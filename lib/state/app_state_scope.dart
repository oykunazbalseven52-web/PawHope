import 'package:flutter/widgets.dart';

import 'app_state.dart';

/// Makes the single [AppState] available to every widget below it.
/// Widgets that call [AppStateScope.of] rebuild when the state notifies.
class AppStateScope extends InheritedNotifier<AppState> {
  /// [state] is null only while the data is still loading (splash).
  const AppStateScope({
    super.key,
    required AppState? state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStateScope>()!.notifier!;

  /// Reads the state without subscribing to changes (for callbacks).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppStateScope>()!.notifier!;
}
