class LocationException implements Exception {
  final String message;

  LocationException(this.message);
}

class DatabaseException implements Exception {
  final String message;

  DatabaseException(this.message);
}
