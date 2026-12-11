import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide Category;

import '../models/category.dart';
import '../models/product.dart';
import '../models/shelter.dart';
import '../models/cart_item.dart';
import '../models/support_transaction.dart';
import '../models/impact_statistics.dart';
import '../services/data_service.dart';
import '../services/need_validator.dart';
import '../models/shelter_post.dart';

class ShelterCartGroup {
  final Shelter shelter;
  final List<CartItem> items;
  ShelterCartGroup({required this.shelter, required List<CartItem> items})
    : items = List.unmodifiable(items);
}

class AppState extends ChangeNotifier {
  final AppData _data;
  final List<Product> _products;
  final List<ShelterPost> _posts = [];
  String? _ownerShelterId;
  int _needCounter = 0;
  int _postCounter = 0;
  final DateTime Function() _clock;
  final Map<String, double> _extraFulfilled = {};
  final Map<String, CartItem> _cart = {};
  final Set<String> _favorites = {};
  final List<SupportTransaction> _transactions = [];
  int _selectedTab = 0;
  String? _pendingExploreCategoryId;
  AppState({required AppData data, DateTime Function()? clock})
    : _data = data,
      _products = List.of(data.products),
      _clock = clock ?? DateTime.now;
  List<Product> get products => List.unmodifiable(_products);
  List<Shelter> get shelters => _data.shelters;
  List<Category> get categories => _data.categories;
  Product productById(String id) => products.firstWhere((p) => p.id == id);
  Product? productByIdOrNull(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  Shelter shelterById(String id) => shelters.firstWhere((s) => s.id == id);
  List<Product> productsOfShelter(String shelterId) =>
      List.unmodifiable(products.where((p) => p.shelterId == shelterId));
  double fulfilledAmountOf(Product p) => math.min(
    p.goalAmount,
    p.initialFulfilledAmount + (_extraFulfilled[p.id] ?? 0),
  );
  double remainingAmountOf(Product p) =>
      math.max(0, p.goalAmount - fulfilledAmountOf(p));
  int remainingUnitsOf(Product p) => remainingAmountOf(p) ~/ p.unitAmount;
  double progressOf(Product p) =>
      p.goalAmount <= 0 ? 0 : (fulfilledAmountOf(p) / p.goalAmount).clamp(0, 1);
  int maxAddableUnits(Product p) =>
      math.max(0, remainingUnitsOf(p) - (_cart[p.id]?.quantity ?? 0));
  int activeNeedsOfShelter(String id) =>
      productsOfShelter(id).where((p) => remainingAmountOf(p) > 0).length;
  int fulfilledNeedsOfShelter(String id) =>
      productsOfShelter(id).where((p) => remainingAmountOf(p) == 0).length;
  double shelterGoalMinor(String id) => productsOfShelter(id)
      .fold(0.0, (sum, p) => sum + p.goalAmount * p.priceMinor / p.unitAmount);

  /// Weight each need by its value so kilograms and pieces can be combined.
  double shelterProgress(String shelterId) {
    final goal = shelterGoalMinor(shelterId);
    final fulfilled = productsOfShelter(shelterId).fold(
      0.0,
      (sum, p) => sum + fulfilledAmountOf(p) * p.priceMinor / p.unitAmount,
    );
    return goal == 0 ? 0 : (fulfilled / goal).clamp(0, 1);
  }

  List<CartItem> get cartItems => List.unmodifiable(_cart.values);
  int get cartItemCount =>
      _cart.values.fold(0, (sum, item) => sum + item.quantity);
  int get cartTotalMinor => _cart.values.fold(
    0,
    (sum, item) => sum + productById(item.productId).priceMinor * item.quantity,
  );
  double get cartFoodKg => _cart.values.fold(0.0, (sum, item) {
    final p = productById(item.productId);
    return sum +
        (p.categoryId == 'food' && p.unit == 'kg'
            ? p.unitAmount * item.quantity
            : 0);
  });
  int get cartShelterCount => _cart.values
      .map((item) => productById(item.productId).shelterId)
      .toSet()
      .length;
  List<ShelterCartGroup> get cartGroupedByShelter {
    final groups = <ShelterCartGroup>[];
    for (final shelter in shelters) {
      final items = cartItems
          .where((item) => productById(item.productId).shelterId == shelter.id)
          .toList();
      if (items.isNotEmpty) {
        groups.add(ShelterCartGroup(shelter: shelter, items: items));
      }
    }
    groups.sort((a, b) => a.shelter.name.compareTo(b.shelter.name));
    return List.unmodifiable(groups);
  }

  void addToCart(String productId, int quantity) {
    if (quantity < 1) {
      throw ArgumentError.value(quantity, 'quantity', 'Must be positive');
    }
    final p = productById(productId);
    final added = math.min(quantity, maxAddableUnits(p));
    if (added == 0) return;
    _cart[productId] = CartItem(
      productId: productId,
      quantity: (_cart[productId]?.quantity ?? 0) + added,
    );
    notifyListeners();
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity < 1) {
      throw ArgumentError.value(quantity, 'quantity', 'Must be positive');
    }
    final p = productById(productId);
    if (!_cart.containsKey(productId)) return;
    final capped = math.min(quantity, remainingUnitsOf(p));
    if (capped == 0) {
      _cart.remove(productId);
    } else {
      _cart[productId] = CartItem(productId: productId, quantity: capped);
    }
    notifyListeners();
  }

