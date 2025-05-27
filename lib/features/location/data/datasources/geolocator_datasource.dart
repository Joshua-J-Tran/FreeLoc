import 'package:flutter/cupertino.dart';
import 'package:free_loc/core/error/exceptions.dart';
import 'package:geolocator/geolocator.dart';

abstract class GeolocatorDataSource {
  Future<Position> getCurrentPosition();
}

class GeolocatorDataSourceImpl implements GeolocatorDataSource {
  @override
  Future<Position> getCurrentPosition() async {
    try {
      debugPrint('Checking if location services are enabled');
      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        debugPrint('Location services are disabled, prompting to enable');
        await Geolocator.openLocationSettings();
        throw LocationException(
            'Location services are disabled. Please enable them.');
      }

      debugPrint('Checking location permission');
      LocationPermission permission = await Geolocator.checkPermission();
      debugPrint('Permission checked: $permission');

      if (permission == LocationPermission.denied) {
        debugPrint('Permission denied, requesting permission');
        permission = await Geolocator.requestPermission();
        debugPrint('Permission request result: $permission');
        if (permission == LocationPermission.denied) {
          throw LocationException('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('Permission denied forever, opening app settings');
        await Geolocator.openAppSettings();
        throw LocationException(
            'Location permissions permanently denied. Please enable in settings.');
      }

      // Request background location permission (Android 10+)
      if (permission != LocationPermission.always) {
        debugPrint('Requesting background location permission');
        permission = await Geolocator.requestPermission();
        debugPrint('Background permission request result: $permission');
        if (permission != LocationPermission.always) {
          await Geolocator.openAppSettings();
          throw LocationException(
              'Background location permission required. Please enable in settings.');
        }
      }

      debugPrint('Fetching position with high accuracy');
      return await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
    } catch (e) {
      debugPrint('Error in getCurrentPosition: $e');
      throw LocationException('Failed to get location: $e');
    }
  }
}
