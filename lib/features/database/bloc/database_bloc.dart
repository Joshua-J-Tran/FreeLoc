import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:free_loc/features/database/data/models/location_model.dart';
import 'package:free_loc/features/database/data/repositories/database_repository.dart';

part 'database_event.dart';
part 'database_state.dart';

class DatabaseBloc extends Bloc<DatabaseEvent, DatabaseState> {
  final DatabaseRepository _databaseRepository;

  DatabaseBloc(this._databaseRepository) : super(DatabaseInitial()) {
    on<LoadLocations>(_onLoadLocations);
    on<AddLocation>(_onAddLocation);
    on<RemoveUser>(_onRemoveUser);
  }

  Future<void> _onLoadLocations(
      LoadLocations event, Emitter<DatabaseState> emit) async {
    emit(DatabaseLoading());
    try {
      final locations =
          await _databaseRepository.getLocations(owner: event.owner);
      emit(DatabaseLoaded(locations));
    } catch (e) {
      emit(DatabaseError('Failed to load locations: $e'));
    }
  }

  Future<void> _onAddLocation(
      AddLocation event, Emitter<DatabaseState> emit) async {
    try {
      await _databaseRepository.insertLocation(event.location);
      final locations =
          await _databaseRepository.getLocations(owner: event.location.owner);
      emit(DatabaseLoaded(locations));
    } catch (e) {
      emit(DatabaseError('Failed to add location: $e'));
    }
  }

  Future<void> _onRemoveUser(
      RemoveUser event, Emitter<DatabaseState> emit) async {
    try {
      await _databaseRepository.deleteLocationsByOwner(event.owner);
      final locations =
          await _databaseRepository.getLocations(owner: event.owner);
      emit(DatabaseLoaded(locations));
    } catch (e) {
      emit(DatabaseError('Failed to remove user locations: $e'));
    }
  }

  @override
  Future<void> close() async {
    await _databaseRepository.close();
    return super.close();
  }
}
