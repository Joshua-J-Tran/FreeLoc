import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:free_loc/features/location/data/repositories/location_repository.dart';
import 'package:geolocator/geolocator.dart';

part 'location_event.dart';
part 'location_state.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  LocationBloc(this.repository) : super(LocationInitial()) {
    on<FetchLocation>((event, emit) async {
      emit(LocationLoading());
      try {
        final position = await repository.getCurrentPosition();
        emit(LocationLoaded(position));
      } catch (e) {
        emit(LocationError(e.toString()));
      }
    });
  }

  final LocationRepository repository;
}
