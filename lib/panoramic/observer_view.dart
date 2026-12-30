import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'calculation.dart';

/// All lengths are logical pixels: the same scale on both axes.
class ObserverGeometry {
  ObserverGeometry(this.size, this.calculation);
  final Size size;
  final PanoramicCalculation calculation;
  double get eyeY => size.height / 2;
  double get focal => calculation.view == 'photo'
      ? size.width / 2 / math.tan(calculation.fieldDeg * math.pi / 360)
      : size.width / 2;
  double get halfSpan => calculation.view == 'cabin'
      ? focal * math.tan(calculation.fieldDeg * math.pi / 360)
      : size.width / 2;
  double y(double x) => eyeY + calculation.dropBelowLevel(x, focal);
  double get centreY => y(0);
  double get edgeY => y(halfSpan);
}

class ObserverView extends StatelessWidget {
  const ObserverView(
      {super.key,
      required this.calculation,
      required this.eyeLevel,
      required this.chord});
  final PanoramicCalculation calculation;
  final bool eyeLevel, chord;
  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final size = Size(
            constraints.maxWidth, math.max(202, constraints.maxWidth * .55));
        return Semantics(
            image: true,
            label:
                '${calculation.view == 'cabin' ? 'Cabin window' : calculation.view == 'pilot' ? 'Cockpit, posts interrupt the full span' : 'Level rectilinear photograph'}. Width of view ${calculation.fieldDeg.toStringAsFixed(1)} degrees. Horizon curve to scale.${eyeLevel ? ' Dashed eye level line.' : ''}${chord ? ' Red line joins the two ends; blue dot marks the horizon centre.' : ''}',
            child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CustomPaint(
                    size: size,
                    painter: ObserverPainter(calculation, eyeLevel, chord))));
      });
}

