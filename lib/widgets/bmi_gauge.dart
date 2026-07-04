import 'dart:math' as math;
import 'package:flutter/material.dart';

class BmiGauge extends StatelessWidget {
  final double bmiValue;
  final Color categoryColor;
  final String categoryText;

  const BmiGauge({
    super.key,
    required this.bmiValue,
    required this.categoryColor,
    required this.categoryText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Animate the BMI value sweep from 10.0 to current value
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 10.0, end: bmiValue.clamp(10.0, 45.0)),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutBack,
      builder: (context, animatedValue, child) {
        return SizedBox(
          width: 240,
          height: 240,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(240, 240),
                painter: BmiGaugePainter(
                  bmi: animatedValue,
                  pointerColor: categoryColor,
                  trackBackgroundColor: colorScheme.surfaceContainerHighest.withAlpha(120),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'BMI SCORE',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant.withAlpha(150),
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    bmiValue.toStringAsFixed(1),
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                    decoration: BoxDecoration(
                      color: categoryColor.withAlpha(30),
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    child: Text(
                      categoryText.toUpperCase(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: categoryColor,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class BmiGaugePainter extends CustomPainter {
  final double bmi;
  final Color pointerColor;
  final Color trackBackgroundColor;

  BmiGaugePainter({
    required this.bmi,
    required this.pointerColor,
    required this.trackBackgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12.0;

    const startAngle = math.pi * 0.8;
    const sweepAngle = math.pi * 1.4;
    const strokeWidth = 14.0;

    // Draw background track
    final backgroundPaint = Paint()
      ..color = trackBackgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      backgroundPaint,
    );

    // Segment ranges: Underweight (10-18.5), Normal (18.5-25), Overweight (25-30), Obese (30-45)
    // Total range: 35.0 units
    const double minBmi = 10.0;
    const double maxBmi = 45.0;
    const double range = maxBmi - minBmi;

    final List<Map<String, dynamic>> segments = [
      {'start': 10.0, 'end': 18.5, 'color': Colors.lightBlue.shade400},
      {'start': 18.5, 'end': 25.0, 'color': Colors.green.shade400},
      {'start': 25.0, 'end': 30.0, 'color': Colors.orange.shade400},
      {'start': 30.0, 'end': 45.0, 'color': Colors.red.shade400},
    ];

    for (final seg in segments) {
      final segStart = seg['start'] as double;
      final segEnd = seg['end'] as double;
      final color = seg['color'] as Color;

      final startFrac = (segStart - minBmi) / range;
      final endFrac = (segEnd - minBmi) / range;

      final segStartAngle = startAngle + startFrac * sweepAngle;
      final segSweepAngle = (endFrac - startFrac) * sweepAngle;

      final segmentPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        // Only round outer edges
        ..strokeCap = (segStart == minBmi || segEnd == maxBmi)
            ? StrokeCap.round
            : StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        segStartAngle,
        segSweepAngle,
        false,
        segmentPaint,
      );
    }

    // Draw pointer indicator on the arc
    final double pointerFrac = (bmi.clamp(minBmi, maxBmi) - minBmi) / range;
    final double pointerAngle = startAngle + pointerFrac * sweepAngle;

    final pointerX = center.dx + radius * math.cos(pointerAngle);
    final pointerY = center.dy + radius * math.sin(pointerAngle);
    final pointerCenter = Offset(pointerX, pointerY);

    // Glow shadow for the pointer
    final shadowPaint = Paint()
      ..color = pointerColor.withAlpha(80)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);
    canvas.drawCircle(pointerCenter, 14.0, shadowPaint);

    // Outer circle
    final outerPointerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pointerCenter, 10.0, outerPointerPaint);

    // Inner circle matching category color
    final innerPointerPaint = Paint()
      ..color = pointerColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pointerCenter, 6.0, innerPointerPaint);
  }

  @override
  bool shouldRepaint(covariant BmiGaugePainter oldDelegate) {
    return oldDelegate.bmi != bmi ||
        oldDelegate.pointerColor != pointerColor ||
        oldDelegate.trackBackgroundColor != trackBackgroundColor;
  }
}
