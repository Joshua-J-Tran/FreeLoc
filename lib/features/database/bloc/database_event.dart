part of 'database_bloc.dart';

abstract class DatabaseEvent extends Equatable {
  const DatabaseEvent();

  @override
  List<Object?> get props => [];
}

class SaveLocation extends DatabaseEvent {
  final LocationModel location;

  const SaveLocation(this.location);

  @override
  List<Object?> get props => [location];
}

class LoadLocations extends DatabaseEvent {}
