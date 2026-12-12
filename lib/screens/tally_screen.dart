import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/theme_provider.dart';
import '../services/tally.dart';
import '../widgets/ios_widgets.dart';

class TallyScreen extends StatefulWidget {
  const TallyScreen({super.key});

  @override
  State<TallyScreen> createState() => _TallyScreenState();
}

class _TallyScreenState extends State<TallyScreen> {
  static const _key = 'tally_count';
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _count = prefs.getInt(_key) ?? 0);
  }

  Future<void> _change(int next) async {
    setState(() => _count = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, next);
  }

  Widget _round(String label, VoidCallback onTap, Color accent, {bool primary = false}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 84,
          height: 84,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: primary ? accent : AppPalette.cardFill,
          ),
          child: Text(label,
              style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: primary ? AppPalette.backgroundStart : AppPalette.textPrimary)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;

    return NexPage(
      title: 'Tally',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const SizedBox(height: 40),
          Center(
            child: Text('$_count',
                style: GoogleFonts.inter(
                    fontSize: 96, fontWeight: FontWeight.w700, color: accent)),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _round('−', () => _change(Tally.decrement(_count)), accent),
              _round('+', () => _change(Tally.increment(_count)), accent, primary: true),
            ],
          ),
          const SizedBox(height: 32),
          Center(
            child: GestureDetector(
              onTap: () => _change(0),
              child: Text('Reset',
                  style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textSecondary)),
            ),
          ),
        ],
      ),
    );
  }
}