  CartItem? removeFromCart(String productId) {
    final removed = _cart.remove(productId);
    if (removed != null) notifyListeners();
    return removed;
  }

  void restoreCartItem(CartItem item) {
    if (productByIdOrNull(item.productId) != null) {
      addToCart(item.productId, item.quantity);
    }
  }

  Set<String> get favorites => Set.unmodifiable(_favorites);
  bool isFavorite(String productId) => _favorites.contains(productId);
  void toggleFavorite(String productId) {
    productById(productId);
    if (!_favorites.remove(productId)) _favorites.add(productId);
    notifyListeners();
  }

  List<SupportTransaction> get transactions => List.unmodifiable(_transactions);
  ImpactStatistics get impact =>
      ImpactStatistics.fromTransactions(_transactions, _clock());
  SupportTransaction completeSupport() {
    if (_cart.isEmpty) throw StateError('Cannot complete an empty cart.');
    final lines = <SupportLine>[];
    for (final item in _cart.values) {
      final p = productById(item.productId);
      final quantity = math.min(item.quantity, remainingUnitsOf(p));
      if (quantity > 0) {
        lines.add(
          SupportLine(
            productId: p.id,
            productName: p.name,
            shelterId: p.shelterId,
            categoryId: p.categoryId,
            quantity: quantity,
            unitAmount: p.unitAmount,
            unit: p.unit,
            priceMinor: p.priceMinor,
          ),
        );
      }
    }
    if (lines.isEmpty) throw StateError('No remaining needs in the cart.');
    final now = _clock();
    // The sequence keeps IDs unique even when the injected clock is fixed.
    final transaction = SupportTransaction(
      id: 'txn_${now.microsecondsSinceEpoch}_${_transactions.length + 1}',
      createdAt: now,
      lines: lines,
    );
    for (final line in lines) {
      _extraFulfilled[line.productId] =
          (_extraFulfilled[line.productId] ?? 0) + line.totalAmount;
    }
    _transactions.add(transaction);
    _cart.clear();
    notifyListeners();
    return transaction;
  }

  String? get ownerShelterId => _ownerShelterId;
  bool get isOwnerSignedIn => _ownerShelterId != null;

  void _validateShelter(String id) {
    if (!shelters.any((s) => s.id == id)) {
      throw ArgumentError('Unknown shelter.');
    }
  }

  void signInAsOwner(String shelterId) {
    _validateShelter(shelterId);
    _ownerShelterId = shelterId;
    notifyListeners();
  }

  void signOutOwner() {
    _ownerShelterId = null;
    notifyListeners();
  }

  void _validateNeed(Product p, {double alreadyFulfilled = 0}) {
    _validateShelter(p.shelterId);
    if (!categories.any((c) => c.id == p.categoryId)) {
      throw ArgumentError('Choose a valid category.');
    }
    if (!const ['kg', 'pcs', 'L'].contains(p.unit)) {
      throw ArgumentError('Choose a valid unit.');
    }
    final error = NeedValidator.validate(
      name: p.name,
      unitAmount: p.unitAmount,
      priceMinor: p.priceMinor,
      goalAmount: p.goalAmount,
      alreadyFulfilled: alreadyFulfilled,
    );
    if (error != null) throw ArgumentError(error);
  }

  Product addNeed({
    required String shelterId,
    required String name,
    required String categoryId,
    required String description,
    required String unit,
    required double unitAmount,
    required String unitLabel,
    required int priceMinor,
    required double goalAmount,
    required bool isUrgent,
  }) {
    final p = Product(
      id: 'prd_custom_${_needCounter + 1}',
      shelterId: shelterId,
      name: name.trim(),
      categoryId: categoryId,
      description: description.trim(),
      unit: unit,
      unitAmount: unitAmount,
      unitLabel: unitLabel.trim(),
      priceMinor: priceMinor,
      goalAmount: goalAmount,
      isUrgent: isUrgent,
      imagePath: NeedValidator.imageForCategory(categoryId),
      initialFulfilledAmount: 0,
      animalTypes: const ['dog', 'cat'],
    );
    _validateNeed(p);
    _needCounter++;
    _products.add(p);
    notifyListeners();
    return p;
  }

