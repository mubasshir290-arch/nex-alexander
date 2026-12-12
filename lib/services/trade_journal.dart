import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TradeEntry {
  final String symbol;
  final bool isLong;
  final double entryPrice;
  final double exitPrice;
  final int shares;

  const TradeEntry(
      this.symbol, this.isLong, this.entryPrice, this.exitPrice, this.shares);

  /// Result of the trade before fees and taxes, from the numbers entered.
  double get pnl => (exitPrice - entryPrice) * shares * (isLong ? 1 : -1);

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'long': isLong,
        'entry': entryPrice,
        'exit': exitPrice,
        'shares': shares,
      };

  factory TradeEntry.fromJson(Map<String, dynamic> json) => TradeEntry(
        json['symbol'] as String,
        json['long'] as bool,
        (json['entry'] as num).toDouble(),
        (json['exit'] as num).toDouble(),
        json['shares'] as int,
      );
}

class TradeJournal {
  static const maxShares = 1000000000;
  static const maxSymbolLength = 12;

  /// Adds a trade to the top of the list (newest first).
  static List<TradeEntry> add(List<TradeEntry> trades, String symbol,
      bool isLong, double entryPrice, double exitPrice, int shares) {
    final name = symbol.trim().toUpperCase();
    if (name.isEmpty) throw const FormatException('Type a symbol');
    if (name.length > maxSymbolLength) {
      throw const FormatException('Symbol must be 12 characters or fewer');
    }
    if (!entryPrice.isFinite || entryPrice <= 0) {
      throw const FormatException('Entry price must be more than zero');
    }
    if (!exitPrice.isFinite || exitPrice <= 0) {
      throw const FormatException('Exit price must be more than zero');
    }
    if (shares < 1 || shares > maxShares) {
      throw const FormatException('Shares must be from 1 to 1000000000');
    }

    final trade = TradeEntry(name, isLong, entryPrice, exitPrice, shares);
    final next = [trade, ...trades];
    if (!totalPnl(next).isFinite) {
      throw const FormatException('Result is too large to calculate');
    }
    return next;
  }

  static List<TradeEntry> remove(List<TradeEntry> trades, int index) =>
      [...trades]..removeAt(index);

  static double totalPnl(List<TradeEntry> trades) =>
      trades.fold(0.0, (sum, t) => sum + t.pnl);

  /// Share of logged trades with a positive result. Null when there are no trades.
  static double? winRate(List<TradeEntry> trades) {
    if (trades.isEmpty) return null;
    final wins = trades.where((t) => t.pnl > 0).length;
    return wins / trades.length * 100;
  }
}

class TradeJournalStore {
  static const _key = 'trade_journal';

  Future<List<TradeEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return [
      for (final e in list) TradeEntry.fromJson(e as Map<String, dynamic>)
    ];
  }

  Future<void> save(List<TradeEntry> trades) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode([for (final t in trades) t.toJson()]));
  }
}
