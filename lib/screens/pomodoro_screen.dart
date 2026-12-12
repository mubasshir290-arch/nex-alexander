import '../theme/app_palette.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/pomodoro_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/nex_icon.dart';

class PomodoroScreen extends StatelessWidget {
  const PomodoroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final p = context.watch<PomodoroProvider>();

    return NexPage(
      title: 'Focus',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _PhasePicker(current: p.phase, accent: accent),
          const SizedBox(height: 36),
          Center(
            child: SizedBox(
              width: 280,
              height: 280,
              child: CustomPaint(
                painter: _RingPainter(progress: p.progress, color: accent),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        p.label,
                        style: GoogleFonts.inter(
                          fontSize: 62,
                          fontWeight: FontWeight.w200,
                          color: AppPalette.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _phaseName(p.phase),
                        style: GoogleFonts.inter(
                            fontSize: 15, color: AppPalette.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _RoundButton(
                size: 60,
                color: AppPalette.textPrimary.withOpacity(0.09),
                onTap: p.reset,
                child: const NexIcon('reset', color: AppPalette.textPrimary, size: 26),
              ),
              const SizedBox(width: 28),
              _RoundButton(
                size: 88,
                color: accent,
                onTap: p.toggle,
                child: NexIcon(
                  p.running ? 'pause' : 'play',
                  color: AppPalette.backgroundStart,
                  size: 38,
                  stroke: 2.2,
                ),
              ),
              const SizedBox(width: 28),
              _RoundButton(
                size: 60,
                color: AppPalette.textPrimary.withOpacity(0.09),
                onTap: p.skip,
                child: const NexIcon('skip', color: AppPalette.textPrimary, size: 26),
              ),
            ],
          ),
          const SizedBox(height: 40),
          GlassCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Today',
                        style: GoogleFonts.inter(
                            fontSize: 13, color: AppPalette.textSecondary)),
                    const SizedBox(height: 4),
                    Text(
                      p.todayCount == 1
                          ? '1 session'
                          : '${p.todayCount} sessions',
                      style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.textPrimary),
                    ),
                  ],
                ),
                Row(
                  children: [
                    for (int i = 0; i < 4; i++)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < p.todayCount % 4
                              ? accent
                              : AppPalette.cardFill,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _phaseName(PomodoroPhase p) {
    switch (p) {
      case PomodoroPhase.focus:
        return 'Focus';
      case PomodoroPhase.shortBreak:
        return 'Short break';
      case PomodoroPhase.longBreak:
        return 'Long break';
    }
  }
}

class _PhasePicker extends StatelessWidget {
  final PomodoroPhase current;
  final Color accent;
  const _PhasePicker({required this.current, required this.accent});

  @override
  Widget build(BuildContext context) {
    const labels = {
      PomodoroPhase.focus: 'Focus',
      PomodoroPhase.shortBreak: 'Short',
      PomodoroPhase.longBreak: 'Long',
    };
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppPalette.textPrimary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final phase in PomodoroPhase.values)
            Expanded(
              child: PressScale(
                scale: 0.97,
                onTap: () =>
                    context.read<PomodoroProvider>().selectPhase(phase),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: phase == current
                        ? AppPalette.textPrimary.withOpacity(0.16)
                        : AppPalette.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    labels[phase]!,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: phase == current ? accent : AppPalette.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final double size;
  final Color color;
  final VoidCallback onTap;
  final Widget child;
  const _RoundButton({
    required this.size,
    required this.color,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scale: 0.92,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        child: child,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 8;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..color = AppPalette.textPrimary.withOpacity(0.08);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawCircle(center, radius, track);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        arc,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}
