import 'package:flutter/material.dart';

/// Shared smooth-motion helpers (phases 5–6, softened for glass): staggered fade/slide/scale
/// entrances for cards and blocks, and a soft cinematic page route.
/// Everything honours the system reduced-motion setting — with
/// animations disabled, content simply appears and pages cut over.

/// Entrance that fades, rises and settles from a slight scale, with a
/// per-item [index] stagger so lists cascade gently instead of
/// popping in all at once. Paint-time only; layout never moves.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.delay = Duration.zero,
  });

  final Widget child;

  /// Position in a list; each step adds a short stagger delay.
  final int index;
  final Duration delay;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 760),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 1;
      return;
    }
    final stagger = Duration(
      milliseconds: (widget.index.clamp(0, 10) * 65) +
          widget.delay.inMilliseconds,
    );
    Future<void>.delayed(stagger, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_controller.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - t)),
            child: Transform.scale(
              scale: 0.986 + 0.014 * t,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Soft page transition: the incoming page fades in while sliding a
/// short way and settling from a slight zoom, like a calm camera
/// push. In RTL the slide follows the reading direction. Reduced
/// motion cuts straight over.
class SmoothPageRoute<T> extends PageRouteBuilder<T> {
  SmoothPageRoute({required WidgetBuilder builder})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionDuration: const Duration(milliseconds: 540),
          reverseTransitionDuration: const Duration(milliseconds: 400),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (MediaQuery.of(context).disableAnimations) return child;
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            final rtl = Directionality.of(context) == TextDirection.rtl;
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(rtl ? -0.035 : 0.035, 0.01),
                  end: Offset.zero,
                ).animate(curved),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.99, end: 1).animate(curved),
                  child: child,
                ),
              ),
            );
          },
        );
}
