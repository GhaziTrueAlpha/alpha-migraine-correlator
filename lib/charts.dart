import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'correlation.dart';

class TriggerBarChart extends StatelessWidget {
  const TriggerBarChart({super.key, required this.insights});

  final List<TriggerInsight> insights;

  @override
  Widget build(BuildContext context) {
    final shown = insights.where((i) => i.exposedDays > 0).take(6).toList();
    if (shown.isEmpty) {
      return const SizedBox(height: 120, child: Center(child: Text('Log a few days to see trigger bars.')));
    }
    return SizedBox(
      height: shown.length * 34.0 + 20,
      child: CustomPaint(painter: _TriggerBarsPainter(shown), child: const SizedBox.expand()),
    );
  }
}

class _TriggerBarsPainter extends CustomPainter {
  _TriggerBarsPainter(this.items);

  final List<TriggerInsight> items;

  @override
  void paint(Canvas canvas, Size size) {
    final labelWidth = math.min(132.0, size.width * 0.42);
    final chartWidth = math.max(40.0, size.width - labelWidth - 44);
    final midX = labelWidth + chartWidth / 2;
    canvas.drawLine(Offset(midX, 8), Offset(midX, items.length * 34.0 + 8), Paint()..color = const Color(0xFFB0BEC5)..strokeWidth = 1);
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final y = 14.0 + i * 34.0;
      final label = _text(item.trigger, 11, const Color(0xFF263238));
      label.layout(maxWidth: labelWidth - 8);
      label.paint(canvas, Offset(0, y - 2));
      final delta = item.riskDelta.clamp(-1.0, 1.0).toDouble();
      final barWidth = delta.abs() * (chartWidth / 2);
      final rect = delta >= 0 ? Rect.fromLTWH(midX, y, barWidth, 14) : Rect.fromLTWH(midX - barWidth, y, barWidth, 14);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)), Paint()..color = delta >= 0 ? const Color(0xFFD84315) : const Color(0xFF2E7D32));
    }
  }

  TextPainter _text(String value, double size, Color color) => TextPainter(
        text: TextSpan(text: value, style: TextStyle(fontSize: size, color: color, fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr,
      );

  @override
  bool shouldRepaint(covariant _TriggerBarsPainter oldDelegate) => oldDelegate.items != items;
}