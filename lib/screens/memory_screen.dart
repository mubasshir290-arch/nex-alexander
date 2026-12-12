import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/memory_provider.dart';
import '../providers/theme_provider.dart';
import '../services/fact_extractor.dart';
import '../services/memory_store.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/nex_icon.dart';

/// Read-only view of Nex's permanent memory. There is intentionally no way
/// to edit or delete anything from this screen.
class MemoryScreen extends StatefulWidget {
  const MemoryScreen({super.key});

  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  String _query = '';
  int _tab = 0; // 0 = what Nex knows, 1 = timeline

  static String _dayLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat(d.year == now.year ? 'MMM d' : 'MMM d, y').format(d);
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final mem = context.watch<MemoryProvider>();
    final searching = _query.trim().isNotEmpty;

    return NexPage(
      title: 'Memory',
      child: !mem.available
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'Memory storage is not available on this device right now.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 15, color: AppPalette.textSecondary),
                ),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: TextField(
                    onChanged: (v) => setState(() => _query = v),
                    cursorColor: accent,
                    style: GoogleFonts.inter(color: AppPalette.textPrimary, fontSize: 16),
                    decoration: InputDecoration(
                      hintText: 'Search ${mem.count} memories',
                      hintStyle: const TextStyle(color: AppPalette.textSecondary),
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(12),
                        child:
                            NexIcon('search', color: AppPalette.textSecondary, size: 20),
                      ),
                      filled: true,
                      fillColor: AppPalette.cardFill,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                if (!searching)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: _Tabs(
                      index: _tab,
                      accent: accent,
                      onChanged: (i) => setState(() => _tab = i),
                    ),
                  ),
                Expanded(
                  child: searching
                      ? _EntryList(entries: mem.search(_query), accent: accent)
                      : _tab == 0
                          ? _Facts(facts: mem.facts, accent: accent)
                          : _EntryList(
                              entries: mem.timeline,
                              accent: accent,
                              groupByDay: true,
                            ),
                ),
              ],
            ),
    );
  }
}

class _Tabs extends StatelessWidget {
  final int index;
  final Color accent;
  final ValueChanged<int> onChanged;
  const _Tabs(
      {required this.index, required this.accent, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const labels = ['What I know', 'Timeline'];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppPalette.textPrimary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: PressScale(
                scale: 0.97,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index
                        ? AppPalette.textPrimary.withOpacity(0.16)
                        : AppPalette.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    labels[i],
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: i == index ? accent : AppPalette.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  final List<MemoryEntry> facts;
  final Color accent;
  const _Facts({required this.facts, required this.accent});

  @override
  Widget build(BuildContext context) {
    if (facts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NexIcon('memory', color: AppPalette.textSecondary, size: 56),
              const SizedBox(height: 14),
              Text('Nothing learned yet',
                  style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppPalette.textSecondary)),
              const SizedBox(height: 4),
              Text(
                'Tell Nex things like "my name is ..." or "I like ..." and he will remember.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      itemCount: facts.length,
      itemBuilder: (context, i) {
        final f = facts[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SizedBox(
            width: double.infinity,
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    FactExtractor.label(f.key ?? '').toUpperCase(),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(f.text,
                      style: GoogleFonts.inter(
                          fontSize: 17, color: AppPalette.textPrimary)),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('MMM d, y  h:mm a').format(f.time),
                    style:
                        GoogleFonts.inter(fontSize: 12, color: AppPalette.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EntryList extends StatelessWidget {
  final List<MemoryEntry> entries;
  final Color accent;
  final bool groupByDay;
  const _EntryList({
    required this.entries,
    required this.accent,
    this.groupByDay = false,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Center(
        child: Text('Nothing here yet',
            style: GoogleFonts.inter(fontSize: 15, color: AppPalette.textSecondary)),
      );
    }

    // Flatten into day headers and entries so the list stays lazy.
    final items = <Object>[];
    String? lastDay;
    for (final e in entries) {
      if (groupByDay) {
        final label = _MemoryScreenState._dayLabel(e.time);
        if (label != lastDay) {
          items.add(label);
          lastDay = label;
        }
      }
      items.add(e);
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        if (item is String) {
          return Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Text(
              item.toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: AppPalette.textSecondary,
              ),
            ),
          );
        }
        final e = item as MemoryEntry;
        final who = switch (e.kind) {
          MemoryKind.userMessage => 'You',
          MemoryKind.nexMessage => 'Nex',
          MemoryKind.call => 'Call',
          MemoryKind.fact => 'Learned',
        };
        final whoColor = e.kind == MemoryKind.userMessage
            ? AppPalette.textSecondary
            : accent;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SizedBox(
            width: double.infinity,
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        who,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: whoColor,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        DateFormat('h:mm a').format(e.time),
                        style: GoogleFonts.inter(
                            fontSize: 12, color: AppPalette.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    e.kind == MemoryKind.fact
                        ? '${FactExtractor.label(e.key ?? '')}: ${e.text}'
                        : e.text,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                        fontSize: 15, color: AppPalette.textPrimary, height: 1.35),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
