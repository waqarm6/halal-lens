import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// A compact, ownable mark built from the two ideas at the centre of the app:
/// a camera frame and a clear decision point.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 40,
    this.inverted = false,
    this.showBackground = true,
  });

  final double size;
  final bool inverted;
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = inverted ? colors.onAction : colors.action;

    return Semantics(
      label: 'Halal Lens',
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _BrandMarkPainter(
            foreground: foreground,
            background: showBackground
                ? (inverted ? colors.action : colors.softAction)
                : Colors.transparent,
          ),
        ),
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter({required this.foreground, required this.background});

  final Color foreground;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = Radius.circular(size.width * .28);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, radius),
      Paint()..color = background,
    );

    final stroke = Paint()
      ..color = foreground
      ..strokeWidth = size.width * .065
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final inset = size.width * .25;
    final arm = size.width * .16;

    final path = Path()
      ..moveTo(inset + arm, inset)
      ..lineTo(inset, inset)
      ..lineTo(inset, inset + arm)
      ..moveTo(size.width - inset - arm, inset)
      ..lineTo(size.width - inset, inset)
      ..lineTo(size.width - inset, inset + arm)
      ..moveTo(inset, size.height - inset - arm)
      ..lineTo(inset, size.height - inset)
      ..lineTo(inset + arm, size.height - inset)
      ..moveTo(size.width - inset - arm, size.height - inset)
      ..lineTo(size.width - inset, size.height - inset)
      ..lineTo(size.width - inset, size.height - inset - arm);
    canvas.drawPath(path, stroke);
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * .075,
      Paint()..color = foreground,
    );
  }

  @override
  bool shouldRepaint(covariant _BrandMarkPainter oldDelegate) =>
      oldDelegate.foreground != foreground ||
      oldDelegate.background != background;
}
