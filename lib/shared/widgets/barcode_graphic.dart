import 'package:flutter/material.dart';

/// A deterministic barcode motif used as a functional brand element.
class BarcodeGraphic extends StatelessWidget {
  const BarcodeGraphic({
    super.key,
    this.color = const Color(0xFF101010),
    this.height = 64,
  });

  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _BarcodePainter(color)),
    );
  }
}

class _BarcodePainter extends CustomPainter {
  const _BarcodePainter(this.color);

  final Color color;

  static const _bars = <double>[
    2,
    1,
    3,
    1,
    1,
    2,
    4,
    1,
    2,
    1,
    3,
    2,
    1,
    1,
    4,
    2,
    2,
    1,
    3,
    1,
    2,
    4,
    1,
    1,
    3,
    2,
    1,
    4,
    1,
    2,
    2,
    3,
    1,
    1,
    4,
    2,
    1,
    3,
    2,
    1,
    2,
    4,
    1,
    3,
    1,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final units = _bars.fold<double>(0, (sum, bar) => sum + bar) + _bars.length;
    final unit = size.width / units;
    final paint = Paint()..color = color;
    var x = 0.0;
    for (var i = 0; i < _bars.length; i++) {
      final width = _bars[i] * unit;
      final inset = i % 9 == 0 ? size.height * .08 : 0.0;
      canvas.drawRect(
        Rect.fromLTWH(x, inset, width, size.height - inset),
        paint,
      );
      x += width + unit;
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter oldDelegate) =>
      oldDelegate.color != color;
}
