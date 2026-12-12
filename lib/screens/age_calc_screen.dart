import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/age_calc.dart';
import '../widgets/ios_widgets.dart';

class AgeCalcScreen extends StatefulWidget {
  const AgeCalcScreen({super.key});

  @override
  State<AgeCalcScreen> createState() => _AgeCalcScreenState();
}

class _AgeCalcScreenState extends State<AgeCalcScreen> {
  DateTime? _birth;

  Future<void> _pick() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birth ?? DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) setState(() => _birth = picked);
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final birth = _birth;

    String? error;
    ({int years, int months, int days})? age;
    if (birth != null) {
      try {
        age = AgeCalc.between(birth, DateTime.now());
      } on FormatException catch (e) {
        error = e.message;
      }
    }

    return NexPage(
      title: 'Age calculator',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GestureDetector(
            onTap: _pick,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(birth == null ? 'Pick your birth date' : 'Change birth date',
                  style: GoogleFonts.inter(
                      fontSize: 16, fontWeight: FontWeight.w600, color: AppPalette.backgroundStart)),
            ),
          ),
          const SizedBox(height: 16),
          if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(error,
                  style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
            )
          else if (age != null)
            GlassCard(
              child: Column(
                children: [
                  Text('${age.years} years',
                      style: GoogleFonts.inter(
                          fontSize: 36, fontWeight: FontWeight.w700, color: accent)),
                  const SizedBox(height: 6),
                  Text('${age.months} months, ${age.days} days',
                      style: GoogleFonts.inter(fontSize: 18, color: AppPalette.textSecondary)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
