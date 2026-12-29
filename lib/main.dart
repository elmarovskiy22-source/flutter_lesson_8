import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var showOnboarding = true;
  try {
    final preferences = await SharedPreferences.getInstance();
    showOnboarding = !(preferences.getBool('has_seen_onboarding') ?? false);
  } catch (_) {
    showOnboarding = true;
  }
  runApp(NoteApp(showOnboarding: showOnboarding));
}

class NoteApp extends StatelessWidget {
  NoteApp({super.key, required bool showOnboarding})
    : _router = AppRouter(showOnboarding: showOnboarding);

  final AppRouter _router;

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF7546F5);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'NoteApp',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F4FF),
        colorScheme: ColorScheme.fromSeed(seedColor: purple),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F4FF),
          surfaceTintColor: Colors.transparent,
          foregroundColor: Color(0xFF201D2A),
        ),
      ),
      routerConfig: _router.config(),
    );
  }
}
