enum AttendanceStatus { present, late, incomplete, absent }

enum AttendanceActionKind {
  notScheduled,
  beforeCheckInWindow,
  checkInAvailable,
  checkInExpired,
  waitingForCheckOut,
  checkOutAvailable,
  completed,
  absent,
  incomplete,
  unavailable,
}

class AttendanceAssignmentStatus {
  const AttendanceAssignmentStatus({
    required this.assignmentId,
    required this.state,
    required this.availableActions,
    this.reason,
    this.timeEligible = false,
  });

  final String assignmentId;
  final AttendanceActionKind state;
  final List<AttendanceAction> availableActions;
  final String? reason;
  final bool timeEligible;
}

enum AttendanceAction { checkIn, checkOut }

class AttendanceStatusEntity {
  const AttendanceStatusEntity({
    required this.state,
    required this.availableActions,
    this.reason,
    this.assignmentId,
    this.assignments = const [],
  });

  final AttendanceActionKind state;
  final List<AttendanceAction> availableActions;
  final String? reason;
  final String? assignmentId;
  final List<AttendanceAssignmentStatus> assignments;

  bool get canCheckIn =>
      availableActions.contains(AttendanceAction.checkIn) &&
      assignmentId != null;

  bool get canCheckOut =>
      availableActions.contains(AttendanceAction.checkOut) &&
      assignmentId != null;
}

class AttendanceScheduleSnapshot {
  const AttendanceScheduleSnapshot({
    this.workDate,
    this.startTime,
    this.endTime,
    this.timezone,
    this.instantsVerified = false,
  });

  final String? workDate;
  final String? startTime;
  final String? endTime;
  final String? timezone;
  final bool instantsVerified;
}

class AttendanceEvidenceAvailability {
  const AttendanceEvidenceAvailability({
    required this.checkInAvailable,
    required this.checkOutAvailable,
  });

  final bool checkInAvailable;
  final bool checkOutAvailable;
}

class AttendanceEntity {
  const AttendanceEntity({
    required this.id,
    required this.status,
    required this.scheduleSnapshot,
    required this.evidence,
    this.workDate,
    this.checkInAt,
    this.checkOutAt,
    this.checkInAccuracyMeters,
    this.checkOutAccuracyMeters,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final AttendanceStatus status;
  final String? workDate;
  final AttendanceScheduleSnapshot scheduleSnapshot;
  final DateTime? checkInAt;
  final DateTime? checkOutAt;
  final num? checkInAccuracyMeters;
  final num? checkOutAccuracyMeters;
  final AttendanceEvidenceAvailability evidence;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

class AttendancePagination {
  const AttendancePagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final int page;
  final int limit;
  final int total;
  final int totalPages;
}
