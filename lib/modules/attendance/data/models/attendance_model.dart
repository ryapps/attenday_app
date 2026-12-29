import '../../domain/entities/attendance_entity.dart';

class AttendanceModel {
  const AttendanceModel();

  static AttendanceStatus statusFromJson(Object? value) => switch (value) {
    'PRESENT' => AttendanceStatus.present,
    'LATE' => AttendanceStatus.late,
    'INCOMPLETE' => AttendanceStatus.incomplete,
    'ABSENT' => AttendanceStatus.absent,
    _ => throw const FormatException('Status attendance tidak valid.'),
  };

  static AttendanceStatusEntity statusEntityFromJson(
    Map<String, dynamic> json,
  ) {
    final state = actionStateFromJson(json['state']);
    final actions = _actionList(json['availableActions']);
    final assignmentsValue = json['assignments'];
    if (assignmentsValue is! List ||
        assignmentsValue.any((item) => item is! Map<String, dynamic>)) {
      throw const FormatException('Data readiness attendance tidak valid.');
    }
    final assignments = assignmentsValue
        .cast<Map<String, dynamic>>()
        .map(
          (item) => AttendanceAssignmentStatus(
            assignmentId: _requiredString(item['assignmentId']),
            state: actionStateFromJson(item['state']),
            availableActions: _actionList(item['availableActions']),
            reason: item['reason'] as String?,
            timeEligible:
                item['timeReadiness'] is Map &&
                (item['timeReadiness'] as Map)['eligible'] == true,
          ),
        )
        .toList(growable: false);
    return AttendanceStatusEntity(
      state: state,
      availableActions: actions,
      reason: json['reason'] as String?,
      assignmentId: json['assignmentId'] as String?,
      assignments: assignments,
    );
  }

  static AttendanceActionKind actionStateFromJson(Object? value) =>
      switch (value) {
        'NOT_SCHEDULED' => AttendanceActionKind.notScheduled,
        'BEFORE_CHECK_IN_WINDOW' => AttendanceActionKind.beforeCheckInWindow,
        'CHECK_IN_AVAILABLE' => AttendanceActionKind.checkInAvailable,
        'CHECK_IN_EXPIRED' => AttendanceActionKind.checkInExpired,
        'WAITING_FOR_CHECK_OUT' => AttendanceActionKind.waitingForCheckOut,
        'CHECK_OUT_AVAILABLE' => AttendanceActionKind.checkOutAvailable,
        'COMPLETED' => AttendanceActionKind.completed,
        'ABSENT' => AttendanceActionKind.absent,
        'INCOMPLETE' => AttendanceActionKind.incomplete,
        'UNAVAILABLE' => AttendanceActionKind.unavailable,
        _ => throw const FormatException('State attendance tidak valid.'),
      };

  static List<AttendanceAction> _actionList(Object? value) {
    if (value == null) return const [];
    if (value is! List) {
      throw const FormatException('Action attendance tidak valid.');
    }
    return value
        .map(
          (action) => switch (action) {
            'CHECK_IN' => AttendanceAction.checkIn,
            'CHECK_OUT' => AttendanceAction.checkOut,
            _ => throw const FormatException(
              'Action attendance tidak dikenal.',
            ),
          },
        )
        .toList(growable: false);
  }

  static AttendanceEntity fromJson(Map<String, dynamic> json) {
    final snapshotValue = json['scheduleSnapshot'];
    if (snapshotValue is! Map<String, dynamic>) {
      throw const FormatException('Snapshot jadwal attendance tidak valid.');
    }
    final evidenceValue = json['evidence'];
    if (evidenceValue is! Map<String, dynamic>) {
      throw const FormatException('Status bukti attendance tidak valid.');
    }
    return AttendanceEntity(
      id: _requiredString(json['id']),
      status: statusFromJson(json['status']),
      workDate: json['workDate'] as String?,
      scheduleSnapshot: AttendanceScheduleSnapshot(
        workDate: snapshotValue['workDate'] as String?,
        startTime: snapshotValue['startTime'] as String?,
        endTime: snapshotValue['endTime'] as String?,
        timezone: snapshotValue['timezone'] as String?,
        instantsVerified: snapshotValue['instantsVerified'] == true,
      ),
      checkInAt: _dateTime(json['checkInAt']),
      checkOutAt: _dateTime(json['checkOutAt']),
      checkInAccuracyMeters: json['checkInAccuracyMeters'] as num?,
      checkOutAccuracyMeters: json['checkOutAccuracyMeters'] as num?,
      evidence: AttendanceEvidenceAvailability(
        checkInAvailable: evidenceValue['checkInAvailable'] == true,
        checkOutAvailable: evidenceValue['checkOutAvailable'] == true,
      ),
      createdAt: _dateTime(json['createdAt']),
      updatedAt: _dateTime(json['updatedAt']),
    );
  }

  static String _requiredString(Object? value) {
    if (value is! String || value.isEmpty) {
      throw const FormatException('Respons attendance tidak valid.');
    }
    return value;
  }

  static DateTime? _dateTime(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
