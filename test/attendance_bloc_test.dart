import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/network/api_failure.dart';
import 'package:frontend/modules/attendance/domain/entities/attendance_entity.dart';
import 'package:frontend/modules/attendance/domain/repositories/attendance_repository.dart';
import 'package:frontend/modules/attendance/domain/services/attendance_capture_service.dart';
import 'package:frontend/modules/attendance/presentation/bloc/attendance_action_bloc.dart';
import 'package:frontend/modules/attendance/presentation/bloc/attendance_history_bloc.dart';
import 'package:frontend/modules/attendance/presentation/bloc/attendance_statistics_bloc.dart';
import 'package:frontend/modules/attendance/presentation/bloc/attendance_status_bloc.dart';

void main() {
  test('status BLoC loads server action state', () async {
    final repository = _FakeAttendanceRepository()
      ..status = const AttendanceStatusEntity(
        state: AttendanceActionKind.checkInAvailable,
        availableActions: [AttendanceAction.checkIn],
        assignmentId: 'assignment-1',
      );
    final bloc = AttendanceStatusBloc(repository);
    bloc.add(const AttendanceStatusLoadRequested());
    await _until(
      bloc.stream,
      (state) => state.loadStatus == AttendanceStatusLoadStatus.loaded,
    );
    expect(bloc.state.status?.canCheckIn, isTrue);
    await bloc.close();
  });

  test('status BLoC handles timezone unavailable', () async {
    final repository = _FakeAttendanceRepository()
      ..status = const AttendanceStatusEntity(
        state: AttendanceActionKind.unavailable,
        availableActions: [],
        reason: 'ASSIGNMENT_TIMEZONE_NOT_VERIFIED',
      );
    final bloc = AttendanceStatusBloc(repository);
    bloc.add(const AttendanceStatusLoadRequested());
    await _until(
      bloc.stream,
      (state) => state.loadStatus == AttendanceStatusLoadStatus.loaded,
    );
    expect(bloc.state.status?.reason, 'ASSIGNMENT_TIMEZONE_NOT_VERIFIED');
    await bloc.close();
  });

  test('check-in prepares preview and submits once', () async {
    final repository = _FakeAttendanceRepository();
    final capture = _FakeCaptureService();
    final bloc = AttendanceActionBloc(repository, capture);
    bloc.add(const AttendancePrepareCheckIn('assignment-1'));
    await _until(
      bloc.stream,
      (state) => state.status == AttendanceActionStatus.preview,
    );
    bloc.add(const AttendanceConfirmCheckIn('assignment-1'));
    bloc.add(const AttendanceConfirmCheckIn('assignment-1'));
    await _until(
      bloc.stream,
      (state) => state.status == AttendanceActionStatus.success,
    );
    expect(repository.checkInCalls, 1);
    await bloc.close();
  });

  test('GPS accuracy rejection becomes capture failure', () async {
    final capture = _FakeCaptureService()
      ..locationFailure = AttendanceCaptureFailure.locationAccuracyTooLow;
    final bloc = AttendanceActionBloc(_FakeAttendanceRepository(), capture);
    bloc.add(const AttendancePrepareCheckIn('assignment-1'));
    await _until(
      bloc.stream,
      (state) => state.status == AttendanceActionStatus.failure,
    );
    expect(bloc.state.message, contains('50 meter'));
    await bloc.close();
  });

  test('location timeout becomes friendly failure', () async {
    final capture = _FakeCaptureService()
      ..locationFailure = AttendanceCaptureFailure.locationTimeout;
    final bloc = AttendanceActionBloc(_FakeAttendanceRepository(), capture);
    bloc.add(const AttendancePrepareCheckIn('assignment-1'));
    await _until(
      bloc.stream,
      (state) => state.status == AttendanceActionStatus.failure,
    );
    expect(bloc.state.message, contains('30 detik'));
    await bloc.close();
  });

  test('camera permission failure prevents attendance submission', () async {
    final repository = _FakeAttendanceRepository();
    final capture = _FakeCaptureService()
      ..selfieFailure = AttendanceCaptureFailure.cameraPermissionDenied;
    final bloc = AttendanceActionBloc(repository, capture);
    bloc.add(const AttendancePrepareCheckIn('assignment-1'));
    await _until(
      bloc.stream,
      (state) => state.status == AttendanceActionStatus.failure,
    );

    expect(bloc.state.message, contains('Izin kamera'));
    expect(repository.checkInCalls, 0);
    await bloc.close();
  });

  test('check-out requires attendance ID and submits once', () async {
    final repository = _FakeAttendanceRepository();
    final bloc = AttendanceActionBloc(repository, _FakeCaptureService());
    bloc.add(const AttendancePrepareCheckOut('attendance-1'));
    await _until(
      bloc.stream,
      (state) => state.status == AttendanceActionStatus.preview,
    );
    bloc.add(const AttendanceConfirmCheckOut('attendance-1'));
    await _until(
      bloc.stream,
      (state) => state.status == AttendanceActionStatus.success,
    );
    expect(repository.checkOutCalls, 1);
    await bloc.close();
  });

  test('history pagination returns loaded and next page', () async {
    final repository = _FakeAttendanceRepository()
      ..history = [
        const AttendanceEntity(
          id: 'attendance-1',
          status: AttendanceStatus.present,
          scheduleSnapshot: AttendanceScheduleSnapshot(
            workDate: '2026-12-01',
            startTime: '08:00',
            endTime: '16:00',
            timezone: 'Asia/Jakarta',
            instantsVerified: true,
          ),
          evidence: AttendanceEvidenceAvailability(
            checkInAvailable: true,
            checkOutAvailable: false,
          ),
        ),
      ];
    final bloc = AttendanceHistoryBloc(repository);
    bloc.add(const AttendanceHistoryLoadRequested(page: 1));
    await _until(
      bloc.stream,
      (state) => state.loadStatus == AttendanceHistoryLoadStatus.loaded,
    );
    expect(bloc.state.attendances, hasLength(1));
    expect(repository.historyCalls, 1);
    await bloc.close();
  });

  test('history empty state', () async {
    final bloc = AttendanceHistoryBloc(_FakeAttendanceRepository());
    bloc.add(const AttendanceHistoryLoadRequested());
    await _until(
      bloc.stream,
      (state) => state.loadStatus == AttendanceHistoryLoadStatus.empty,
    );
    await bloc.close();
  });

  test('history keeps existing items while loading the next page', () async {
    final repository = _FakeAttendanceRepository()
      ..history = List.generate(
        21,
        (index) => _attendance('attendance-$index', AttendanceStatus.present),
      );
    final bloc = AttendanceHistoryBloc(repository);
    bloc.add(const AttendanceHistoryLoadRequested());
    await _until(
      bloc.stream,
      (state) => state.loadStatus == AttendanceHistoryLoadStatus.loaded,
    );

    final loadingMore = _until(
      bloc.stream,
      (state) => state.loadStatus == AttendanceHistoryLoadStatus.loadingMore,
    );
    bloc.add(const AttendanceHistoryLoadRequested(page: 2));
    await loadingMore;
    await _until(
      bloc.stream,
      (state) =>
          state.loadStatus == AttendanceHistoryLoadStatus.loaded &&
          state.attendances.length == 21,
    );
    expect(bloc.state.attendances, hasLength(21));
    await bloc.close();
  });

  test('monthly statistics load every history page before counting', () async {
    final repository = _FakeAttendanceRepository()
      ..history = List.generate(
        101,
        (index) => _attendance('attendance-$index', switch (index % 4) {
          0 => AttendanceStatus.present,
          1 => AttendanceStatus.late,
          2 => AttendanceStatus.absent,
          _ => AttendanceStatus.incomplete,
        }),
      );
    final bloc = AttendanceStatisticsBloc(repository);
    bloc.add(AttendanceStatisticsMonthRequested(DateTime(2026, 12)));
    await _until(
      bloc.stream,
      (state) => state.loadStatus == AttendanceStatisticsLoadStatus.loaded,
    );

    expect(repository.historyCalls, 2);
    expect(repository.requestedRanges.first, ('2026-12-01', '2026-12-31'));
    expect(bloc.state.statistics?.present, 26);
    expect(bloc.state.statistics?.late, 25);
    expect(bloc.state.statistics?.absent, 25);
    expect(bloc.state.statistics?.incomplete, 25);
    await bloc.close();
  });

  test(
    'monthly statistics do not expose partial pages after an error',
    () async {
      final repository = _FakeAttendanceRepository()
        ..history = List.generate(
          101,
          (index) => _attendance('attendance-$index', AttendanceStatus.present),
        )
        ..failHistoryPage = 2;
      final bloc = AttendanceStatisticsBloc(repository);
      bloc.add(AttendanceStatisticsMonthRequested(DateTime(2026, 12)));
      await _until(
        bloc.stream,
        (state) => state.loadStatus == AttendanceStatisticsLoadStatus.failure,
      );

      expect(bloc.state.statistics, isNull);
      await bloc.close();
    },
  );
}

