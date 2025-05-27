import 'package:flutter/cupertino.dart';
import 'package:free_loc/app/app.dart';
import 'package:free_loc/bootstrap.dart';
import 'package:free_loc/core/di/injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setup();
  // await initializeBackgroundService();
  await bootstrap(() => const App());
}
