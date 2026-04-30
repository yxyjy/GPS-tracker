import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../services/geolocator_service.dart';
import '../../models/tracker_state.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:saver_gallery/saver_gallery.dart'; // ← swap to this
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

final trackerProvider = NotifierProvider<TrackerNotifier, TrackerState>(() {
  return TrackerNotifier();
});

class TrackerNotifier extends Notifier<TrackerState> {
  final _service = GeolocatorService();
  StreamSubscription? _sub;

  @override
  TrackerState build() =>
      TrackerState(path: [], markers: {}, isRecording: false);

  Future<void> initialise() async {
    final granted = await _service.requestPermissions();
    if (!granted) {
      state = state.copyWith(errorMessage: 'Location permission denied.');
    }

    // Storage permission — needed to save to gallery
    final deviceInfo = await DeviceInfoPlugin().androidInfo;
    final sdkInt = deviceInfo.version.sdkInt;

    if (sdkInt >= 33) {
      // Android 13+ uses READ_MEDIA_IMAGES
      final photosPermission = await Permission.photos.request();
      if (!photosPermission.isGranted) {
        state = state.copyWith(errorMessage: 'Photos permission denied.');
      }
    } else if (sdkInt < 29) {
      // Android 9 and below needs legacy storage
      final storagePermission = await Permission.storage.request();
      if (!storagePermission.isGranted) {
        state = state.copyWith(errorMessage: 'Storage permission denied.');
      }
    }
    // Android 10–12 (SDK 29–32): no permission needed to write to gallery
  }

  void toggleRecording() {
    state.isRecording ? _stop() : _start();
  }

  void _start() {
    state = state.copyWith(isRecording: true, path: [], markers: {});
    _sub = _service.getPositionStream().listen((pos) {
      final newPoint = LatLng(pos.latitude, pos.longitude);

      if (_service.isValidMovement(
        pos,
        state.path.isEmpty ? null : state.path.last,
      )) {
        state = state.copyWith(
          path: [...state.path, newPoint],
          lastKnownLocation: newPoint,
        );
      }
    });
  }

  void _stop() {
    _sub?.cancel();
    state = state.copyWith(isRecording: false);
  }

  void addMarker() {
    if (state.lastKnownLocation == null) return;

    final newMarker = Marker(
      markerId: MarkerId(DateTime.now().toIso8601String()),
      position: state.lastKnownLocation!,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
    );

    state = state.copyWith(markers: {...state.markers, newMarker});
  }

  Future<void> saveSnapshot(Uint8List? imageBytes) async {
    if (imageBytes == null) {
      state = state.copyWith(errorMessage: 'Failed to capture snapshot.');
      return;
    }

    try {
      final result = await SaverGallery.saveImage(
        imageBytes,
        fileName: 'track_${DateTime.now().millisecondsSinceEpoch}',
        androidRelativePath: 'Pictures/GPS Tracker',
        skipIfExists: false,
      );

      // Log the actual result to debug
      print('SaverGallery result: $result');
      print('isSuccess: ${result.isSuccess}');

      if (result.isSuccess) {
        state = state.copyWith(snapshotSaved: true);
      } else {
        state = state.copyWith(
          errorMessage: 'Save failed: ${result.errorMessage}',
        );
      }
    } catch (e) {
      state = state.copyWith(errorMessage: 'Save failed: $e');
    }
  }
}
