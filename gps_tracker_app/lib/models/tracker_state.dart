import 'package:google_maps_flutter/google_maps_flutter.dart';

class TrackerState {
  final List<LatLng> path;
  final Set<Marker> markers;
  final bool isRecording;
  final LatLng? lastKnownLocation;
  final String? errorMessage;
  final bool snapshotSaved;

  TrackerState({
    required this.path,
    required this.markers,
    required this.isRecording,
    this.lastKnownLocation,
    this.errorMessage,
    this.snapshotSaved = false,
  });

  TrackerState copyWith({
    List<LatLng>? path,
    Set<Marker>? markers,
    bool? isRecording,
    LatLng? lastKnownLocation,
    String? errorMessage,
    bool? snapshotSaved,
  }) {
    return TrackerState(
      path: path ?? this.path,
      markers: markers ?? this.markers,
      isRecording: isRecording ?? this.isRecording,
      lastKnownLocation: lastKnownLocation ?? this.lastKnownLocation,
      errorMessage: errorMessage ?? this.errorMessage,
      snapshotSaved: snapshotSaved ?? this.snapshotSaved,
    );
  }
}
