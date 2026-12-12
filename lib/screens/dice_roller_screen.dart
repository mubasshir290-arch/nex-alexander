import '../theme/app_palette.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/dice_roller.dart';
import '../widgets/ios_widgets.dart';

class DiceRollerScreen extends StatefulWidget {
  const DiceRollerScreen({super.key});

  @override
  State<DiceRollerScreen> createState() => _DiceRollerScreenState();
}

class _DiceRollerScreenState extends State<DiceRollerScreen> {
  static const _countChoices = [1, 2, 3, 4];
  static const _sideChoices = [4, 6, 8, 10, 12, 20];
  int _diceCount = 2;
  int _dieSides = 6;
  List<int> _rolls = [];

  void _roll() {
    setState(() {
      _rolls = DiceRoller.roll(count: _diceCount, sides: _dieSides, random: Random());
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
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: selected ? AppPalette.backgroundStart : AppPalette.textPrimary)),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;

    return NexPage(
      title: 'Dice roller',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text('Number of dice',
              style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final c in _countChoices)
                _chip('$c', _diceCount == c, () => setState(() => _diceCount = c), accent),
            ],
          ),
          const SizedBox(height: 16),
          Text('Sides',
              style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final s in _sideChoices)
                _chip('d$s', _dieSides == s, () => setState(() => _dieSides = s), accent),
            ],
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _roll,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text('Roll',
                  style: GoogleFonts.inter(
                      fontSize: 16, fontWeight: FontWeight.w600, color: AppPalette.backgroundStart)),
            ),
          ),
          const SizedBox(height: 16),
          if (_rolls.isNotEmpty)
            GlassCard(
              child: Column(
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final r in _rolls)
                        Container(
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppPalette.cardFill,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text('$r',
                              style: GoogleFonts.inter(
                                  fontSize: 22, fontWeight: FontWeight.w700, color: accent)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Total ${DiceRoller.total(_rolls)}',
                      style: GoogleFonts.inter(fontSize: 18, color: AppPalette.textPrimary)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
