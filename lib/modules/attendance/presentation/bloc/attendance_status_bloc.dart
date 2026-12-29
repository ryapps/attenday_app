import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_failure.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../../schedule/domain/entities/my_schedule_entity.dart';
import '../../../schedule/domain/entities/schedule_entity.dart';
import '../../../schedule/domain/repositories/my_schedule_repository.dart';

enum AttendanceStatusLoadStatus { initial, loading, loaded, empty, failure }

final class AttendanceStatusState {
  const AttendanceStatusState({
    this.loadStatus = AttendanceStatusLoadStatus.initial,
    this.status,
    this.message,
    this.activeAttendanceId,
    this.todaySchedules = const [],
    this.todayAttendances = const [],
    this.scheduleMessage,
    this.timelineMessage,
  });

  final AttendanceStatusLoadStatus loadStatus;
  final AttendanceStatusEntity? status;
  final String? message;
  final String? activeAttendanceId;
  final List<MyScheduleEntity> todaySchedules;
  final List<AttendanceEntity> todayAttendances;
  final String? scheduleMessage;
  final String? timelineMessage;

  AttendanceStatusState copyWith({
    AttendanceStatusLoadStatus? loadStatus,
    AttendanceStatusEntity? status,
    String? message,
    String? activeAttendanceId,
    List<MyScheduleEntity>? todaySchedules,
    List<AttendanceEntity>? todayAttendances,
    String? scheduleMessage,
    String? timelineMessage,
    bool clearStatus = false,
    bool clearMessage = false,
    bool clearActiveAttendance = false,
    bool clearScheduleMessage = false,
    bool clearTimelineMessage = false,
  }) => AttendanceStatusState(
    loadStatus: loadStatus ?? this.loadStatus,
    status: clearStatus ? null : status ?? this.status,
    message: clearMessage ? null : message ?? this.message,
    activeAttendanceId: clearActiveAttendance
        ? null
        : activeAttendanceId ?? this.activeAttendanceId,
    todaySchedules: todaySchedules ?? this.todaySchedules,
    todayAttendances: todayAttendances ?? this.todayAttendances,
    scheduleMessage: clearScheduleMessage
        ? null
        : scheduleMessage ?? this.scheduleMessage,
    timelineMessage: clearTimelineMessage
        ? null
        : timelineMessage ?? this.timelineMessage,
  );
}

sealed class AttendanceStatusEvent {
  const AttendanceStatusEvent();
}

final class AttendanceStatusLoadRequested extends AttendanceStatusEvent {
  const AttendanceStatusLoadRequested();
}

final class AttendanceStatusRefreshRequested extends AttendanceStatusEvent {
  const AttendanceStatusRefreshRequested();
}

