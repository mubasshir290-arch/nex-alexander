import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/percent_calc.dart';
import '../widgets/ios_widgets.dart';

class PercentCalcScreen extends StatefulWidget {
  const PercentCalcScreen({super.key});

  @override
  State<PercentCalcScreen> createState() => _PercentCalcScreenState();
}

class _PercentCalcScreenState extends State<PercentCalcScreen> {
  final _p1 = TextEditingController();
  final _v1 = TextEditingController();
  final _part = TextEditingController();
  final _whole = TextEditingController();
  final _from = TextEditingController();
  final _to = TextEditingController();

  @override
  void dispose() {
    for (final c in [_p1, _v1, _part, _whole, _from, _to]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _field(TextEditingController c, String hint) => TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() {}),
        style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(color: AppPalette.textSecondary),
          border: InputBorder.none,
        ),
      );

  Widget _card(String title, TextEditingController a, String hintA,
          TextEditingController b, String hintB, String result, Color accent) =>
      GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: GoogleFonts.inter(
                    fontSize: 16, fontWeight: FontWeight.w600, color: AppPalette.textPrimary)),
            const SizedBox(height: 8),
            _field(a, hintA),
            _field(b, hintB),
            const SizedBox(height: 8),
            Text(result,
                style: GoogleFonts.inter(
                    fontSize: 18, fontWeight: FontWeight.w700, color: accent)),
          ],
        ),
      );

  String _calc(String? a, String? b, double Function(double, double) f, String suffix) {
    final x = double.tryParse(a?.trim() ?? '');
    final y = double.tryParse(b?.trim() ?? '');
    if (x == null || y == null) return '—';
    try {
      return '${f(x, y).toStringAsFixed(2)}$suffix';
    } on FormatException catch (e) {
      return e.message;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;

    return NexPage(
      title: 'Percentage',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _card('What is X% of Y?', _p1, 'Percent (X)', _v1, 'Number (Y)',
              _calc(_p1.text, _v1.text, PercentCalc.percentOf, ''), accent),
          const SizedBox(height: 12),
          _card('X is what % of Y?', _part, 'Part (X)', _whole, 'Whole (Y)',
              _calc(_part.text, _whole.text, PercentCalc.whatPercent, '%'), accent),
          const SizedBox(height: 12),
          _card('Change from A to B', _from, 'From (A)', _to, 'To (B)',
              _calc(_from.text, _to.text, PercentCalc.change, '%'), accent),
        ],
      ),
    );
  }
}
