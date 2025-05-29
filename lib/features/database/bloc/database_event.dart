part of 'database_bloc.dart';

abstract class DatabaseEvent {
  const DatabaseEvent();
}

class LoadLocations extends DatabaseEvent {
  final int? owner;

  const LoadLocations({this.owner});
}

class AddLocation extends DatabaseEvent {
  final LocationModel location;

  const AddLocation(this.location);
}

class RemoveUser extends DatabaseEvent {
  final int owner;

  const RemoveUser({required this.owner});
}
