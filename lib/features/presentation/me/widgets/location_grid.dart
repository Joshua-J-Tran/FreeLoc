import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:free_loc/features/database/bloc/database_bloc.dart';

class LocationGrid extends StatelessWidget {
  const LocationGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DatabaseBloc, DatabaseState>(
      builder: (context, state) {
        if (state is DatabaseLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is DatabaseLoaded) {
          final locations = state.locations;
          if (locations.isEmpty) {
            return const Center(child: Text('No locations'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 1, // One item per row
              crossAxisSpacing: 8.0,
              mainAxisSpacing: 8.0,
              childAspectRatio: 4, // Adjusted for taller rows
            ),
            itemCount: locations.length,
            itemBuilder: (context, index) {
              final location = locations[index];
              return Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Time: ${location.timestamp.toLocal().toString().split('.')[0]}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      Text(
                        'Lat: ${location.latitude.toStringAsFixed(4)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        'Lon: ${location.longitude.toStringAsFixed(4)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        } else if (state is DatabaseError) {
          return Center(child: Text('Error: ${state.message}'));
        }
        return const Center(child: Text('No locations'));
      },
    );
  }
}
