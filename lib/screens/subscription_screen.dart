import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/subscription_provider.dart';
import '../providers/theme_provider.dart';
import '../services/subscription_store.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/nex_icon.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final provider = context.watch<SubscriptionProvider>();
    final now = DateTime.now();
    final sorted = [...provider.items]..sort((a, b) =>
        daysUntilRenewal(a.renewalDay, now)
            .compareTo(daysUntilRenewal(b.renewalDay, now)));

    return NexPage(
      title: 'Subscriptions',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: Row(
              children: [
                Expanded(
                  child: Text('Per month',
                      style: GoogleFonts.inter(
                          fontSize: 15, color: AppPalette.textSecondary)),
                ),
                Text(_money(provider.monthlyTotal),
                    style: GoogleFonts.inter(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: accent)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
            child: Text('ALL SUBSCRIPTIONS',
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
                child: Text('No subscriptions yet',
                    style: GoogleFonts.inter(
                        fontSize: 15, color: AppPalette.textSecondary)),
              ),
            )
          else
            for (final s in sorted)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name,
                                style: GoogleFonts.inter(
                                    fontSize: 15, color: AppPalette.textPrimary)),
                            const SizedBox(height: 3),
                            Text(
                              '${_money(s.amount)} a month  ·  renews on day ${s.renewalDay}  ·  ${_renewalText(daysUntilRenewal(s.renewalDay, now))}',
                              style: GoogleFonts.inter(
                                  fontSize: 12, color: AppPalette.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      PressScale(
                        onTap: () => context
                            .read<SubscriptionProvider>()
                            .remove(s.id),
                        child: const NexIcon('trash',
                            color: AppPalette.textSecondary, size: 20),
                      ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 12),
          PressScale(
            onTap: () => _openAddSheet(context),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
              child: Text('Add subscription',
                  style: GoogleFonts.inter(
                      fontSize: 15, fontWeight: FontWeight.w600, color: accent)),
            ),
          ),
        ],
      ),
    );
  }

  static String _money(double v) =>
      NumberFormat.currency(symbol: '₹', decimalDigits: 2).format(v);

  static String _renewalText(int days) {
    if (days == 0) return 'renews today';
    if (days == 1) return 'renews tomorrow';
    return 'renews in $days days';
  }

  Future<void> _openAddSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppPalette.silver,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: _AddSubscriptionForm(
          onSave: (name, amount, day) async {
            await context.read<SubscriptionProvider>().add(
                  name: name,
                  amount: amount,
                  renewalDay: day,
                );
            if (sheetContext.mounted) Navigator.of(sheetContext).pop();
          },
        ),
      ),
    );
  }
}

class _AddSubscriptionForm extends StatefulWidget {
  final Future<void> Function(String name, double amount, int day) onSave;
  const _AddSubscriptionForm({required this.onSave});

  @override
  State<_AddSubscriptionForm> createState() => _AddSubscriptionFormState();
}

class _AddSubscriptionFormState extends State<_AddSubscriptionForm> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _day = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _day.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text.trim());
    final day = int.tryParse(_day.text.trim());
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Enter a name');
      return;
    }
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Enter an amount above zero');
      return;
    }
    if (day == null || day < 1 || day > 31) {
      setState(() => _error = 'Renewal day must be between 1 and 31');
      return;
    }
    await widget.onSave(_name.text, amount, day);
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Field(controller: _name, hint: 'Name (e.g. Netflix)'),
        const SizedBox(height: 10),
        _Field(controller: _amount, hint: 'Amount per month', number: true),
        const SizedBox(height: 10),
        _Field(controller: _day, hint: 'Renewal day of month (1 to 31)', number: true),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!,
              style: GoogleFonts.inter(
                  fontSize: 13, color: AppPalette.silver)),
        ],
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: PressScale(
            onTap: _save,
            child: Text('Save',
                style: GoogleFonts.inter(
                    fontSize: 16, fontWeight: FontWeight.w600, color: accent)),
          ),
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool number;

  const _Field({
    required this.controller,
    required this.hint,
    this.number = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: AppPalette.textSecondary),
        filled: true,
        fillColor: AppPalette.cardFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
