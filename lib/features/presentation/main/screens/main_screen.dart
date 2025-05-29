import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:free_loc/features/presentation/shared/widgets/app_bar.dart';
import 'package:free_loc/features/presentation/shared/widgets/bottom_app_bar.dart';
import 'package:free_loc/features/presentation/shared/widgets/circular_button.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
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
    return Scaffold(
      appBar: const MainAppBar(
        title: "Main",
      ),
      body: Center(
        child: CircularToggleButton(
          isActive: _isServiceRunning,
          onPressed: _toggleService,
        ),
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
    );
  }
}
