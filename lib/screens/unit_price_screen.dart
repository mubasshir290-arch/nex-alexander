import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/unit_price.dart';
import '../widgets/ios_widgets.dart';

class UnitPriceScreen extends StatefulWidget {
  const UnitPriceScreen({super.key});

  @override
  State<UnitPriceScreen> createState() => _UnitPriceScreenState();
}

class _UnitPriceScreenState extends State<UnitPriceScreen> {
  final _priceA = TextEditingController();
  final _qtyA = TextEditingController();
  final _priceB = TextEditingController();
  final _qtyB = TextEditingController();

  @override
  void dispose() {
    _priceA.dispose();
    _qtyA.dispose();
    _priceB.dispose();
    _qtyB.dispose();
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

  Widget _product(String title, TextEditingController price, TextEditingController qty) =>
      GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: GoogleFonts.inter(
                    fontSize: 16, fontWeight: FontWeight.w600, color: AppPalette.textPrimary)),
            const SizedBox(height: 8),
            _field(price, 'Price (₹)'),
            _field(qty, 'Quantity (e.g. 500 for 500 g)'),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final pa = double.tryParse(_priceA.text.trim());
    final qa = double.tryParse(_qtyA.text.trim());
    final pb = double.tryParse(_priceB.text.trim());
    final qb = double.tryParse(_qtyB.text.trim());

    String? error;
    String? verdict;
    double? ua;
    double? ub;
    if (pa == null || qa == null || pb == null || qb == null) {
      error = 'Fill in both products';
    } else {
      try {
        ua = UnitPrice.perUnit(pa, qa);
        ub = UnitPrice.perUnit(pb, qb);
      } on FormatException catch (e) {
        error = e.message;
      }
    }
    if (error == null && ua != null && ub != null) {
      final c = UnitPrice.cheaper(ua, ub);
      if (c == -1) {
        verdict = 'Same price per unit';
      } else {
        final cheapU = c == 0 ? ua : ub;
        final dearU = c == 0 ? ub : ua;
        final pct = UnitPrice.savingsPercent(dearU, cheapU).round();
        verdict = '${c == 0 ? 'Product A' : 'Product B'} is cheaper per unit, by $pct%';
      }
    }

    return NexPage(
      title: 'Unit price',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _product('Product A', _priceA, _qtyA),
          const SizedBox(height: 12),
          _product('Product B', _priceB, _qtyB),
          const SizedBox(height: 16),
          if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(error,
                  style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
            )
          else if (ua != null && ub != null)
            GlassCard(
              child: Column(
                children: [
                  Text('A: ₹${ua.toStringAsFixed(2)} per unit',
                      style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary)),
                  const SizedBox(height: 6),
                  Text('B: ₹${ub.toStringAsFixed(2)} per unit',
                      style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary)),
                  const SizedBox(height: 12),
                  Text(verdict ?? '',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                          fontSize: 18, fontWeight: FontWeight.w700, color: accent)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
