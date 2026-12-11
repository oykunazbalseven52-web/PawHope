import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../routes/app_routes.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/motion.dart';
import '../../widgets/app_image.dart';
import '../../widgets/buttons/circle_icon_button.dart';
import '../../widgets/buttons/favorite_button.dart';
import '../../widgets/buttons/pressable_scale.dart';
import '../../widgets/progress/support_progress_bar.dart';
import '../../widgets/quantity_selector.dart';
import '../../widgets/tags/soft_chip.dart';
import '../../widgets/tags/urgent_tag.dart';
import '../not_found/not_found_screen.dart';
import '../shell/main_shell.dart';

/// Product need detail: progress, quantity selection, add to cart.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId, this.heroTag});

  final String productId;

  /// Hero tag of the image the user tapped (if any).
  final String? heroTag;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;
  bool _justAdded = false;

  void _add(AppState state, Product product) {
    HapticFeedback.lightImpact();
    state.addToCart(product.id, _quantity);
    setState(() {
      _justAdded = true;
      _quantity = 1;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} added to your support cart'),
          // Snack bars with an action persist by default in Material 3.
          persist: false,
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'View cart',
            onPressed: () {
              state.selectTab(AppTab.cart);
              Navigator.popUntil(context, (r) => r.isFirst);
            },
          ),
        ),
      );
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _justAdded = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final product = state.products
        .where((p) => p.id == widget.productId)
        .firstOrNull;
    if (product == null) return const NotFoundScreen();

    final text = Theme.of(context).textTheme;
    final shelter = state.shelterById(product.shelterId);
    final category = state.categories.firstWhere(
      (c) => c.id == product.categoryId,
    );
    final maxUnits = state.maxAddableUnits(product);
    final inCart =
        state.cartItems
            .where((i) => i.productId == product.id)
            .firstOrNull
            ?.quantity ??
        0;
    final remaining = state.remainingAmountOf(product);
    final fullyMet = remaining <= 0;
    // Keep the selection valid when the limit changes (e.g. after adding).
    final quantity = maxUnits == 0 ? 0 : _quantity.clamp(1, maxUnits);
    final contribution = product.unitAmount * quantity;
    final total = product.priceMinor * quantity;
    String amount(double v) => CurrencyFormatter.formatAmount(v, product.unit);
    final imageHeight = MediaQuery.sizeOf(context).height * 0.42;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: SizedBox(
                  height: imageHeight,
                  child: Hero(
                    tag: widget.heroTag ?? 'product-${product.id}',
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(AppRadius.xl),
                      ),
                      child: AppImage(
                        product.imagePath,
                        semanticLabel: product.name,
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.xl,
                  AppSpacing.screen,
                  140,
                ),
                sliver: SliverList.list(
                  children: [
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        SoftChip(label: category.name),
                        if (product.isUrgent && !fullyMet) const UrgentTag(),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(product.name, style: text.headlineMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${CurrencyFormatter.formatMinor(product.priceMinor)} · ${product.unitLabel}',
                      style: text.titleMedium?.copyWith(
                        color: AppColors.primaryDeep,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(product.description, style: text.bodyLarge),
                    const SizedBox(height: AppSpacing.lg),
                    _ShelterRow(
                      name: shelter.name,
                      location: '${shelter.city}, ${shelter.region}',
                      imagePath: shelter.imagePath,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.shelterDetail,
                        arguments: shelter.id,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _NeedCard(
                      goal: amount(product.goalAmount),
                      fulfilled: amount(state.fulfilledAmountOf(product)),
                      remaining: amount(remaining),
                      progress: state.progressOf(product),
                      preview: product.goalAmount == 0
                          ? 0
                          : contribution / product.goalAmount,
                      contributionLabel: quantity > 0
                          ? '+${amount(contribution)} with your support'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (fullyMet)
                      _InfoText(
                        icon: Icons.celebration_rounded,
                        text: 'This need is fully met. Thank you!',
                      )
                    else if (maxUnits == 0)
                      _InfoText(
                        icon: Icons.shopping_bag_outlined,
                        text:
                            'All remaining units ($inCart) are already in your support cart.',
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Quantity', style: text.titleMedium),
                                Text(
                                  '$quantity × ${product.unitLabel} = ${amount(contribution)}',
                                  style: text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          QuantitySelector(
                            value: quantity,
                            max: maxUnits,
                            onChanged: (v) => setState(() => _quantity = v),
                          ),
                        ],
                      ),
                    if (!fullyMet && maxUnits > 0 && quantity == maxUnits) ...[
                      const SizedBox(height: AppSpacing.sm),
                      const _InfoText(
                        icon: Icons.check_circle_outline_rounded,
                        text: 'That covers the remaining need for this item.',
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          // Floating top buttons.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                children: [
                  CircleIconButton(
                    icon: Icons.arrow_back_rounded,
                    semanticLabel: 'Back',
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  FavoriteButton(
                    size: 44,
                    isFavorite: state.isFavorite(product.id),
                    onPressed: () => state.toggleFavorite(product.id),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomBar(
        total: CurrencyFormatter.formatMinor(total),
        enabled: quantity > 0,
        justAdded: _justAdded,
        onAdd: () => _add(state, product),
      ),
    );
  }
}

class _ShelterRow extends StatelessWidget {
  const _ShelterRow({
    required this.name,
    required this.location,
    required this.imagePath,
    required this.onTap,
  });

  final String name;
  final String location;
  final String imagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.lgAll,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: AppRadius.mdAll,
              child: SizedBox(
                width: 52,
                height: 52,
                child: AppImage(imagePath, cacheWidth: 160),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Supports', style: text.bodySmall),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                  Text(location, style: text.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
          ],
        ),
      ),
    );
  }
}

class _NeedCard extends StatelessWidget {
  const _NeedCard({
    required this.goal,
    required this.fulfilled,
    required this.remaining,
    required this.progress,
    required this.preview,
    this.contributionLabel,
  });

  final String goal;
  final String fulfilled;
  final String remaining;
  final double progress;
  final double preview;
  final String? contributionLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget stat(String label, String value, Color color) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.bodySmall),
          const SizedBox(height: 2),
          Text(value, style: text.titleMedium?.copyWith(color: color)),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Shelter need', style: text.titleMedium),
              const Spacer(),
              Text(
                '${(progress * 100).round()}% met',
                style: text.labelMedium?.copyWith(
                  color: AppColors.secondaryDeep,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SupportProgressBar(
            value: progress,
            previewValue: preview,
            height: 12,
          ),
          AnimatedSwitcher(
            duration: Motion.of(context, Motion.fast),
            child: contributionLabel == null
                ? const SizedBox(height: AppSpacing.md)
                : Padding(
                    key: ValueKey(contributionLabel),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      contributionLabel!,
                      style: text.labelMedium?.copyWith(
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ),
          ),
          Row(
            children: [
              stat('Goal', goal, AppColors.darkText),
              stat('Fulfilled', fulfilled, AppColors.secondaryDeep),
              stat('Remaining', remaining, AppColors.primaryDeep),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoText extends StatelessWidget {
  const _InfoText({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.secondaryDeep),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.secondaryDeep),
          ),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.total,
    required this.enabled,
    required this.justAdded,
    required this.onAdd,
  });

  final String total;
  final bool enabled;
  final bool justAdded;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        boxShadow: AppShadows.floating,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.md,
            AppSpacing.screen,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total', style: text.bodySmall),
                  AnimatedSwitcher(
                    duration: Motion.of(context, Motion.fast),
                    child: Text(
                      total,
                      key: ValueKey(total),
                      style: text.headlineSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: PressableScale(
                  onTap: enabled && !justAdded ? onAdd : null,
                  child: AnimatedContainer(
                    duration: Motion.of(context, Motion.medium),
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: justAdded
                          ? AppColors.secondary
                          : enabled
                          ? AppColors.primary
                          : AppColors.accent,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: AnimatedSwitcher(
                      duration: Motion.of(context, Motion.medium),
                      transitionBuilder: (child, a) =>
                          ScaleTransition(scale: a, child: child),
                      child: justAdded
                          ? const Icon(
                              Icons.check_rounded,
                              key: ValueKey('done'),
                              color: Colors.white,
                              size: 28,
                            )
                          : Text(
                              'Add to Support Cart',
                              key: const ValueKey('label'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelLarge?.copyWith(
                                color: enabled
                                    ? AppColors.darkText
                                    : AppColors.mutedText,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
