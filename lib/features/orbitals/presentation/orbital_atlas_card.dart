import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/chemverse_theme.dart';

enum OrbitalShape2D { s, px, py, dxy, dx2y2, dz2, fProjection }

class OrbitalAtlasCard extends StatefulWidget {
  const OrbitalAtlasCard({required this.isPersian, super.key});
  final bool isPersian;

  @override
  State<OrbitalAtlasCard> createState() => _OrbitalAtlasCardState();
}

class _OrbitalAtlasCardState extends State<OrbitalAtlasCard> {
  OrbitalShape2D _selected = OrbitalShape2D.px;

  String _label(OrbitalShape2D shape) {
    if (!widget.isPersian) {
      return switch (shape) {
        OrbitalShape2D.s => 's orbital',
        OrbitalShape2D.px => 'pₓ orbital',
        OrbitalShape2D.py => 'pᵧ orbital',
        OrbitalShape2D.dxy => 'dₓᵧ orbital',
        OrbitalShape2D.dx2y2 => 'dₓ²₋ᵧ² orbital',
        OrbitalShape2D.dz2 => 'd_z² projection',
        OrbitalShape2D.fProjection => 'f-orbital projection',
      };
    }
    return switch (shape) {
      OrbitalShape2D.s => 'اوربیتال s',
      OrbitalShape2D.px => 'اوربیتال pₓ',
      OrbitalShape2D.py => 'اوربیتال pᵧ',
      OrbitalShape2D.dxy => 'اوربیتال dₓᵧ',
      OrbitalShape2D.dx2y2 => 'اوربیتال dₓ²₋ᵧ²',
      OrbitalShape2D.dz2 => 'نمای دوبعدی d_z²',
      OrbitalShape2D.fProjection => 'تصویر شماتیک اوربیتال f',
    };
  }

  @override
  Widget build(BuildContext context) {
    final isPersian = widget.isPersian;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<OrbitalShape2D>(
              value: _selected,
              isExpanded: true,
              decoration: InputDecoration(
                isDense: true,
                labelText: isPersian ? 'نوع اوربیتال' : 'Orbital type',
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final shape in OrbitalShape2D.values)
                  DropdownMenuItem(
                    value: shape,
                    child: Text(_label(shape)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _selected = value);
              },
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              height: 220,
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: CustomPaint(
                painter: _OrbitalPainter(
                  shape: _selected,
                  positive: ChemverseTheme.cyan,
                  negative: ChemverseTheme.violet,
                  axisColor: Theme.of(context).hintColor.withValues(alpha: 0.24),
                ),
              ),
            ),
            const SizedBox(height: 9),
            Text(
              isPersian
                  ? 'این تصویر، شماتیک دوبعدیِ شکل زاویه‌ای اوربیتال است؛ مرز واقعی ابر الکترونی، تابع موج محاسبه‌شده یا آرایش الکترونی عنصر انتخاب‌شده نیست. فرافکنی d_z² و f به‌ویژه ساده‌سازی شده‌اند.'
                  : 'This is a 2D schematic of angular orbital shape, not a physical boundary, computed wavefunction, or the electron configuration of the selected element. The d_z² and f projections are especially simplified.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).hintColor,
                    height: 1.4,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrbitalPainter extends CustomPainter {
  const _OrbitalPainter({
    required this.shape,
    required this.positive,
    required this.negative,
    required this.axisColor,
  });

  final OrbitalShape2D shape;
  final Color positive;
  final Color negative;
  final Color axisColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final axis = Paint()
      ..color = axisColor
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(20, center.dy), Offset(size.width - 20, center.dy), axis);
    canvas.drawLine(Offset(center.dx, 16), Offset(center.dx, size.height - 16), axis);

    switch (shape) {
      case OrbitalShape2D.s:
        final radius = math.min(size.width, size.height) * 0.25;
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..shader = RadialGradient(
              colors: [positive.withValues(alpha: 0.72), positive.withValues(alpha: 0.28), positive.withValues(alpha: 0.05)],
            ).createShader(Rect.fromCircle(center: center, radius: radius)),
        );
        canvas.drawCircle(center, radius, Paint()..color = positive.withValues(alpha: 0.7)..style = PaintingStyle.stroke..strokeWidth = 1.5);
        break;
      case OrbitalShape2D.px:
        _drawPair(canvas, center, 0);
        break;
      case OrbitalShape2D.py:
        _drawPair(canvas, center, math.pi / 2);
        break;
      case OrbitalShape2D.dxy:
        _drawFourLobes(canvas, center, math.pi / 4);
        break;
      case OrbitalShape2D.dx2y2:
        _drawFourLobes(canvas, center, 0);
        break;
      case OrbitalShape2D.dz2:
        _drawDz2(canvas, center);
        break;
      case OrbitalShape2D.fProjection:
        _drawSixLobes(canvas, center);
        break;
    }

    final nucleus = Paint()..color = ThemeColor.center;
    canvas.drawCircle(center, 3.2, nucleus);
  }

  void _drawPair(Canvas canvas, Offset center, double angle) {
    _drawLobe(canvas, center, angle, positive);
    _drawLobe(canvas, center, angle + math.pi, negative);
  }

  void _drawFourLobes(Canvas canvas, Offset center, double startAngle) {
    for (var index = 0; index < 4; index++) {
      _drawLobe(
        canvas,
        center,
        startAngle + index * math.pi / 2,
        index.isEven ? positive : negative,
        length: 51,
        width: 29,
      );
    }
  }

  void _drawSixLobes(Canvas canvas, Offset center) {
    for (var index = 0; index < 6; index++) {
      _drawLobe(
        canvas,
        center,
        index * math.pi / 3,
        index.isEven ? positive : negative,
        length: 43,
        width: 24,
      );
    }
  }

  void _drawLobe(
    Canvas canvas,
    Offset center,
    double angle,
    Color color, {
    double length = 66,
    double width = 38,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(0, 0)
      ..cubicTo(length * 0.18, -width * 0.75, length * 0.82, -width * 0.75, length, 0)
      ..cubicTo(length * 0.82, width * 0.75, length * 0.18, width * 0.75, 0, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.56));
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.86)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.restore();
  }

  void _drawDz2(Canvas canvas, Offset center) {
    _drawLobe(canvas, center, -math.pi / 2, positive, length: 60, width: 30);
    _drawLobe(canvas, center, math.pi / 2, negative, length: 60, width: 30);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 86, height: 27),
      Paint()
        ..color = positive.withValues(alpha: 0.52)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11,
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitalPainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.positive != positive ||
      oldDelegate.negative != negative ||
      oldDelegate.axisColor != axisColor;
}

abstract final class ThemeColor {
  static const Color center = Color(0xFFE9F2FF);
}
