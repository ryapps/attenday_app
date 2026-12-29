import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
import '../domain/entities/attendance_entity.dart';
import '../domain/repositories/attendance_repository.dart';
import 'models/attendance_model.dart';

class RestAttendanceRepository implements AttendanceRepository {
  RestAttendanceRepository({Dio? client}) : _client = client ?? ApiClient.dio;

  final Dio _client;

  @override
  Future<AttendanceStatusEntity> getStatus() => executeApiRequest(() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/api/me/attendance/status',
    );
    final data = _data(response, 'Respons status absensi tidak valid.');
    return AttendanceModel.statusEntityFromJson(data);
  });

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
  }) => executeApiRequest(() async {
    final queryParameters = <String, dynamic>{'page': page, 'limit': limit};
    if (startDate != null) queryParameters['startDate'] = startDate;
    if (endDate != null) queryParameters['endDate'] = endDate;
    if (status != null) queryParameters['status'] = _statusApi(status);
    final response = await _client.get<Map<String, dynamic>>(
      '/api/me/attendance',
      queryParameters: queryParameters,
    );
    final data = _data(response, 'Respons riwayat absensi tidak valid.');
    final raw = data['attendances'];
    if (raw is! List || raw.any((item) => item is! Map<String, dynamic>)) {
      throw const ApiFailure('Data riwayat absensi tidak valid.');
    }
    final rawPagination = data['pagination'];
    if (rawPagination is! Map<String, dynamic>) {
      throw const ApiFailure('Pagination riwayat absensi tidak valid.');
    }
    final attendances = raw
        .cast<Map<String, dynamic>>()
        .map(AttendanceModel.fromJson)
        .toList(growable: false);
    final pagination = AttendancePagination(
      page: rawPagination['page'] as int,
      limit: rawPagination['limit'] as int,
      total: rawPagination['total'] as int,
      totalPages: rawPagination['totalPages'] as int,
    );
    return (attendances: attendances, pagination: pagination);
  });

  @override
  Future<AttendanceEntity> getDetail(String attendanceId) =>
      executeApiRequest(() async {
        final response = await _client.get<Map<String, dynamic>>(
          '/api/me/attendance/$attendanceId',
        );
        final data = _data(response, 'Respons detail absensi tidak valid.');
        final raw = data['attendance'];
        if (raw is! Map<String, dynamic>) {
          throw const ApiFailure('Data detail absensi tidak valid.');
        }
        return AttendanceModel.fromJson(raw);
      });

  @override
  Future<AttendanceEntity> checkIn({
    required String assignmentId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required String photoPath,
  }) => _submit(
    '/api/me/attendance/check-in',
    fields: {
      'assignmentId': assignmentId,
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'accuracy': accuracy.toString(),
    },
    photoPath: photoPath,
  );

  @override
  Future<AttendanceEntity> checkOut({
    required String attendanceId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required String photoPath,
  }) => _submit(
    '/api/me/attendance/check-out',
    fields: {
      'attendanceId': attendanceId,
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'accuracy': accuracy.toString(),
    },
    photoPath: photoPath,
  );

  Future<AttendanceEntity> _submit(
    String path, {
    required Map<String, String> fields,
    required String photoPath,
  }) => executeApiRequest(() async {
    final extension = photoPath.split('.').last.toLowerCase();
    final subtype = switch (extension) {
      'jpg' || 'jpeg' => 'jpeg',
      'png' => 'png',
      'webp' => 'webp',
      _ => throw const ApiFailure('Pilih foto selfie JPEG, PNG, atau WebP.'),
    };
    if (await File(photoPath).length() > 5 * 1024 * 1024) {
      throw const ApiFailure('Ukuran selfie maksimal 5 MB.');
    }
    final response = await _client.post<Map<String, dynamic>>(
      path,
      data: FormData.fromMap({
        ...fields,
        'photo': await MultipartFile.fromFile(
          photoPath,
          filename: 'attendance.$extension',
          contentType: DioMediaType('image', subtype),
        ),
      }),
      options: Options(
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    final data = _data(response, 'Respons absensi tidak valid.');
    final raw = data['attendance'];
    if (raw is! Map<String, dynamic>) {
      throw const ApiFailure('Data absensi tidak valid.');
    }
    return AttendanceModel.fromJson(raw);
  });

  Map<String, dynamic> _data(
    Response<Map<String, dynamic>> response,
    String message,
  ) {
    final data = response.data?['data'];
    if (data is! Map<String, dynamic>) throw ApiFailure(message);
    return data;
  }

  String _statusApi(AttendanceStatus status) => switch (status) {
    AttendanceStatus.present => 'PRESENT',
    AttendanceStatus.late => 'LATE',
    AttendanceStatus.incomplete => 'INCOMPLETE',
    AttendanceStatus.absent => 'ABSENT',
  };
}
