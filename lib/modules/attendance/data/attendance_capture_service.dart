import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../domain/services/attendance_capture_service.dart';

class PlatformAttendanceCaptureService implements AttendanceCaptureService {
  PlatformAttendanceCaptureService({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  @override
  Future<AttendanceLocation> acquireLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw AttendanceCaptureFailure.locationServicesDisabled;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw AttendanceCaptureFailure.locationPermissionDenied;
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 30),
        ),
      ).timeout(const Duration(seconds: 31));
      if (!position.latitude.isFinite ||
          !position.longitude.isFinite ||
          position.latitude < -90 ||
          position.latitude > 90 ||
          position.longitude < -180 ||
          position.longitude > 180) {
        throw AttendanceCaptureFailure.locationUnavailable;
      }
      if (!position.accuracy.isFinite || position.accuracy <= 0) {
        throw AttendanceCaptureFailure.locationAccuracyTooLow;
      }
      if (position.accuracy > 50) {
        throw AttendanceCaptureFailure.locationAccuracyTooLow;
      }
      return AttendanceLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
      );
    } on TimeoutException {
      throw AttendanceCaptureFailure.locationTimeout;
    } on AttendanceCaptureFailure {
      rethrow;
    } on Exception {
      throw AttendanceCaptureFailure.locationUnavailable;
    }
  }

  @override
  Future<String?> takeSelfie() async {
    final XFile? image;
    try {
      image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 90,
        maxWidth: 1024,
        maxHeight: 1024,
      );
    } on PlatformException catch (error) {
      final errorDetails = '${error.code} ${error.message}'.toLowerCase();
      if (errorDetails.contains('denied') ||
          errorDetails.contains('restricted')) {
        throw AttendanceCaptureFailure.cameraPermissionDenied;
      }
      throw AttendanceCaptureFailure.selfieUnavailable;
    }
    if (image == null) return null;
    final extension = image.name.split('.').last.toLowerCase();
    if (!{'jpg', 'jpeg', 'png', 'webp'}.contains(extension)) {
      throw AttendanceCaptureFailure.selfieInvalid;
    }
    final size = await image.length();
    if (size <= 0) throw AttendanceCaptureFailure.selfieUnavailable;
    if (size > 5 * 1024 * 1024) {
      throw AttendanceCaptureFailure.selfieTooLarge;
    }
    if (!await File(image.path).exists()) {
      throw AttendanceCaptureFailure.selfieUnavailable;
    }
    return image.path;
  }
}
