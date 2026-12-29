import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_failure.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';

enum AttendanceStatisticsLoadStatus { initial, loading, loaded, failure }

final class AttendanceStatistics {
  const AttendanceStatistics({
    required this.present,
    required this.late,
    required this.absent,
    required this.incomplete,
  });

  final int present;
  final int late;
  final int absent;
  final int incomplete;

  factory AttendanceStatistics.fromAttendances(
    Iterable<AttendanceEntity> attendances,
  ) {
    var present = 0;
    var late = 0;
    var absent = 0;
    var incomplete = 0;
    for (final attendance in attendances) {
      switch (attendance.status) {
        case AttendanceStatus.present:
          present++;
        case AttendanceStatus.late:
          late++;
        case AttendanceStatus.absent:
          absent++;
        case AttendanceStatus.incomplete:
          incomplete++;
      }
    }
    return AttendanceStatistics(
      present: present,
      late: late,
      absent: absent,
      incomplete: incomplete,
    );
  }
}

final class AttendanceStatisticsState {
  const AttendanceStatisticsState({
    this.loadStatus = AttendanceStatisticsLoadStatus.initial,
    this.month,
    this.statistics,
    this.message,
  });

  final AttendanceStatisticsLoadStatus loadStatus;
  final DateTime? month;
  final AttendanceStatistics? statistics;
  final String? message;

  AttendanceStatisticsState copyWith({
    AttendanceStatisticsLoadStatus? loadStatus,
    DateTime? month,
    AttendanceStatistics? statistics,
    String? message,
    bool clearStatistics = false,
    bool clearMessage = false,
  }) => AttendanceStatisticsState(
    loadStatus: loadStatus ?? this.loadStatus,
    month: month ?? this.month,
    statistics: clearStatistics ? null : statistics ?? this.statistics,
    message: clearMessage ? null : message ?? this.message,
  );
}

final class AttendanceStatisticsMonthRequested {
  const AttendanceStatisticsMonthRequested(this.month);

  final DateTime month;
}

class AttendanceStatisticsBloc
    extends
        Bloc<AttendanceStatisticsMonthRequested, AttendanceStatisticsState> {
  AttendanceStatisticsBloc(this._repository)
    : super(const AttendanceStatisticsState()) {
    on<AttendanceStatisticsMonthRequested>(_load);
  }

  final AttendanceRepository _repository;
  int _requestId = 0;

  Future<void> _load(
    AttendanceStatisticsMonthRequested event,
    Emitter<AttendanceStatisticsState> emit,
  ) async {
    final requestId = ++_requestId;
    final month = DateTime(event.month.year, event.month.month);
    final startDate = _apiDate(month);
    final endDate = _apiDate(DateTime(month.year, month.month + 1, 0));
    emit(
      AttendanceStatisticsState(
        loadStatus: AttendanceStatisticsLoadStatus.loading,
        month: month,
      ),
    );

    try {
      final attendances = <String, AttendanceEntity>{};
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
        if (requestId != _requestId) return;
        if (result.pagination.page != page ||
            result.pagination.total < 0 ||
            result.pagination.totalPages < 0 ||
            (page == 1 &&
                result.pagination.totalPages == 0 &&
                result.pagination.total != 0) ||
            (page > 1 &&
                (result.pagination.total != expectedTotal ||
                    result.pagination.totalPages != totalPages))) {
          throw const ApiFailure('Pagination statistik absensi tidak valid.');
        }
        if (page == 1) {
          expectedTotal = result.pagination.total;
          totalPages = result.pagination.totalPages;
        }
        for (final attendance in result.attendances) {
          attendances[attendance.id] = attendance;
        }
        page++;
      } while (page <= totalPages);

      if (attendances.length != expectedTotal) {
        throw const ApiFailure(
          'Data riwayat belum lengkap untuk menghitung statistik.',
        );
      }
      emit(
        AttendanceStatisticsState(
          loadStatus: AttendanceStatisticsLoadStatus.loaded,
          month: month,
          statistics: AttendanceStatistics.fromAttendances(attendances.values),
        ),
      );
    } on ApiFailure catch (error) {
      if (requestId != _requestId) return;
      emit(
        AttendanceStatisticsState(
          loadStatus: AttendanceStatisticsLoadStatus.failure,
          month: month,
          message: error.message,
        ),
      );
    }
  }

  String _apiDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
