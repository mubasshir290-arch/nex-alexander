import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/position_size.dart';
import '../theme/app_palette.dart';
import '../widgets/ios_widgets.dart';

class PositionSizeScreen extends StatefulWidget {
  const PositionSizeScreen({super.key});

  @override
  State<PositionSizeScreen> createState() => _PositionSizeScreenState();
}

class _PositionSizeScreenState extends State<PositionSizeScreen> {
  final _account = TextEditingController();
  final _risk = TextEditingController();
  final _entry = TextEditingController();
  final _stop = TextEditingController();

  @override
  void dispose() {
    for (final c in [_account, _risk, _entry, _stop]) {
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

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: GoogleFonts.inter(
                      fontSize: 15, color: AppPalette.textSecondary)),
            ),
            Text(value,
                style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.textPrimary)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;

    final account = double.tryParse(_account.text.trim());
    final risk = double.tryParse(_risk.text.trim());
    final entry = double.tryParse(_entry.text.trim());
    final stop = double.tryParse(_stop.text.trim());

    String? error;
    int? shares;
    double? budget;
    double? loss;
    double? value;
    if (account == null || risk == null || entry == null || stop == null) {
      error = 'Fill in account size, risk %, entry price and stop price';
    } else {
      try {
        shares = PositionSize.shares(
          accountSize: account,
          riskPercent: risk,
          entryPrice: entry,
          stopPrice: stop,
        );
        budget = PositionSize.riskAmount(account, risk);
        loss = PositionSize.estimatedLoss(shares, entry, stop);
        value = PositionSize.positionValue(shares, entry);
      } on FormatException catch (e) {
        error = e.message;
      }
    }

    return NexPage(
      title: 'Position size',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _field(_account, 'Account size'),
                _field(_risk, 'Risk budget per trade (%)'),
                _field(_entry, 'Entry price'),
                _field(_stop, 'Stop-loss price'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(error,
                  style: GoogleFonts.inter(
                      fontSize: 14, color: AppPalette.textSecondary)),
            )
          else if (shares != null &&
              budget != null &&
              loss != null &&
              value != null)
            GlassCard(
              child: Column(
                children: [
                  Text('$shares',
                      style: GoogleFonts.inter(
                          fontSize: 56,
                          fontWeight: FontWeight.w700,
                          color: accent)),
                  Text('estimated shares, rounded down',
                      style: GoogleFonts.inter(
                          fontSize: 14, color: AppPalette.textSecondary)),
                  Divider(color: AppPalette.cardBorder, height: 24),
                  _row('Risk budget from your inputs (account × risk %)',
                      budget.toStringAsFixed(2)),
                  _row('Estimated loss at your stop price, rounded shares',
                      loss.toStringAsFixed(2)),
                  _row('Estimated position value', value.toStringAsFixed(2)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              'Offline estimate based on the stop price you enter. It is not a limit on '
              'loss. Actual fills may differ from the stop price. Fees, taxes and '
              'buying-power limits are not included. Not a recommendation or trading advice.',
              style: GoogleFonts.inter(
                  fontSize: 12, color: AppPalette.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
