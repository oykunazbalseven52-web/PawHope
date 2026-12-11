import '../../widgets/demo_notice.dart';

import 'package:material_ui/material_ui.dart';

import '../../routes/app_routes.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/app_image.dart';
import '../../widgets/buttons/circle_icon_button.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/stat_tile.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/progress/impact_ring.dart';
import '../../widgets/progress/support_progress_bar.dart';

/// Session dashboard for a shelter's needs, news and received support.
class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});
  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  final _message = TextEditingController();
  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    final state = AppStateScope.read(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your shelter changes remain available during this demo session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    state.signOutOwner();
    Navigator.pop(context);
  }

  Widget _card(Widget child) => Container(
    margin: const EdgeInsets.only(bottom: AppSpacing.md),
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: const BoxDecoration(
      color: AppColors.surface,
      borderRadius: AppRadius.lgAll,
      boxShadow: AppShadows.card,
    ),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final id = state.ownerShelterId;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: Center(
            child: EmptyState(
              icon: Icons.house_outlined,
              title: 'Your shelter dashboard',
              message: 'Choose your shelter to manage its needs and updates.',
              actionLabel: 'Shelter owner access',
              onAction: () =>
                  Navigator.pushReplacementNamed(context, AppRoutes.ownerLogin),
            ),
          ),
        ),
      );
    }
    final shelter = state.shelterById(id);
    final needs = state.productsOfShelter(id);
    final posts = state.postsOf(id);
    final lines = state.supportLinesForShelter(id);
    final text = Theme.of(context).textTheme;
    Widget heading(String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Text(value, style: text.headlineSmall),
    );
    Widget stat(
      String label,
      double value,
      IconData icon, {
      String Function(double)? format,
    }) => StatTile(
      icon: icon,
      label: label,
      value: value,
      format: format ?? (v) => v.round().toString(),
    );
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.needEditor),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add need'),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              leading: CircleIconButton(
                icon: Icons.arrow_back_rounded,
                semanticLabel: 'Back',
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                CircleIconButton(
                  icon: Icons.logout_rounded,
                  semanticLabel: 'Sign out',
                  onPressed: _signOut,
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppImage(shelter.coverImagePath),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.darkText.withValues(alpha: 0.1),
                            AppColors.darkText.withValues(alpha: 0.8),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.screen,
                      right: AppSpacing.screen,
                      bottom: AppSpacing.xl,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Shelter dashboard',
                            style: text.labelLarge?.copyWith(
                              color: AppColors.surface,
                            ),
                          ),
                          Text(
                            shelter.name,
                            style: text.headlineMedium?.copyWith(
                              color: AppColors.surface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      AppSpacing.xl,
                      AppSpacing.screen,
                      AppSpacing.xxxl * 2,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back, ${shelter.name} team',
                          style: text.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const DemoNotice(
                          message: 'Support figures come from demo transactions in this session only.',
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        _card(
                          Row(
                            children: [
                              ImpactRing(
                                value: state.shelterProgress(id),
                                child: Text(
                                  '${(state.shelterProgress(id) * 100).round()}%',
                                  style: text.titleLarge,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  '${state.fulfilledNeedsOfShelter(id)} of ${needs.length} needs met',
                                  style: text.titleMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: AppSpacing.md,
                          crossAxisSpacing: AppSpacing.md,
                          childAspectRatio:
                              1.2 / MediaQuery.textScalerOf(context).scale(1),
                          children: [
                            stat(
                              'Active needs',
                              state.activeNeedsOfShelter(id).toDouble(),
                              Icons.inventory_2_outlined,
                            ),
                            stat(
                              'Urgent needs',
                              state.urgentNeedsOfShelter(id).toDouble(),
                              Icons.priority_high_rounded,
                            ),
                            stat(
                              'Demo supports',
                              state.supportCountForShelter(id).toDouble(),
                              Icons.favorite_outline_rounded,
                            ),
                            stat(
                              'Demo amount',
                              state.receivedMinorForShelter(id).toDouble(),
                              Icons.payments_outlined,
                              format: (v) =>
                                  CurrencyFormatter.formatMinor(v.round()),
                            ),
                            stat(
                              'Demo food',
                              state.receivedFoodKgForShelter(id),
                              Icons.restaurant_rounded,
                              format: (v) =>
                                  CurrencyFormatter.formatAmount(v, 'kg'),
                            ),
                            stat(
                              'Fulfilled needs',
                              state.fulfilledNeedsOfShelter(id).toDouble(),
                              Icons.check_circle_outline_rounded,
                            ),
                          ],
                        ),
                        heading('Your needs'),
                        if (needs.isEmpty)
                          Text(
                            'Add your first need to welcome support.',
                            style: text.bodyLarge,
                          ),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: needs.length,
                          itemBuilder: (context, index) {
                            final p = needs[index];
                            return _card(
                              Column(
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius: AppRadius.mdAll,
                                        child: SizedBox.square(
                                          dimension: 64,
                                          child: AppImage(p.imagePath),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              p.name,
                                              style: text.titleMedium,
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.xs,
                                            ),
                                            SupportProgressBar(
                                              value: state.progressOf(p),
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.xs,
                                            ),
                                            Text(
                                              '${CurrencyFormatter.formatAmount(state.fulfilledAmountOf(p), p.unit)} of ${CurrencyFormatter.formatAmount(p.goalAmount, p.unit)} fulfilled',
                                              style: text.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        'Mark urgent',
                                        style: text.bodyMedium,
                                      ),
                                      Switch(
                                        value: p.isUrgent,
                                        onChanged: (v) =>
                                            state.setUrgent(p.id, v),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        tooltip: 'Edit need',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () => Navigator.pushNamed(
                                          context,
                                          AppRoutes.needEditor,
                                          arguments: p.id,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        heading('Post an update'),
                        _card(
                          Column(
                            children: [
                              TextField(
                                controller: _message,
                                maxLength: 280,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  hintText:
                                      'Share a little news from your shelter',
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              PrimaryButton(
                                label: 'Post update',
                                onPressed: _message.text.trim().isEmpty
                                    ? null
                                    : () {
                                        try {
                                          state.addPost(id, _message.text);
                                          _message.clear();
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              persist: false,
                                              content: Text('Update posted'),
                                            ),
                                          );
                                        } on ArgumentError catch (error) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              persist: false,
                                              content: Text('${error.message}'),
                                            ),
                                          );
                                        }
                                      },
                              ),
                            ],
                          ),
                        ),
                        heading('Recent updates'),
                        if (posts.isEmpty)
                          Text(
                            'Your next update can brighten someone’s day.',
                            style: text.bodyMedium,
                          ),
                        for (final post in posts)
                          _card(
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    post.message,
                                    style: text.bodyLarge,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete update',
                                  onPressed: () => state.removePost(post.id),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        heading('Recent supports'),
                        if (lines.isEmpty)
                          Text(
                            'Every helping paw will appear here. Your first support is still to come.',
                            style: text.bodyMedium,
                          ),
                        for (final line in lines)
                          _card(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${line.productName} × ${line.quantity}',
                                  style: text.titleMedium,
                                ),
                                Text(
                                  CurrencyFormatter.formatMinor(
                                    line.totalMinor,
                                  ),
                                  style: text.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
