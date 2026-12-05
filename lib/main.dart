import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/start_screen.dart';
import 'screens/destination_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/sign_up_screen.dart';
import 'screens/country_web_screen.dart';

import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'screens/auth_screen.dart';
import 'screens/profile_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/presence_service.dart';
import 'screens/buddies_screen.dart';
import 'screens/sensor_lab_screen.dart';
import 'screens/cafes_screen.dart'; // Lab 6

final PresenceService presenceService = PresenceService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Start presence if a user is already signed in
  if (FirebaseAuth.instance.currentUser != null) {
    presenceService.start();
  }

  runApp(const PostcardApp());
}

final List<Map<String, String>> destinations = [
  {'name': 'Tokyo, Japan', 'category': 'City break'},
  {'name': 'Bali, Indonesia', 'category': 'Beach getaway'},
  {'name': 'Paris, France', 'category': 'Culture & romance'},
  {'name': 'Interlaken, Switzerland', 'category': 'Nature & adventure'},
  {'name': 'Cairo, Egypt', 'category': 'History & culture'},
];

class PostcardApp extends StatefulWidget {
  const PostcardApp({super.key});

  @override
  State<PostcardApp> createState() => _PostcardAppState();
}

class _PostcardAppState extends State<PostcardApp>
    with WidgetsBindingObserver {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (FirebaseAuth.instance.currentUser == null) return;

    if (state == AppLifecycleState.resumed) {
      presenceService.setOnline();
      debugPrint('User is online');
    } else if (state == AppLifecycleState.paused) {
      presenceService.setOffline();
      debugPrint('User is offline');
    }
  }

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  late final GoRouter _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => StartScreen(onToggleTheme: _toggleTheme),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/welcome/:name',
        builder: (context, state) {
          final name = state.pathParameters['name']!;
          return WelcomeScreen(name: name);
        },
      ),
      GoRoute(
        path: '/destinations',
        builder: (context, state) => const DestinationScreen(),
      ),
      GoRoute(
        path: '/country/:country',
        builder: (context, state) {
          final country = state.pathParameters['country']!;

          return CountryWebScreen(country: country);
        },
      ),
      GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/buddies',
        builder: (context, state) => const BuddiesScreen(),
      ),
      GoRoute(
        path: '/sensors',
        builder: (context, state) => const SensorLabScreen(),
      ),
      // Lab 6
      GoRoute(
        path: '/cafes',
        builder: (context, state) => const CafesScreen(),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFFFF5E0),
        colorScheme: ColorScheme.light(
          primary: const Color(0xFF790D16), // Burgundy
          onPrimary: const Color(0xFFFFF5E0), // Cream text on burgundy
          surface: const Color(0xFFFFF5E0),
          onSurface: const Color(0xFF141E46), // Navy text on cream
        ),
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF141E46),
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF790D16), // Burgundy buttons
          onPrimary: const Color(0xFFFFF5E0), // Cream text on burgundy
          surface: const Color(0xFF141E46),
          onSurface: const Color(0xFFFFF5E0), // Cream text on navy
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF790D16), // Burgundy
          foregroundColor: Color(0xFFFFF5E0), // Cream text on burgundy
        ),

        cardTheme: const CardThemeData(
          color: Color(0xFF1E2A5C), // Darker navy for cards
          shadowColor: Colors.black54,
        ),
      ),

      themeMode: _themeMode,
    );
  }
}