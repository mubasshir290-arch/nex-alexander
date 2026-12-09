import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/theme_service.dart';
import 'chat_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color accent = ThemeService.accent;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: Text('NEX',
                  style: GoogleFonts.orbitron(
                      fontSize: 42, fontWeight: FontWeight.w900, color: accent, letterSpacing: 8)),
            ),
            const SizedBox(height: 8),
            Text('Hello, Sir',
                style: GoogleFonts.inter(fontSize: 16, color: Colors.white54)),
            const SizedBox(height: 60),
            GestureDetector(
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const ChatScreen())),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: accent, width: 2),
                  boxShadow: [BoxShadow(color: accent.withOpacity(0.3), blurRadius: 30, spreadRadius: 5)],
                ),
                child: Icon(Icons.mic, color: accent, size: 48),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
