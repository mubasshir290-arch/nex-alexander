import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/tip_calculator.dart';
import '../widgets/ios_widgets.dart';

class TipCalculatorScreen extends StatefulWidget {
  const TipCalculatorScreen({super.key});

  @override
  State<TipCalculatorScreen> createState() => _TipCalculatorScreenState();
}

class _TipCalculatorScreenState extends State<TipCalculatorScreen> {
  static const _choices = [5.0, 10.0, 15.0, 20.0];
  final _bill = TextEditingController();
  double _percent = 10;

  @override
  void dispose() {
    _bill.dispose();
    super.dispose();
  }

  String _money(double v) => NumberFormat.currency(symbol: '₹', decimalDigits: 2).format(v);

  Widget _row(String label, String value, Color accent) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textSecondary)),
            ),
            Text(value,
                style: GoogleFonts.inter(
                    fontSize: 20, fontWeight: FontWeight.w700, color: accent)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final bill = double.tryParse(_bill.text.trim());

    String? error;
    double tip = 0;
    double total = 0;
    if (bill == null) {
      error = 'Enter the bill amount';
    } else {
      try {
        tip = TipCalculator.tipAmount(bill, _percent);
        total = TipCalculator.totalWithTip(bill, _percent);
      } on FormatException catch (e) {
        error = e.message;
      }
    }

    return NexPage(
      title: 'Tip calculator',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: TextField(
              controller: _bill,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              style: GoogleFonts.inter(fontSize: 22, color: AppPalette.textPrimary),
              decoration: InputDecoration(
                hintText: 'Bill amount',
                hintStyle: GoogleFonts.inter(color: AppPalette.textSecondary),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final p in _choices)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () => setState(() => _percent = p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _percent == p ? accent : AppPalette.cardFill,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('${p.toInt()}%',
                            style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                                color: _percent == p ? AppPalette.backgroundStart : AppPalette.textPrimary)),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(error,
                  style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
            )
          else
            GlassCard(
              child: Column(
                children: [
                  _row('Tip', _money(tip), accent),
                  _row('Total', _money(total), accent),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
