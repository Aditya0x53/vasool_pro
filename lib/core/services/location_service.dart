import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

/// Result wrapper for location operations.
class LocationResult {
  const LocationResult({
    required this.success,
    this.position,
    this.errorMessage,
  });

  final bool success;
  final Position? position;
  final String? errorMessage;

  factory LocationResult.failure(String message) =>
      LocationResult(success: false, errorMessage: message);

  factory LocationResult.ok(Position position) =>
      LocationResult(success: true, position: position);
}

/// Geolocator-based location access for collection geo-tagging.
class LocationService {
  LocationService();

  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  Future<LocationPermission> checkPermission() =>
      Geolocator.checkPermission();

  Future<LocationPermission> requestPermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      await openAppSettings();
    }
    return permission;
  }

  Future<LocationResult> getCurrentPosition({
    LocationAccuracy accuracy = LocationAccuracy.high,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    try {
      if (!await isServiceEnabled()) {
        return LocationResult.failure(
          'Location services are disabled. Please enable GPS.',
        );
      }

      final permission = await requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return LocationResult.failure(
          'Location permission denied. Enable it in app settings.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: accuracy,
          timeLimit: timeout,
        ),
      );

      return LocationResult.ok(position);
    } on LocationServiceDisabledException {
      return LocationResult.failure('Location services are disabled.');
    } on PermissionDeniedException {
      return LocationResult.failure('Location permission denied.');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[LocationService] getCurrentPosition failed: $e');
      }
      return LocationResult.failure('Unable to fetch location: $e');
    }
  }

  Future<double?> distanceInMeters({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) async {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  Stream<Position> watchPosition({
    LocationAccuracy accuracy = LocationAccuracy.high,
    int distanceFilter = 10,
  }) {
    return Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
      ),
    );
  }
}

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});
