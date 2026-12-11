import 'package:material_ui/material_ui.dart';

import '../../models/shelter.dart';
import '../../routes/app_routes.dart';
import '../../services/product_filter.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/motion.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/product_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/staggered_reveal.dart';

/// Product catalog with search, filters and sorting.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  ProductFilter _filter = const ProductFilter();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A category tile on Home can ask Explore to open pre-filtered.
    final pending = AppStateScope.of(context).consumePendingExploreCategoryId();
    if (pending != null) {
      _filter = _copy(categoryId: pending, clearCategory: false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Small copy helper; ProductFilter fields are final.
  ProductFilter _copy({
    String? query,
    String? categoryId,
    bool clearCategory = false,
    bool? urgentOnly,
    String? shelterId,
    bool clearShelter = false,
    ProductSort? sort,
  }) {
    return ProductFilter(
      query: query ?? _filter.query,
      categoryId: clearCategory ? null : (categoryId ?? _filter.categoryId),
      urgentOnly: urgentOnly ?? _filter.urgentOnly,
      shelterId: clearShelter ? null : (shelterId ?? _filter.shelterId),
      sort: sort ?? _filter.sort,
    );
  }

  int get _activeSheetFilters =>
      (_filter.urgentOnly ? 1 : 0) +
      (_filter.shelterId != null ? 1 : 0) +
      (_filter.sort != ProductSort.defaultOrder ? 1 : 0);

  void _clearAll() {
    _searchController.clear();
    setState(() => _filter = const ProductFilter());
  }

  Future<void> _openFilters(AppState state) async {
    final result = await showModalBottomSheet<ProductFilter>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FilterSheet(initial: _filter, shelters: state.shelters),
    );
    if (result != null) setState(() => _filter = result);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final text = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 600 ? 3 : 2;
    final shelterMap = {for (final s in state.shelters) s.id: s};
    final results = _filter.apply(
      state.products,
      shelterMap,
      state.remainingAmountOf,
    );

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.md,
                AppSpacing.screen,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Explore Needs', style: text.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Find what shelters need right now',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onChanged: (v) =>
                              setState(() => _filter = _copy(query: v)),
                          decoration: InputDecoration(
                            hintText: 'Search food, beds, shelters…',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _filter.query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(
                                        () => _filter = _copy(query: ''),
                                      );
                                    },
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _FilterButton(
                        count: _activeSheetFilters,
                        onTap: () => _openFilters(state),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 64,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screen,
                  vertical: AppSpacing.sm,
                ),
                itemCount: state.categories.length + 1,
                itemBuilder: (context, i) {
                  final isAll = i == 0;
                  final id = isAll ? null : state.categories[i - 1].id;
                  final label = isAll ? 'All' : state.categories[i - 1].name;
                  final selected = _filter.categoryId == id;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: _CategoryChip(
                      label: label,
                      selected: selected,
                      onTap: () => setState(
                        () => _filter = isAll
                            ? _copy(clearCategory: true)
                            : _copy(categoryId: id),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                0,
                AppSpacing.screen,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Text(
                    '${results.length} ${results.length == 1 ? 'item' : 'items'}',
                    style: text.labelMedium,
                  ),
                  const Spacer(),
                  if (_filter.query.isNotEmpty ||
                      _filter.categoryId != null ||
                      _activeSheetFilters > 0)
                    TextButton(
                      onPressed: _clearAll,
                      child: const Text('Clear filters'),
                    ),
                ],
              ),
            ),
          ),
          if (results.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No needs found',
                message: 'Try another search or clear your filters.',
                actionLabel: 'Clear filters',
                onAction: _clearAll,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.xs,
                AppSpacing.screen,
                120,
              ),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 0.62,
                ),
                itemCount: results.length,
                itemBuilder: (context, i) {
                  final p = results[i];
                  final tag = 'explore-product-${p.id}';
                  return StaggeredReveal(
                    key: ValueKey(p.id),
                    index: i,
                    child: ProductCard(
                      heroTag: tag,
                      imagePath: p.imagePath,
                      name: p.name,
                      shelterName: shelterMap[p.shelterId]?.name ?? '',
                      priceLabel: CurrencyFormatter.formatMinor(p.priceMinor),
                      progress: state.progressOf(p),
                      isUrgent: p.isUrgent && state.remainingAmountOf(p) > 0,
                      isFavorite: state.isFavorite(p.id),
                      onFavorite: () => state.toggleFavorite(p.id),
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.productDetail,
                        arguments: ProductDetailArgs(
                          productId: p.id,
                          heroTag: tag,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.of(context, Motion.medium),
          curve: Motion.enter,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.darkText : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: selected ? Colors.white : AppColors.darkText),
          ),
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: count > 0 ? 'Filters, $count active' : 'Filters',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: count > 0 ? AppColors.primary : AppColors.darkText,
            borderRadius: AppRadius.mdAll,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.tune_rounded,
                color: count > 0 ? AppColors.darkText : Colors.white,
              ),
              if (count > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: AppColors.darkText,
                    child: Text(
                      '$count',
                      style: const TextStyle(fontSize: 10, color: Colors.white),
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

/// Bottom sheet with urgency, shelter and sort options.
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial, required this.shelters});

  final ProductFilter initial;
  final List<Shelter> shelters;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late bool _urgentOnly = widget.initial.urgentOnly;
  late String? _shelterId = widget.initial.shelterId;
  late ProductSort _sort = widget.initial.sort;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget option(String label, bool selected, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(
        right: AppSpacing.xs,
        bottom: AppSpacing.xs,
      ),
      child: _CategoryChip(label: label, selected: selected, onTap: onTap),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Filters', style: text.headlineSmall),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(() {
                    _urgentOnly = false;
                    _shelterId = null;
                    _sort = ProductSort.defaultOrder;
                  }),
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Urgency', style: text.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              height: 40,
              child: Row(
                children: [
                  option(
                    'All needs',
                    !_urgentOnly,
                    () => setState(() => _urgentOnly = false),
                  ),
                  option(
                    'Urgent only',
                    _urgentOnly,
                    () => setState(() => _urgentOnly = true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Shelter', style: text.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              children: [
                SizedBox(
                  height: 40,
                  child: option(
                    'All shelters',
                    _shelterId == null,
                    () => setState(() => _shelterId = null),
                  ),
                ),
                for (final s in widget.shelters)
                  SizedBox(
                    height: 40,
                    child: option(
                      s.name,
                      _shelterId == s.id,
                      () => setState(() => _shelterId = s.id),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Sort by', style: text.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              children: [
                SizedBox(
                  height: 40,
                  child: option(
                    'Most urgent',
                    _sort == ProductSort.defaultOrder,
                    () => setState(() => _sort = ProductSort.defaultOrder),
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: option(
                    'Price: low to high',
                    _sort == ProductSort.priceLowHigh,
                    () => setState(() => _sort = ProductSort.priceLowHigh),
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: option(
                    'Price: high to low',
                    _sort == ProductSort.priceHighLow,
                    () => setState(() => _sort = ProductSort.priceHighLow),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Show results',
              onPressed: () => Navigator.pop(
                context,
                ProductFilter(
                  query: widget.initial.query,
                  categoryId: widget.initial.categoryId,
                  urgentOnly: _urgentOnly,
                  shelterId: _shelterId,
                  sort: _sort,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
