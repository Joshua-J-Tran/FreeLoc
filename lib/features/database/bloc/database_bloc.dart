import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:free_loc/features/database/data/models/location_model.dart';
import 'package:free_loc/features/database/data/repositories/database_repository.dart';
import 'package:free_loc/features/location/bloc/location_bloc.dart';

part 'database_event.dart';
part 'database_state.dart';

class DatabaseBloc extends Bloc<DatabaseEvent, DatabaseState> {
  DatabaseBloc(this.repository, this.locationBloc) : super(DatabaseInitial()) {
    _locationSubscription = locationBloc.stream.listen((state) {
      if (state is LocationLoaded) {
        debugPrint('Received LocationLoaded, saving location');
        add(SaveLocation(LocationModel(
          latitude: state.position.latitude,
          longitude: state.position.longitude,
          timestamp: state.position.timestamp ?? DateTime.now(),
        )));
      }
    });

    on<SaveLocation>((event, emit) async {
      emit(DatabaseLoading());
      try {
        await repository.saveLocation(event.location);
        final locations = await repository.getLocations();
        emit(DatabaseLoaded(locations));
      } catch (e) {
        emit(DatabaseError(e.toString()));
      }
    });

    on<LoadLocations>((event, emit) async {
      emit(DatabaseLoading());
      try {
        final locations = await repository.getLocations();
        emit(DatabaseLoaded(locations));
      } catch (e) {
        emit(DatabaseError(e.toString()));
      }
    });
  }

  final DatabaseRepository repository;
  final LocationBloc locationBloc;
  StreamSubscription<LocationState>? _locationSubscription;

  @override
  Future<void> close() {
    _locationSubscription?.cancel();
    return super.close();
  }
}
