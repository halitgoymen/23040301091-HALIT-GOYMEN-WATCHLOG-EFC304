import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../services/session_manager.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final savedUserId = await DatabaseHelper.instance.getSavedSession();
    if (savedUserId != null) {
      final user = await DatabaseHelper.instance.getUserById(savedUserId);
      if (user != null) {
        SessionManager.instance.setUser(user);
        if (mounted) Navigator.pushReplacementNamed(context, '/home');
        return;
      }
    }
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
              child: const Icon(Icons.remove_red_eye_outlined, size: 54, color: Colors.indigo),
            ),
            const SizedBox(height: 24),
            const Text('WatchLog', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
            const SizedBox(height: 8),
            Text('Dizi · Film · Anime', style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: 0.7))),
            const SizedBox(height: 48),
            const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}
