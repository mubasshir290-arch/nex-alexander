import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/calculator.dart';
import '../widgets/ios_widgets.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expr = '';
  String _result = '';

  void _press(String key) {
    setState(() {
      if (key == 'C') {
        _expr = '';
        _result = '';
      } else if (key == '⌫') {
        if (_expr.isNotEmpty) _expr = _expr.substring(0, _expr.length - 1);
      } else if (key == '=') {
        try {
          _result = Calculator.format(Calculator.evaluate(_expr));
        } on FormatException catch (e) {
          _result = e.message;
        }
      } else {
        _expr += key;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    const keys = [
      ['C', '(', ')', '⌫'],
      ['7', '8', '9', '÷'],
      ['4', '5', '6', '×'],
      ['1', '2', '3', '-'],
      ['0', '.', '=', '+'],
    ];

    return NexPage(
      title: 'Calculator',
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(_expr.isEmpty ? '0' : _expr,
                      style: GoogleFonts.inter(fontSize: 22, color: AppPalette.textSecondary)),
                  const SizedBox(height: 8),
                  Text(_result,
                      style: GoogleFonts.inter(
                          fontSize: 44, fontWeight: FontWeight.w300, color: AppPalette.textPrimary)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              children: [
                for (final row in keys)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        for (final k in row)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5),
                              child: _Key(
                                label: k,
                                accent: accent,
                                highlight: k == '=' || k == '+' || k == '-' || k == '×' || k == '÷',
                                onTap: () => _press(k),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  final String label;
  final Color accent;
  final bool highlight;
  final VoidCallback onTap;

  const _Key({
    required this.label,
    required this.accent,
    required this.highlight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: highlight ? accent.withOpacity(0.25) : AppPalette.cardFill,
        ),
        child: Text(label,
            style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: highlight ? accent : AppPalette.textPrimary)),
      ),
    );
  }
}
