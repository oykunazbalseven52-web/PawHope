import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/motion.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/secondary_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/demo_notice.dart';
import '../../widgets/progress/support_progress_bar.dart';
import '../../widgets/tags/soft_chip.dart';
import '../../models/support_transaction.dart';
import '../shell/main_shell.dart';

class SupportSuccessScreen extends StatefulWidget {
  const SupportSuccessScreen({super.key, required this.transactionId});
  final String transactionId;
  @override
  State<SupportSuccessScreen> createState() => _SupportSuccessScreenState();
}

class _SupportSuccessScreenState extends State<SupportSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final List<_Particle> _particles;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    // Clear "added to cart" messages left from earlier screens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.of(context).clearSnackBars();
    });
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _scale = Tween<double>(begin: 0.6, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.35, curve: Curves.elasticOut),
      ),
    );
    final random = math.Random(7);
    _particles = List.generate(
      24,
      (i) => _Particle(
        x: random.nextDouble(),
        delay: random.nextDouble() * 0.25,
        sway: random.nextDouble() * math.pi * 2,
        size: 10 + random.nextDouble() * 12,
        heart: i.isEven,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _controller.stop();
      _controller.value = 1;
      _started = true;
    } else if (!_started) {
      _started = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _returnTo(int tab) {
    AppStateScope.read(context).selectTab(tab);
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final matches = state.transactions.where(
      (t) => t.id == widget.transactionId,
    );
    final text = Theme.of(context).textTheme;
    final transaction = matches.isEmpty ? null : matches.first;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _returnTo(AppTab.home);
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              if (transaction == null)
                Center(
                  child: EmptyState(
                    icon: Icons.favorite_border_rounded,
                    title: 'Support not found',
                    message: 'This demo support is unavailable.',
                    actionLabel: 'Return Home',
                    onAction: () => _returnTo(AppTab.home),
                  ),
                )
              else
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpacing.maxContentWidth,
                    ),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.screen),
                      itemCount: 1,
                      itemBuilder: (context, _) => Column(
                        children: [
                          const SizedBox(height: AppSpacing.xxl),
                          ScaleTransition(
                            scale: _scale,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: const BoxDecoration(
                                color: AppColors.primarySoft,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.favorite_rounded,
                                color: AppColors.primaryDeep,
                                size: 64,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            'You made a difference!',
                            textAlign: TextAlign.center,
                            style: text.displaySmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Small help, happier paws. Thank you for showing up for them.',
                            textAlign: TextAlign.center,
                            style: text.bodyLarge,
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: const BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: AppRadius.lgAll,
                              boxShadow: AppShadows.card,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Your support', style: text.titleLarge),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  CurrencyFormatter.formatMinor(
                                    transaction.totalMinor,
                                  ),
                                  style: text.headlineMedium,
                                ),
                                if (transaction.foodKg > 0) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '${CurrencyFormatter.formatAmount(transaction.foodKg, 'kg')} of food provided',
                                    style: text.bodyMedium,
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.lg),
                                Text(
                                  transaction.shelterIds.length == 1
                                      ? '1 shelter supported'
                                      : '${transaction.shelterIds.length} shelters supported',
                                  style: text.titleSmall,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Wrap(
                                  spacing: AppSpacing.xs,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    for (final id in transaction.shelterIds)
                                      SoftChip(
                                        label: state.shelterById(id).name,
                                      ),
                                  ],
                                ),
                                const Divider(height: AppSpacing.xxl),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: transaction.lines.length,
                                  itemBuilder: (context, i) {
                                    final line = transaction.lines[i];
                                    return _LineImpact(line: line);
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            '"Thank you for thinking of our animals. Every bowl counts." – the shelter team',
                            textAlign: TextAlign.center,
                            style: text.bodyLarge?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const DemoNotice(
                            message: 'This was a demo. No real donation was made and the shelters are fictional.',
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          PrimaryButton(
                            label: 'View My Impact',
                            onPressed: () => _returnTo(AppTab.profile),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SecondaryButton(
                            label: 'Return Home',
                            onPressed: () => _returnTo(AppTab.home),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                      ),
                    ),
                  ),
                ),
              if (transaction != null && !Motion.reduced(context))
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _CelebrationPainter(
                          animation: _controller,
                          particles: _particles,
                        ),
                      ),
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

class _Particle {
  const _Particle({
    required this.x,
    required this.delay,
    required this.sway,
    required this.size,
    required this.heart,
  });
  final double x;
  final double delay;
  final double sway;
  final double size;
  final bool heart;
}

class _CelebrationPainter extends CustomPainter {
  _CelebrationPainter({required this.animation, required this.particles})
    : super(repaint: animation);
  final Animation<double> animation;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final t = ((animation.value - particle.delay) / (1 - particle.delay))
          .clamp(0.0, 1.0);
      if (t <= 0 || t >= 1) continue;
      final opacity = math.sin(t * math.pi) * 0.75;
      final paint = Paint()
        ..color = (particle.heart ? AppColors.primary : AppColors.secondary)
            .withValues(alpha: opacity);
      canvas.save();
      canvas.translate(
        particle.x * size.width +
            math.sin(t * math.pi * 3 + particle.sway) * 24,
        size.height * (1.05 - t * 1.15),
      );
      canvas.scale(particle.size);
      canvas.rotate(math.sin(t * math.pi + particle.sway) * 0.3);
      if (particle.heart) {
        final heart = Path()
          ..moveTo(0, 0.4)
          ..cubicTo(-1, -0.2, -0.5, -0.9, 0, -0.4)
          ..cubicTo(0.5, -0.9, 1, -0.2, 0, 0.4)
          ..close();
        canvas.drawPath(heart, paint);
      } else {
        canvas.drawOval(const Rect.fromLTWH(-0.3, 0, 0.6, 0.45), paint);
        for (final toe in const [
          Offset(-0.4, -0.15),
          Offset(-0.15, -0.4),
          Offset(0.15, -0.4),
          Offset(0.4, -0.15),
        ]) {
          canvas.drawCircle(toe, 0.14, paint);
        }
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CelebrationPainter oldDelegate) =>
      oldDelegate.animation != animation || oldDelegate.particles != particles;
}

/// One supported product with its need progress before and after.
class _LineImpact extends StatelessWidget {
  const _LineImpact({required this.line});

  final SupportLine line;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final state = AppStateScope.of(context);
    final product = state.productByIdOrNull(line.productId);
    final after = product == null ? 0.0 : state.progressOf(product);
    final before = product == null || product.goalAmount == 0
        ? after
        : ((state.fulfilledAmountOf(product) - line.totalAmount) /
                  product.goalAmount)
              .clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${line.productName} × ${line.quantity}',
                  style: text.titleSmall,
                ),
              ),
              Text(
                CurrencyFormatter.formatMinor(line.totalMinor),
                style: text.titleSmall,
              ),
            ],
          ),
          if (product != null) ...[
            const SizedBox(height: AppSpacing.xs),
            SupportProgressBar(
              value: before,
              previewValue: after - before,
              color: AppColors.secondary,
              semanticLabel: '${line.productName} need progress',
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Need met: ${(before * 100).round()}% → ${(after * 100).round()}%',
              style: text.bodySmall?.copyWith(color: AppColors.secondaryDeep),
            ),
          ],
        ],
      ),
    );
  }
}
