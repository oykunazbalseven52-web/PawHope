import 'dart:convert';

import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/services.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../models/shelter.dart';

class AppData {
  final List<Category> categories;
  final List<Shelter> shelters;
  final List<Product> products;
  AppData({
    required List<Category> categories,
    required List<Shelter> shelters,
    required List<Product> products,
  }) : categories = List.unmodifiable(categories),
       shelters = List.unmodifiable(shelters),
       products = List.unmodifiable(products);
}

class DataService {
  Future<AppData> load() async {
    final strings = await Future.wait(
      [
        'categories',
        'shelters',
        'products',
      ].map((name) => rootBundle.loadString('assets/data/$name.json')),
    );
    return fromStrings(
      categoriesJson: strings[0],
      sheltersJson: strings[1],
      productsJson: strings[2],
    );
  }

  static AppData fromStrings({
    required String categoriesJson,
    required String sheltersJson,
    required String productsJson,
  }) {
    final categories = _parse(categoriesJson, Category.fromJson);
    final shelters = _parse(sheltersJson, Shelter.fromJson);
    final categoryIds = categories.map((c) => c.id).toSet();
    final shelterIds = shelters.map((s) => s.id).toSet();
    final products = _parse(productsJson, Product.fromJson).where((p) {
      final valid =
          categoryIds.contains(p.categoryId) &&
          shelterIds.contains(p.shelterId) &&
          p.unitAmount.isFinite &&
          p.unitAmount > 0 &&
          p.goalAmount.isFinite &&
          p.goalAmount > 0 &&
          p.initialFulfilledAmount.isFinite &&
          p.initialFulfilledAmount >= 0 &&
          p.initialFulfilledAmount <= p.goalAmount &&
          p.priceMinor >= 0;
      if (!valid && kDebugMode) debugPrint('Skipping invalid product ${p.id}.');
      return valid;
    }).toList();
    return AppData(
      categories: categories,
      shelters: shelters,
      products: products,
    );
  }

  /// A malformed entry is skipped; a malformed document fails loading for retry.
  static List<T> _parse<T>(
    String source,
    T Function(Map<String, dynamic>) parse,
  ) {
    final entries = jsonDecode(source) as List;
    final result = <T>[];
    final ids = <String>{};
    for (final entry in entries) {
      try {
        final json = Map<String, dynamic>.from(entry as Map);
        final value = parse(json);
        final id = json['id'] as String;
        if (id.isEmpty || !ids.add(id)) {
          throw const FormatException('Duplicate or empty ID');
        }
        result.add(value);
      } catch (error) {
        if (kDebugMode) debugPrint('Skipping malformed data entry: $error');
      }
    }
    return result;
  }
}
