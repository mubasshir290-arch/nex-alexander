import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/password_generator.dart';
import '../widgets/ios_widgets.dart';

class PasswordGeneratorScreen extends StatefulWidget {
  const PasswordGeneratorScreen({super.key});

  @override
  State<PasswordGeneratorScreen> createState() => _PasswordGeneratorScreenState();
}

class _PasswordGeneratorScreenState extends State<PasswordGeneratorScreen> {
  int _length = 16;
  bool _upper = true;
  bool _digits = true;
  bool _symbols = true;
  bool _copied = false;
  late String _password;

  @override
  void initState() {
    super.initState();
    _password = _make();
  }

  String _make() => PasswordGenerator.generate(
        length: _length,
        upper: _upper,
        digits: _digits,
        symbols: _symbols,
      );

  void _regen() {
    setState(() {
      _password = _make();
      _copied = false;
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
      title: 'Password generator',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: SelectableText(
              _password,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 20, fontWeight: FontWeight.w600, color: accent),
            ),
          ),
          const SizedBox(height: 16),
          Text('Length: $_length',
              style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
          Slider(
            value: _length.toDouble(),
            min: 8,
            max: 64,
            divisions: 56,
            activeColor: accent,
            onChanged: (v) {
              setState(() => _length = v.round());
              _regen();
            },
          ),
          Row(
            children: [
              _chip('A–Z', _upper, () {
                setState(() => _upper = !_upper);
                _regen();
              }, accent),
              _chip('0–9', _digits, () {
                setState(() => _digits = !_digits);
                _regen();
              }, accent),
              _chip('!@#', _symbols, () {
                setState(() => _symbols = !_symbols);
                _regen();
              }, accent),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _regen,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppPalette.cardFill,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text('Generate again',
                        style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: _password));
                    setState(() => _copied = true);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(_copied ? 'Copied' : 'Copy',
                        style: GoogleFonts.inter(
                            fontSize: 16, fontWeight: FontWeight.w600, color: AppPalette.backgroundStart)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
