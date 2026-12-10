import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/bill_splitter.dart';
import '../widgets/ios_widgets.dart';

class BillSplitScreen extends StatefulWidget {
  const BillSplitScreen({super.key});

  @override
  State<BillSplitScreen> createState() => _BillSplitScreenState();
}

class _BillSplitScreenState extends State<BillSplitScreen> {
  final _names = TextEditingController();
  final _total = TextEditingController();

  @override
  void dispose() {
    _names.dispose();
    _total.dispose();
    super.dispose();
  }

  String _money(double v) => NumberFormat.currency(symbol: '₹', decimalDigits: 2).format(v);

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final names = BillSplitter.parseNames(_names.text);
    final total = double.tryParse(_total.text.trim());

    String? error;
    List<double> shares = [];
    if (total == null) {
      error = 'Enter the bill total';
    } else if (names.isEmpty) {
      error = 'Enter at least one name, separated by commas';
    } else {
      try {
        shares = BillSplitter.splitEqually(total, names.length);
      } on FormatException catch (e) {
        error = e.message;
      }
    }

    return NexPage(
      title: 'Split bill',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _total,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  style: GoogleFonts.inter(fontSize: 22, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Bill total',
                    hintStyle: GoogleFonts.inter(color: Colors.white38),
                    border: InputBorder.none,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _names,
                  onChanged: (_) => setState(() {}),
                  style: GoogleFonts.inter(fontSize: 16, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Names, separated by commas',
                    hintStyle: GoogleFonts.inter(color: Colors.white38),
                    border: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(error,
                  style: GoogleFonts.inter(fontSize: 14, color: Colors.white54)),
            )
          else
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < names.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(names[i],
                                style: GoogleFonts.inter(fontSize: 16, color: Colors.white)),
                          ),
                          Text(_money(shares[i]),
                              style: GoogleFonts.inter(
                                  fontSize: 16, fontWeight: FontWeight.w600, color: accent)),
                        ],
                      ),
                    ),
                  const Divider(color: Colors.white12, height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Total',
                            style: GoogleFonts.inter(fontSize: 14, color: Colors.white54)),
                      ),
                      Text(_money(total!),
                          style: GoogleFonts.inter(fontSize: 14, color: Colors.white54)),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
