import 'package:free_loc/features/database/data/datasources/sqflite_datasource.dart';
import 'package:free_loc/features/database/data/models/location_model.dart';

abstract class DatabaseRepository {
  Future<List<LocationModel>> getLocations({int? owner});

  Future<void> deleteLocationsByOwner(int owner);

  Future<void> insertLocation(LocationModel location);

  Future<void> close();
}

class DatabaseRepositoryImpl implements DatabaseRepository {
  final DatabaseDataSource _dataSource;

  DatabaseRepositoryImpl(this._dataSource);

  @override
  Future<List<LocationModel>> getLocations({int? owner}) =>
      _dataSource.getLocations(owner: owner);

  @override
  Future<void> insertLocation(LocationModel location) =>
      _dataSource.insertLocation(location);

  @override
  Future<void> deleteLocationsByOwner(int owner) =>
      _dataSource.deleteLocationsByOwner(owner);

  @override
  Future<void> close() => _dataSource.close();
}
