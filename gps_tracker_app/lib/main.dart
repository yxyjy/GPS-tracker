import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/tracker_screen.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  // Ensure Flutter bindings are initialized before any plugin code runs
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    // ProviderScope is mandatory for Riverpod to store the state of providers
    const ProviderScope(child: GPSTrackerApp()),
  );
}

class GPSTrackerApp extends StatelessWidget {
  const GPSTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GPS Path Tracker',
      debugShowCheckedModeBanner: false,

      // Use Material 3 for a modern look
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blueAccent,
        brightness: Brightness.light,
      ),

      // Points to your UI layer in presentation/screens/
      home: const TrackerScreen(),
    );
  }
}
