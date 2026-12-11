import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// PawHope mark: a paw drawn with [CustomPainter] inside a soft circle,
/// with the optional wordmark next to it.
class PawLogo extends StatelessWidget {
  const PawLogo({
    super.key,
    this.size = 40,
    this.showWordmark = true,
    this.padProgress = 1,
  });

  final double size;
  final bool showWordmark;

  /// 0..1, used by the splash to reveal the paw pads one by one.
  final double padProgress;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      padding: EdgeInsets.all(size * 0.2),
      child: CustomPaint(
        painter: PawPainter(color: AppColors.darkText, progress: padProgress),
      ),
    );
    if (!showWordmark) return Semantics(label: 'PawHope', child: mark);

    return Semantics(
      label: 'PawHope',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          SizedBox(width: size * 0.25),
          Text(
            'PawHope',
            style: TextStyle(
              fontFamily: AppTextStyles.displayFont,
              fontSize: size * 0.6,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws a paw: one main pad and four toe pads.
class PawPainter extends CustomPainter {
  PawPainter({required this.color, this.progress = 1});

  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = color;

    // Toe pads: (center x, center y, radius x, radius y) as fractions.
    const toes = [
      [0.17, 0.42, 0.11, 0.14],
      [0.37, 0.2, 0.12, 0.15],
      [0.63, 0.2, 0.12, 0.15],
      [0.83, 0.42, 0.11, 0.14],
    ];

    // Main pad appears first, then each toe (staggered by progress).
    final mainT = (progress * 5).clamp(0.0, 1.0);
    if (mainT > 0) {
      final pad = Path()
        ..moveTo(w * 0.5, h * 0.48)
        ..cubicTo(w * 0.78, h * 0.48, w * 0.9, h * 0.78, w * 0.76, h * 0.9)
        ..cubicTo(w * 0.64, h * 1.0, w * 0.58, h * 0.9, w * 0.5, h * 0.9)
        ..cubicTo(w * 0.42, h * 0.9, w * 0.36, h * 1.0, w * 0.24, h * 0.9)
        ..cubicTo(w * 0.1, h * 0.78, w * 0.22, h * 0.48, w * 0.5, h * 0.48)
        ..close();
      canvas.save();
      canvas.translate(w * 0.5, h * 0.72);
      canvas.scale(mainT);
      canvas.translate(-w * 0.5, -h * 0.72);
      canvas.drawPath(pad, paint);
      canvas.restore();
    }

    for (var i = 0; i < toes.length; i++) {
      final t = ((progress * 5) - (i + 1)).clamp(0.0, 1.0);
      if (t == 0) continue;
      final toe = toes[i];
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * toe[0], h * toe[1]),
          width: w * toe[2] * 2 * t,
          height: h * toe[3] * 2 * t,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(PawPainter old) =>
      old.progress != progress || old.color != color;
}
