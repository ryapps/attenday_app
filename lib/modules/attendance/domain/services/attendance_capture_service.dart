enum AttendanceCaptureFailure {
  cameraPermissionDenied,
  locationPermissionDenied,
  locationServicesDisabled,
  locationTimeout,
  locationUnavailable,
  locationAccuracyTooLow,
  selfieUnavailable,
  selfieTooLarge,
  selfieInvalid,
}

class AttendanceLocation {
  const AttendanceLocation({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
  });

  final double latitude;
  final double longitude;
  final double accuracy;
}

class AttendanceCapturedEvidence {
  const AttendanceCapturedEvidence({
    required this.location,
    required this.photoPath,
  });

  final AttendanceLocation location;
  final String photoPath;
}

abstract interface class AttendanceCaptureService {
  Future<AttendanceLocation> acquireLocation();
  Future<String?> takeSelfie();
}
