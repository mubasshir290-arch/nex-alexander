import '../theme/app_palette.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/random_picker.dart';
import '../widgets/ios_widgets.dart';

class RandomPickerScreen extends StatefulWidget {
  const RandomPickerScreen({super.key});

  @override
  State<RandomPickerScreen> createState() => _RandomPickerScreenState();
}

class _RandomPickerScreenState extends State<RandomPickerScreen> {
  final _options = TextEditingController();
  String? _result;
  String? _error;

  @override
  void dispose() {
    _options.dispose();
    super.dispose();
  }

  void _pick() {
    final list = RandomPicker.parseOptions(_options.text);
    try {
      final choice = RandomPicker.pick(list, random: Random());
      setState(() {
        _result = choice;
        _error = null;
      });
    } on FormatException catch (e) {
      setState(() {
        _result = null;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;

    return NexPage(
      title: 'Random picker',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: TextField(
              controller: _options,
              style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary),
              decoration: InputDecoration(
                hintText: 'Options, separated by commas',
                hintStyle: GoogleFonts.inter(color: AppPalette.textSecondary),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _pick,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text('Pick one',
                  style: GoogleFonts.inter(
                      fontSize: 16, fontWeight: FontWeight.w600, color: AppPalette.backgroundStart)),
            ),
          ),
          const SizedBox(height: 16),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(_error!,
                  style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
            )
          else if (_result != null)
            GlassCard(
              child: Column(
                children: [
                  Text('Picked for you',
                      style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
                  const SizedBox(height: 8),
                  Text(_result!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                          fontSize: 28, fontWeight: FontWeight.w700, color: accent)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
