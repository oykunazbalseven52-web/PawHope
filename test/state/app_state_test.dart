import 'package:flutter_test/flutter_test.dart';
import 'package:pawhope/models/impact_statistics.dart';
import 'package:pawhope/models/support_transaction.dart';
import 'package:pawhope/state/app_state.dart';

import '../test_data.dart';

void main() {
  late AppState state;
  setUp(
    () => state = AppState(
      data: loadTestData(),
      clock: () => DateTime(2026, 12, 11),
    ),
  );
  tearDown(() => state.dispose());
  test('100kg goal / 65kg fulfilled / 5kg bag allows seven units', () {
    final p = state.productById('prd_001');
    expect(state.fulfilledAmountOf(p), 65);
    expect(state.remainingAmountOf(p), 35);
    expect(state.remainingUnitsOf(p), 7);
    expect(state.maxAddableUnits(p), 7);
    expect(state.progressOf(p), .65);
    state.addToCart(p.id, 2);
    expect(state.cartFoodKg, 10);
    expect(state.maxAddableUnits(p), 5);
  });
  test('Empty cart totals and impact are zero', () {
    expect(state.cartItemCount, 0);
    expect(state.cartTotalMinor, 0);
    expect(state.cartFoodKg, 0);
    expect(state.cartShelterCount, 0);
    expect(state.cartGroupedByShelter, isEmpty);
    final impact = state.impact;
    expect(impact.hasSupport, false);
    expect(impact.totalAmountMinor, 0);
    expect(impact.foodProvidedKg, 0);
    expect(impact.sheltersSupported, 0);
    expect(impact.totalItems, 0);
    expect(impact.completedTransactions, 0);
    expect(impact.monthlyTotalsMinor.values, everyElement(0));
    expect(impact.achievements.every((a) => !a.isUnlocked), true);
    expect(state.completeSupport, throwsStateError);
  });
  test('Add merges, caps, updates and removes with undo', () {
    state.addToCart('prd_001', 2);
    state.addToCart('prd_001', 100);
    expect(state.cartItems.single.quantity, 7);
    expect(state.maxAddableUnits(state.productById('prd_001')), 0);
    state.updateQuantity('prd_001', 3);
    expect(state.cartItems.single.quantity, 3);
    state.updateQuantity('prd_001', 100);
    expect(state.cartItems.single.quantity, 7);
    final removed = state.removeFromCart('prd_001');
    expect(removed!.quantity, 7);
    expect(state.cartItems, isEmpty);
    state.restoreCartItem(removed);
    expect(state.cartItems.single.quantity, 7);
    expect(state.removeFromCart('missing'), isNull);
  });
  test('Invalid quantities are rejected and missing IDs do not mutate', () {
    expect(() => state.addToCart('prd_001', 0), throwsArgumentError);
    expect(() => state.addToCart('prd_001', -1), throwsArgumentError);
    expect(() => state.updateQuantity('prd_001', 0), throwsArgumentError);
    expect(() => state.addToCart('missing', 1), throwsStateError);
    expect(state.cartItems, isEmpty);
  });
  test('Totals count food kilograms only and group alphabetically', () {
    state.addToCart('prd_001', 2);
    state.addToCart('prd_007', 3);
    state.addToCart('prd_020', 1);
    expect(state.cartItemCount, 6);
    expect(state.cartFoodKg, 10);
    expect(state.cartTotalMinor, 90000 + 54000 + 32000);
    expect(state.cartShelterCount, 2);
    final groups = state.cartGroupedByShelter;
    expect(groups.map((g) => g.shelter.id), ['shl_famagusta', 'shl_lefke']);
    expect(groups.last.items.length, 2);
    expect(() => groups.clear(), throwsUnsupportedError);
    expect(() => groups.first.items.clear(), throwsUnsupportedError);
  });
  test(
    'Support snapshots, updates fulfillment, clears cart and notifies once',
    () {
      state.addToCart('prd_001', 2);
      var notifications = 0;
      state.addListener(() => notifications++);
      final transaction = state.completeSupport();
      expect(notifications, 1);
      expect(transaction.createdAt, DateTime(2026, 12, 11));
      expect(transaction.lines.single.productName, 'Adult Dog Food');
      expect(transaction.totalMinor, 90000);
      expect(state.cartItems, isEmpty);
      expect(state.transactions.single, same(transaction));
      expect(state.fulfilledAmountOf(state.productById('prd_001')), 75);
      expect(state.impact.foodProvidedKg, 10);
      state.addToCart('prd_001', 100);
      state.completeSupport();
      expect(state.transactions.length, 2);
      expect(state.transactions.map((t) => t.id).toSet().length, 2);
      final p = state.productById('prd_001');
      expect(state.remainingAmountOf(p), 0);
      expect(state.progressOf(p), 1);
      state.addToCart(p.id, 1);
      expect(state.cartItems, isEmpty);
      expect(transaction.totalMinor, 90000);
    },
  );
  test(
    'Impact after two transactions has distinct shelters and achievements',
    () {
      state.addToCart('prd_001', 5);
      state.addToCart('prd_007', 5);
      final first = state.completeSupport();
      expect(state.impact.completedTransactions, 1);
      expect(state.impact.totalItems, 10);
      state.addToCart('prd_002', 1);
      state.addToCart('prd_003', 1);
      state.addToCart('prd_004', 1);
      final second = state.completeSupport();
      final impact = state.impact;
      expect(impact.completedTransactions, 2);
      expect(impact.totalItems, 13);
      expect(impact.foodProvidedKg, 31);
      expect(impact.sheltersSupported, 4);
      expect(impact.totalAmountMinor, first.totalMinor + second.totalMinor);
      expect(
        impact.monthlyTotalsMinor[DateTime(2026, 12)],
        impact.totalAmountMinor,
      );
      expect(impact.achievements.every((a) => a.isUnlocked), true);
    },
  );
  test(
    'Monthly buckets cross years and exclude older totals from chart only',
    () {
      SupportTransaction transaction(String id, DateTime date) =>
          SupportTransaction(
            id: id,
            createdAt: date,
            lines: [
              const SupportLine(
                productId: 'p',
                productName: 'Item',
                shelterId: 's',
                categoryId: 'hygiene',
                quantity: 1,
                unitAmount: 10,
                unit: 'L',
                priceMinor: 123,
              ),
            ],
          );
      final impact = ImpactStatistics.fromTransactions([
        transaction('old', DateTime(2025, 7)),
        transaction('aug', DateTime(2025, 8)),
        transaction('jan', DateTime(2026, 1)),
        transaction('jan2', DateTime(2026, 1, 15)),
      ], DateTime(2026, 1, 30));
      expect(impact.monthlyTotalsMinor.keys.first, DateTime(2025, 8));
      expect(impact.monthlyTotalsMinor.length, 6);
      expect(impact.monthlyTotalsMinor[DateTime(2026, 1)], 246);
      expect(impact.monthlyTotalsMinor[DateTime(2025, 9)], 0);
      expect(impact.totalAmountMinor, 492);
      expect(impact.foodProvidedKg, 0);
      expect(() => impact.monthlyTotalsMinor.clear(), throwsUnsupportedError);
    },
  );
  test(
    'Shelter progress is value weighted and counts track completed needs',
    () {
      final products = state.productsOfShelter('shl_lefke');
      final goal = products.fold(
        0.0,
        (sum, p) => sum + p.goalAmount * p.priceMinor / p.unitAmount,
      );
      final fulfilled = products.fold(
        0.0,
        (sum, p) =>
            sum + p.initialFulfilledAmount * p.priceMinor / p.unitAmount,
      );
      expect(state.shelterGoalMinor('shl_lefke'), goal);
      expect(
        state.shelterProgress('shl_lefke'),
        closeTo(fulfilled / goal, 1e-10),
      );
      expect(state.activeNeedsOfShelter('shl_lefke'), products.length);
      state.addToCart('prd_001', 7);
      state.completeSupport();
      expect(state.fulfilledNeedsOfShelter('shl_lefke'), 1);
      expect(state.activeNeedsOfShelter('shl_lefke'), products.length - 1);
    },
  );
  test('Favorites toggle and exposed collections are immutable', () {
    state.toggleFavorite('prd_001');
    expect(state.isFavorite('prd_001'), true);
    expect(() => state.favorites.clear(), throwsUnsupportedError);
    expect(() => state.products.clear(), throwsUnsupportedError);
    expect(() => state.cartItems.clear(), throwsUnsupportedError);
    expect(() => state.transactions.clear(), throwsUnsupportedError);
    state.toggleFavorite('prd_001');
    expect(state.isFavorite('prd_001'), false);
  });
  test('Navigation accepts five tabs and consumes Explore preset once', () {
    state.selectTab(4);
    expect(state.selectedTab, 4);
    expect(() => state.selectTab(5), throwsRangeError);
    state.openExploreWithCategory('food');
    expect(state.selectedTab, 1);
    expect(state.pendingExploreCategoryId, 'food');
    expect(state.consumePendingExploreCategoryId(), 'food');
    expect(state.consumePendingExploreCategoryId(), isNull);
    expect(() => state.openExploreWithCategory('missing'), throwsArgumentError);
  });
}
