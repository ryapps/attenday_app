import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_failure.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';

enum AttendanceHistoryLoadStatus {
  initial,
  loading,
  loaded,
  loadingMore,
  empty,
  failure,
}

final class AttendanceHistoryState {
  const AttendanceHistoryState({
    this.loadStatus = AttendanceHistoryLoadStatus.initial,
    this.attendances = const [],
    this.pagination,
    this.message,
  });

  final AttendanceHistoryLoadStatus loadStatus;
  final List<AttendanceEntity> attendances;
  final AttendancePagination? pagination;
  final String? message;

  AttendanceHistoryState copyWith({
    AttendanceHistoryLoadStatus? loadStatus,
    List<AttendanceEntity>? attendances,
    AttendancePagination? pagination,
    String? message,
    bool clearPagination = false,
    bool clearMessage = false,
  }) => AttendanceHistoryState(
    loadStatus: loadStatus ?? this.loadStatus,
    attendances: attendances ?? this.attendances,
    pagination: clearPagination ? null : pagination ?? this.pagination,
    message: clearMessage ? null : message ?? this.message,
  );
}

sealed class AttendanceHistoryEvent {
  const AttendanceHistoryEvent();
}

final class AttendanceHistoryLoadRequested extends AttendanceHistoryEvent {
  const AttendanceHistoryLoadRequested({
    this.startDate,
    this.endDate,
    this.status,
    this.page = 1,
  });
  final String? startDate;
  final String? endDate;
  final AttendanceStatus? status;
  final int page;
}

final class AttendanceHistoryRefreshRequested extends AttendanceHistoryEvent {
  const AttendanceHistoryRefreshRequested({
    this.startDate,
    this.endDate,
    this.status,
  });
  final String? startDate;
  final String? endDate;
  final AttendanceStatus? status;
}

class AttendanceHistoryBloc
    extends Bloc<AttendanceHistoryEvent, AttendanceHistoryState> {
  AttendanceHistoryBloc(this._repository)
    : super(const AttendanceHistoryState()) {
    on<AttendanceHistoryLoadRequested>(_load);
    on<AttendanceHistoryRefreshRequested>(_loadRefresh);
  }

  final AttendanceRepository _repository;
  int _requestId = 0;

  Future<void> _load(
    AttendanceHistoryLoadRequested event,
    Emitter<AttendanceHistoryState> emit,
  ) async {
    final requestId = ++_requestId;
    emit(
      state.copyWith(
        loadStatus: event.page > 1 && state.attendances.isNotEmpty
            ? AttendanceHistoryLoadStatus.loadingMore
            : AttendanceHistoryLoadStatus.loading,
        clearMessage: true,
      ),
    );
    await _fetch(
      emit,
      requestId,
      startDate: event.startDate,
      endDate: event.endDate,
      status: event.status,
      page: event.page,
      append: event.page > 1,
    );
  }

  Future<void> _loadRefresh(
    AttendanceHistoryRefreshRequested event,
    Emitter<AttendanceHistoryState> emit,
  ) async {
    await _fetch(
      emit,
      ++_requestId,
      startDate: event.startDate,
      endDate: event.endDate,
      status: event.status,
      page: 1,
    );
  }

  Future<void> _fetch(
    Emitter<AttendanceHistoryState> emit,
    int requestId, {
    String? startDate,
    String? endDate,
    AttendanceStatus? status,
    required int page,
    bool append = false,
  }) async {
    try {
      final result = await _repository.getHistory(
        startDate: startDate,
        endDate: endDate,
        status: status,
        page: page,
        limit: 20,
      );
      if (requestId != _requestId) return;
      final mergedAttendances = append
          ? {
              for (final attendance in state.attendances)
                attendance.id: attendance,
              for (final attendance in result.attendances)
                attendance.id: attendance,
            }.values.toList(growable: false)
          : result.attendances;
      emit(
        state.copyWith(
          loadStatus: mergedAttendances.isEmpty
              ? AttendanceHistoryLoadStatus.empty
              : AttendanceHistoryLoadStatus.loaded,
          attendances: mergedAttendances,
          pagination: result.pagination,
          clearMessage: true,
        ),
      );
    } on ApiFailure catch (error) {
      if (requestId != _requestId) return;
      emit(
        state.copyWith(
          loadStatus: AttendanceHistoryLoadStatus.failure,
          message: error.message,
        ),
      );
    }
  }
}
