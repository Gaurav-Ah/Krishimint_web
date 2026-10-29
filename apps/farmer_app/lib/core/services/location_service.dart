import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

enum LocationStatus {
  success,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  error,
}

class LocationResult {
  final LocationStatus status;
  final LatLng? position;
  final String? message;

  const LocationResult({
    required this.status,
    this.position,
    this.message,
  });

  bool get isSuccess => status == LocationStatus.success && position != null;

  String get displayMessage {
    switch (status) {
      case LocationStatus.success:
        return 'Location acquired';
      case LocationStatus.serviceDisabled:
        return 'Location services (GPS) are disabled on your device.';
      case LocationStatus.permissionDenied:
        return 'Location permission was denied.';
      case LocationStatus.permissionDeniedForever:
        return 'Location permission permanently denied. Enable it in device Settings.';
      case LocationStatus.timeout:
        return 'Location request timed out. Using default region center.';
      case LocationStatus.error:
        return message ?? 'Unable to determine location.';
    }
  }
}

class LocationService {
  /// Default agricultural hub (Nashik, Maharashtra) used when GPS is disabled or denied.
  static const LatLng defaultLocation = LatLng(19.9975, 73.7898);
  static const String defaultLocationName = 'Nashik, Maharashtra';

  /// Determines whether given coordinates are valid on Earth.
  static bool isValidCoordinate(double? lat, double? lng) {
    if (lat == null || lng == null) return false;
    if (lat.isNaN || lng.isNaN) return false;
    return lat >= -90.0 && lat <= 90.0 && lng >= -180.0 && lng <= 180.0;
  }

  /// Request current GPS location safely with timeout and permission checks.
  Future<LocationResult> getCurrentPosition({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          status: LocationStatus.serviceDisabled,
          message: 'Location services are disabled on this device.',
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationResult(
            status: LocationStatus.permissionDenied,
            message: 'Location permission was denied.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          status: LocationStatus.permissionDeniedForever,
          message: 'Location permission is permanently denied.',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: timeout,
        ),
      );

      if (!isValidCoordinate(pos.latitude, pos.longitude)) {
        return const LocationResult(
          status: LocationStatus.error,
          message: 'Device reported invalid coordinates.',
        );
      }

      return LocationResult(
        status: LocationStatus.success,
        position: LatLng(pos.latitude, pos.longitude),
      );
    } on TimeoutException {
      return const LocationResult(
        status: LocationStatus.timeout,
        message: 'Location request timed out.',
      );
    } catch (e) {
      debugPrint('LocationService.getCurrentPosition error: $e');
      return LocationResult(
        status: LocationStatus.error,
        message: e.toString(),
      );
    }
  }
}
