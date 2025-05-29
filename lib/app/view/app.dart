import 'package:flutter/material.dart';
import 'package:free_loc/features/presentation/main/screens/main_screen.dart';
import 'package:free_loc/features/presentation/me/screens/me_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Free Loc',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const MainScreen(),
        // Placeholder routes for future screens
        '/me': (context) => const MeScreen(),
        '/history': (context) => const Placeholder(),
        '/settings': (context) => const Placeholder(),
        '/info': (context) => const Placeholder(),
      },
    );
  }
}
