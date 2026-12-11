import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/motion.dart';
import '../paw_logo.dart';

/// Turns raw impact numbers into a short, emotional story,
/// e.g. "10 kg of food = 25 dog meals".
class ImpactStoryCard extends StatelessWidget {
  const ImpactStoryCard({
    super.key,
    required this.foodKg,
    required this.items,
    required this.shelters,
  });

  final double foodKg;
  final int items;
  final int shelters;

  /// Demo assumption: one shelter dog eats about 0.4 kg of dry food a day.
  static const double kgPerDogMeal = 0.4;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final meals = (foodKg / kgPerDogMeal).floor();
    final headline = meals > 0
        ? 'You filled $meals bowls'
        : 'You sent $items care ${items == 1 ? 'item' : 'items'}';
    final detail = meals > 0
        ? '${foodKg.toStringAsFixed(foodKg % 1 == 0 ? 0 : 1)} kg of food is about $meals daily dog meals across $shelters ${shelters == 1 ? 'shelter' : 'shelters'}.'
        : 'Comfort, care and play for animals in $shelters ${shelters == 1 ? 'shelter' : 'shelters'}.';

    return ClipRRect(
      borderRadius: AppRadius.xlAll,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDeep],
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Large faded paw as a watermark.
            Positioned(
              right: -36,
              bottom: -44,
              child: Opacity(
                opacity: 0.16,
                child: SizedBox(
                  width: 150,
                  height: 150,
                  child: CustomPaint(painter: PawPainter(color: Colors.white)),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR STORY',
                  style: text.labelSmall?.copyWith(
                    color: Colors.white70,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Motion.of(context, Motion.slow * 2),
                  curve: Motion.enter,
                  builder: (context, t, child) => Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, 12 * (1 - t)),
                      child: child,
                    ),
                  ),
                  child: Text(
                    headline,
                    style: text.displaySmall?.copyWith(
                      color: Colors.white,
                      fontSize: 30,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Padding(
                  padding: const EdgeInsets.only(right: 60),
                  child: Text(
                    detail,
                    style: text.bodyMedium?.copyWith(color: Colors.white),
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
