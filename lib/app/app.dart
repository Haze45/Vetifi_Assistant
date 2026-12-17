import 'package:flutter/material.dart';

import '../features/splash/presentation/screens/splash_screen.dart';

class VetifiApp extends StatelessWidget {
  const VetifiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vetifi Assistant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF008F79)),
      ),
      home: const SplashScreen(),
    );
  }
}
