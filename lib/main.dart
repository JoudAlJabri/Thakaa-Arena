import 'package:flutter/material.dart';
import 'package:thakaa_arena/screens/home_screen.dart';
import 'package:thakaa_arena/theme.dart';

// TODO: Replace with real Firebase initialization once configured:
//   import 'package:firebase_core/firebase_core.dart';
//   await Firebase.initializeApp();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase.initializeApp(); // uncomment when firebase_options.dart is ready
  runApp(const ThakaaArenaApp());
}

class ThakaaArenaApp extends StatelessWidget {
  const ThakaaArenaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Thakaa Arena',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      home: const HomeScreen(),
    );
  }
}
