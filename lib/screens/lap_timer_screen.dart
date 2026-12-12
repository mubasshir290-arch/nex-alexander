import '../theme/app_palette.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/lap_timer.dart';
import '../widgets/ios_widgets.dart';

class LapTimerScreen extends StatefulWidget {
  const LapTimerScreen({super.key});

  @override
  State<LapTimerScreen> createState() => _LapTimerScreenState();
}

class _LapTimerScreenState extends State<LapTimerScreen> {
  final _watch = Stopwatch();
  final List<Duration> _laps = [];
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _toggleRun() {
    if (_watch.isRunning) {
      _watch.stop();
      _ticker?.cancel();
    } else {
      _watch.start();
      _ticker = Timer.periodic(
          const Duration(milliseconds: 50), (_) => setState(() {}));
    }
    setState(() {});
  }

  void _lap() {
    if (!_watch.isRunning) return;
    setState(() => _laps.add(_watch.elapsed));
  }

  void _reset() {
    _watch.reset();
    _ticker?.cancel();
    setState(() => _laps.clear());
  }

  Widget _button(String label, VoidCallback? onTap, Color accent,
          {bool primary = false}) =>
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
                          : (onTap == null ? AppPalette.textSecondary : AppPalette.textPrimary))),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final splits = LapTimer.splits(_laps);

    return NexPage(
      title: 'Stopwatch',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const SizedBox(height: 24),
          Center(
            child: Text(LapTimer.format(_watch.elapsed),
                style: GoogleFonts.inter(
                    fontSize: 48, fontWeight: FontWeight.w700, color: AppPalette.textPrimary)),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _button(_watch.isRunning ? 'Stop' : 'Start', _toggleRun, accent,
                  primary: true),
              _button('Lap', _watch.isRunning ? _lap : null, accent),
              _button('Reset', _reset, accent),
            ],
          ),
          const SizedBox(height: 24),
          for (var i = _laps.length - 1; i >= 0; i--)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Lap ${i + 1}',
                          style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textSecondary)),
                    ),
                    Text(LapTimer.format(splits[i]),
                        style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary)),
                    const SizedBox(width: 16),
                    Text(LapTimer.format(_laps[i]),
                        style: GoogleFonts.inter(fontSize: 16, color: accent)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
