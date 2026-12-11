import 'package:material_ui/material_ui.dart';

import '../../widgets/empty_state.dart';

/// Shown for unknown routes or invalid route arguments.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Page not found',
          message: 'We could not find what you were looking for.',
          actionLabel: 'Go back',
          onAction: () => Navigator.pop(context),
        ),
      ),
    );
  }
}
