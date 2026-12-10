import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/bill_splitter.dart';

void main() {
  test('an even split gives every person the same share', () {
    expect(BillSplitter.splitEqually(300, 3), [100, 100, 100]);
  });

  test('leftover paise go to the first people so the total is exact', () {
    final shares = BillSplitter.splitEqually(100, 3);
    expect(shares, [33.34, 33.33, 33.33]);
    expect((shares[0] * 100).round() + (shares[1] * 100).round() + (shares[2] * 100).round(), 10000);
  });

  test('one person pays the whole bill', () {
    expect(BillSplitter.splitEqually(499.5, 1), [499.5]);
  });

  test('zero people is reported', () {
    expect(() => BillSplitter.splitEqually(100, 0), throwsFormatException);
  });

  test('negative total is reported', () {
    expect(() => BillSplitter.splitEqually(-5, 2), throwsFormatException);
  });

  test('names are trimmed and empty entries are dropped', () {
    expect(BillSplitter.parseNames(' Ravi, Asha ,, Kiran '), ['Ravi', 'Asha', 'Kiran']);
  });
}
