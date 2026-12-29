import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/router/route_names.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/core/utils/date_formatter.dart';
import 'package:frontend/modules/attendance/domain/entities/attendance_entity.dart';
import 'package:frontend/modules/attendance/domain/repositories/attendance_repository.dart';
import 'package:frontend/modules/attendance/domain/services/attendance_capture_service.dart';
import 'package:frontend/modules/attendance/presentation/bloc/attendance_action_bloc.dart';
import 'package:frontend/modules/attendance/presentation/bloc/attendance_history_bloc.dart';
import 'package:frontend/modules/attendance/presentation/bloc/attendance_statistics_bloc.dart';
import 'package:frontend/modules/attendance/presentation/bloc/attendance_status_bloc.dart';
import 'package:frontend/modules/attendance/presentation/pages/attendance_page.dart';
import 'package:frontend/modules/attendance/presentation/pages/attendance_history_page.dart';
import 'package:frontend/modules/auth/data/auth_repository.dart';
import 'package:frontend/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/modules/schedule/domain/entities/my_schedule_entity.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_entity.dart';
import 'package:frontend/modules/schedule/domain/repositories/my_schedule_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('attendance tabs switch content and fit supported widths', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _FakeAttendanceRepository();
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthBloc(AuthRepository())),
          BlocProvider(
            create: (_) => AttendanceStatusBloc(
              repository,
              scheduleRepository: _FakeMyScheduleRepository(),
            ),
          ),
          BlocProvider(
            create: (_) =>
                AttendanceActionBloc(repository, _FakeCaptureService()),
          ),
          BlocProvider(create: (_) => AttendanceHistoryBloc(repository)),
          BlocProvider(create: (_) => AttendanceStatisticsBloc(repository)),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const AttendancePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ringkasan bulanan'), findsOneWidget);
    expect(find.text('Absensi belum tersedia'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('attendance-tab-history')));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada riwayat absensi'), findsOneWidget);
    expect(find.text('Ringkasan bulanan'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Terlambat'));
    await tester.tap(find.byKey(const ValueKey('attendance-month-previous')));
    await tester.pumpAndSettle();
    final previousMonth = DateTime(
      DateTime.now().year,
      DateTime.now().month - 1,
    );
    final previousMonthLabel =
        '${GawenDateFormatter.month(previousMonth)} ${previousMonth.year}';
    expect(find.text(previousMonthLabel), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('attendance-tab-dashboard')));
    await tester.pumpAndSettle();
    expect(find.text(previousMonthLabel), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('attendance-tab-history')));
    await tester.pumpAndSettle();
    final lateFilter = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Terlambat'),
    );
    expect(lateFilter.selected, isTrue);

    for (final width in [360.0, 375.0, 393.0, 430.0]) {
      tester.view.physicalSize = Size(width, 852);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Width: $width dp');
    }
  });

  testWidgets('history item opens the existing attendance detail route', (
    tester,
  ) async {
    final repository = _FakeAttendanceRepository()
      ..history = [
        AttendanceEntity(
          id: 'attendance-1',
          status: AttendanceStatus.present,
          workDate: GawenDateFormatter.apiDate(DateTime.now()),
          scheduleSnapshot: const AttendanceScheduleSnapshot(),
          evidence: const AttendanceEvidenceAvailability(
            checkInAvailable: false,
            checkOutAvailable: false,
          ),
        ),
      ];
    final router = GoRouter(
      initialLocation: '/history',
      routes: [
        GoRoute(
          path: '/history',
          builder: (_, _) => const AttendanceHistoryPage(),
        ),
        GoRoute(
          path: AppRoutes.attendanceDetail,
          builder: (_, state) =>
              Text('Detail ${state.pathParameters['attendanceId']}'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AttendanceHistoryBloc(repository)),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hadir').last);
    await tester.pumpAndSettle();
    expect(find.text('Detail attendance-1'), findsOneWidget);
  });
}

class _FakeAttendanceRepository implements AttendanceRepository {
  List<AttendanceEntity> history = const [];

  @override
  Future<AttendanceStatusEntity> getStatus() async =>
      const AttendanceStatusEntity(
        state: AttendanceActionKind.unavailable,
        availableActions: [],
        reason: 'ASSIGNMENT_TIMEZONE_NOT_VERIFIED',
        assignmentId: 'assignment-1',
        assignments: [
          AttendanceAssignmentStatus(
            assignmentId: 'assignment-1',
            state: AttendanceActionKind.unavailable,
            availableActions: [],
            reason: 'ASSIGNMENT_TIMEZONE_NOT_VERIFIED',
          ),
        ],
      );

  @override
  Future<
    ({List<AttendanceEntity> attendances, AttendancePagination pagination})
  >
  getHistory({
    String? startDate,
    String? endDate,
    AttendanceStatus? status,
    int page = 1,
    int limit = 20,
  }) async {
    final start = (page - 1) * limit;
    final items = start >= history.length
        ? const <AttendanceEntity>[]
        : history.skip(start).take(limit).toList(growable: false);
    return (
      attendances: items,
      pagination: AttendancePagination(
        page: page,
        limit: limit,
        total: history.length,
        totalPages: history.isEmpty ? 0 : (history.length / limit).ceil(),
      ),
    );
  }

  @override
  Future<AttendanceEntity> getDetail(String attendanceId) =>
      throw UnimplementedError();

  @override
  Future<AttendanceEntity> checkIn({
    required String assignmentId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required String photoPath,
  }) => throw UnimplementedError();

  @override
  Future<AttendanceEntity> checkOut({
    required String attendanceId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required String photoPath,
  }) => throw UnimplementedError();
}

class _FakeCaptureService implements AttendanceCaptureService {
  @override
  Future<AttendanceLocation> acquireLocation() async =>
      const AttendanceLocation(latitude: -6.2, longitude: 106.8, accuracy: 10);

  @override
  Future<String?> takeSelfie() async => null;
}

class _FakeMyScheduleRepository implements MyScheduleRepository {
  @override
  Future<MyScheduleCollection> getMySchedules({
    required String startDate,
    required String endDate,
  }) async => (
    schedules: const <MyScheduleEntity>[],
    capacitySummaries: const <ScheduleCapacitySummary>[],
  );

  @override
  Future<MyScheduleEntity> getMyScheduleDetail(String scheduleId) =>
      throw UnimplementedError();
}
