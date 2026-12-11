import 'package:material_ui/material_ui.dart';

import '../utils/motion.dart';
import 'app_image.dart';

/// Image that slowly zooms and drifts (the "Ken Burns" effect).
/// Static when the user prefers reduced motion.
class KenBurnsImage extends StatefulWidget {
  const KenBurnsImage(this.path, {super.key, this.semanticLabel});

  final String path;
  final String? semanticLabel;

  @override
  State<KenBurnsImage> createState() => _KenBurnsImageState();
}

class _KenBurnsImageState extends State<KenBurnsImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: curved,
        builder: (context, child) => Transform.scale(
          scale: 1.0 + 0.1 * curved.value,
          alignment: Alignment(-0.3 + 0.6 * curved.value, -0.2),
          child: child,
        ),
        child: AppImage(widget.path, semanticLabel: widget.semanticLabel),
      ),
    );
  }
}
