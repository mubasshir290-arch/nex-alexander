import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/calls_provider.dart';
import '../providers/memory_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/nex_icon.dart';
import '../widgets/text_input_sheet.dart';

class CallsScreen extends StatelessWidget {
  const CallsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final calls = context.watch<MemoryProvider>().calls;
    final provider = context.watch<CallsProvider>();

    return NexPage(
      title: 'Calls',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: Row(
              children: [
                NexIcon('phone', color: accent, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.active
                            ? 'Call screening is on'
                            : 'Call screening is off',
                        style: GoogleFonts.inter(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Nex sees incoming calls and logs them. Calls still ring normally.',
                        style: GoogleFonts.inter(
                            fontSize: 13, color: Colors.white54),
                      ),
                    ],
                  ),
                ),
                if (!provider.active)
                  PressScale(
                    onTap: () => provider.enable(),
                    child: Text('Turn on',
                        style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: accent)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
            child: Text(
              'RECENT',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: Colors.white38,
              ),
            ),
          ),
          if (calls.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Text('No calls logged yet',
                    style: GoogleFonts.inter(
                        fontSize: 15, color: Colors.white38)),
              ),
            )
          else
            for (final e in calls)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PressScale(
                  scale: 0.98,
                  onTap: () => _addNote(context),
                  child: SizedBox(
                    width: double.infinity,
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.text,
                            style: GoogleFonts.inter(
                                fontSize: 15, color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('MMM d, h:mm a').format(e.time),
                            style: GoogleFonts.inter(
                                fontSize: 12, color: Colors.white38),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _addNote(BuildContext context) async {
    final note = await showTextInputSheet(
      context,
      title: 'Add a note',
      hint: 'What did they want?',
      actionLabel: 'Save note',
    );
    if (note == null || !context.mounted) return;
    await context.read<CallsProvider>().addNote(note);
  }
}
