import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/rest_timer.dart';
import '../theme/app_palette.dart';
import '../widgets/ios_widgets.dart';

class RestTimerScreen extends StatefulWidget {
  const RestTimerScreen({super.key});

  @override
  State<RestTimerScreen> createState() => _RestTimerScreenState();
}

class _RestTimerScreenState extends State<RestTimerScreen> {
  int _preset = 60;
  int _remaining = 60;
  Timer? _ticker;

  bool get _running => _ticker != null;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _start() {
    if (_running || RestTimer.isDone(_remaining)) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _remaining = RestTimer.tick(_remaining));
      if (RestTimer.isDone(_remaining)) {
        _ticker?.cancel();
        _ticker = null;
        HapticFeedback.heavyImpact();
      }
    });
    setState(() {});
  }

  void _pause() {
    _ticker?.cancel();
    _ticker = null;
    setState(() {});
  }

  void _reset() {
    _pause();
    setState(() => _remaining = _preset);
  }

  void _choose(int seconds) {
    _pause();
    setState(() {
      _preset = seconds;
      _remaining = seconds;
    });
  }

  Widget _chip(String label, bool selected, VoidCallback onTap, Color accent) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? accent : AppPalette.cardFill,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(label,
                  style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? AppPalette.backgroundStart
                          : AppPalette.textPrimary)),
            ),
          ),
        ),
      );

  Widget _button(String label, VoidCallback onTap, Color accent, {bool primary = false}) =>
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: primary ? accent : AppPalette.cardFill,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(label,
                  style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: primary
                          ? AppPalette.backgroundStart
                          : AppPalette.textPrimary)),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final done = RestTimer.isDone(_remaining);

    return NexPage(
      title: 'Rest timer',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Row(
            children: [
              for (final s in RestTimer.presets)
                _chip('${s}s', _preset == s, () => _choose(s), accent),
            ],
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(RestTimer.format(_remaining),
                style: GoogleFonts.inter(
                    fontSize: 80, fontWeight: FontWeight.w700, color: accent)),
          ),
          if (done)
            Center(
              child: Text('Rest over',
                  style: GoogleFonts.inter(
                      fontSize: 18, color: AppPalette.textSecondary)),
            ),
          const SizedBox(height: 32),
          Row(
            children: [
              _button(_running ? 'Pause' : 'Start', _running ? _pause : _start, accent,
                  primary: true),
              _button('Reset', _reset, accent),
            ],
          ),
        ],
      ),
    );
  }
}
