import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/trade_journal.dart';

void main() {
  test('adds a trade with an upper-case, trimmed symbol at the top', () {
    var trades = TradeJournal.add([], '  reliance ', true, 100, 110, 5);
    trades = TradeJournal.add(trades, 'tcs', true, 50, 45, 2);
    expect(trades.map((t) => t.symbol), ['TCS', 'RELIANCE']);
  });

  test('empty symbol and too-long symbol are reported', () {
    expect(() => TradeJournal.add([], '  ', true, 100, 110, 5),
        throwsFormatException);
    expect(() => TradeJournal.add([], 'X' * 13, true, 100, 110, 5),
        throwsFormatException);
  });

  test('bad prices are reported, including non-finite values', () {
    expect(() => TradeJournal.add([], 'A', true, 0, 110, 5),
        throwsFormatException);
    expect(() => TradeJournal.add([], 'A', true, 100, -1, 5),
        throwsFormatException);
    expect(() => TradeJournal.add([], 'A', true, double.nan, 110, 5),
        throwsFormatException);
    expect(() => TradeJournal.add([], 'A', true, 100, double.infinity, 5),
        throwsFormatException);
  });

  test('shares outside 1 to the limit are reported', () {
    expect(() => TradeJournal.add([], 'A', true, 100, 110, 0),
        throwsFormatException);
    expect(() => TradeJournal.add([], 'A', true, 100, 110, 1000000001),
        throwsFormatException);
  });

  test('long trade result is price gain times shares', () {
    expect(const TradeEntry('A', true, 100, 110, 5).pnl, 50);
  });

  test('short trade result is price fall times shares', () {
    expect(const TradeEntry('A', false, 100, 110, 5).pnl, -50);
  });

  test('total result adds every trade', () {
    final trades = [
      const TradeEntry('A', true, 100, 110, 5),
      const TradeEntry('B', false, 100, 110, 5),
    ];
    expect(TradeJournal.totalPnl(trades), 0);
  });

  test('win rate counts trades with a positive result', () {
    final trades = [
      const TradeEntry('A', true, 100, 110, 5),
      const TradeEntry('B', true, 100, 120, 5),
      const TradeEntry('C', true, 100, 90, 5),
    ];
    expect(TradeJournal.winRate(trades), closeTo(66.67, 0.01));
    expect(TradeJournal.winRate([]), isNull);
  });

  test('a result that overflows is reported', () {
    expect(() => TradeJournal.add([], 'A', true, 1e-300, 1e300, 1000000000),
        throwsFormatException);
  });

  test('remove deletes the trade at that index', () {
    final trades = [
      const TradeEntry('A', true, 100, 110, 5),
      const TradeEntry('B', true, 100, 90, 5),
    ];
    expect(TradeJournal.remove(trades, 0).map((t) => t.symbol), ['B']);
  });

  test('a trade survives a JSON round trip', () {
    const trade = TradeEntry('A', false, 100, 95, 4);
    final back = TradeEntry.fromJson(trade.toJson());
    expect(back.symbol, 'A');
    expect(back.isLong, isFalse);
    expect(back.shares, 4);
    expect(back.pnl, 20);
  });
}
