import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/tracker_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProviderScope(child: GPSTrackerApp()));
}

class GPSTrackerApp extends StatelessWidget {
  const GPSTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GPS Path Tracker',
      debugShowCheckedModeBanner: false,

      // Use Material 3 for a modern look
      // theme: ThemeData(
      //   useMaterial3: true,
      //   colorSchemeSeed: Colors.blueAccent,
      //   brightness: Brightness.light,
      // ),

      // Points to your UI layer in presentation/screens/
      home: const TrackerScreen(),
    );
  }
}
