import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:free_loc/core/di/injection.dart';
import 'package:free_loc/features/database/bloc/database_bloc.dart';
import 'package:free_loc/features/location/bloc/location_bloc.dart';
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

  void _navigateTo(String route) {
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<LocationBloc>()),
        BlocProvider(
          create: (context) =>
              getIt<DatabaseBloc>()..add(LoadLocations(owner: 1)),
        ),
      ],
      child: Scaffold(
        appBar: const MainAppBar(title: "Me"),
        body: Column(
          children: [
// Location Info
            BlocBuilder<LocationBloc, LocationState>(
              builder: (context, state) {
                String lastUpdated = 'Never';
                String position = 'Unknown';
                if (state is LocationLoaded) {
                  lastUpdated = timeago.format(state.position.timestamp);
                  position =
                      'Lat ${state.position.latitude.toStringAsFixed(4)}, Lon ${state.position.longitude.toStringAsFixed(4)}';
                } else if (state is LocationError) {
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
                      const Text('Status: Temp',
                          style: TextStyle(fontSize: 16)),
                    ],
                  ),
                );
              },
            ),
// Location Grid
            Expanded(
              child: BlocBuilder<DatabaseBloc, DatabaseState>(
                builder: (context, state) {
                  if (state is DatabaseLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is DatabaseLoaded) {
                    return LocationGrid();
                  } else if (state is DatabaseError) {
                    return Center(child: Text('Error: ${state.message}'));
                  }
                  return const Center(child: Text('No locations'));
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: MainBottomAppBar(
          onCenterButtonPressed: _toggleService,
        ),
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
