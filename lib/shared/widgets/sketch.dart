import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Pencil-outlined, washed and hatched rounded box: the base of every panel,
/// card and button. Matches the renderer in tool/art/sketch.py.
class SketchPainter extends CustomPainter {
  const SketchPainter({required this.color, this.radius = 18, this.stroke = 2, this.ink = Hue.ink, this.hatch = true, this.shadow = true});
  final Color color, ink;
  final double radius, stroke;
  final bool hatch, shadow;

  Path _wobbly(Rect r, int seed, double amount) {
    final rnd = Random(seed);
    final base = Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(min(radius, r.shortestSide / 2))));
    final m = base.computeMetrics().first;
    final n = max(10, (m.length / 22).round());
    final pts = <Offset>[for (var i = 0; i < n; i++) m.getTangentForOffset(m.length * i / n)!.position + Offset(rnd.nextDouble() - .5, rnd.nextDouble() - .5) * amount];
    Offset mid(int i) => (pts[i % n] + pts[(i + 1) % n]) / 2;
    final p = Path()..moveTo(mid(0).dx, mid(0).dy);
    for (var i = 1; i <= n; i++) {
      p.quadraticBezierTo(pts[i % n].dx, pts[i % n].dy, mid(i).dx, mid(i).dy);
    }
    return p..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final seed = (size.width * 7 + size.height * 13).round();
    final r = (Offset.zero & size).deflate(stroke);
    final shape = _wobbly(r, seed, 1.6);
    if (shadow) canvas.drawPath(shape.shift(const Offset(1.5, 3.5)), Paint()..color = ink.withValues(alpha: .16));
    canvas.drawPath(
      shape,
      Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(color, Colors.white, .28)!, color, Color.lerp(color, ink, .07)!]).createShader(r),
    );
    if (hatch && color.a > 0) {
      canvas.save();
      canvas.clipPath(shape);
      final line = Paint()
        ..color = ink.withValues(alpha: .07)
        ..strokeWidth = 1.4;
      final reach = min(size.width * .5, 90.0) + size.height * .4;
      for (var d = 0.0; d < reach; d += 6) {
        canvas.drawLine(Offset(size.width - reach + d + size.height * .2, size.height), Offset(size.width, size.height - reach + d + size.height * .2), line);
      }
      canvas.restore();
    }
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..color = ink.withValues(alpha: ink.a * .92)
      ..strokeWidth = stroke;
    canvas.drawPath(shape, pen);
    canvas.drawPath(
      _wobbly(r, seed + 5, 2.4),
      pen
        ..color = ink.withValues(alpha: ink.a * .38)
        ..strokeWidth = stroke * .5,
    );
  }

  @override
  bool shouldRepaint(SketchPainter o) => o.color != color || o.radius != radius || o.stroke != stroke || o.ink != ink || o.shadow != shadow;
}

class SketchPanel extends StatelessWidget {
  const SketchPanel({super.key, required this.child, this.color = Hue.card, this.padding = const EdgeInsets.all(12), this.radius = 18, this.stroke = 2, this.ink = Hue.ink});
  final Widget child;
  final Color color, ink;
  final EdgeInsets padding;
  final double radius, stroke;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: SketchPainter(color: color, radius: radius, stroke: stroke, ink: ink),
    child: Padding(padding: padding, child: child),
  );
}

/// An image from the art folder. Decorative unless a [label] is given.
class Pic extends StatelessWidget {
  const Pic(this.path, {super.key, this.size, this.width, this.height, this.fit = BoxFit.contain, this.label, this.grey = false, this.alignment = Alignment.center});
  final String path;
  final double? size, width, height;
  final BoxFit fit;
  final String? label;
  final bool grey;
  final Alignment alignment;

  static const _greyMatrix = ColorFilter.matrix([.25, .5, .12, 0, 30, .25, .5, .12, 0, 28, .25, .5, .12, 0, 24, 0, 0, 0, .75, 0]);

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      path,
      width: width ?? size,
      height: height ?? size,
      fit: fit,
      alignment: alignment,
      semanticLabel: label,
      excludeFromSemantics: label == null,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
    );
    return grey ? ColorFiltered(colorFilter: _greyMatrix, child: img) : img;
  }
}