  void updateNeed(Product updated) {
    final old = productById(updated.id);
    if (fulfilledAmountOf(old) > 0 &&
        (old.unit != updated.unit || old.unitAmount != updated.unitAmount)) {
      throw ArgumentError(
        'Unit cannot change after a need has received support.',
      );
    }
    final p = updated.copyWith(
      shelterId: old.shelterId,
      imagePath: old.imagePath,
      initialFulfilledAmount: old.initialFulfilledAmount,
    );
    _validateNeed(p, alreadyFulfilled: fulfilledAmountOf(old));
    _products[_products.indexWhere((item) => item.id == old.id)] = p;
    final item = _cart[p.id];
    if (item != null) {
      final quantity = math.min(item.quantity, remainingUnitsOf(p));
      if (quantity == 0) {
        _cart.remove(p.id);
      } else {
        _cart[p.id] = item.copyWith(quantity: quantity);
      }
    }
    notifyListeners();
  }

  Product? removeNeed(String productId) {
    final product = productByIdOrNull(productId);
    if (product == null) return null;
    final removed = product.copyWith(
      initialFulfilledAmount: fulfilledAmountOf(product),
    );
    _products.removeWhere((p) => p.id == productId);
    _cart.remove(productId);
    _favorites.remove(productId);
    _extraFulfilled.remove(productId);
    notifyListeners();
    return removed;
  }

  void restoreNeed(Product product, {int? index}) {
    if (productByIdOrNull(product.id) != null) return;
    _validateNeed(product, alreadyFulfilled: product.initialFulfilledAmount);
    _products.insert(
      (index ?? _products.length).clamp(0, _products.length),
      product,
    );
    notifyListeners();
  }

  void setUrgent(String productId, bool urgent) {
    final index = _products.indexOf(productById(productId));
    _products[index] = _products[index].copyWith(isUrgent: urgent);
    notifyListeners();
  }

  List<ShelterPost> postsOf(String shelterId) {
    final posts = _posts.reversed
        .where((p) => p.shelterId == shelterId)
        .toList();
    // Stable insertion order resolves equal timestamps from a fixed clock.
    posts.sort((a, b) {
      final date = b.createdAt.compareTo(a.createdAt);
      return date != 0 ? date : _posts.indexOf(b).compareTo(_posts.indexOf(a));
    });
    return List.unmodifiable(posts);
  }

  void addPost(String shelterId, String message) {
    _validateShelter(shelterId);
    final trimmed = message.trim();
    if (trimmed.isEmpty || trimmed.runes.length > 280) {
      throw ArgumentError('Enter an update of 1 to 280 characters.');
    }
    _posts.add(
      ShelterPost(
        id: 'post_${++_postCounter}',
        shelterId: shelterId,
        message: trimmed,
        createdAt: _clock(),
      ),
    );
    notifyListeners();
  }

  void removePost(String postId) {
    final before = _posts.length;
    _posts.removeWhere((p) => p.id == postId);
    if (_posts.length != before) notifyListeners();
  }

  List<SupportLine> supportLinesForShelter(String shelterId) =>
      List.unmodifiable(
        _transactions.reversed
            .expand((t) => t.lines)
            .where((line) => line.shelterId == shelterId),
      );
  int receivedMinorForShelter(String id) =>
      supportLinesForShelter(id).fold(0, (sum, line) => sum + line.totalMinor);
  double receivedFoodKgForShelter(String id) =>
      supportLinesForShelter(id)
          .where((line) => line.categoryId == 'food' && line.unit == 'kg')
          .fold(0.0, (sum, line) => sum + line.totalAmount);
  int supportCountForShelter(String id) =>
      _transactions.where((t) => t.shelterIds.contains(id)).length;
  int urgentNeedsOfShelter(String id) =>
      productsOfShelter(id)
          .where((p) => p.isUrgent && remainingAmountOf(p) > 0)
          .length;

  int get selectedTab => _selectedTab;
  void selectTab(int index) {
    if (index < 0 || index > 4) throw RangeError.range(index, 0, 4);
    if (_selectedTab == index) return;
    _selectedTab = index;
    notifyListeners();
  }

  String? get pendingExploreCategoryId => _pendingExploreCategoryId;
  void openExploreWithCategory(String categoryId) {
    if (!categories.any((c) => c.id == categoryId)) {
      throw ArgumentError.value(categoryId, 'categoryId');
    }
    _pendingExploreCategoryId = categoryId;
    _selectedTab = 1;
    notifyListeners();
  }

  /// Read once by Explore while it builds. Does not notify listeners,
  /// because notifying during a build is not allowed.
  String? consumePendingExploreCategoryId() {
    final categoryId = _pendingExploreCategoryId;
    _pendingExploreCategoryId = null;
    return categoryId;
  }
}
