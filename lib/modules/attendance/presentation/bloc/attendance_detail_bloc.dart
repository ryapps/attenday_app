import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_failure.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';

enum AttendanceDetailLoadStatus { initial, loading, loaded, failure }

final class AttendanceDetailState {
  const AttendanceDetailState({
    this.loadStatus = AttendanceDetailLoadStatus.initial,
    this.attendance,
    this.message,
  });

  final AttendanceDetailLoadStatus loadStatus;
  final AttendanceEntity? attendance;
  final String? message;

  AttendanceDetailState copyWith({
    AttendanceDetailLoadStatus? loadStatus,
    AttendanceEntity? attendance,
    String? message,
    bool clearAttendance = false,
    bool clearMessage = false,
  }) => AttendanceDetailState(
    loadStatus: loadStatus ?? this.loadStatus,
    attendance: clearAttendance ? null : attendance ?? this.attendance,
    message: clearMessage ? null : message ?? this.message,
  );
}

final class AttendanceDetailLoadRequested {
  const AttendanceDetailLoadRequested(this.attendanceId);
  final String attendanceId;
}

class AttendanceDetailBloc
    extends Bloc<AttendanceDetailLoadRequested, AttendanceDetailState> {
  AttendanceDetailBloc(this._repository)
    : super(const AttendanceDetailState()) {
    on<AttendanceDetailLoadRequested>(_load);
  }

  final AttendanceRepository _repository;

  Future<void> _load(
    AttendanceDetailLoadRequested event,
    Emitter<AttendanceDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        loadStatus: AttendanceDetailLoadStatus.loading,
        clearAttendance: true,
        clearMessage: true,
      ),
    );
    try {
      final attendance = await _repository.getDetail(event.attendanceId);
      emit(
        state.copyWith(
          loadStatus: AttendanceDetailLoadStatus.loaded,
          attendance: attendance,
          clearMessage: true,
        ),
      );
    } on ApiFailure catch (error) {
      emit(
        state.copyWith(
          loadStatus: AttendanceDetailLoadStatus.failure,
          message: error.message,
        ),
      );
    }
  }
}
