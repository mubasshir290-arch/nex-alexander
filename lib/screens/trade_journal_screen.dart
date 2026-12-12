import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/trade_journal.dart';
import '../theme/app_palette.dart';
import '../widgets/ios_widgets.dart';

class TradeJournalScreen extends StatefulWidget {
  const TradeJournalScreen({super.key});

  @override
  State<TradeJournalScreen> createState() => _TradeJournalScreenState();
}

class _TradeJournalScreenState extends State<TradeJournalScreen> {
  final _symbol = TextEditingController();
  final _entry = TextEditingController();
  final _exit = TextEditingController();
  final _shares = TextEditingController();
  final _store = TradeJournalStore();
  bool _isLong = true;
  List<TradeEntry> _trades = [];
  String? _error;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _symbol.dispose();
    _entry.dispose();
    _exit.dispose();
    _shares.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final trades = await _store.load();
    if (!mounted) return;
    setState(() {
      _trades = trades;
      _loaded = true;
    });
  }

  void _add() {
    final entry = double.tryParse(_entry.text.trim());
    final exit = double.tryParse(_exit.text.trim());
    final shares = int.tryParse(_shares.text.trim());
    if (entry == null || exit == null || shares == null) {
      setState(() => _error = 'Enter entry price, exit price and shares');
      return;
    }
    try {
      final next =
          TradeJournal.add(_trades, _symbol.text, _isLong, entry, exit, shares);
      setState(() {
        _trades = next;
        _error = null;
        _entry.clear();
        _exit.clear();
        _shares.clear();
      });
      _store.save(_trades);
    } on FormatException catch (e) {
      setState(() => _error = e.message);
    }
  }

  void _remove(int i) {
    setState(() => _trades = TradeJournal.remove(_trades, i));
    _store.save(_trades);
  }

  String _signed(double v) =>
      '${v >= 0 ? '+' : '−'}${v.abs().toStringAsFixed(2)}';

  Widget _field(TextEditingController c, String hint, {bool decimal = true}) =>
      TextField(
        controller: c,
        keyboardType: decimal
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.number,
        onChanged: (_) => setState(() {}),
        style: GoogleFonts.inter(fontSize: 16, color: AppPalette.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(color: AppPalette.textSecondary),
          border: InputBorder.none,
        ),
      );

  Widget _chip(String label, bool selected, VoidCallback onTap, Color accent) =>
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? accent
                    : AppPalette.backgroundStart.withOpacity(0),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppPalette.cardBorder),
              ),
              child: Text(label,
                  style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? AppPalette.backgroundStart
                          : AppPalette.textPrimary)),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    final winRate = TradeJournal.winRate(_trades);
    final total = TradeJournal.totalPnl(_trades);

    return NexPage(
      title: 'Trade journal',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _field(_symbol, 'Symbol, e.g. RELIANCE', decimal: false),
                _field(_entry, 'Entry price'),
                _field(_exit, 'Exit price'),
                _field(_shares, 'Shares', decimal: false),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _chip('Long', _isLong, () => setState(() => _isLong = true),
                        accent),
                    _chip('Short', !_isLong,
                        () => setState(() => _isLong = false), accent),
                  ],
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: _add,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('Add trade',
                        style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.backgroundStart)),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 12, 6, 0),
              child: Text(_error!,
                  style: GoogleFonts.inter(
                      fontSize: 14, color: AppPalette.textSecondary)),
            ),
          if (_loaded && _trades.isNotEmpty) ...[
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Trades logged: ${_trades.length}',
                      style: GoogleFonts.inter(
                          fontSize: 16, color: AppPalette.textPrimary)),
                  const SizedBox(height: 6),
                  Text(
                      'Win rate: ${winRate == null ? '—' : '${winRate.toStringAsFixed(1)}%'}',
                      style: GoogleFonts.inter(
                          fontSize: 16, color: AppPalette.textPrimary)),
                  const SizedBox(height: 6),
                  Text('Total result: ${_signed(total)}',
                      style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.textPrimary)),
                  const SizedBox(height: 6),
                  Text('Before fees and taxes',
                      style: GoogleFonts.inter(
                          fontSize: 12, color: AppPalette.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < _trades.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                '${_trades[i].symbol}  ${_trades[i].isLong ? 'Long' : 'Short'}  ${_trades[i].shares} sh',
                                style: GoogleFonts.inter(
                                    fontSize: 16,
                                    color: AppPalette.textPrimary)),
                            Text(
                                '${_trades[i].entryPrice.toStringAsFixed(2)} → ${_trades[i].exitPrice.toStringAsFixed(2)}',
                                style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: AppPalette.textSecondary)),
                          ],
                        ),
                      ),
                      Text(_signed(_trades[i].pnl),
                          style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppPalette.textPrimary)),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () => _remove(i),
                        child: Text('Remove',
                            style: GoogleFonts.inter(
                                fontSize: 14, color: AppPalette.textSecondary)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
