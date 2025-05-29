import 'package:flutter/material.dart';

class MainBottomAppBar extends StatelessWidget {
  final VoidCallback onCenterButtonPressed;

  const MainBottomAppBar({
    super.key,
    required this.onCenterButtonPressed,
  });

  void _navigateTo(BuildContext context, String route) {
    if (ModalRoute.of(context)?.settings.name != route) {
      Navigator.pushNamed(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: Colors.white,
      shape: CircularNotchedRectangle(),
      notchMargin: 12.0,
      child: SizedBox(
        height: 60.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(Icons.group, color: Colors.black87),
              onPressed: () => _navigateTo(context, '/friends'),
              tooltip: 'Friends',
            ),
            IconButton(
              icon: const Icon(Icons.person, color: Colors.black87),
              onPressed: () => _navigateTo(context, '/me'),
              tooltip: 'Me',
            ),
            const SizedBox(width: 64),
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.black87),
              onPressed: () => _navigateTo(context, '/settings'),
              tooltip: 'Settings',
            ),
            IconButton(
              icon: const Icon(Icons.info, color: Colors.black87),
              onPressed: () => _navigateTo(context, '/info'),
              tooltip: 'Info',
            ),
          ],
        ),
      ),
    );
  }
}
