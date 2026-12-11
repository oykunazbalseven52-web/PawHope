import 'package:flutter_test/flutter_test.dart';
import 'package:pawhope/models/product.dart';
import 'package:pawhope/models/shelter_post.dart';
import 'package:pawhope/services/need_validator.dart';
import 'package:pawhope/services/product_filter.dart';
import 'package:pawhope/state/app_state.dart';

import '../test_data.dart';

void main() {
  late AppState state;
  late String shelterId;
  setUp(() {
    state = AppState(data: loadTestData());
    shelterId = state.shelters.first.id;
  });
  tearDown(() => state.dispose());

  Product add({
    double goal = 20,
    double amount = 5,
    int price = 45000,
    String name = 'Owner food',
  }) => state.addNeed(
    shelterId: shelterId,
    name: name,
    categoryId: 'food',
    description: 'Warm care',
    unit: 'kg',
    unitAmount: amount,
    unitLabel: '5 kg bag',
    priceMinor: price,
    goalAmount: goal,
    isUrgent: false,
  );

  test(
    'owner sign in validates shelter and signs out with one notification',
    () {
      var notifications = 0;
      state.addListener(() => notifications++);
      expect(state.ownerShelterId, isNull);
      expect(() => state.signInAsOwner('unknown'), throwsArgumentError);
      expect(notifications, 0);
      state.signInAsOwner(shelterId);
      expect(state.isOwnerSignedIn, isTrue);
      expect(state.ownerShelterId, shelterId);
      expect(notifications, 1);
      state.signOutOwner();
      expect(state.isOwnerSignedIn, isFalse);
      expect(notifications, 2);
    },
  );

  test('new need has defaults and reaches shelter and Explore filters', () {
    final p = add();
    expect(p.id, 'prd_custom_1');
    expect(add().id, 'prd_custom_2');
    expect(p.imagePath, 'assets/images/products/dog_food_adult.jpg');
    expect(p.initialFulfilledAmount, 0);
    expect(p.animalTypes, ['dog', 'cat']);
    expect(state.productsOfShelter(shelterId), contains(p));
    final filtered =
        ProductFilter(
          query: 'Owner food',
          categoryId: 'food',
          shelterId: shelterId,
        ).apply(state.products, {
          for (final s in state.shelters) s.id: s,
        }, state.remainingAmountOf);
    expect(filtered, contains(p));
    expect(() => state.products.clear(), throwsUnsupportedError);
  });

  test('validation rejects empty names, invalid numbers and partial units', () {
    expect(() => add(name: '  '), throwsArgumentError);
    expect(() => add(amount: 0), throwsArgumentError);
    expect(() => add(amount: double.nan), throwsArgumentError);
    expect(() => add(price: 0), throwsArgumentError);
    expect(() => add(goal: -1), throwsArgumentError);
    expect(() => add(goal: 12), throwsArgumentError);
    expect(
      NeedValidator.validate(
        name: 'Food',
        unitAmount: 0.1,
        priceMinor: 100,
        goalAmount: 0.3,
      ),
      isNull,
    );
    expect(state.products.any((p) => p.id == 'prd_custom_1'), isFalse);
  });

  test('update preserves identity and baseline, clamps and removes cart', () {
    final p = add();
    state.addToCart(p.id, 4);
    state.updateNeed(
      p.copyWith(goalAmount: 10, shelterId: 'other', imagePath: 'other'),
    );
    expect(state.cartItems.single.quantity, 2);
    final updated = state.productById(p.id);
    expect(updated.shelterId, shelterId);
    expect(updated.imagePath, p.imagePath);
    state.completeSupport();
    expect(
      () => state.updateNeed(updated.copyWith(goalAmount: 5)),
      throwsArgumentError,
    );
    state.updateNeed(updated.copyWith(goalAmount: 20));
    state.addToCart(p.id, 2);
    state.updateNeed(state.productById(p.id).copyWith(goalAmount: 10));
    expect(state.cartItems, isEmpty);
    expect(state.fulfilledAmountOf(state.productById(p.id)), 10);
  });

  test(
    'remove cleans cart and favorites and urgent mutation notifies once',
    () {
      final p = add();
      state.addToCart(p.id, 1);
      state.toggleFavorite(p.id);
      var notifications = 0;
      state.addListener(() => notifications++);
      state.setUrgent(p.id, true);
      expect(state.productById(p.id).isUrgent, isTrue);
      expect(notifications, 1);
      state.removeNeed(p.id);
      expect(notifications, 2);
      expect(state.cartItems, isEmpty);
      expect(state.favorites, isNot(contains(p.id)));
      expect(
        state.productsOfShelter(shelterId).any((item) => item.id == p.id),
        isFalse,
      );
    },
  );

  test('supported needs lock unit and unit amount but allow other edits', () {
    final p = add();
    state.addToCart(p.id, 1);
    state.completeSupport();
    for (final updated in [
      p.copyWith(unit: 'pcs'),
      p.copyWith(unitAmount: 1),
    ]) {
      expect(
        () => state.updateNeed(updated),
        throwsA(
          isA<ArgumentError>().having(
            (error) => error.message,
            'message',
            'Unit cannot change after a need has received support.',
          ),
        ),
      );
    }
    state.updateNeed(p.copyWith(name: 'Updated food', goalAmount: 25));
    expect(state.productById(p.id).name, 'Updated food');
    expect(state.fulfilledAmountOf(state.productById(p.id)), 5);
    final baseline = state.products.firstWhere(
      (product) => product.initialFulfilledAmount > 0,
    );
    expect(
      () => state.updateNeed(
        baseline.copyWith(unitAmount: baseline.unitAmount * 2),
      ),
      throwsArgumentError,
    );
  });

  test('unsupported needs can change unit and unit amount', () {
    final p = add();
    state.updateNeed(p.copyWith(unit: 'pcs', unitAmount: 2));
    expect(state.productById(p.id).unit, 'pcs');
    expect(state.productById(p.id).unitAmount, 2);
  });

  test(
    'delete and undo preserve order and support but clear cart and favorites',
    () {
      final p = add();
      add(name: 'Later need');
      final index = state.products.indexOf(p);
      state.addToCart(p.id, 1);
      final transaction = state.completeSupport();
      state.addToCart(p.id, 1);
      state.toggleFavorite(p.id);
      expect(state.productByIdOrNull(p.id), same(p));
      final removed = state.removeNeed(p.id);
      expect(removed, isNotNull);
      expect(state.productByIdOrNull(p.id), isNull);
      expect(state.productByIdOrNull('missing'), isNull);
      expect(state.removeNeed('missing'), isNull);
      expect(state.transactions.single, same(transaction));
      expect(transaction.lines.single.productName, p.name);
      expect(transaction.lines.single.priceMinor, p.priceMinor);
      state.restoreNeed(removed!, index: index);
      expect(state.products[index].id, p.id);
      expect(state.fulfilledAmountOf(state.products[index]), 5);
      expect(state.cartItems, isEmpty);
      expect(state.isFavorite(p.id), isFalse);
      state.restoreNeed(removed, index: index);
      expect(state.products.where((product) => product.id == p.id).length, 1);
    },
  );

  test('posts trim, validate, sort newest first and round trip JSON', () {
    var now = DateTime(2026, 12, 11);
    final timed = AppState(data: loadTestData(), clock: () => now);
    addTearDown(timed.dispose);
    timed.addPost(shelterId, '  First news  ');
    now = now.add(const Duration(minutes: 1));
    timed.addPost(shelterId, 'Second news');
    timed.addPost(shelterId, 'Same time, newer post');
    expect(timed.postsOf(shelterId).map((p) => p.message), [
      'Same time, newer post',
      'Second news',
      'First news',
    ]);
    expect(() => timed.addPost(shelterId, ' '), throwsArgumentError);
    expect(
      () => timed.addPost(shelterId, List.filled(281, 'x').join()),
      throwsArgumentError,
    );
    timed.addPost(shelterId, List.filled(280, 'x').join());
    final post = timed.postsOf(shelterId).first;
    expect(ShelterPost.fromJson(post.toJson()).message, post.message);
    timed.removePost(post.id);
    expect(timed.postsOf(shelterId).length, 3);
  });

  test(
    'received stats count transaction snapshots after support and deletion',
    () {
      final food = add();
      final otherShelter = state.shelters.last.id;
      final other = state
          .productsOfShelter(otherShelter)
          .firstWhere((p) => state.remainingUnitsOf(p) > 0);
      state.addToCart(food.id, 2);
      state.addToCart(other.id, 1);
      state.completeSupport();
      expect(state.receivedMinorForShelter(shelterId), 90000);
      expect(state.receivedFoodKgForShelter(shelterId), 10);
      expect(state.supportCountForShelter(shelterId), 1);
      expect(state.supportLinesForShelter(shelterId).single.quantity, 2);
      state.setUrgent(food.id, true);
      final urgent = state.urgentNeedsOfShelter(shelterId);
      state.addToCart(food.id, 2);
      state.completeSupport();
      expect(state.supportCountForShelter(shelterId), 2);
      expect(state.urgentNeedsOfShelter(shelterId), urgent - 1);
      state.removeNeed(food.id);
      expect(state.receivedFoodKgForShelter(shelterId), 20);
      expect(state.receivedMinorForShelter(shelterId), 180000);
    },
  );
}
