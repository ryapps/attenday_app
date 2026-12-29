import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_failure.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../domain/services/attendance_capture_service.dart';

enum AttendanceActionStatus {
  idle,
  capturing,
  preview,
  submitting,
  success,
  failure,
}

final class AttendanceActionState {
  const AttendanceActionState({
    this.status = AttendanceActionStatus.idle,
    this.attendance,
    this.location,
    this.photoPath,
    this.message,
  });

  final AttendanceActionStatus status;
  final AttendanceEntity? attendance;
  final AttendanceLocation? location;
  final String? photoPath;
  final String? message;

  bool get isSubmitting =>
      status == AttendanceActionStatus.submitting ||
      status == AttendanceActionStatus.capturing;

  AttendanceActionState copyWith({
    AttendanceActionStatus? status,
    AttendanceEntity? attendance,
    AttendanceLocation? location,
    String? photoPath,
    String? message,
    bool clearAttendance = false,
    bool clearEvidence = false,
    bool clearMessage = false,
  }) => AttendanceActionState(
    status: status ?? this.status,
    attendance: clearAttendance ? null : attendance ?? this.attendance,
    location: clearEvidence ? null : location ?? this.location,
    photoPath: clearEvidence ? null : photoPath ?? this.photoPath,
    message: clearMessage ? null : message ?? this.message,
  );
}

sealed class AttendanceActionEvent {
  const AttendanceActionEvent();
}

final class AttendancePrepareCheckIn extends AttendanceActionEvent {
  const AttendancePrepareCheckIn(this.assignmentId);
  final String assignmentId;
}

final class AttendancePrepareCheckOut extends AttendanceActionEvent {
  const AttendancePrepareCheckOut(this.attendanceId);
  final String attendanceId;
}

final class AttendanceConfirmCheckIn extends AttendanceActionEvent {
  const AttendanceConfirmCheckIn(this.assignmentId);
  final String assignmentId;
}

final class AttendanceConfirmCheckOut extends AttendanceActionEvent {
  const AttendanceConfirmCheckOut(this.attendanceId);
  final String attendanceId;
}

final class AttendanceActionReset extends AttendanceActionEvent {
  const AttendanceActionReset();
}

