import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:free_loc/features/database/bloc/database_bloc.dart';
import 'package:free_loc/features/database/data/models/location_model.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> initializeService() async {
  if (!await _requestPermissions()) {
    debugPrint('Permissions denied, cannot start service');
    return;
  }

  final service = FlutterBackgroundService();
  const channel = AndroidNotificationChannel(
    'my_foreground',
    'Foreground Service',
    description: 'Notifications for foreground service',
    importance: Importance.low,
  );

  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  if (Platform.isAndroid) {
    await flutterLocalNotificationsPlugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: true,
      isForegroundMode: true,
      notificationChannelId: 'my_foreground',
      initialNotificationTitle: 'Free Loc',
      initialNotificationContent: 'Service running',
      foregroundServiceNotificationId: 888,
      foregroundServiceTypes: [AndroidForegroundType.location],
    ),
    iosConfiguration: IosConfiguration(autoStart: true),
  );

  // Listen for location updates in the main isolate
  service.on('addLocation').listen((event) {
    if (event != null) {
      try {
        final location = {
          'latitude': event['latitude'] as double,
          'longitude': event['longitude'] as double,
          'timestamp': event['timestamp'] as String,
          'owner': event['owner'] as int,
          'status': event['status'] as int,
        };
        // Use GetIt in main isolate
        final databaseBloc = GetIt.instance<DatabaseBloc>();
        databaseBloc.add(AddLocation(LocationModel.fromMap(location)));
        debugPrint(
            'Main isolate: Dispatched location: ${location['latitude']}, ${location['longitude']}');
      } catch (e) {
        debugPrint('Error dispatching location in main isolate: $e');
      }
    }
  });

  debugPrint('Starting service');
  await service.startService();
}

Future<bool> _requestPermissions() async {
  final locationStatus = await Permission.location.request();
  final notificationStatus = await Permission.notification.request();
  debugPrint('Location status: $locationStatus');
  debugPrint('Notification status: $notificationStatus');
  return locationStatus.isGranted && notificationStatus.isGranted;
}

@pragma('vm:entry-point')
Future<void> onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  if (service is AndroidServiceInstance) {
    await service.setAsForegroundService();
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
      debugPrint('Foreground mode activated');
    });
  }

  service.on('stopService').listen((event) {
    service.stopSelf();
    debugPrint('Service stopped');
  });

  Timer.periodic(const Duration(seconds: 5), (timer) async {
    if (service is AndroidServiceInstance &&
        await service.isForegroundService()) {
      try {
        // Update notification
        await flutterLocalNotificationsPlugin.show(
          888,
          'Free Loc',
          'Running at ${DateTime.now()}',
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'my_foreground',
              'Foreground Service',
              channelDescription: 'Notifications for foreground service',
              importance: Importance.low,
              priority: Priority.low,
              ongoing: true,
              icon: '@mipmap/ic_launcher',
            ),
          ),
        );
        await service.setForegroundNotificationInfo(
          title: 'Free Loc Service',
          content: 'Updated at ${DateTime.now()}',
        );

        // Fetch location
        try {
          final position = await Geolocator.getCurrentPosition(
              locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ));
          final location = LocationModel(
            latitude: position.latitude,
            longitude: position.longitude,
            timestamp: DateTime.now(),
            owner: 0,
            status: 0,
          );
          // Send to main isolate
          service.invoke('addLocation', location.toMap());
          debugPrint(
              'Background isolate: Sent location: ${location.latitude}, ${location.longitude}');
        } catch (e) {
          debugPrint('Error fetching location: $e');
        }

        // Device info
        final deviceInfo = DeviceInfoPlugin();
        String? device;
        if (Platform.isAndroid) {
          final androidInfo = await deviceInfo.androidInfo;
          device = androidInfo.model;
        } else if (Platform.isIOS) {
          final iosInfo = await deviceInfo.iosInfo;
          device = iosInfo.model;
        }

        service.invoke(
          'update',
          {
            'current_date': DateTime.now().toIso8601String(),
            'device': device,
          },
        );
      } catch (e) {
        debugPrint('Error in timer: $e');
      }
    }
    debugPrint('FLUTTER BACKGROUND SERVICE: ${DateTime.now()}');
  });
}
