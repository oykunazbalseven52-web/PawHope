import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/motion.dart';

/// One bar of the monthly chart.
class ChartBar {
  const ChartBar({required this.label, required this.value});

  final String label;
  final double value;
}

/// Simple animated bar chart drawn with [CustomPainter] (no chart package).
class MonthlySupportChart extends StatelessWidget {
  const MonthlySupportChart({super.key, required this.bars, this.height = 160});

  final List<ChartBar> bars;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Monthly support chart',
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Motion.of(context, Motion.slow * 2),
          curve: Motion.enter,
          builder: (context, t, _) => CustomPaint(
            size: Size(double.infinity, height),
            painter: _BarChartPainter(bars, t),
          ),
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter(this.bars, this.t);

  final List<ChartBar> bars;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    const labelHeight = 22.0;
    final chartHeight = size.height - labelHeight;
    final maxValue = bars
        .map((b) => b.value)
        .fold<double>(0, (a, b) => a > b ? a : b);
    final slot = size.width / bars.length;
    final barWidth = slot * 0.46;

    final trackPaint = Paint()..color = AppColors.accent.withValues(alpha: 0.5);
    for (var i = 0; i < bars.length; i++) {
      final bar = bars[i];
      final x = slot * i + (slot - barWidth) / 2;
      final ratio = maxValue == 0 ? 0.0 : bar.value / maxValue;
      final h = chartHeight * ratio * t;
      final isLast = i == bars.length - 1;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, barWidth, chartHeight),
          const Radius.circular(10),
        ),
        trackPaint,
      );
      if (h > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, chartHeight - h, barWidth, h),
            const Radius.circular(10),
          ),
          Paint()..color = isLast ? AppColors.primary : AppColors.secondary,
        );
      }

      final painter = TextPainter(
        text: TextSpan(
          text: bar.label,
          style: TextStyle(
            fontFamily: AppTextStyles.bodyFont,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isLast ? AppColors.darkText : AppColors.mutedText,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        Offset(slot * i + (slot - painter.width) / 2, chartHeight + 6),
      );
    }
  }

  @override
  bool shouldRepaint(_BarChartPainter old) => old.t != t || old.bars != bars;
}
