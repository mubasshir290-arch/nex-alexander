import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/text_stats.dart';
import '../widgets/ios_widgets.dart';

class TextStatsScreen extends StatefulWidget {
  const TextStatsScreen({super.key});

  @override
  State<TextStatsScreen> createState() => _TextStatsScreenState();
}

class _TextStatsScreenState extends State<TextStatsScreen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textSecondary)),
            ),
            Text(value,
                style: GoogleFonts.inter(
                    fontSize: 16, fontWeight: FontWeight.w600, color: AppPalette.textPrimary)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final text = _text.text;

    return NexPage(
      title: 'Text stats',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: TextField(
              controller: _text,
              minLines: 6,
              maxLines: null,
              onChanged: (_) => setState(() {}),
              style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary),
              decoration: InputDecoration(
                hintText: 'Paste or type your text',
                hintStyle: GoogleFonts.inter(color: AppPalette.textSecondary),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              children: [
                _row('Words', '${TextStats.words(text)}'),
                _row('Characters', '${TextStats.characters(text)}'),
                _row('Characters without spaces', '${TextStats.charactersNoSpaces(text)}'),
                _row('Sentences', '${TextStats.sentences(text)}'),
                _row('Reading time (200 wpm)',
                    TextStats.formatReadingTime(TextStats.readingTime(text))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
