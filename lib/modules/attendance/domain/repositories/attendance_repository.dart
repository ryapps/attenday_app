import '../entities/attendance_entity.dart';

abstract interface class AttendanceRepository {
  Future<AttendanceStatusEntity> getStatus();

  Future<
    ({List<AttendanceEntity> attendances, AttendancePagination pagination})
  >
  getHistory({
    String? startDate,
    String? endDate,
    AttendanceStatus? status,
    int page = 1,
    int limit = 20,
  });

  Future<AttendanceEntity> getDetail(String attendanceId);

  Future<AttendanceEntity> checkIn({
    required String assignmentId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required String photoPath,
  });

  Future<AttendanceEntity> checkOut({
    required String attendanceId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required String photoPath,
  });
}
