import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../app_image.dart';
import '../buttons/favorite_button.dart';
import '../buttons/pressable_scale.dart';
import '../progress/support_progress_bar.dart';
import '../tags/urgent_tag.dart';

/// Grid card for a product need. Data comes in as plain values so the
/// card stays reusable and easy to test.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.heroTag,
    required this.imagePath,
    required this.name,
    required this.shelterName,
    required this.priceLabel,
    required this.progress,
    required this.isUrgent,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
  });

  final String heroTag;
  final String imagePath;
  final String name;
  final String shelterName;
  final String priceLabel;
  final double progress;
  final bool isUrgent;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Semantics(
      button: true,
      label:
          '$name for $shelterName${isUrgent ? ', urgent' : ''}, ${(progress * 100).round()} percent met, $priceLabel',
      excludeSemantics: true,
      child: PressableScale(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.lgAll,
            boxShadow: AppShadows.card,
          ),
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Hero(
                        tag: heroTag,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(18),
                          ),
                          child: AppImage(
                            imagePath,
                            cacheWidth: (220 * dpr).round(),
                          ),
                        ),
                      ),
                    ),
                    if (isUrgent)
                      const Positioned(
                        left: 8,
                        top: 8,
                        child: UrgentTag(compact: true),
                      ),
                    Positioned(
                      right: -4,
                      top: -4,
                      child: FavoriteButton(
                        isFavorite: isFavorite,
                        onPressed: onFavorite,
                        size: 32,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 10, 6, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      shelterName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    SupportProgressBar(value: progress, height: 5),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            priceLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium,
                          ),
                        ),
                        Text(
                          '${(progress * 100).round()}%',
                          style: text.labelSmall?.copyWith(
                            color: AppColors.secondaryDeep,
                          ),
                        ),
                      ],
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
