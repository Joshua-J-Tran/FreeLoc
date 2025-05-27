import 'package:geolocator/geolocator.dart';

import '../datasources/geolocator_datasource.dart';

abstract class LocationRepository {
  Future<Position> getCurrentPosition();
}

class LocationRepositoryImpl implements LocationRepository {
  final GeolocatorDataSource dataSource;

  LocationRepositoryImpl(this.dataSource);

  @override
  Future<Position> getCurrentPosition() async {
    return await dataSource.getCurrentPosition();
  }
}