class AttendanceStatusBloc
    extends Bloc<AttendanceStatusEvent, AttendanceStatusState> {
  AttendanceStatusBloc(this._repository, {this.scheduleRepository})
    : super(const AttendanceStatusState()) {
    on<AttendanceStatusLoadRequested>(_load);
    on<AttendanceStatusRefreshRequested>(_load);
  }

  final AttendanceRepository _repository;
  final MyScheduleRepository? scheduleRepository;
  int _requestId = 0;

  Future<void> _load(
    AttendanceStatusEvent event,
    Emitter<AttendanceStatusState> emit,
  ) async {
    final requestId = ++_requestId;
    final refreshing = event is AttendanceStatusRefreshRequested;
    emit(
      state.copyWith(
        loadStatus: refreshing
            ? state.status == null
                  ? AttendanceStatusLoadStatus.loading
                  : state.loadStatus
            : AttendanceStatusLoadStatus.loading,
        clearMessage: true,
        clearActiveAttendance: true,
        clearScheduleMessage: true,
        clearTimelineMessage: true,
      ),
    );
    try {
      final status = await _repository.getStatus();
      if (requestId != _requestId) return;
      String? activeAttendanceId;
      if (status.canCheckOut) {
        final history = await _repository.getHistory(limit: 100);
        final active = history.attendances
            .where((item) => item.checkInAt != null && item.checkOutAt == null)
            .toList(growable: false);
        if (active.length == 1) activeAttendanceId = active.first.id;
      }
      if (requestId != _requestId) return;

      final today = DateTime.now();
      List<MyScheduleEntity> schedules = const [];
      String? scheduleMessage;
      if (scheduleRepository != null && status.assignments.isNotEmpty) {
        try {
          final assignmentIds = status.assignments
              .map((assignment) => assignment.assignmentId)
              .toSet();
          final result = await scheduleRepository!.getMySchedules(
            startDate: GawenDateFormatter.apiDate(
              today.subtract(const Duration(days: 1)),
            ),
            endDate: GawenDateFormatter.apiDate(
              today.add(const Duration(days: 1)),
            ),
          );
          schedules =
              result.schedules
                  .where(
                    (schedule) =>
                        assignmentIds.contains(schedule.id) &&
                        schedule.status == ScheduleStatus.published,
                  )
                  .toList()
                ..sort(
                  (first, second) => first.startsAt.compareTo(second.startsAt),
                );
        } on ApiFailure catch (error) {
          scheduleMessage = error.message;
        }
      }

      List<AttendanceEntity> todayAttendances = const [];
      String? timelineMessage;
      try {
        todayAttendances = await _loadTodayAttendances(today);
      } on ApiFailure catch (error) {
        timelineMessage = error.message;
      }
      if (requestId != _requestId) return;

      emit(
        state.copyWith(
          loadStatus: status.state == AttendanceActionKind.notScheduled
              ? AttendanceStatusLoadStatus.empty
              : AttendanceStatusLoadStatus.loaded,
          status: status,
          activeAttendanceId: activeAttendanceId,
          todaySchedules: schedules,
          todayAttendances: todayAttendances,
          scheduleMessage: scheduleMessage,
          timelineMessage: timelineMessage,
          clearMessage: true,
        ),
      );
    } on ApiFailure catch (error) {
      if (requestId != _requestId) return;
      emit(
        state.copyWith(
          loadStatus: AttendanceStatusLoadStatus.failure,
          message: error.message,
          clearActiveAttendance: true,
        ),
      );
    }
  }

  Future<List<AttendanceEntity>> _loadTodayAttendances(DateTime today) async {
    final startDate = GawenDateFormatter.apiDate(
      today.subtract(const Duration(days: 1)),
    );
    final endDate = GawenDateFormatter.apiDate(
      today.add(const Duration(days: 1)),
    );
    final all = <String, AttendanceEntity>{};
    var page = 1;
    var expectedTotal = 0;
    var totalPages = 0;
    do {
      final result = await _repository.getHistory(
        startDate: startDate,
        endDate: endDate,
        page: page,
        limit: 100,
      );
      if (result.pagination.page != page ||
          result.pagination.total < 0 ||
          result.pagination.totalPages < 0 ||
          (page == 1 &&
              result.pagination.totalPages == 0 &&
              result.pagination.total != 0) ||
          (page > 1 &&
              (result.pagination.total != expectedTotal ||
                  result.pagination.totalPages != totalPages))) {
        throw const ApiFailure('Pagination riwayat absensi tidak valid.');
      }
      if (page == 1) {
        expectedTotal = result.pagination.total;
        totalPages = result.pagination.totalPages;
      }
      for (final attendance in result.attendances) {
        all[attendance.id] = attendance;
      }
      page++;
    } while (page <= totalPages);

    if (all.length != expectedTotal) {
      throw const ApiFailure('Data riwayat absensi belum lengkap.');
    }
    return all.values
        .where(
          (attendance) =>
              attendance.workDate == GawenDateFormatter.apiDate(today) ||
              _isToday(attendance.checkInAt, today) ||
              _isToday(attendance.checkOutAt, today),
        )
        .toList()
      ..sort((first, second) {
        final firstTime = first.checkInAt ?? first.checkOutAt;
        final secondTime = second.checkInAt ?? second.checkOutAt;
        if (firstTime == null) return secondTime == null ? 0 : 1;
        if (secondTime == null) return -1;
        return firstTime.compareTo(secondTime);
      });
  }

  bool _isToday(DateTime? value, DateTime today) {
    if (value == null) return false;
    final local = value.toLocal();
    return local.year == today.year &&
        local.month == today.month &&
        local.day == today.day;
  }
}
