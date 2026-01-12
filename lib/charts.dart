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
      return const SizedBox(height: 120, child: Center(child: Text('Log a few days to see trigger risk bars.')));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 10, height: 10, color: const Color(0xFFD84315)),
        const SizedBox(width: 4),
        const Text('higher attack risk with trigger', style: TextStyle(fontSize: 11, color: Color(0xFF546E7A))),
        const SizedBox(width: 12),
        Container(width: 10, height: 10, color: const Color(0xFF2E7D32)),
        const SizedBox(width: 4),
        const Text('lower risk', style: TextStyle(fontSize: 11, color: Color(0xFF546E7A))),
      ]),
      const SizedBox(height: 8),
      SizedBox(
        height: shown.length * 34.0 + 20,
        child: CustomPaint(painter: _TriggerBarsPainter(shown), child: const SizedBox.expand()),
      ),
    ]);
  }
}

class _TriggerBarsPainter extends CustomPainter {
  _TriggerBarsPainter(this.items);

  final List<TriggerInsight> items;

  @override
  void paint(Canvas canvas, Size size) {
    final labelWidth = math.min(132.0, size.width * 0.42);
    final valueWidth = 46.0;
    final chartWidth = math.max(40.0, size.width - labelWidth - valueWidth - 8);
    final midX = labelWidth + chartWidth / 2;
    final axisPaint = Paint()..color = const Color(0xFFB0BEC5)..strokeWidth = 1;
    canvas.drawLine(Offset(midX, 4), Offset(midX, items.length * 34.0 + 4), axisPaint);
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final y = 12.0 + i * 34.0;
      final label = _text(item.trigger + (item.reliable ? '' : ' *'), 11, item.reliable ? const Color(0xFF263238) : const Color(0xFF78909C));
      label.layout(maxWidth: labelWidth - 8);
      label.paint(canvas, Offset(0, y - 1));
      final delta = item.riskDelta.clamp(-1.0, 1.0).toDouble();
      final barWidth = delta.abs() * (chartWidth / 2);
      final rect = delta >= 0 ? Rect.fromLTWH(midX, y, barWidth, 16) : Rect.fromLTWH(midX - barWidth, y, barWidth, 16);
      final barPaint = Paint()..color = (delta >= 0 ? const Color(0xFFD84315) : const Color(0xFF2E7D32)).withOpacity(item.reliable ? 1.0 : 0.45);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)), barPaint);
      final valueText = (delta >= 0 ? '+' : '') + (delta * 100).toStringAsFixed(0) + '%';
      final value = _text(valueText, 10, const Color(0xFF546E7A));
      value.layout();
      value.paint(canvas, Offset(midX + chartWidth / 2 + 6, y + 1));
    }
  }

  TextPainter _text(String value, double size, Color color) => TextPainter(
        text: TextSpan(text: value, style: TextStyle(fontSize: size, color: color, fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr,
      );

  @override
  bool shouldRepaint(covariant _TriggerBarsPainter oldDelegate) => oldDelegate.items != items;
}