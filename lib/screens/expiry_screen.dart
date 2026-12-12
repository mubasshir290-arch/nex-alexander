import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/expiry_provider.dart';
import '../providers/theme_provider.dart';
import '../services/expiry_store.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/nex_icon.dart';
import '../widgets/text_input_sheet.dart';

class ExpiryScreen extends StatelessWidget {
  const ExpiryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final provider = context.watch<ExpiryProvider>();
    final now = DateTime.now();
    final sorted = [...provider.items]
      ..sort((a, b) => daysLeft(a.expiresOn, now).compareTo(daysLeft(b.expiresOn, now)));

    return NexPage(
      title: 'Expiry',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
            child: Text('WARRANTIES, RETURNS AND DOCUMENTS',
                style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: AppPalette.textSecondary)),
          ),
          if (!provider.loaded)
            const SizedBox.shrink()
          else if (sorted.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Text('Nothing tracked yet',
                    style: GoogleFonts.inter(fontSize: 15, color: AppPalette.textSecondary)),
              ),
            )
          else
            for (final e in sorted)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.name,
                                style: GoogleFonts.inter(fontSize: 15, color: AppPalette.textPrimary)),
                            const SizedBox(height: 3),
                            Text(
                              '${DateFormat('d MMM yyyy').format(e.expiresOn)}  ·  ${_statusText(daysLeft(e.expiresOn, now))}',
                              style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: _statusColor(daysLeft(e.expiresOn, now))),
                            ),
                          ],
                        ),
                      ),
                      PressScale(
                        onTap: () => context.read<ExpiryProvider>().remove(e.id),
                        child: const NexIcon('trash', color: AppPalette.textSecondary, size: 20),
                      ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 12),
          PressScale(
            onTap: () => _add(context),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
              child: Text('Add item',
                  style: GoogleFonts.inter(
                      fontSize: 15, fontWeight: FontWeight.w600, color: accent)),
            ),
          ),
        ],
      ),
    );
  }

  static String _statusText(int days) {
    if (days < 0) return 'expired ${-days} day${days == -1 ? '' : 's'} ago';
    if (days == 0) return 'expires today';
    if (days == 1) return 'expires tomorrow';
    return 'expires in $days days';
  }

  static Color _statusColor(int days) {
    if (days < 0) return AppPalette.silver;
    if (days <= 30) return AppPalette.silver;
    return AppPalette.textSecondary;
  }

  Future<void> _add(BuildContext context) async {
    final name = await showTextInputSheet(
      context,
      title: 'Item name',
      hint: 'e.g. Laptop warranty',
      actionLabel: 'Next',
    );
    if (name == null || !context.mounted) return;
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 20)),
    );
    if (date == null || !context.mounted) return;
    await context.read<ExpiryProvider>().add(name: name, expiresOn: date);
  }
}
