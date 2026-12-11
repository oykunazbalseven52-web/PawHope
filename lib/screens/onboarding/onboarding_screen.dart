import 'package:material_ui/material_ui.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../utils/motion.dart';
import '../../widgets/app_image.dart';
import '../../widgets/buttons/primary_button.dart';

/// Content of one onboarding page.
class _OnboardingPage {
  const _OnboardingPage(this.title, this.message, this.imagePath);

  final String title;
  final String message;
  final String imagePath;
}

const _pages = [
  _OnboardingPage(
    'Discover Shelters',
    'Meet local shelters and the animals waiting for a second chance.',
    'assets/images/onboarding/onboarding_1.jpg',
  ),
  _OnboardingPage(
    'Support Their Needs',
    'Choose the food, beds and care items shelters need most right now.',
    'assets/images/onboarding/onboarding_2.jpg',
  ),
  _OnboardingPage(
    'Make a Difference',
    'Track your impact. PawHope is a demo: shelters and data are fictional.',
    'assets/images/onboarding/onboarding_3.jpg',
  ),
];

/// Three-page introduction shown after the splash screen.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() => Navigator.pushReplacementNamed(context, AppRoutes.home);

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: Motion.of(context, Motion.slow),
        curve: Motion.enter,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with skip action.
            SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Row(
                  children: [
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '${_index + 1} / ${_pages.length}',
                      style: text.labelMedium,
                    ),
                    const Spacer(),
                    AnimatedOpacity(
                      opacity: _isLast ? 0 : 1,
                      duration: Motion.of(context, Motion.medium),
                      child: TextButton(
                        onPressed: _isLast ? null : _finish,
                        child: Text('Skip', style: text.labelLarge),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  child: ClipRRect(
                    borderRadius: AppRadius.xlAll,
                    child: AppImage(
                      _pages[i].imagePath,
                      semanticLabel: _pages[i].title,
                      cacheWidth: (size.width * 2).round(),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.xl,
                AppSpacing.screen,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AnimatedPageText(
                    key: ValueKey(_index),
                    title: _pages[_index].title,
                    message: _pages[_index].message,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      for (var i = 0; i < _pages.length; i++)
                        AnimatedContainer(
                          duration: Motion.of(context, Motion.medium),
                          curve: Motion.enter,
                          margin: const EdgeInsets.only(right: 6),
                          width: i == _index ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index
                                ? AppColors.primary
                                : AppColors.accent,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      const Spacer(),
                      AnimatedSwitcher(
                        duration: Motion.of(context, Motion.medium),
                        child: PrimaryButton(
                          key: ValueKey(_isLast),
                          label: _isLast ? 'Get Started' : 'Next',
                          icon: _isLast
                              ? Icons.pets_rounded
                              : Icons.arrow_forward_rounded,
                          dark: !_isLast,
                          expand: false,
                          onPressed: _next,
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
    );
  }
}

/// Title + message that slide and fade in each time the page changes.
class _AnimatedPageText extends StatefulWidget {
  const _AnimatedPageText({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  State<_AnimatedPageText> createState() => _AnimatedPageTextState();
}

class _AnimatedPageTextState extends State<_AnimatedPageText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.slow,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final curved = CurvedAnimation(parent: _controller, curve: Motion.enter);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(curved),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: text.displaySmall),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 48,
              child: Text(
                widget.message,
                style: text.bodyLarge?.copyWith(color: AppColors.mutedText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
