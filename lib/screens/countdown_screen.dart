import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/countdown.dart';
import '../widgets/ios_widgets.dart';

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key});

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen> {
  final _name = TextEditingController();
  DateTime? _target;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _target ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 20),
    );
    if (picked != null) setState(() => _target = picked);
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final target = _target;
    final days = target == null ? null : Countdown.daysUntil(target, DateTime.now());
    final name = _name.text.trim();

    return NexPage(
      title: 'Countdown',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: TextField(
              controller: _name,
              onChanged: (_) => setState(() {}),
              style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary),
              decoration: InputDecoration(
                hintText: 'Event name (optional)',
                hintStyle: GoogleFonts.inter(color: AppPalette.textSecondary),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _pick,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(target == null ? 'Pick a date' : 'Change date',
                  style: GoogleFonts.inter(
                      fontSize: 16, fontWeight: FontWeight.w600, color: AppPalette.backgroundStart)),
            ),
          ),
          const SizedBox(height: 16),
          if (target != null && days != null)
            GlassCard(
              child: Column(
                children: [
                  if (name.isNotEmpty)
                    Text(name,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(fontSize: 18, color: AppPalette.textPrimary)),
                  Text('${days.abs()}',
                      style: GoogleFonts.inter(
                          fontSize: 56, fontWeight: FontWeight.w700, color: accent)),
                  Text(Countdown.label(days),
                      style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textSecondary)),
                  const SizedBox(height: 8),
                  Text('${target.day}/${target.month}/${target.year}',
                      style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