class AttendanceActionBloc
    extends Bloc<AttendanceActionEvent, AttendanceActionState> {
  AttendanceActionBloc(this._repository, this._captureService)
    : super(const AttendanceActionState()) {
    on<AttendancePrepareCheckIn>(_prepareCheckIn);
    on<AttendancePrepareCheckOut>(_prepareCheckOut);
    on<AttendanceConfirmCheckIn>(_confirmCheckIn);
    on<AttendanceConfirmCheckOut>(_confirmCheckOut);
    on<AttendanceActionReset>((_, emit) => emit(const AttendanceActionState()));
  }

  final AttendanceRepository _repository;
  final AttendanceCaptureService _captureService;
  bool _submitting = false;

  Future<void> _prepareCheckIn(
    AttendancePrepareCheckIn event,
    Emitter<AttendanceActionState> emit,
  ) => _prepare(event.assignmentId, null, emit);

  Future<void> _prepareCheckOut(
    AttendancePrepareCheckOut event,
    Emitter<AttendanceActionState> emit,
  ) => _prepare(null, event.attendanceId, emit);

  Future<void> _prepare(
    String? assignmentId,
    String? attendanceId,
    Emitter<AttendanceActionState> emit,
  ) async {
    if (_submitting) return;
    emit(
      state.copyWith(
        status: AttendanceActionStatus.capturing,
        clearEvidence: true,
        clearAttendance: true,
        clearMessage: true,
      ),
    );
    try {
      final location = await _captureService.acquireLocation();
      final photoPath = await _captureService.takeSelfie();
      if (photoPath == null) {
        emit(
          state.copyWith(
            status: AttendanceActionStatus.failure,
            message: 'Pengambilan selfie dibatalkan.',
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: AttendanceActionStatus.preview,
          location: location,
          photoPath: photoPath,
          clearMessage: true,
        ),
      );
    } on AttendanceCaptureFailure catch (error) {
      emit(
        state.copyWith(
          status: AttendanceActionStatus.failure,
          message: _captureMessage(error),
        ),
      );
    } on ApiFailure catch (error) {
      emit(
        state.copyWith(
          status: AttendanceActionStatus.failure,
          message: error.message,
        ),
      );
    }
  }

  Future<void> _confirmCheckIn(
    AttendanceConfirmCheckIn event,
    Emitter<AttendanceActionState> emit,
  ) async {
    if (_submitting ||
        state.status != AttendanceActionStatus.preview ||
        state.location == null ||
        state.photoPath == null) {
      return;
    }
    await _submit(
      emit,
      () => _repository.checkIn(
        assignmentId: event.assignmentId,
        latitude: state.location!.latitude,
        longitude: state.location!.longitude,
        accuracy: state.location!.accuracy,
        photoPath: state.photoPath!,
      ),
    );
  }

  Future<void> _confirmCheckOut(
    AttendanceConfirmCheckOut event,
    Emitter<AttendanceActionState> emit,
  ) async {
    if (_submitting ||
        state.status != AttendanceActionStatus.preview ||
        state.location == null ||
        state.photoPath == null) {
      return;
    }
    await _submit(
      emit,
      () => _repository.checkOut(
        attendanceId: event.attendanceId,
        latitude: state.location!.latitude,
        longitude: state.location!.longitude,
        accuracy: state.location!.accuracy,
        photoPath: state.photoPath!,
      ),
    );
  }

  Future<void> _submit(
    Emitter<AttendanceActionState> emit,
    Future<AttendanceEntity> Function() submit,
  ) async {
    _submitting = true;
    emit(
      state.copyWith(
        status: AttendanceActionStatus.submitting,
        clearMessage: true,
      ),
    );
    try {
      final attendance = await submit();
      emit(
        state.copyWith(
          status: AttendanceActionStatus.success,
          attendance: attendance,
          clearEvidence: true,
          clearMessage: true,
        ),
      );
    } on ApiFailure catch (error) {
      emit(
        state.copyWith(
          status: AttendanceActionStatus.failure,
          message: friendlyAttendanceApiMessage(error),
        ),
      );
    } finally {
      _submitting = false;
    }
  }

  String _captureMessage(AttendanceCaptureFailure failure) => switch (failure) {
    AttendanceCaptureFailure.cameraPermissionDenied =>
      'Izin kamera diperlukan untuk mengambil selfie.',
    AttendanceCaptureFailure.locationPermissionDenied =>
      'Izin lokasi diperlukan. Aktifkan izin lokasi Gawen di pengaturan perangkat.',
    AttendanceCaptureFailure.locationServicesDisabled =>
      'Aktifkan layanan lokasi pada perangkat.',
    AttendanceCaptureFailure.locationTimeout =>
      'Lokasi tidak dapat diperoleh dalam 30 detik. Coba lagi.',
    AttendanceCaptureFailure.locationUnavailable =>
      'Lokasi GPS tidak dapat diperoleh. Periksa layanan lokasi lalu coba lagi.',
    AttendanceCaptureFailure.locationAccuracyTooLow =>
      'Akurasi GPS lebih dari 50 meter. Pindah ke area dengan sinyal GPS lebih baik.',
    AttendanceCaptureFailure.selfieUnavailable ||
    AttendanceCaptureFailure.selfieInvalid =>
      'Ambil selfie JPEG, PNG, atau WebP yang valid.',
    AttendanceCaptureFailure.selfieTooLarge => 'Ukuran selfie maksimal 5 MB.',
  };
}

String friendlyAttendanceApiMessage(ApiFailure error) {
  final code = error.code;
  return switch (code) {
    'OUTSIDE_GEOFENCE' => 'Anda berada di luar area kerja.',
    'LOCATION_ACCURACY_TOO_LOW' =>
      'Akurasi GPS melebihi 50 meter. Pindah ke lokasi yang lebih terbuka.',
    'LOCATION_PERMISSION_REQUIRED' ||
    'INVALID_COORDINATES' => 'Izin atau koordinat lokasi tidak valid.',
    'ASSIGNMENT_TIMEZONE_NOT_VERIFIED' =>
      'Snapshot waktu shift belum terverifikasi.',
    'ATTENDANCE_UNAVAILABLE' ||
    'TEMPORARILY_UNAVAILABLE' => 'Layanan absensi sementara tidak tersedia.',
    'CHECK_IN_WINDOW_CLOSED' ||
    'EARLY_CHECK_OUT' ||
    'CHECK_OUT_NOT_OPEN' => 'Waktu absensi belum tersedia atau sudah berakhir.',
    'ATTENDANCE_ALREADY_EXISTS' ||
    'CHECK_OUT_ALREADY_COMPLETED' ||
    'ATTENDANCE_CONFLICT' =>
      'Absensi sudah diproses. Segarkan halaman untuk melihat hasil terbaru.',
    'EVIDENCE_REQUIRED' || 'INVALID_EVIDENCE' || 'EVIDENCE_TOO_LARGE' =>
      'Selfie wajib berupa gambar JPEG, PNG, atau WebP maksimal 5 MB.',
    _ => error.message,
  };
}
