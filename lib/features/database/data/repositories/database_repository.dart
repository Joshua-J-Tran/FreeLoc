import '../datasources/sqflite_datasource.dart';
import '../models/location_model.dart';

abstract class DatabaseRepository {
  Future<void> saveLocation(LocationModel location);

  Future<List<LocationModel>> getLocations();
}

class DatabaseRepositoryImpl implements DatabaseRepository {
  final DatabaseDataSource dataSource;

  DatabaseRepositoryImpl(this.dataSource);

  @override
  Future<void> saveLocation(LocationModel location) async {
    await dataSource.saveLocation(location);
  }

  @override
  Future<List<LocationModel>> getLocations() async {
    return await dataSource.getLocations();
  }
}
