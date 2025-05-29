import 'package:flutter/cupertino.dart';
import 'package:free_loc/app/app.dart';
import 'package:free_loc/bootstrap.dart';
import 'package:free_loc/core/di/injection.dart';
import 'package:free_loc/core/services/background_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setup();
  await initializeService();
  await bootstrap(() => const App());
}
