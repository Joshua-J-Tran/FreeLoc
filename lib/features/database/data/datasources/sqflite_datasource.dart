import 'package:free_loc/features/database/data/models/location_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

abstract class DatabaseDataSource {
  Future<List<LocationModel>> getLocations({int? owner});

  Future<void> insertLocation(LocationModel location);

  Future<void> deleteLocationsByOwner(int owner);

  Future<void> close();
}

class SqfliteDataSource implements DatabaseDataSource {
  final Database _database;

  SqfliteDataSource(this._database);

  static Future<Database> init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'locations.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE locations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            timestamp TEXT NOT NULL,
            owner INTEGER NOT NULL,
            status INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  @override
  Future<List<LocationModel>> getLocations({int? owner}) async {
    final maps = await _database.query(
      'locations',
      where: owner != null ? 'owner = ?' : null,
      whereArgs: owner != null ? [owner] : null,
      orderBy: 'timestamp DES',
    );
    return maps.map(LocationModel.fromMap).toList();
  }

  @override
  Future<void> insertLocation(LocationModel location) async {
    await _database.insert('locations', location.toMap());
  }

  @override
  Future<void> deleteLocationsByOwner(int owner) async {
    await _database.delete(
      'locations',
      where: 'owner = ?',
      whereArgs: [owner],
    );
  }

  @override
  Future<void> close() async {
    await _database.close();
  }
}
