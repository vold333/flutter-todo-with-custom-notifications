import 'dart:async';
import 'package:flutter/material.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'todo_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Timezone init (Android)
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));

  // Init services
  await StorageService.instance.init();
  await NotificationService.instance.init(); // requests Android 13+ permission

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _darkMode = StorageService.instance.loadDarkMode();
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    // Show splash for 2 seconds
    Timer(const Duration(seconds: 4), () {
      setState(() => _showSplash = false);
    });
  }

  Future<void> _toggleTheme(bool v) async {
    setState(() => _darkMode = v);
    await StorageService.instance.saveDarkMode(v);
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = _darkMode ? ThemeData.dark() : ThemeData.light();

    return MaterialApp(
      title: 'Todo App',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        // ✨ TextField cursor, highlight, and droplet colors
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: Colors.blue,         // cursor line
          selectionColor: Colors.blue[200], // text highlight background
          selectionHandleColor: Colors.blue, // droplet/handle
        ),        
      ),
      home: _showSplash
          ? const SplashScreen()
          : TodoPage(
              darkMode: _darkMode,
              onToggleTheme: _toggleTheme,
            ),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBBDEFB), // light blue background
      body: Center(
        child: Image.asset(
          'assets/dolphin.png',
          width: 150,
          height: 150,
        ),
      ),
    );
  }
}
