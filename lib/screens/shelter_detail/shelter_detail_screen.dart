import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../routes/app_routes.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/post_date_formatter.dart';
import '../../widgets/app_image.dart';
import '../../widgets/buttons/circle_icon_button.dart';
import '../../widgets/buttons/pressable_scale.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/progress/impact_ring.dart';
import '../../widgets/progress/support_progress_bar.dart';
import '../../widgets/section_header.dart';
import '../../widgets/tags/soft_chip.dart';
import '../../widgets/tags/urgent_tag.dart';

class ShelterDetailScreen extends StatelessWidget {
  const ShelterDetailScreen({super.key, required this.shelterId});
  final String shelterId;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final matches = state.shelters.where((s) => s.id == shelterId);
    if (matches.isEmpty) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: EmptyState(
              icon: Icons.house_outlined,
              title: 'Shelter not found',
              message: 'This shelter is unavailable.',
              actionLabel: 'Go back',
              onAction: () => Navigator.pop(context),
            ),
          ),
        ),
      );
    }
    final shelter = matches.first;
    final products = state.productsOfShelter(shelterId);
    final urgent = products
        .where((p) => p.isUrgent && state.remainingAmountOf(p) > 0)
        .toList();
    final progress = state.shelterProgress(shelterId);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              leading: CircleIconButton(
                icon: Icons.arrow_back_rounded,
                semanticLabel: 'Go back',
                onPressed: () => Navigator.pop(context),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'shelter-$shelterId',
                      child: AppImage(
                        shelter.coverImagePath,
                        semanticLabel: shelter.name,
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.darkText.withValues(alpha: 0.1),
                            AppColors.darkText.withValues(alpha: 0.65),
                          ],
                        ),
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
                    padding: const EdgeInsets.all(AppSpacing.screen),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(shelter.name, style: text.headlineMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: AppColors.mutedText,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Expanded(
                              child: Text(
                                '${shelter.city}, ${shelter.region}',
                                style: text.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const SoftChip(
                          label: 'Fictional demo shelter',
                          icon: Icons.info_outline_rounded,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(shelter.description, style: text.bodyLarge),
                        const SizedBox(height: AppSpacing.xl),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SmallStat(label: 'Dogs', value: shelter.dogCount),
                            _SmallStat(label: 'Cats', value: shelter.catCount),
                            _SmallStat(
                              label: 'Active needs',
                              value: state.activeNeedsOfShelter(shelterId),
                            ),
                            _SmallStat(
                              label: 'Fulfilled needs',
                              value: state.fulfilledNeedsOfShelter(shelterId),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: const BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.lgAll,
                            boxShadow: AppShadows.card,
                          ),
                          child: Row(
                            children: [
                              ImpactRing(
                                value: progress,
                                child: Text(
                                  '${(progress * 100).round()}%',
                                  style: text.titleLarge,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Together, we care',
                                      style: text.titleMedium,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      'Support goal ${CurrencyFormatter.formatMinor(state.shelterGoalMinor(shelterId).round())}',
                                      style: text.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (urgent.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxl),
                          const SectionHeader(
                            title: 'Urgent support needed',
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            height:
                                270 * MediaQuery.textScalerOf(context).scale(1),
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: urgent.length,
                              itemBuilder: (context, i) => SizedBox(
                                width: 220,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    right: AppSpacing.md,
                                  ),
                                  child: _NeedCard(
                                    product: urgent[i],
                                    compact: true,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xxl),
                        if (state.postsOf(shelterId).isNotEmpty) ...[
                          const SectionHeader(
                            title: 'News from the shelter',
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          for (final post in state.postsOf(shelterId))
                            Container(
                              margin: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: const BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: AppRadius.lgAll,
                                boxShadow: AppShadows.card,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipOval(
                                    child: SizedBox.square(
                                      dimension: AppSpacing.xxxl,
                                      child: AppImage(shelter.imagePath),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          PostDateFormatter.format(
                                            post.createdAt,
                                          ),
                                          style: text.bodySmall,
                                        ),
                                        const SizedBox(height: AppSpacing.xxs),
                                        Text(
                                          post.message,
                                          style: text.bodyLarge,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        const SectionHeader(
                          title: 'All needs',
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: products.length,
                          itemBuilder: (context, i) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: _NeedCard(product: products[i]),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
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

class _SmallStat extends StatelessWidget {
  const _SmallStat({required this.label, required this.value});
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.xxs,
        ),
        decoration: const BoxDecoration(
          color: AppColors.secondarySoft,
          borderRadius: AppRadius.smAll,
        ),
        child: Column(
          children: [
            Text('$value', style: Theme.of(context).textTheme.titleLarge),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    ),
  );
}

class _NeedCard extends StatelessWidget {
  const _NeedCard({required this.product, this.compact = false});
  final Product product;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final text = Theme.of(context).textTheme;
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name,
          style: text.titleSmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          compact
              ? '${CurrencyFormatter.formatAmount(state.remainingAmountOf(product), product.unit)} remaining'
              : state.categories
                    .firstWhere((c) => c.id == product.categoryId)
                    .name,
          style: text.bodySmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        SupportProgressBar(value: state.progressOf(product)),
        const SizedBox(height: AppSpacing.xs),
        if (!compact)
          Text(
            '${CurrencyFormatter.formatAmount(state.fulfilledAmountOf(product), product.unit)} of ${CurrencyFormatter.formatAmount(product.goalAmount, product.unit)} fulfilled',
            style: text.bodySmall,
          ),
        Text(
          CurrencyFormatter.formatMinor(product.priceMinor),
          style: text.titleSmall,
        ),
      ],
    );
    final image = ClipRRect(
      borderRadius: AppRadius.smAll,
      child: AppImage(product.imagePath, cacheWidth: compact ? 440 : 192),
    );
    return PressableScale(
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
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 120, child: image),
                  const SizedBox(height: AppSpacing.xs),
                  const UrgentTag(compact: true),
                  const SizedBox(height: AppSpacing.xs),
                  details,
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox.square(dimension: 64, child: image),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: details),
                ],
              ),
      ),
    );
  }
}
