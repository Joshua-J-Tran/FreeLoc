import 'package:free_loc/features/database/bloc/database_bloc.dart';
import 'package:free_loc/features/database/data/datasources/sqflite_datasource.dart';
import 'package:free_loc/features/database/data/repositories/database_repository.dart';
import 'package:free_loc/features/location/data/datasources/geolocator_datasource.dart';
import 'package:free_loc/features/location/data/repositories/location_repository.dart';
import 'package:get_it/get_it.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

final getIt = GetIt.instance;

Future<void> setup() async {
  try {
    // Geolocator
    getIt.registerSingleton<GeolocatorDataSource>(GeolocatorDataSourceImpl());
    getIt.registerSingleton<LocationRepository>(
        LocationRepositoryImpl(getIt<GeolocatorDataSource>()));

    // Sqflite
    final database = await SqfliteDataSource.init();
    getIt.registerSingleton<sqflite.Database>(database);
    getIt.registerSingleton<DatabaseDataSource>(
        SqfliteDataSource(getIt<sqflite.Database>()));
    getIt.registerSingleton<DatabaseRepository>(
        DatabaseRepositoryImpl(getIt<DatabaseDataSource>()));

    // DatabaseBloc
    getIt.registerSingleton<DatabaseBloc>(
        DatabaseBloc(getIt<DatabaseRepository>()));
  } catch (e) {
    print('Injection setup failed: $e');
    rethrow;
  }
}
