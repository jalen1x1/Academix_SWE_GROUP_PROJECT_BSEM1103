import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 900), _continue);
  }

  Future<void> _continue() async {
    if (!mounted) return;
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    context.go(preferences.getBool('onboarding_complete') == true ? '/login' : '/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: const Color(0xFF4F46E5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.school_rounded, color: Colors.white, size: 46),
            ),
            const SizedBox(height: 18),
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  color: Color(0xFF111827),
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                ),
                children: [
                  TextSpan(text: 'Edu'),
                  TextSpan(text: 'Track', style: TextStyle(color: Color(0xFF4F46E5))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
