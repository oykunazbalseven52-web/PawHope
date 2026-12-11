import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/cart_item.dart';
import '../../routes/app_routes.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/motion.dart';
import '../../widgets/app_image.dart';
import '../../widgets/buttons/circle_icon_button.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/demo_notice.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/quantity_selector.dart';
import '../shell/main_shell.dart';

class SupportCartScreen extends StatelessWidget {
  const SupportCartScreen({super.key});

  Future<void> _complete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Complete demo support?'),
        content: const Text(
          'This is a demo support. No real payment or donation is made.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;
    final state = AppStateScope.read(context);
    if (state.cartItems.isEmpty) return;
    HapticFeedback.mediumImpact();
    final txn = state.completeSupport();
    Navigator.pushNamed(context, AppRoutes.success, arguments: txn.id);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final groups = state.cartGroupedByShelter;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: AnimatedSwitcher(
            duration: Motion.of(context, Motion.medium),
            // Drop the outgoing tree so a dismissed final row is never retained.
            layoutBuilder: (current, previous) =>
                Stack(fit: StackFit.expand, children: [?current]),
            child: state.cartItems.isEmpty
                ? ListView.builder(
                    key: const ValueKey('empty'),
                    padding: const EdgeInsets.only(bottom: 120),
                    itemCount: 1,
                    itemBuilder: (context, _) => EmptyState(
                      icon: Icons.volunteer_activism,
                      title: 'Your support cart is empty',
                      message: 'A little care can make a big difference.',
                      actionLabel: 'Explore needs',
                      onAction: () =>
                          AppStateScope.read(context).selectTab(AppTab.explore),
                    ),
                  )
                : ListView.builder(
                    key: const ValueKey('filled'),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      AppSpacing.xl,
                      AppSpacing.screen,
                      120,
                    ),
                    itemCount: groups.length + 2,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Support Cart',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium,
                              ),
                              Text(
                                '${state.cartItemCount} items',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        );
                      }
                      if (index <= groups.length) {
                        return _CartGroup(group: groups[index - 1]);
                      }
                      return Column(
                        children: [
                          AnimatedSize(
                            duration: Motion.of(context, Motion.medium),
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: const BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: AppRadius.lgAll,
                                boxShadow: AppShadows.card,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _SummaryLine(
                                    label: 'Total items',
                                    value: '${state.cartItemCount}',
                                  ),
                                  _SummaryLine(
                                    label: 'Food provided',
                                    value: CurrencyFormatter.formatAmount(
                                      state.cartFoodKg,
                                      'kg',
                                    ),
                                  ),
                                  _SummaryLine(
                                    label: 'Shelters supported',
                                    value: '${state.cartShelterCount}',
                                  ),
                                  const Divider(height: AppSpacing.xl),
                                  Text(
                                    'Total support amount',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    CurrencyFormatter.formatMinor(
                                      state.cartTotalMinor,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          const DemoNotice(
                            message: 'No real payment is made. This is a demo support.',
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          PrimaryButton(
                            label: 'Complete Support',
                            onPressed: () => _complete(context),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _CartGroup extends StatelessWidget {
  const _CartGroup({required this.group});
  final ShelterCartGroup group;
  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final subtotal = group.items.fold<int>(
      0,
      (sum, item) =>
          sum +
          (state.productByIdOrNull(item.productId)?.priceMinor ?? 0) *
              item.quantity,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.shelter.name,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            CurrencyFormatter.formatMinor(subtotal),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: group.items.length,
            itemBuilder: (context, i) => _CartRow(item: group.items[i]),
          ),
        ],
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({required this.item});
  final CartItem item;

  void _remove(BuildContext context) {
    final state = AppStateScope.read(context);
    state.removeFromCart(item.productId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Removed from cart'),
        // Snack bars with an action persist by default in Material 3.
        persist: false,
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => state.restoreCartItem(item),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final product = state.productByIdOrNull(item.productId);
    if (product == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Dismissible(
        key: ValueKey(item.productId),
        direction: DismissDirection.endToStart,
        movementDuration: Motion.of(context, Motion.medium),
        resizeDuration: Motion.reduced(context) ? null : Motion.medium,
        onDismissed: (_) => _remove(context),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: const BoxDecoration(
            color: AppColors.urgent,
            borderRadius: AppRadius.lgAll,
          ),
          child: const Icon(
            Icons.delete_outline_rounded,
            color: AppColors.surface,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.lgAll,
            boxShadow: AppShadows.card,
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox.square(
                    dimension: 72,
                    child: ClipRRect(
                      borderRadius: AppRadius.smAll,
                      child: AppImage(product.imagePath, cacheWidth: 216),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: text.titleSmall),
                        Text(product.unitLabel, style: text.bodySmall),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          CurrencyFormatter.formatMinor(
                            product.priceMinor * item.quantity,
                          ),
                          style: text.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  QuantitySelector(
                    compact: true,
                    value: item.quantity,
                    max: state.remainingUnitsOf(product),
                    onChanged: (value) =>
                        AppStateScope.read(context)
                            .updateQuantity(product.id, value),
                  ),
                  CircleIconButton(
                    icon: Icons.delete_outline_rounded,
                    semanticLabel: 'Remove ${product.name}',
                    elevated: false,
                    onPressed: () => _remove(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    ),
  );
}