Future<T> _until<T>(Stream<T> stream, bool Function(T state) predicate) =>
    stream.firstWhere(predicate);

class _FakeAttendanceRepository implements AttendanceRepository {
  AttendanceStatusEntity status = const AttendanceStatusEntity(
    state: AttendanceActionKind.notScheduled,
    availableActions: [],
  );
  List<AttendanceEntity> history = const [];
  int checkInCalls = 0;
  int checkOutCalls = 0;
  int historyCalls = 0;
  int? failHistoryPage;
  final List<(String?, String?)> requestedRanges = [];

  @override
  Future<AttendanceStatusEntity> getStatus() async => status;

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
    historyCalls++;
    requestedRanges.add((startDate, endDate));
    if (page == failHistoryPage) {
      throw const ApiFailure('Riwayat tidak dapat dimuat.');
    }
    final start = (page - 1) * limit;
    final pageItems = start >= history.length
        ? const <AttendanceEntity>[]
        : history.skip(start).take(limit).toList(growable: false);
    return (
      attendances: pageItems,
      pagination: AttendancePagination(
        page: page,
        limit: limit,
        total: history.length,
        totalPages: history.isEmpty ? 0 : (history.length / limit).ceil(),
      ),
    );
  }

  @override
  Future<AttendanceEntity> getDetail(String attendanceId) async =>
      history.first;

  @override
  Future<AttendanceEntity> checkIn({
    required String assignmentId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required String photoPath,
  }) async {
    checkInCalls++;
    return AttendanceEntity(
      id: 'attendance-1',
      status: AttendanceStatus.present,
      scheduleSnapshot: AttendanceScheduleSnapshot(),
      evidence: AttendanceEvidenceAvailability(
        checkInAvailable: true,
        checkOutAvailable: false,
      ),
    );
  }

  @override
  Future<AttendanceEntity> checkOut({
    required String attendanceId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required String photoPath,
  }) async {
    checkOutCalls++;
    return AttendanceEntity(
      id: attendanceId,
      status: AttendanceStatus.present,
      scheduleSnapshot: AttendanceScheduleSnapshot(),
      evidence: AttendanceEvidenceAvailability(
        checkInAvailable: true,
        checkOutAvailable: true,
      ),
    );
  }
}

AttendanceEntity _attendance(String id, AttendanceStatus status) =>
    AttendanceEntity(
      id: id,
      status: status,
      scheduleSnapshot: const AttendanceScheduleSnapshot(),
      evidence: const AttendanceEvidenceAvailability(
        checkInAvailable: false,
        checkOutAvailable: false,
      ),
    );

class _FakeCaptureService implements AttendanceCaptureService {
  AttendanceCaptureFailure? locationFailure;
  AttendanceCaptureFailure? selfieFailure;

  @override
  Future<AttendanceLocation> acquireLocation() async {
    if (locationFailure != null) throw locationFailure!;
    return const AttendanceLocation(
      latitude: -6.2,
      longitude: 106.8,
      accuracy: 10,
    );
  }

  @override
  Future<String?> takeSelfie() async {
    if (selfieFailure != null) throw selfieFailure!;
    return '/tmp/selfie.jpg';
  }
}
