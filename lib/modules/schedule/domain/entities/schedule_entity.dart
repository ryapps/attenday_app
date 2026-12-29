import '../../../shift/domain/entities/shift_entity.dart';
import 'schedule_employee_entity.dart';

enum ScheduleStatus { draft, published, cancelled }

class ScheduleCapacitySummary {
  const ScheduleCapacitySummary({
    required this.shiftId,
    required this.workDate,
    required this.capacity,
    required this.filled,
    required this.remaining,
    required this.isFull,
  });

  final String shiftId;
  final String workDate;
  final int capacity;
  final int filled;
  final int remaining;
  final bool isFull;
}

class ScheduleEntity {
  const ScheduleEntity({
    required this.id,
    required this.organizationId,
    required this.employeeId,
    required this.shiftId,
    required this.workDate,
    required this.startTime,
    required this.endTime,
    required this.startsAt,
    required this.endsAt,
    required this.status,
    required this.employee,
    this.shift,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.capacitySummary,
  });

  final String id;
  final String organizationId;
  final String employeeId;
  final String? shiftId;
  final DateTime workDate;
  final String startTime;
  final String endTime;
  final DateTime startsAt;
  final DateTime endsAt;
  final ScheduleStatus status;
  final ScheduleEmployeeEntity employee;
  final ShiftEntity? shift;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final ScheduleCapacitySummary? capacitySummary;

  int get durationMinutes => endsAt.difference(startsAt).inMinutes;

  bool get crossesMidnight =>
      _minutesOfDay(endTime) <= _minutesOfDay(startTime);
}

int _minutesOfDay(String value) {
  final parts = value.split(':');
  if (parts.length != 2) {
    throw const FormatException('Waktu shift tidak valid.');
  }
  final hours = int.tryParse(parts[0]);
  final minutes = int.tryParse(parts[1]);
  if (hours == null ||
      minutes == null ||
      hours < 0 ||
      hours > 23 ||
      minutes < 0 ||
      minutes > 59) {
    throw const FormatException('Waktu shift tidak valid.');
  }
  return hours * 60 + minutes;
}

class SchedulePagination {
  const SchedulePagination({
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
