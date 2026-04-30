import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GeolocatorService {
  Future<bool> requestPermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }

    return perm == LocationPermission.whileInUse ||
        perm == LocationPermission.always;
  }

  Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 3, // Initial filter: only updates every 3 meters
      ),
    );
  }

  // bool isValidMovement(Position pos, LatLng? lastPoint) {
  //   // Requirement: Data Integrity / Filtering outliers
  //   if (pos.accuracy > 20) return false; // Ignore accuracy worse than 20m

  //   if (lastPoint != null) {
  //     double distance = Geolocator.distanceBetween(
  //       lastPoint.latitude,
  //       lastPoint.longitude,
  //       pos.latitude,
  //       pos.longitude,
  //     );
  //     return distance > 2.0; // Filter out GPS "jitter" while standing still
  //   }
  //   return true;
  // }

  bool isValidMovement(Position pos, LatLng? lastPoint) {
    // In debug mode, only filter impossible jumps — skip accuracy + jitter checks
    const isDebug = bool.fromEnvironment('dart.vm.product') == false;

    if (!isDebug && pos.accuracy > 20) return false;

    if (lastPoint != null) {
      double distance = Geolocator.distanceBetween(
        lastPoint.latitude,
        lastPoint.longitude,
        pos.latitude,
        pos.longitude,
      );
      // Relax to 0.5m in debug so fake GPS static pins still register
      return distance > (isDebug ? 0.5 : 2.0);
    }
    return true;
  }
}
