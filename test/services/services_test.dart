import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pawhope/services/data_service.dart';
import 'package:pawhope/models/product.dart';
import 'package:pawhope/services/product_filter.dart';

import '../test_data.dart';

void main() {
  final data = loadTestData();
  final shelters = {for (final shelter in data.shelters) shelter.id: shelter};
  double remaining(Product p) => p.goalAmount - p.initialFulfilledAmount;
  test('Disk JSON integrity and registered existing images', () {
    expect(data.products.length, 22);
    expect(data.categories.length, 5);
    expect(data.shelters.length, 4);
    for (final ids in [
      data.products.map((p) => p.id),
      data.categories.map((c) => c.id),
      data.shelters.map((s) => s.id),
    ]) {
      expect(ids.toSet().length, ids.length);
    }
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final p in data.products) {
      expect(data.categories.any((c) => c.id == p.categoryId), true);
      expect(shelters.containsKey(p.shelterId), true);
      expect(p.goalAmount % p.unitAmount, 0);
      expect(p.initialFulfilledAmount % p.unitAmount, 0);
      expect(p.initialFulfilledAmount, lessThanOrEqualTo(p.goalAmount));
      expect(p.priceMinor, greaterThan(0));
      expect(File(p.imagePath).existsSync(), true, reason: p.imagePath);
      expect(pubspec, contains('assets/images/products/'));
    }
    for (final s in data.shelters) {
      expect(s.isFictional, true);
      expect(File(s.imagePath).existsSync(), true);
      expect(File(s.coverImagePath).existsSync(), true);
      expect(pubspec, contains('assets/images/shelters/'));
    }
  });
  test('Malformed entries, duplicates and invalid references are skipped', () {
    final valid = data.products.first.toJson();
    final invalid = {...valid, 'id': 'bad', 'shelterId': 'missing'};
    final parsed = DataService.fromStrings(
      categoriesJson: jsonEncode(
        data.categories.map((c) => c.toJson()).toList(),
      ),
      sheltersJson: jsonEncode(data.shelters.map((s) => s.toJson()).toList()),
      productsJson: jsonEncode([null, {}, invalid, valid, valid]),
    );
    expect(parsed.products.length, 1);
    expect(() => parsed.products.clear(), throwsUnsupportedError);
  });
  test('Malformed document fails so caller can retry', () {
    expect(
      () => DataService.fromStrings(
        categoriesJson: '{',
        sheltersJson: '[]',
        productsJson: '[]',
      ),
      throwsFormatException,
    );
  });
  test('Search trims and ignores case across all searchable fields', () {
    expect(
      const ProductFilter(query: '  ADULT DOG  ')
          .apply(data.products, shelters, remaining)
          .single
          .id,
      'prd_001',
    );
    expect(
      const ProductFilter(query: 'nicosia animal haven')
          .apply(data.products, shelters, remaining)
          .length,
      6,
    );
    expect(
      const ProductFilter(query: 'busy shelter days')
          .apply(data.products, shelters, remaining)
          .single
          .id,
      'prd_001',
    );
  });
  test('Category, shelter and urgency filters combine with AND', () {
    final result = const ProductFilter(
      categoryId: 'food',
      shelterId: 'shl_nicosia',
      urgentOnly: true,
    ).apply(data.products, shelters, remaining);
    expect(result.single.id, 'prd_002');
    expect(
      const ProductFilter(query: 'not found')
          .apply(data.products, shelters, remaining),
      isEmpty,
    );
    expect(
      const ProductFilter(categoryId: 'toys')
          .apply(data.products, shelters, remaining)
          .length,
      3,
    );
  });
  test('Urgency excludes fulfilled items', () {
    final result = const ProductFilter(urgentOnly: true)
        .apply(data.products, shelters, (_) => 0);
    expect(result, isEmpty);
  });
  test('Default order is open urgent first then name', () {
    final result = const ProductFilter().apply(
      data.products,
      shelters,
      remaining,
    );
    final urgent = result.where((p) => p.isUrgent).toList();
    expect(result.take(urgent.length), urgent);
    final names = urgent.map((p) => p.name).toList();
    expect(names, [...names]..sort());
    expect(data.products.first.id, 'prd_001');
  });
  test('Price sorts ascending and descending', () {
    for (final sort in [ProductSort.priceLowHigh, ProductSort.priceHighLow]) {
      final prices = ProductFilter(sort: sort)
          .apply(data.products, shelters, remaining)
          .map((p) => p.priceMinor)
          .toList();
      final sorted = [...prices]..sort();
      expect(
        prices,
        sort == ProductSort.priceLowHigh ? sorted : sorted.reversed.toList(),
      );
    }
  });
}
