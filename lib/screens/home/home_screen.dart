import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../routes/app_routes.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/category_style.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/app_image.dart';
import '../../widgets/buttons/pressable_scale.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/category_tile.dart';
import '../../widgets/cards/shelter_card.dart';
import '../../widgets/paw_logo.dart';
import '../../widgets/progress/impact_ring.dart';
import '../../widgets/progress/support_progress_bar.dart';
import '../../widgets/section_header.dart';
import '../../widgets/staggered_reveal.dart';
import '../../widgets/tags/soft_chip.dart';
import '../../widgets/tags/urgent_tag.dart';
import '../shell/main_shell.dart';

/// Landing tab: hero, urgent needs, shelters, categories, community impact.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final urgent =
        state.products
            .where((p) => p.isUrgent && state.remainingAmountOf(p) > 0)
            .toList()
          // Most underfunded first.
          ..sort((a, b) => state.progressOf(a).compareTo(state.progressOf(b)));

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: _Header()),
          SliverToBoxAdapter(
            child: _HeroBanner(
              onExplore: () => state.selectTab(AppTab.explore),
            ),
          ),
          if (urgent.isNotEmpty) ...[
            _gap(AppSpacing.xxl),
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Urgent Needs',
                subtitle: 'Shelters need these items most',
                actionLabel: 'See all',
                onAction: () => state.selectTab(AppTab.explore),
              ),
            ),
            _gap(AppSpacing.md),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 232,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  itemCount: urgent.length,
                  itemBuilder: (context, i) => StaggeredReveal(
                    index: i,
                    child: _UrgentNeedCard(product: urgent[i], state: state),
                  ),
                ),
              ),
            ),
          ],
          _gap(AppSpacing.xxl),
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Featured Shelters',
              subtitle: 'Fictional demo shelters across Cyprus',
              actionLabel: 'See all',
              onAction: () => state.selectTab(AppTab.shelters),
            ),
          ),
          _gap(AppSpacing.md),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 330,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  0,
                  AppSpacing.screen,
                  16,
                ),
                itemCount: state.shelters.length,
                itemBuilder: (context, i) {
                  final shelter = state.shelters[i];
                  final hasUrgent = state
                      .productsOfShelter(shelter.id)
                      .any((p) => p.isUrgent && state.remainingAmountOf(p) > 0);
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.md),
                    child: SizedBox(
                      width: 280,
                      child: ShelterCard(
                        compact: true,
                        heroTag: 'home-shelter-${shelter.id}',
                        imagePath: shelter.imagePath,
                        name: shelter.name,
                        location: '${shelter.city}, ${shelter.region}',
                        animalCount: shelter.animalCount,
                        activeNeeds: state.activeNeedsOfShelter(shelter.id),
                        progress: state.shelterProgress(shelter.id),
                        goalLabel: CurrencyFormatter.formatMinor(
                          state.shelterGoalMinor(shelter.id).round(),
                        ),
                        hasUrgent: hasUrgent,
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.shelterDetail,
                          arguments: shelter.id,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          _gap(AppSpacing.xl),
          const SliverToBoxAdapter(
            child: SectionHeader(title: 'Explore Categories'),
          ),
          _gap(AppSpacing.md),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 112,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screen - 6,
                ),
                itemCount: state.categories.length,
                itemBuilder: (context, i) {
                  final category = state.categories[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: CategoryTile(
                      icon: CategoryStyle.icon(category.iconName),
                      label: category.name,
                      tint: CategoryStyle.tint(category.colorHex),
                      onTap: () => state.openExploreWithCategory(category.id),
                    ),
                  );
                },
              ),
            ),
          ),
          _gap(AppSpacing.xl),
          SliverToBoxAdapter(child: _CommunityImpact(state: state)),
          _gap(120),
        ],
      ),
    );
  }

  static Widget _gap(double h) =>
      SliverToBoxAdapter(child: SizedBox(height: h));
}

