import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawhope/routes/app_routes.dart';
import 'package:pawhope/screens/owner/need_editor_screen.dart';
import 'package:pawhope/state/app_state.dart';
import 'package:pawhope/state/app_state_scope.dart';
import 'package:pawhope/theme/app_theme.dart';

import '../test_data.dart';

void main() {
  testWidgets('Owner adds a new need through the editor form', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    final state = AppState(data: loadTestData())..signInAsOwner('shl_lefke');
    final before = state.productsOfShelter('shl_lefke').length;

    await tester.pumpWidget(
      AppStateScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const NeedEditorScreen(),
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> fill(String label, String value) async {
      final field = find.widgetWithText(TextFormField, label);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pump();
    }

    await fill('Name', 'Puppy Milk');
    await fill('Description', 'Formula for orphan puppies.');
    await fill('Unit amount', '1');
    await fill('Price (₺)', '250');
    await fill('Goal amount', '20');

    final save = find.text('Save need');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    final needs = state.productsOfShelter('shl_lefke');
    expect(needs.length, before + 1);
    final added = needs.firstWhere((p) => p.name == 'Puppy Milk');
    expect(added.priceMinor, 25000);
    expect(added.goalAmount, 20);
    expect(state.remainingAmountOf(added), 20);
  });
}
