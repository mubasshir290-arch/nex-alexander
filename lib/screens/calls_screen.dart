import '../theme/app_palette.dart';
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
import '../services/call_screening.dart';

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
                            color: AppPalette.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Nex sees incoming calls and logs them. Calls still ring normally.',
                        style: GoogleFonts.inter(
                            fontSize: 13, color: AppPalette.textSecondary),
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
          const SizedBox(height: 12),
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
                        provider.canAnswer
                            ? 'Answering allowed numbers is on'
                            : 'Answering allowed numbers is off',
                        style: GoogleFonts.inter(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Only numbers on your list below are answered. Nex says a short greeting and hangs up.',
                        style: GoogleFonts.inter(
                            fontSize: 13, color: AppPalette.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (!provider.canAnswer)
                  PressScale(
                    onTap: () => provider.enableAnswering(),
                    child: Text('Allow',
                        style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: accent)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const _DebugCard(),
          const SizedBox(height: 24),
          _SectionLabel('ALLOWED NUMBERS'),
          if (provider.allowed.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                child: Text('No numbers yet. Calls from unknown numbers keep ringing.',
                    style: GoogleFonts.inter(
                        fontSize: 14, color: AppPalette.textSecondary)),
              ),
            )
          else
            for (final n in provider.allowed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(n,
                            style: GoogleFonts.inter(
                                fontSize: 15, color: AppPalette.textPrimary)),
                      ),
                      PressScale(
                        onTap: () => context.read<CallsProvider>().disallow(n),
                        child: Text('Remove',
                            style: GoogleFonts.inter(
                                fontSize: 14, color: AppPalette.textSecondary)),
                      ),
                    ],
                  ),
                ),
              ),
          PressScale(
            onTap: () => _addNumber(context),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
              child: Text('Add a number',
                  style: GoogleFonts.inter(
                      fontSize: 15, fontWeight: FontWeight.w600, color: accent)),
            ),
          ),
          const SizedBox(height: 24),
          _SectionLabel('RECENT'),
          if (calls.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Text('No calls logged yet',
                    style: GoogleFonts.inter(
                        fontSize: 15, color: AppPalette.textSecondary)),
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
                                fontSize: 15, color: AppPalette.textPrimary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('MMM d, h:mm a').format(e.time),
                            style: GoogleFonts.inter(
                                fontSize: 12, color: AppPalette.textSecondary),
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

  Future<void> _addNumber(BuildContext context) async {
    final number = await showTextInputSheet(
      context,
      title: 'Allow a number',
      hint: 'Phone number with country code',
      actionLabel: 'Allow',
    );
    if (number == null || !context.mounted) return;
    await context.read<CallsProvider>().allow(number);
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

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: AppPalette.textSecondary,
        ),
      ),
    );
  }
}

class _DebugCard extends StatefulWidget {
  const _DebugCard();

  @override
  State<_DebugCard> createState() => _DebugCardState();
}

class _DebugCardState extends State<_DebugCard> {
  String _log = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final text = await CallScreening.readLog();
    if (mounted) setState(() => _log = text);
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Diagnostics',
                    style: GoogleFonts.inter(
                        fontSize: 13, color: AppPalette.textSecondary)),
              ),
              PressScale(
                onTap: () async {
                  await _load();
                },
                child: Text('Refresh',
                    style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textPrimary)),
              ),
              const SizedBox(width: 16),
              PressScale(
                onTap: () async {
                  await CallScreening.clearLog();
                  await _load();
                },
                child: Text('Clear',
                    style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _log.isEmpty ? 'No log yet' : _log,
            style: const TextStyle(
                fontFamily: 'monospace', fontSize: 12, color: AppPalette.textSecondary),
          ),
        ],
      ),
    );
  }
}
