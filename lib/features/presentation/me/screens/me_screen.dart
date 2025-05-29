import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:free_loc/core/di/injection.dart';
import 'package:free_loc/features/database/bloc/database_bloc.dart';
import 'package:free_loc/features/presentation/me/widgets/location_grid.dart';
import 'package:free_loc/features/presentation/shared/widgets/app_bar.dart';
import 'package:free_loc/features/presentation/shared/widgets/bottom_app_bar.dart';
import 'package:free_loc/features/presentation/shared/widgets/circular_button.dart';
import 'package:timeago/timeago.dart' as timeago;

class MeScreen extends StatefulWidget {
  const MeScreen({super.key});

  @override
  State<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends State<MeScreen> {
  bool _isServiceRunning = false;

  @override
  void initState() {
    super.initState();
    _checkServiceStatus();
  }

  Future<void> _checkServiceStatus() async {
    final service = FlutterBackgroundService();
    final isRunning = await service.isRunning();
    setState(() {
      _isServiceRunning = isRunning;
    });
  }

  Future<void> _toggleService() async {
    final service = FlutterBackgroundService();
    try {
      if (_isServiceRunning) {
        service.invoke('stopService');
        debugPrint('Service stopped');
      } else {
        await service.startService();
        debugPrint('Service started');
      }
      setState(() {
        _isServiceRunning = !_isServiceRunning;
      });
    } catch (e) {
      debugPrint('Error toggling service: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<DatabaseBloc>()..add(const LoadLocations(owner: 0)),
      child: Scaffold(
        appBar: const MainAppBar(title: 'Me'),
        body: Column(
          children: [
            // Location Info
            BlocBuilder<DatabaseBloc, DatabaseState>(
              builder: (context, state) {
                String lastUpdated = 'Never';
                String position = 'Unknown';
                String status = 'Temp';
                if (state is DatabaseLoaded && state.locations.isNotEmpty) {
                  final latestLocation = state.locations.last;
                  lastUpdated = timeago.format(latestLocation.timestamp);
                  position =
                      'Lat ${latestLocation.latitude.toStringAsFixed(4)}, Lon ${latestLocation.longitude.toStringAsFixed(4)}';
                  status = 'Status: ${latestLocation.status}';
                } else if (state is DatabaseError) {
                  position = 'Error: ${state.message}';
                }
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Last Updated: $lastUpdated',
                          style: const TextStyle(fontSize: 16)),
                      Text('At Position: $position',
                          style: const TextStyle(fontSize: 16)),
                      Text(status, style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                );
              },
            ),
            // Location Grid
            const Expanded(child: LocationGrid()),
          ],
        ),
        bottomNavigationBar:
            MainBottomAppBar(onCenterButtonPressed: _toggleService),
        floatingActionButton: FloatingActionButton(
          onPressed: _toggleService,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: CircularToggleButton(
            isActive: _isServiceRunning,
            onPressed: _toggleService,
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      ),
    );
  }
}
