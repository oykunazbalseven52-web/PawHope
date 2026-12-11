import 'package:material_ui/material_ui.dart';

import '../../routes/app_routes.dart';
import '../../state/app_state_holder.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/paw_logo.dart';

/// Animated logo shown while the JSON data loads.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  // Staggered parts of one timeline.
  late final Animation<double> _logoScale = Tween(begin: 0.6, end: 1.0).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.45, curve: Curves.easeOutBack),
    ),
  );
  late final Animation<double> _logoFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.3, curve: Curves.easeOut),
  );
  late final Animation<double> _pads = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.1, 0.7, curve: Curves.easeOut),
  );
  late final Animation<double> _textFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.55, 0.9, curve: Curves.easeOut),
  );
  late final Animation<Offset> _textSlide =
      Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.55, 1, curve: Curves.easeOutCubic),
        ),
      );

  bool _navigated = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (reduced) {
        _controller.value = 1;
        Future.delayed(const Duration(milliseconds: 400), _tryNavigate);
      } else {
        _controller.forward().whenComplete(_tryNavigate);
      }
    }
    // Data may finish loading after the animation: try again on change.
    if (_controller.isCompleted) _tryNavigate();
  }

  void _tryNavigate() {
    if (!mounted || _navigated || !_controller.isCompleted) return;
    if (AppStateLoader.of(context).state == null) return;
    _navigated = true;
    Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loader = AppStateLoader.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition(
                opacity: _logoFade,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: AnimatedBuilder(
                    animation: _pads,
                    builder: (context, _) => PawLogo(
                      size: 112,
                      showWordmark: false,
                      padProgress: _pads.value,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              FadeTransition(
                opacity: _textFade,
                child: SlideTransition(
                  position: _textSlide,
                  child: Column(
                    children: [
                      Text(
                        'PawHope',
                        style: text.displaySmall?.copyWith(fontSize: 40),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Small help, big paws.',
                        style: text.bodyLarge?.copyWith(
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (loader.error != null) ...[
                const SizedBox(height: AppSpacing.xxl),
                Text('Could not load shelter data.', style: text.bodyMedium),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: 'Retry',
                  expand: false,
                  onPressed: loader.retry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
