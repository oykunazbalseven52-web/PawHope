import 'package:material_ui/material_ui.dart';

import '../../models/support_transaction.dart';
import '../../routes/app_routes.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/motion.dart';
import '../../widgets/app_image.dart';
import '../../widgets/buttons/favorite_button.dart';
import '../../widgets/buttons/pressable_scale.dart';
import '../../widgets/cards/impact_story_card.dart';
import '../../widgets/cards/stat_tile.dart';
import '../../widgets/charts/monthly_support_chart.dart';
import '../../widgets/demo_notice.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/paw_logo.dart';
import '../../widgets/section_header.dart';
import '../../widgets/tags/soft_chip.dart';
import '../shell/main_shell.dart';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final impact = state.impact;
    final text = Theme.of(context).textTheme;
    final favorites = state.products
        .where((p) => state.isFavorite(p.id))
        .toList();
    final supportedIds = state.transactions
        .expand((t) => t.shelterIds)
        .toSet()
        .toList();
    final history = state.transactions.reversed.toList();
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final sections = <Widget>[
      Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
            child: const PawLogo(size: 48, showWordmark: false),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('PawHope Supporter', style: text.headlineSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text('Thank you for caring.', style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
      _OwnerEntry(signedIn: state.isOwnerSignedIn),
      if (!impact.hasSupport)
        EmptyState(
          icon: Icons.favorite,
          title: 'Your impact starts with your first support',
          message: 'Choose a need and help a shelter take its next step.',
          actionLabel: 'Explore needs',
          onAction: () => AppStateScope.read(context).selectTab(AppTab.explore),
        )
      else ...[
        ImpactStoryCard(
          foodKg: impact.foodProvidedKg,
          items: impact.totalItems,
          shelters: impact.sheltersSupported,
        ),
        const SectionHeader(title: 'My Impact', padding: EdgeInsets.zero),
        LayoutBuilder(
          builder: (context, constraints) => GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            childAspectRatio: constraints.maxWidth < 340 || scale > 1.1
                ? 0.85
                : 1.2,
            children: [
              StatTile(
                icon: Icons.volunteer_activism_outlined,
                label: 'Total support amount',
                value: impact.totalAmountMinor.toDouble(),
                format: (v) => CurrencyFormatter.formatMinor(v.round()),
              ),
              StatTile(
                icon: Icons.restaurant_rounded,
                label: 'Food provided',
                value: impact.foodProvidedKg,
                format: (v) =>
                    CurrencyFormatter.formatAmount((v * 10).round() / 10, 'kg'),
              ),
              StatTile(
                icon: Icons.house_outlined,
                label: 'Shelters supported',
                value: impact.sheltersSupported.toDouble(),
                format: (v) => '${v.round()}',
              ),
              StatTile(
                icon: Icons.inventory_2_outlined,
                label: 'Items donated',
                value: impact.totalItems.toDouble(),
                format: (v) => '${v.round()}',
              ),
              StatTile(
                icon: Icons.favorite_border_rounded,
                label: 'Completed supports',
                value: impact.completedTransactions.toDouble(),
                format: (v) => '${v.round()}',
              ),
              StatTile(
                icon: Icons.pets_rounded,
                label: 'Bowls filled',
                value: (impact.foodProvidedKg / ImpactStoryCard.kgPerDogMeal)
                    .floorToDouble(),
                format: (v) => '${v.round()}',
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.lgAll,
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Monthly support', style: text.titleLarge),
              const SizedBox(height: AppSpacing.lg),
              MonthlySupportChart(
                bars: impact.monthlyTotalsMinor.entries
                    .map(
                      (entry) => ChartBar(
                        label: _months[entry.key.month - 1],
                        value: entry.value / 100,
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        const SectionHeader(title: 'Achievements', padding: EdgeInsets.zero),
        SizedBox(
          height: 170.0 * scale.clamp(1.0, 1.5),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: impact.achievements.length,
            itemBuilder: (context, i) {
              final badge = impact.achievements[i];
              return Container(
                width: 180,
                margin: const EdgeInsets.only(right: AppSpacing.sm),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: badge.isUnlocked
                      ? AppColors.primarySoft
                      : AppColors.accent.withValues(alpha: 0.4),
                  borderRadius: AppRadius.lgAll,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      badge.isUnlocked
                          ? Icons.workspace_premium_rounded
                          : Icons.lock_outline_rounded,
                      color: badge.isUnlocked
                          ? AppColors.primaryDeep
                          : AppColors.mutedText,
                      size: 32,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(badge.title, style: text.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(badge.description, style: text.bodySmall),
                  ],
                ),
              );
            },
          ),
        ),
        const SectionHeader(
          title: 'Supported shelters',
          padding: EdgeInsets.zero,
        ),
        SizedBox(
          height: 60 * scale,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: supportedIds.length,
            itemBuilder: (context, i) {
              final shelter = state.shelterById(supportedIds[i]);
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: Center(
                  child: PressableScale(
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.shelterDetail,
                      arguments: shelter.id,
                    ),
                    child: SoftChip(
                      label: shelter.name,
                      icon: Icons.pets_rounded,
                      background: AppColors.secondarySoft,
                      foreground: AppColors.secondaryDeep,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SectionHeader(title: 'Support history', padding: EdgeInsets.zero),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: history.length,
          itemBuilder: (context, i) => _HistoryCard(
            key: ValueKey(history[i].id),
            transaction: history[i],
          ),
        ),
      ],
      const SectionHeader(title: 'Favorites', padding: EdgeInsets.zero),
      if (favorites.isEmpty)
        Text(
          'Save a need with the heart button to find it here.',
          style: text.bodyMedium,
        )
      else
        SizedBox(
          height: 280.0 * scale.clamp(1.0, 1.4),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: favorites.length,
            itemBuilder: (context, i) {
              final product = favorites[i];
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: SizedBox(
                  width: 190,
                  child: PressableScale(
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.productDetail,
                      arguments: product.id,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.lgAll,
                        boxShadow: AppShadows.card,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: ClipRRect(
                                    borderRadius: AppRadius.mdAll,
                                    child: AppImage(
                                      product.imagePath,
                                      cacheWidth: 380,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: FavoriteButton(
                                    isFavorite: state.isFavorite(product.id),
                                    onPressed: () =>
                                        AppStateScope.read(context)
                                            .toggleFavorite(product.id),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            product.name,
                            style: text.titleSmall,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            CurrencyFormatter.formatMinor(product.priceMinor),
                            style: text.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      const DemoNotice(),
    ];
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.xl,
              AppSpacing.screen,
              120,
            ),
            itemCount: sections.length,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              child: sections[i],
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatefulWidget {
  const _HistoryCard({super.key, required this.transaction});
  final SupportTransaction transaction;
  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  bool _expanded = false;
  @override
  Widget build(BuildContext context) {
    final transaction = widget.transaction;
    final date = transaction.createdAt;
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: AppRadius.lgAll,
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${date.day.toString().padLeft(2, '0')} ${_months[date.month - 1]} ${date.year}',
                          style: text.titleSmall,
                        ),
                        Text(
                          '${transaction.shelterIds.length} ${transaction.shelterIds.length == 1 ? 'shelter' : 'shelters'} · ${transaction.totalItems} ${transaction.totalItems == 1 ? 'item' : 'items'}',
                          style: text.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          CurrencyFormatter.formatMinor(transaction.totalMinor),
                          style: text.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: Motion.of(context, Motion.medium),
            alignment: Alignment.topCenter,
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: transaction.lines.length,
                      itemBuilder: (context, i) {
                        final line = transaction.lines[i];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xxs,
                          ),
                          child: Text(
                            '${line.productName} × ${line.quantity} · ${CurrencyFormatter.formatMinor(line.totalMinor)}',
                            style: text.bodyMedium,
                          ),
                        );
                      },
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// Entry point to the demo shelter owner mode.
class _OwnerEntry extends StatelessWidget {
  const _OwnerEntry({required this.signedIn});

  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PressableScale(
      onTap: () => Navigator.pushNamed(
        context,
        signedIn ? AppRoutes.ownerDashboard : AppRoutes.ownerLogin,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.darkText,
          borderRadius: AppRadius.lgAll,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.house_siding_rounded,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    signedIn
                        ? 'Open shelter dashboard'
                        : 'Shelter owner? Sign in',
                    style: text.titleSmall?.copyWith(color: Colors.white),
                  ),
                  Text(
                    signedIn
                        ? 'Manage needs and post updates'
                        : 'List your needs and thank supporters',
                    style: text.bodySmall?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
