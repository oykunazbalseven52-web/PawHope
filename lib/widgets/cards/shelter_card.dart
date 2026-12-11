import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../app_image.dart';
import '../buttons/pressable_scale.dart';
import '../progress/support_progress_bar.dart';
import '../tags/urgent_tag.dart';

/// Large photo card for a shelter with stats and support progress.
class ShelterCard extends StatelessWidget {
  const ShelterCard({
    super.key,
    required this.heroTag,
    required this.imagePath,
    required this.name,
    required this.location,
    required this.animalCount,
    required this.activeNeeds,
    required this.progress,
    required this.goalLabel,
    required this.hasUrgent,
    required this.onTap,
    this.compact = false,
  });

  final String heroTag;
  final String imagePath;
  final String name;
  final String location;
  final int animalCount;
  final int activeNeeds;
  final double progress;
  final String goalLabel;
  final bool hasUrgent;
  final VoidCallback onTap;

  /// Compact version for horizontal carousels.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '$name, $location',
      child: PressableScale(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.lgAll,
            boxShadow: AppShadows.card,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: compact ? 16 / 10 : 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: heroTag,
                      child: AppImage(imagePath, cacheWidth: 900),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0x99292D2A)],
                          stops: [0.5, 1],
                        ),
                      ),
                    ),
                    if (hasUrgent)
                      const Positioned(left: 12, top: 12, child: UrgentTag()),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 12,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelMedium?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: compact ? text.titleMedium : text.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        _Stat(
                          icon: Icons.pets_rounded,
                          label: '$animalCount animals',
                        ),
                        const SizedBox(width: AppSpacing.md),
                        _Stat(
                          icon: Icons.inventory_2_outlined,
                          label: '$activeNeeds needs',
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SupportProgressBar(
                      value: progress,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Text(
                          '${(progress * 100).round()}% supported',
                          style: text.labelMedium?.copyWith(
                            color: AppColors.secondaryDeep,
                          ),
                        ),
                        const Spacer(),
                        if (!compact)
                          Flexible(
                            child: Text(
                              'Goal $goalLabel',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall,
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

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.mutedText),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
