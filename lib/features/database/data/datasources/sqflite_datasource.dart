import 'package:free_loc/core/error/exceptions.dart';
import 'package:free_loc/features/database/data/models/location_model.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

abstract class DatabaseDataSource {
  Future<void> saveLocation(LocationModel location);

  Future<List<LocationModel>> getLocations();
}

class SqfliteDataSource implements DatabaseDataSource {
  final sqflite.Database database;

  SqfliteDataSource(this.database);

  static Future<sqflite.Database> initialize() async {
    final path = await sqflite.getDatabasesPath();
    return await sqflite.openDatabase(
      '$path/locations.db',
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE locations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            latitude REAL,
            longitude REAL,
            timestamp TEXT
          )
        ''');
      },
    );
  }

  @override
  Future<void> saveLocation(LocationModel location) async {
    try {
      await database.insert(
        'locations',
        location.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw DatabaseException('Failed to save location: $e');
    }
  }

  @override
  Future<List<LocationModel>> getLocations() async {
    try {
      final List<Map<String, dynamic>> maps = await database.query('locations');
      return List.generate(maps.length, (i) => LocationModel.fromMap(maps[i]));
    } catch (e) {
      throw DatabaseException('Failed to fetch locations: $e');
    }
  }
}