class ObserverPainter extends CustomPainter {
  ObserverPainter(this.a, this.eyeLevel, this.chord);
  final PanoramicCalculation a;
  final bool eyeLevel, chord;
  @override
  void paint(Canvas canvas, Size size) {
    final g = ObserverGeometry(size, a),
        w = size.width,
        h = size.height,
        c = size.width / 2;
    final bounds = Offset.zero & size;
    canvas.save();
    canvas.clipRect(bounds);
    canvas.drawRect(
        bounds,
        Paint()
          ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xff28649b),
                Color(0xffa0c9e1),
                Color(0xfffff1d9)
              ]).createShader(bounds));
    final edge = Path();
    for (var i = 0; i <= 300; i++) {
      final x = w * i / 300, y = g.y(x - c);
      if (i == 0) {
        edge.moveTo(x, y);
      } else {
        edge.lineTo(x, y);
      }
    }
    final water = Path.from(edge)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
        water,
        Paint()
          ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xffc8d7dc), Color(0xff3e7299)])
              .createShader(Rect.fromLTWH(0, g.centreY, w, h - g.centreY)));
    canvas.drawPath(
        edge,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0xff718e9f)
          ..strokeWidth = .9);
    // Restrained illustrative sea texture, clipped below the exact trace.
    canvas.save();
    canvas.clipPath(water);
    final random = math.Random(78325);
    for (var i = 0; i < 180; i++) {
      final x = random.nextDouble() * w, depth = random.nextDouble();
      final y = g.edgeY + depth * (h - g.edgeY);
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(x, y),
              width: (2 + random.nextDouble() * 16) * depth,
              height: .4 + depth),
          Paint()..color = const Color(0x18ffffff));
    }
    canvas.restore();
    if (eyeLevel) {
      final paint = Paint()
        ..color = const Color(0xff233e56)
        ..strokeWidth = 1.3;
      for (double x = c - g.halfSpan; x < c + g.halfSpan; x += 12) {
        canvas.drawLine(Offset(x, g.eyeY),
            Offset(math.min(x + 7, c + g.halfSpan), g.eyeY), paint);
      }
      // Place the label inside even the narrowest cabin opening.
      final text = TextPainter(
          text: const TextSpan(
              text: 'Eye level',
              style: TextStyle(
                  fontSize: 11,
                  color: Color(0xff133451),
                  backgroundColor: Color(0xddeef7fc))),
          textDirection: TextDirection.ltr)
        ..layout();
      text.paint(canvas, Offset(c - text.width / 2, g.eyeY - text.height - 5));
    }
    if (chord) {
      canvas.drawLine(
          Offset(c - g.halfSpan, g.edgeY),
          Offset(c + g.halfSpan, g.edgeY),
          Paint()
            ..color = const Color(0xffa92f12)
            ..strokeWidth = 1.5);
      canvas.drawLine(
          Offset(c, g.centreY),
          Offset(c, g.edgeY),
          Paint()
            ..color = const Color(0xff173e60)
            ..strokeWidth = 1);
      canvas.drawCircle(
          Offset(c, g.centreY), 2.15, Paint()..color = const Color(0xff173e60));
    }
    if (a.view == 'cabin') {
      Path outline(double r, double v) => Path()
        ..moveTo(c - r, g.eyeY - v * .4)
        ..cubicTo(
            c - r, g.eyeY - v * .87, c - r * .6, g.eyeY - v, c, g.eyeY - v)
        ..cubicTo(c + r * .6, g.eyeY - v, c + r, g.eyeY - v * .87, c + r,
            g.eyeY - v * .4)
        ..lineTo(c + r, g.eyeY + v * .4)
        ..cubicTo(
            c + r, g.eyeY + v * .87, c + r * .6, g.eyeY + v, c, g.eyeY + v)
        ..cubicTo(c - r * .6, g.eyeY + v, c - r, g.eyeY + v * .87, c - r,
            g.eyeY + v * .4)
        ..close();
      final r = g.halfSpan;
      for (final layer in <(double, Color)>[
        (0, const Color(0xff203344)),
        (.016, const Color(0xff485867)),
        (.062, const Color(0xffb5c1ca)),
        (.095, const Color(0xff778897)),
        (.115, const Color(0xffcad2d7)),
        (.34, const Color(0xffdbe1e5)),
        (.37, const Color(0xff9aa7b0)),
        (.4, const Color(0xffc9d4dd))
      ]) {
        final mask = Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(bounds)
          ..addPath(
              outline(r * (1 + layer.$1), r * (1.4 + layer.$1)), Offset.zero);
        canvas.drawPath(mask, Paint()..color = layer.$2);
      }
    }
    if (a.view == 'pilot') {
      for (final post in <(double, double, double)>[
        (-36, .17, .052),
        (27, -.105, .036)
      ]) {
        final x = c + g.focal * math.tan(post.$1 * math.pi / 180),
            top = x + post.$2 * g.eyeY,
            bottom = x - post.$2 * (h - g.eyeY),
            t = w * post.$3;
        canvas.drawPath(
            Path()
              ..moveTo(top - t * .7, 0)
              ..lineTo(top + t * .7, 0)
              ..lineTo(bottom + t * .41, h)
              ..lineTo(bottom - t * .41, h)
              ..close(),
            Paint()
              ..shader = const LinearGradient(colors: [
                Color(0xff122132),
                Color(0xff435160),
                Color(0xff202e39)
              ]).createShader(Rect.fromLTWH(x - t, 0, 2 * t, h)));
      }
      canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(w, 0)
            ..lineTo(w, h * .15)
            ..lineTo(w * .78, h * .085)
            ..lineTo(w * .22, h * .108)
            ..lineTo(0, h * .175)
            ..close(),
          Paint()..color = const Color(0xff192731));
      canvas.drawPath(
          Path()
            ..moveTo(0, h)
            ..lineTo(0, h * .87)
            ..lineTo(w * .12, h * .81)
            ..quadraticBezierTo(w * .28, h * .78, w * .68, h * .79)
            ..lineTo(w * .9, h * .83)
            ..lineTo(w, h * .88)
            ..lineTo(w, h)
            ..close(),
          Paint()..color = const Color(0xff2c3b49));
      for (var i = 0; i < 4; i++) {
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(
                    w * (.225 + .166 * i), h * .91, w * .119, h * .10),
                const Radius.circular(4)),
            Paint()..color = const Color(0xff0a1b28));
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ObserverPainter oldDelegate) =>
      oldDelegate.a != a ||
      oldDelegate.eyeLevel != eyeLevel ||
      oldDelegate.chord != chord;
}
