import 'package:flutter/material.dart';

import '../../../chat/presentation/screens/chat_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToChat();
  }

  Future<void> _navigateToChat() async {
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => const ChatScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Stack(
          children: [
            // Background image
            Positioned.fill(
              child: Image.asset(
                'assets/branding/vetifi_splash_bg.png',
                fit: BoxFit.cover,
              ),
            ),

            // Logo, app name and loading indicator
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/branding/vetifi_logo.png',
                    width: 180,
                    height: 180,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 24),

                  RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 36, color: Color(0xFF064F45)),
                      children: [
                        TextSpan(
                          text: 'Vetifi',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: ' Assistant'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'V E T E R I N A R Y   C A S E   N O T E S',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.5,
                      color: Color(0xFF315D56),
                    ),
                  ),

                  const SizedBox(height: 100),

                  const SizedBox(
                    width: 42,
                    height: 42,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Color(0xFF008F79),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
