import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/morse.dart';
import '../widgets/ios_widgets.dart';

class MorseScreen extends StatefulWidget {
  const MorseScreen({super.key});

  @override
  State<MorseScreen> createState() => _MorseScreenState();
}

class _MorseScreenState extends State<MorseScreen> {
  final _input = TextEditingController();
  bool _encoding = true;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Widget _chip(String label, bool selected, VoidCallback onTap, Color accent) =>
      Expanded(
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
      );

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final input = _input.text;

    String result = '';
    String? error;
    if (input.trim().isNotEmpty) {
      try {
        result = _encoding ? Morse.encode(input) : Morse.decode(input);
      } on FormatException catch (e) {
        error = e.message;
      }
    }

    return NexPage(
      title: 'Morse code',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Row(
            children: [
              _chip('Text → Morse', _encoding,
                  () => setState(() => _encoding = true), accent),
              const SizedBox(width: 8),
              _chip('Morse → Text', !_encoding,
                  () => setState(() => _encoding = false), accent),
            ],
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: TextField(
              controller: _input,
              minLines: 4,
              maxLines: null,
              onChanged: (_) => setState(() {}),
              style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary),
              decoration: InputDecoration(
                hintText:
                    _encoding ? 'Type text' : 'Type Morse, e.g. ... --- ...',
                hintStyle: GoogleFonts.inter(color: AppPalette.textSecondary),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(error,
                  style:
                      GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
            )
          else if (result.isNotEmpty)
            GlassCard(
              child: SelectableText(result,
                  style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: accent)),
            ),
        ],
      ),
    );
  }
}