class _Header extends StatelessWidget {
  const _Header();

  /// Greeting that follows the time of day.
  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.md,
        AppSpacing.screen,
        AppSpacing.lg,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const PawLogo(size: 30),
                    const Spacer(),
                    SoftChip(
                      label: 'Demo app',
                      icon: Icons.info_outline_rounded,
                      background: AppColors.secondarySoft,
                      foreground: AppColors.secondaryDeep,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(_greeting(), style: text.headlineMedium),
                const SizedBox(height: 2),
                Text('Who will you help today?', style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final compact = MediaQuery.sizeOf(context).width < 360;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      child: ClipRRect(
        borderRadius: AppRadius.xlAll,
        child: SizedBox(
          height: compact ? 300 : 360,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const AppImage(
                'assets/images/home/hero.jpg',
                semanticLabel: 'Happy shelter dog',
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00292D2A), Color(0xCC292D2A)],
                    stops: [0.35, 1],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Every paw deserves\na chance.',
                      style: text.displaySmall?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Fill a shelter\'s needs, one bowl at a time.',
                      style: text.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      label: 'Explore Needs',
                      icon: Icons.arrow_forward_rounded,
                      expand: false,
                      onPressed: onExplore,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UrgentNeedCard extends StatelessWidget {
  const _UrgentNeedCard({required this.product, required this.state});

  final Product product;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final shelter = state.shelterById(product.shelterId);
    final remaining = CurrencyFormatter.formatAmount(
      state.remainingAmountOf(product),
      product.unit,
    );
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.md, bottom: 12),
      child: PressableScale(
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.productDetail,
          arguments: ProductDetailArgs(
            productId: product.id,
            heroTag: 'home-product-${product.id}',
          ),
        ),
        child: Container(
          width: 250,
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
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
                      child: Hero(
                        tag: 'home-product-${product.id}',
                        child: ClipRRect(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(18),
                          ),
                          child: AppImage(product.imagePath, cacheWidth: 600),
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 8,
                      top: 8,
                      child: UrgentTag(compact: true),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium,
              ),
              Text(
                '${shelter.name} · $remaining left',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              SupportProgressBar(value: state.progressOf(product), height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

/// Aggregate demo progress of all shelters (not personal statistics).
class _CommunityImpact extends StatelessWidget {
  const _CommunityImpact({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final food = state.products.where(
      (p) => p.categoryId == 'food' && p.unit == 'kg',
    );
    final foodGoal = food.fold<double>(0, (s, p) => s + p.goalAmount);
    final foodDone = food.fold<double>(
      0,
      (s, p) => s + state.fulfilledAmountOf(p),
    );
    final foodShare = foodGoal == 0 ? 0.0 : foodDone / foodGoal;
    final animals = state.shelters.fold<int>(0, (s, sh) => s + sh.animalCount);
    final met = state.products
        .where((p) => state.remainingAmountOf(p) == 0)
        .length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: AppRadius.xlAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Community Impact',
              style: text.headlineSmall?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 2),
            Text(
              'Together across all demo shelters',
              style: text.bodySmall?.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                ImpactRing(
                  value: foodShare,
                  size: 104,
                  color: AppColors.primary,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(foodShare * 100).round()}%',
                        style: text.titleLarge?.copyWith(color: Colors.white),
                      ),
                      Text(
                        'food',
                        style: text.bodySmall?.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ImpactLine(
                        value: '${state.shelters.length}',
                        label: 'shelters',
                      ),
                      _ImpactLine(
                        value: '$animals',
                        label: 'animals cared for',
                      ),
                      _ImpactLine(
                        value: '$met / ${state.products.length}',
                        label: 'needs fully met',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ImpactLine extends StatelessWidget {
  const _ImpactLine({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$value ',
              style: text.titleMedium?.copyWith(color: Colors.white),
            ),
            TextSpan(
              text: label,
              style: text.bodySmall?.copyWith(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
