import 'package:material_ui/material_ui.dart';

import '../services/data_service.dart';
import 'app_state.dart';
import 'app_state_scope.dart';

/// Loads the JSON data once, then provides a single [AppState] to the
/// whole app through [AppStateScope].
///
/// While loading, [AppStateLoader.of] reports the status so the splash
/// screen can wait for it.
class AppStateHolder extends StatefulWidget {
  const AppStateHolder({super.key, required this.child, this.dataService});

  final Widget child;
  final DataService? dataService;

  @override
  State<AppStateHolder> createState() => _AppStateHolderState();
}

class _AppStateHolderState extends State<AppStateHolder> {
  late Future<AppState> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<AppState> _load() async {
    final data = await (widget.dataService ?? DataService()).load();
    return AppState(data: data);
  }

  void _retry() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppState>(
      future: _future,
      builder: (context, snapshot) {
        return AppStateLoader(
          state: snapshot.data,
          error: snapshot.error,
          retry: _retry,
          // Same widget structure before and after loading, so the
          // navigator (and the splash screen) is not rebuilt from scratch.
          child: AppStateScope(state: snapshot.data, child: widget.child),
        );
      },
    );
  }
}

/// Exposes the loading status of [AppState] to the splash screen.
class AppStateLoader extends InheritedWidget {
  const AppStateLoader({
    super.key,
    required this.state,
    required this.error,
    required this.retry,
    required super.child,
  });

  final AppState? state;
  final Object? error;
  final VoidCallback retry;

  static AppStateLoader of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStateLoader>()!;

  @override
  bool updateShouldNotify(AppStateLoader old) =>
      old.state != state || old.error != error;
}
