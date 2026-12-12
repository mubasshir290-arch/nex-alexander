import '../theme/app_palette.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/ios_widgets.dart';
import '../widgets/nex_icon.dart';
import '../widgets/text_input_sheet.dart';

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final provider = context.watch<FinanceProvider>();
    final summary = provider.thisMonth();
    final month = DateFormat('MMMM yyyy').format(DateTime.now());

    return NexPage(
      title: 'Finance',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(month,
                    style: GoogleFonts.inter(
                        fontSize: 13, color: AppPalette.textSecondary)),
                const SizedBox(height: 12),
                _Row('Income', summary.income, AppPalette.silver),
                const SizedBox(height: 6),
                _Row('Expenses', summary.expenses, AppPalette.silver),
                const Divider(color: AppPalette.cardFill, height: 22),
                _Row(
                  'Profit',
                  summary.profit,
                  summary.profit >= 0 ? accent : AppPalette.silver,
                  bold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _TargetCard(accent: accent, provider: provider),
          if (summary.expenseByCategory.isNotEmpty) ...[
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Spending this month',
                      style: GoogleFonts.inter(
                          fontSize: 13, color: AppPalette.textSecondary)),
                  const SizedBox(height: 10),
                  for (final e in (summary.expenseByCategory.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value))))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: _Row(e.key, e.value, AppPalette.textSecondary),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          _SectionLabel('ENTRIES'),
          if (!provider.loaded)
            const SizedBox.shrink()
          else if (provider.entries.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Text('No entries yet',
                    style: GoogleFonts.inter(
                        fontSize: 15, color: AppPalette.textSecondary)),
              ),
            )
          else
            for (final e in provider.entries)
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
                            Text(
                              '${e.isIncome ? '+' : '-'} ${_money(e.amount)}  ${e.category}',
                              style: GoogleFonts.inter(
                                  fontSize: 15,
                                  color: e.isIncome
                                      ? AppPalette.silver
                                      : AppPalette.textPrimary),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              [
                                DateFormat('MMM d, h:mm a').format(e.date),
                                if (e.note.isNotEmpty) e.note,
                              ].join('  ·  '),
                              style: GoogleFonts.inter(
                                  fontSize: 12, color: AppPalette.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      PressScale(
                        onTap: () =>
                            context.read<FinanceProvider>().remove(e.id),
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
              child: Text('Add entry',
                  style: GoogleFonts.inter(
                      fontSize: 15, fontWeight: FontWeight.w600, color: accent)),
            ),
          ),
        ],
      ),
    );
  }

  static String _money(double v) {
    final f = NumberFormat.currency(symbol: '₹', decimalDigits: 2);
    return f.format(v);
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
        child: _AddEntryForm(
          onSave: (isIncome, amount, category, note) async {
            await context.read<FinanceProvider>().add(
                  isIncome: isIncome,
                  amount: amount,
                  category: category,
                  note: note,
                );
            if (sheetContext.mounted) Navigator.of(sheetContext).pop();
          },
        ),
      ),
    );
  }
}

class _AddEntryForm extends StatefulWidget {
  final Future<void> Function(
      bool isIncome, double amount, String category, String note) onSave;
  const _AddEntryForm({required this.onSave});

  @override
  State<_AddEntryForm> createState() => _AddEntryFormState();
}

class _AddEntryFormState extends State<_AddEntryForm> {
  bool _isIncome = false;
  final _amount = TextEditingController();
  final _category = TextEditingController();
  final _note = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _category.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Enter an amount above zero');
      return;
    }
    await widget.onSave(_isIncome, amount, _category.text, _note.text);
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _TypeChip(
              label: 'Expense',
              selected: !_isIncome,
              accent: accent,
              onTap: () => setState(() => _isIncome = false),
            ),
            const SizedBox(width: 8),
            _TypeChip(
              label: 'Income',
              selected: _isIncome,
              accent: accent,
              onTap: () => setState(() => _isIncome = true),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _Field(controller: _amount, hint: 'Amount', number: true),
        const SizedBox(height: 10),
        _Field(controller: _category, hint: 'Category (e.g. Stock, Ads)'),
        const SizedBox(height: 10),
        _Field(controller: _note, hint: 'Note (optional)'),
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

class _TypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected ? accent.withOpacity(0.2) : AppPalette.cardFill,
        ),
        child: Text(label,
            style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? accent : AppPalette.textSecondary)),
      ),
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

class _Row extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final bool bold;

  const _Row(this.label, this.value, this.color, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label,
              style: GoogleFonts.inter(
                  fontSize: bold ? 17 : 15,
                  fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                  color: AppPalette.textPrimary)),
        ),
        Text(_FinanceMoney.format(value),
            style: GoogleFonts.inter(
                fontSize: bold ? 17 : 15,
                fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                color: color)),
      ],
    );
  }
}

class _FinanceMoney {
  static String format(double v) =>
      NumberFormat.currency(symbol: '₹', decimalDigits: 2).format(v);
}

class _TargetCard extends StatelessWidget {
  final Color accent;
  final FinanceProvider provider;

  const _TargetCard({required this.accent, required this.provider});

  @override
  Widget build(BuildContext context) {
    final target = provider.dailyTarget;
    final today = provider.todayIncome();
    final progress = target <= 0 ? 0.0 : (today / target).clamp(0.0, 1.0);
    final hit = target > 0 && today >= target;
    final green = AppPalette.silver;

    return PressScale(
      onTap: () => _setTarget(context),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Today\'s income target',
                      style: GoogleFonts.inter(
                          fontSize: 13, color: AppPalette.textSecondary)),
                ),
                Text(target <= 0 ? 'Set a goal' : 'Edit',
                    style: GoogleFonts.inter(fontSize: 13, color: accent)),
              ],
            ),
            const SizedBox(height: 10),
            if (target <= 0)
              Text('Set a daily income goal to track it here.',
                  style: GoogleFonts.inter(fontSize: 14, color: AppPalette.textSecondary))
            else ...[
              Text(
                '${_FinanceMoney.format(today)} of ${_FinanceMoney.format(target)}',
                style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: hit ? green : AppPalette.textPrimary),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppPalette.cardFill,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(hit ? green : accent),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hit
                    ? 'Target reached today'
                    : '${_FinanceMoney.format(target - today)} to go',
                style: GoogleFonts.inter(fontSize: 13, color: AppPalette.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _setTarget(BuildContext context) async {
    final text = await showTextInputSheet(
      context,
      title: 'Daily income target',
      hint: 'Amount in rupees, 0 to clear',
      actionLabel: 'Save',
    );
    if (text == null) return;
    final value = double.tryParse(text.trim());
    if (value == null) return;
    await provider.setDailyTarget(value);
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
