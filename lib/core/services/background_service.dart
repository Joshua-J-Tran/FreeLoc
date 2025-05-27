import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:free_loc/core/di/injection.dart';
import 'package:free_loc/features/location/bloc/location_bloc.dart';
import 'package:geolocator/geolocator.dart';

Future<bool> _checkAndRequestPermissions() async {
  try {
    debugPrint('Checking location services and permissions');
    final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isServiceEnabled) {
      debugPrint('Location services disabled');
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      debugPrint('Requesting location permission');
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('Location permission denied');
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('Location permission permanently denied');
      return false;
    }

    // Request background location permission
    if (permission != LocationPermission.always) {
      debugPrint('Requesting background location permission');
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.always) {
        debugPrint('Background location permission not granted');
        return false;
      }
    }

    debugPrint('All required permissions granted');
    return true;
  } catch (e) {
    debugPrint('Error checking permissions: $e');
    return false;
  }
}

Future<void> initializeBackgroundService() async {
  final hasPermissions = await _checkAndRequestPermissions();
  if (!hasPermissions) {
    debugPrint('Cannot start background service: missing permissions');
    return;
  }

  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      isForegroundMode: true,
      autoStart: true,
      notificationChannelId: 'location_service',
      initialNotificationTitle: 'Free Loc',
      initialNotificationContent: 'Tracking location in the background',
      foregroundServiceNotificationId: 888,
      foregroundServiceTypes: [AndroidForegroundType.location],
    ),
    iosConfiguration: IosConfiguration(), // Placeholder for iOS
  );

  await service.startService();
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });
    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });
    service.on('stopService').listen((event) {
      service.stopSelf();
    });
  }

  debugPrint('Background service started');
  await setup(); // Initialize GetIt dependencies

  final locationBloc = getIt<LocationBloc>();
  Timer.periodic(const Duration(hours: 1), (timer) async {
    debugPrint('Periodic location fetch at ${DateTime.now()}');
    try {
      locationBloc.add(FetchLocation());
      debugPrint('FetchLocation event dispatched');
    } catch (e) {
      debugPrint('Error in background location fetch: $e');
    }
  });

  // Immediate fetch on start
  try {
    locationBloc.add(FetchLocation());
    debugPrint('Initial FetchLocation event dispatched');
  } catch (e) {
    debugPrint('Error in initial background location fetch: $e');
  }
}
