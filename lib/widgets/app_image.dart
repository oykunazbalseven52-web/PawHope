import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// [Image.asset] with a soft placeholder when the file is missing and
/// optional decode-size limit for better memory use in grids.
class AppImage extends StatelessWidget {
  const AppImage(
    this.path, {
    super.key,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.semanticLabel,
  });

  final String path;
  final BoxFit fit;
  final int? cacheWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      cacheWidth: cacheWidth,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      errorBuilder: (context, error, stack) => Container(
        color: AppColors.accent,
        alignment: Alignment.center,
        child: const Icon(
          Icons.pets_rounded,
          color: AppColors.primaryDeep,
          size: 36,
        ),
      ),
    );
  }
}
