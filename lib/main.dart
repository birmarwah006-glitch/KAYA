// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/swipe_provider.dart';
import 'pages/swipepage.dart';
import 'pages/style_onboarding.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => SwipeProvider(userId: 'local_user'), // swap with real auth UID later
      child: const EliteEditApp(),
    ),
  );
}

class EliteEditApp extends StatelessWidget {
  const EliteEditApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Elite Edit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE8D5B7),
          surface: Color(0xFF0A0A0A),
        ),
      ),
      // Show onboarding if no style profile, else go straight to shell
      // For now always start at shell (feed loads regardless, onboarding is optional)
      initialRoute: '/home',
      routes: {
        '/home': (_) => const EliteEditShell(),
        '/onboarding': (_) => const StyleOnboardingPage(isModal: false),
      },
    );
  }
}