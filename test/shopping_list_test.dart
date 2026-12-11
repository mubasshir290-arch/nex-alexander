import 'package:flutter_test/flutter_test.dart';
import 'package:nex_alexander/services/shopping_list.dart';

void main() {
  test('adds a trimmed item', () {
    final items = ShoppingList.add([], '  Milk  ');
    expect(items.map((i) => i.name), ['Milk']);
  });

  test('empty name is reported', () {
    expect(() => ShoppingList.add([], '   '), throwsFormatException);
  });

  test('duplicate names are reported, ignoring case', () {
    final items = ShoppingList.add([], 'Milk');
    expect(() => ShoppingList.add(items, 'milk'), throwsFormatException);
  });

  test('toggle marks an item done and back', () {
    var items = ShoppingList.add([], 'Eggs');
    items = ShoppingList.toggle(items, 0);
    expect(items.first.done, isTrue);
    items = ShoppingList.toggle(items, 0);
    expect(items.first.done, isFalse);
  });

  test('remove deletes the item at that index', () {
    var items = ShoppingList.add([], 'Milk');
    items = ShoppingList.add(items, 'Bread');
    items = ShoppingList.remove(items, 0);
    expect(items.map((i) => i.name), ['Bread']);
  });

  test('remaining counts items not yet done', () {
    var items = ShoppingList.add([], 'Milk');
    items = ShoppingList.add(items, 'Bread');
    items = ShoppingList.toggle(items, 1);
    expect(ShoppingList.remaining(items), 1);
  });

  test('items survive a JSON round trip', () {
    const item = ShoppingItem('Tea', done: true);
    final back = ShoppingItem.fromJson(item.toJson());
    expect(back.name, 'Tea');
    expect(back.done, isTrue);
  });
}
