import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/dropship_profit.dart';
import '../widgets/ios_widgets.dart';

class DropshipScreen extends StatefulWidget {
  const DropshipScreen({super.key});

  @override
  State<DropshipScreen> createState() => _DropshipScreenState();
}

class _DropshipScreenState extends State<DropshipScreen> {
  final _sell = TextEditingController();
  final _cost = TextEditingController();
  final _ship = TextEditingController();
  final _fee = TextEditingController();
  final _other = TextEditingController();

  @override
  void dispose() {
    for (final c in [_sell, _cost, _ship, _fee, _other]) {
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

  String _money(double v) => NumberFormat.currency(symbol: '₹', decimalDigits: 2).format(v);

  Widget _row(String label, String value, {Color color = AppPalette.textPrimary}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: GoogleFonts.inter(fontSize: 15, color: AppPalette.textSecondary)),
            ),
            Text(value,
                style: GoogleFonts.inter(
                    fontSize: 16, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final sell = double.tryParse(_sell.text.trim());
    final cost = double.tryParse(_cost.text.trim());
    final ship = double.tryParse(_ship.text.trim());
    final fee = double.tryParse(_fee.text.trim());
    final other = double.tryParse(_other.text.trim()) ?? 0;

    String? error;
    DropshipResult? result;
    if (sell == null || cost == null || ship == null || fee == null) {
      error = 'Fill in selling price, product cost, shipping and platform fee';
    } else {
      try {
        result = DropshipProfit.calculate(
          sellPrice: sell,
          productCost: cost,
          shippingCost: ship,
          platformFeePercent: fee,
          otherCost: other,
        );
      } on FormatException catch (e) {
        error = e.message;
      }
    }
    final r = result;

    return NexPage(
      title: 'Dropshipping profit',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _field(_sell, 'Selling price (₹)'),
                _field(_cost, 'Product cost (₹)'),
                _field(_ship, 'Shipping cost (₹)'),
                _field(_fee, 'Platform fee (%)'),
                _field(_other, 'Other costs per order (₹), e.g. ads, packing'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(error,
                  style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
            )
          else if (r != null)
            GlassCard(
              child: Column(
                children: [
                  _row('Platform fee', _money(r.platformFee)),
                  _row('Total cost', _money(r.totalCost)),
                  _row('Profit per order', _money(r.profit),
                      color: r.profit >= 0 ? accent : Colors.redAccent),
                  _row('Margin', '${r.marginPercent.toStringAsFixed(1)}%'),
                  _row('Break-even price', _money(r.breakEvenPrice)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
