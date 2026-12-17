import 'package:flutter/material.dart';

import '../theme/brand.dart';

/// A fine, elegant thread of light that replaces the bead cord in
/// journeys and stories (Marco: «إلغاء حبل الخرز في الرحلات وباقي
/// القصص» then «استبدله بشي احسن وارقى»).
///
/// One shallow luminous curve rests under the scene; its glow advances
/// with [progress] and a single soft point of light travels along it,
/// right to left with the Arabic reading direction. No beads, no heavy
/// ornament — just a quiet line of light over the natural backdrop.
///
/// The adhkar/misbaha section keeps its real bead arc; this thread is
/// only for stories, previews, the opening and the completion moment.
/// Decorative for screen readers (progress is announced elsewhere) and
/// still under reduced motion.
class LightThread extends StatelessWidget {
  const LightThread({
    super.key,
    required this.progress,
    this.animate = true,
    this.height = 46,
  });

  /// Lit portion of the thread in [0, 1].
  final double progress;

  /// Smoothly tween towards new progress values. Previews that feed a
  /// continuously travelling value pass false.
  final bool animate;

  final double height;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.of(context).disableAnimations;
    final target = progress.clamp(0.0, 1.0);
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: animate && !reduced
            ? TweenAnimationBuilder<double>(
                tween: Tween<double>(end: target),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => CustomPaint(
                  painter: _LightThreadPainter(progress: value),
                ),
              )
            : CustomPaint(
                painter: _LightThreadPainter(progress: target),
              ),
      ),
    );
  }
}

class _LightThreadPainter extends CustomPainter {
  const _LightThreadPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final start = Offset(size.width * 0.94, size.height * 0.30);
    final end = Offset(size.width * 0.06, size.height * 0.30);
    final control = Offset(size.width * 0.5, size.height * 1.02);
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);

    // The resting thread: barely-there cream hairline.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round
        ..color = Brand.cream.withAlpha(40),
    );

    final metric = path.computeMetrics().first;
    final litLength = metric.length * progress.clamp(0.0, 1.0);
    if (litLength <= 0.5) {
      _paintPoint(canvas, start, strength: 0.35);
      return;
    }
    final lit = metric.extractPath(0, litLength);
    final bounds = Rect.fromLTWH(0, 0, size.width, size.height);

    // Soft halo under the lit thread, then the fine bright core.
    canvas.drawPath(
      lit,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = Brand.goldLight.withAlpha(46)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      lit,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            Brand.gold.withAlpha(120),
            Brand.goldLight,
            Brand.cream,
          ],
          stops: const [0, 0.65, 1],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ).createShader(bounds),
    );

    // The single travelling point of light at the head of the glow.
    final head = metric.getTangentForOffset(litLength)?.position ?? end;
    _paintPoint(canvas, head, strength: 1);
  }

  void _paintPoint(Canvas canvas, Offset center, {required double strength}) {
    final haloRadius = 13.0 * strength + 4;
    canvas.drawCircle(
      center,
      haloRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Brand.goldLight.withAlpha((110 * strength).round()),
            Brand.goldLight.withAlpha(0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: haloRadius)),
    );
    canvas.drawCircle(
      center,
      2.6 + 0.9 * strength,
      Paint()..color = Brand.cream.withAlpha((140 + 115 * strength).round()),
    );
    // A whisper of a sparkle: two hairline rays, kept very quiet.
    final ray = Paint()
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round
      ..color = Brand.goldLight.withAlpha((70 * strength).round());
    final r = 7.0 * strength + 2;
    canvas.drawLine(
        center + Offset(-r, 0), center + Offset(r, 0), ray);
    canvas.drawLine(
        center + Offset(0, -r * 0.7), center + Offset(0, r * 0.7), ray);
  }

  @override
  bool shouldRepaint(_LightThreadPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
