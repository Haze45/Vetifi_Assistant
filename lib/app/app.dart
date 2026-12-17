import 'package:flutter/material.dart';

import 'router.dart';

class VetifiApp extends StatelessWidget {
  const VetifiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Vetifi Assistant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF008F79)),
      ),
      routerConfig: appRouter,
    );
  }
}
