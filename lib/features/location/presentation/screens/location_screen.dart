import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:free_loc/core/di/injection.dart';
import 'package:free_loc/features/database/bloc/database_bloc.dart';
import 'package:free_loc/features/location/bloc/location_bloc.dart';

class LocationScreen extends StatelessWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<LocationBloc>()),
        BlocProvider(
          create: (context) => getIt<DatabaseBloc>()..add(LoadLocations()),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('Location Details')),
        body: Column(
          children: [
            // Current Location
            BlocBuilder<LocationBloc, LocationState>(
              builder: (context, state) {
                if (state is LocationLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is LocationLoaded) {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(
                          'Current: Lat ${state.position.latitude}, Lon ${state.position.longitude}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        Text(
                          'Current Time ${state.position.timestamp}',
                          style: const TextStyle(fontSize: 16),
                        )
                      ],
                    ),
                  );
                } else if (state is LocationError) {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text('Error: ${state.message}',
                        style: const TextStyle(color: Colors.red)),
                  );
                }
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Press Fetch to get location'),
                );
              },
            ),
            Builder(
              builder: (buttonContext) => ElevatedButton(
                onPressed: () {
                  debugPrint('Button pressed');
                  try {
                    buttonContext.read<LocationBloc>().add(FetchLocation());
                    debugPrint('FetchLocation event dispatched');
                  } catch (e) {
                    debugPrint('Error dispatching FetchLocation: $e');
                  }
                },
                child: const Text('Fetch and Save Location'),
              ),
            ),
            // Stored Locations
            Expanded(
              child: BlocBuilder<DatabaseBloc, DatabaseState>(
                builder: (context, state) {
                  if (state is DatabaseLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is DatabaseLoaded) {
                    if (state.locations.isEmpty) {
                      return const Center(child: Text('No locations stored'));
                    }
                    return ListView.builder(
                      itemCount: state.locations.length,
                      itemBuilder: (context, index) {
                        final location = state.locations[index];
                        return ListTile(
                          title: Text(
                              'Lat: ${location.latitude}, Lon: ${location.longitude}'),
                          subtitle:
                              Text('Time: ${location.timestamp.toLocal()}'),
                        );
                      },
                    );
                  } else if (state is DatabaseError) {
                    return Center(
                        child: Text('Error: ${state.message}',
                            style: const TextStyle(color: Colors.red)));
                  }
                  return const Center(child: Text('Loading locations...'));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
