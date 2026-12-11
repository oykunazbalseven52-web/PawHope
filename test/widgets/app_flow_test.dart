import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawhope/routes/app_routes.dart';
import 'package:pawhope/screens/product_detail/product_detail_screen.dart';
import 'package:pawhope/screens/shell/main_shell.dart';
import 'package:pawhope/state/app_state.dart';
import 'package:pawhope/state/app_state_scope.dart';
import 'package:pawhope/theme/app_theme.dart';
import 'package:pawhope/widgets/cards/product_card.dart';
import 'package:pawhope/widgets/quantity_selector.dart';

import '../test_data.dart';

/// Pumps the main shell with real demo data and a tall phone viewport.
Future<AppState> pumpShell(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);

  final state = AppState(
    data: loadTestData(),
    clock: () => DateTime(2026, 12, 11),
  );
  await tester.pumpWidget(
    AppStateScope(
      state: state,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const MainShell(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return state;
}

void main() {
  testWidgets('Explore search narrows the product grid', (tester) async {
    final state = await pumpShell(tester);
    state.selectTab(AppTab.explore);
    await tester.pumpAndSettle();

    final before = tester.widgetList(find.byType(ProductCard)).length;
    expect(before, greaterThan(0));

    await tester.enterText(find.byType(TextField), 'litter');
    await tester.pumpAndSettle();

    expect(find.byType(ProductCard), findsOneWidget);
    expect(find.text('Cat Litter'), findsOneWidget);
  });

  testWidgets('Product detail adds to cart and updates the badge', (
    tester,
  ) async {
    final state = await pumpShell(tester);
    state.selectTab(AppTab.explore);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Adult Dog Food');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ProductCard).first);
    await tester.pumpAndSettle();

    // Detail screen shows the 100 kg goal example (scroll it into view).
    final detailScroll = find.descendant(
      of: find.byType(ProductDetailScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('100 kg'),
      200,
      scrollable: detailScroll.first,
    );
    expect(find.text('100 kg'), findsOneWidget);
    expect(find.text('35 kg'), findsOneWidget);

    // Select 2 bags = 10 kg.
    await tester.scrollUntilVisible(
      find.bySemanticsLabel('Increase quantity'),
      200,
      scrollable: detailScroll.first,
    );
    await tester.tap(find.bySemanticsLabel('Increase quantity'));
    await tester.pumpAndSettle();
    expect(find.byType(QuantitySelector), findsOneWidget);
    expect(find.text('2 × 5 kg bag = 10 kg'), findsOneWidget);

    await tester.tap(find.text('Add to Support Cart'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(state.cartItemCount, 2);
    expect(state.cartFoodKg, 10);

    // Back to the shell: the badge shows the count.
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsWidgets);
  });

  testWidgets('Empty cart shows the empty state', (tester) async {
    final state = await pumpShell(tester);
    state.selectTab(AppTab.cart);
    await tester.pumpAndSettle();
    expect(find.text('Your support cart is empty'), findsOneWidget);
  });

  testWidgets('Profile shows no personal stats before any support', (
    tester,
  ) async {
    final state = await pumpShell(tester);
    state.selectTab(AppTab.profile);
    await tester.pumpAndSettle();
    expect(
      find.text('Your impact starts with your first support'),
      findsOneWidget,
    );
    expect(find.text('Total support amount'), findsNothing);
  });

  testWidgets('Complete support flow updates impact', (tester) async {
    final state = await pumpShell(tester);
    state.addToCart('prd_001', 2);
    state.selectTab(AppTab.cart);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Complete Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('You made a difference!'), findsOneWidget);
    expect(state.cartItemCount, 0);
    expect(state.impact.foodProvidedKg, 10);

    await tester.ensureVisible(find.text('View My Impact'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View My Impact'));
    await tester.pumpAndSettle();
    expect(state.selectedTab, AppTab.profile);
    expect(
      find.text('Your impact starts with your first support'),
      findsNothing,
    );
  });
}
