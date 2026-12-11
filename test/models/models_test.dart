import 'package:flutter_test/flutter_test.dart';
import 'package:pawhope/models/category.dart';
import 'package:pawhope/models/shelter.dart';
import 'package:pawhope/models/product.dart';
import 'package:pawhope/models/cart_item.dart';
import 'package:pawhope/models/support_transaction.dart';
import 'package:pawhope/models/impact_statistics.dart';
import 'package:pawhope/utils/currency_formatter.dart';

import '../test_data.dart';

void main() {
  final data = loadTestData();
  test('Category round trip', () {
    final value = data.categories.first;
    expect(Category.fromJson(value.toJson()).toJson(), value.toJson());
  });
  test('Shelter round trip and animal count', () {
    final value = data.shelters.first;
    expect(Shelter.fromJson(value.toJson()).toJson(), value.toJson());
    expect(value.animalCount, 70);
  });
  test('Product round trip accepts integer and double JSON numbers', () {
    final value = data.products.first;
    expect(Product.fromJson(value.toJson()).toJson(), value.toJson());
    final json = value.toJson()
      ..['unitAmount'] = 5
      ..['priceMinor'] = 45000.0;
    expect(Product.fromJson(json).unitAmount, 5.0);
  });
  test('Optional fields have safe defaults', () {
    final product = data.products.first.toJson()
      ..remove('description')
      ..remove('animalTypes')
      ..remove('isUrgent');
    final parsed = Product.fromJson(product);
    expect(parsed.description, '');
    expect(parsed.animalTypes, isEmpty);
    expect(parsed.isUrgent, false);
    final shelter = data.shelters.first.toJson()
      ..remove('description')
      ..remove('isFictional');
    expect(Shelter.fromJson(shelter).isFictional, true);
  });
  test('CartItem round trip and copy', () {
    const item = CartItem(productId: 'prd_001', quantity: 2);
    expect(CartItem.fromJson(item.toJson()).toJson(), item.toJson());
    expect(item.copyWith(quantity: 3).quantity, 3);
    expect(item.copyWith().quantity, 2);
  });
  test('SupportLine and transaction round trip with computed totals', () {
    const line = SupportLine(
      productId: 'prd_001',
      productName: 'Food',
      shelterId: 'shl_lefke',
      categoryId: 'food',
      quantity: 2,
      unitAmount: 5,
      unit: 'kg',
      priceMinor: 45000,
    );
    expect(SupportLine.fromJson(line.toJson()).toJson(), line.toJson());
    final transaction = SupportTransaction(
      id: 'txn_1',
      createdAt: DateTime(2026, 12, 1),
      lines: [line],
    );
    expect(
      SupportTransaction.fromJson(transaction.toJson()).toJson(),
      transaction.toJson(),
    );
    expect(transaction.totalMinor, 90000);
    expect(transaction.totalItems, 2);
    expect(transaction.foodKg, 10);
    expect(transaction.shelterIds, {'shl_lefke'});
  });
  test('Achievement round trip and default locked state', () {
    const value = Achievement(
      id: 'a',
      title: 'Title',
      description: 'Requirement',
      isUnlocked: true,
    );
    expect(Achievement.fromJson(value.toJson()).toJson(), value.toJson());
    expect(
      Achievement.fromJson(value.toJson()..remove('isUnlocked')).isUnlocked,
      false,
    );
  });
  test('Model lists are immutable defensive copies', () {
    final types = ['dog'];
    final product = Product.fromJson(
      data.products.first.toJson()..['animalTypes'] = types,
    );
    types.clear();
    expect(product.animalTypes, ['dog']);
    expect(() => product.animalTypes.clear(), throwsUnsupportedError);
    final lines = <SupportLine>[];
    final transaction = SupportTransaction(
      id: 't',
      createdAt: DateTime(2026),
      lines: lines,
    );
    expect(() => transaction.lines.clear(), throwsUnsupportedError);
  });
  test('Currency and amounts use requested formatting', () {
    expect(CurrencyFormatter.formatMinor(125000), '₺1.250');
    expect(CurrencyFormatter.formatMinor(125050), '₺1.250,50');
    expect(CurrencyFormatter.formatMinor(1), '₺0,01');
    expect(CurrencyFormatter.formatMinor(0), '₺0');
    expect(CurrencyFormatter.formatMinor(-150), '-₺1,50');
    expect(CurrencyFormatter.formatAmount(10, 'kg'), '10 kg');
    expect(CurrencyFormatter.formatAmount(3, 'pcs'), '3 pcs');
    expect(CurrencyFormatter.formatAmount(20, 'L'), '20 L');
    expect(CurrencyFormatter.formatAmount(2.5, 'kg'), '2.5 kg');
  });
}
