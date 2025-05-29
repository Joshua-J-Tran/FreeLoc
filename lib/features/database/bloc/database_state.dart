part of 'database_bloc.dart';

abstract class DatabaseState extends Equatable {
  const DatabaseState();

  @override
  List<Object?> get props => [];
}

class DatabaseInitial extends DatabaseState {
  const DatabaseInitial();
}

class DatabaseLoading extends DatabaseState {
  const DatabaseLoading();
}

class DatabaseLoaded extends DatabaseState {
  final List<LocationModel> locations;

  const DatabaseLoaded(this.locations);

  @override
  List<Object?> get props => [locations];
}

class DatabaseError extends DatabaseState {
  final String message;

  const DatabaseError(this.message);

  @override
  List<Object?> get props => [message];
}
