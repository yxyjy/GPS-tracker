import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../providers/tracker_provider.dart';

// Step 1: Change ConsumerWidget → ConsumerStatefulWidget
class TrackerScreen extends ConsumerStatefulWidget {
  const TrackerScreen({super.key});

  @override
  ConsumerState<TrackerScreen> createState() => _TrackerScreenState();
}

// Step 2: Change State<> → ConsumerState<>
class _TrackerScreenState extends ConsumerState<TrackerScreen> {
  // Step 3: mapController lives here now — survives rebuilds
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    // Step 4: Call initialise() once when screen first loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(trackerProvider.notifier).initialise();
    });
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tracker = ref.watch(trackerProvider);
    final notifier = ref.read(trackerProvider.notifier);

    ref.listen(trackerProvider, (previous, next) {
      if (previous?.lastKnownLocation == null &&
          next.lastKnownLocation != null) {
        _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(next.lastKnownLocation!, 17),
        );
      }

      // Follow location while recording
      if (next.isRecording &&
          next.lastKnownLocation != null &&
          previous?.lastKnownLocation != next.lastKnownLocation) {
        _mapController?.animateCamera(
          CameraUpdate.newLatLng(next.lastKnownLocation!),
        );
      }

      // ADD: success toast
      if (next.snapshotSaved && previous?.snapshotSaved == false) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Snapshot saved to gallery ✅')),
        );
      }

      // ADD: error toast
      if (next.errorMessage != null &&
          previous?.errorMessage != next.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: Colors.red,
          ),
        );
      }
    });

    return Scaffold(
      extendBody: true,

      body: Stack(
        children: [
          GoogleMap(
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            initialCameraPosition: CameraPosition(
              target:
                  tracker.lastKnownLocation ?? const LatLng(3.1390, 101.6869),
              zoom: 15,
            ),
            onMapCreated: (c) => _mapController = c,
            markers: tracker.markers,
            polylines: {
              Polyline(
                polylineId: const PolylineId("route"),
                points: tracker.path,
                color: Color(0xFF61E2FF),
                width: 6,
              ),
            },
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              decoration: const BoxDecoration(
                color: Color(0xFF202122),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FloatingActionButton(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        50,
                      ), // any value you want
                    ),
                    heroTag: 'record',
                    backgroundColor: tracker.isRecording
                        ? const Color(0xFF6A6B6E)
                        : const Color(0xFF61E2FF),
                    onPressed: () async {
                      if (tracker.isRecording) {
                        final image = await _mapController?.takeSnapshot();
                        await notifier.saveSnapshot(image); // ADD
                      }
                      notifier.toggleRecording();
                    },
                    child: Icon(
                      tracker.isRecording ? Icons.stop : Icons.play_arrow,
                    ),
                  ),
                  FloatingActionButton(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        50,
                      ), // any value you want
                    ),
                    heroTag: 'marker',
                    backgroundColor: const Color(0xFF6A6B6E),
                    onPressed: notifier.addMarker,
                    child: const Icon(Icons.push_pin),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
