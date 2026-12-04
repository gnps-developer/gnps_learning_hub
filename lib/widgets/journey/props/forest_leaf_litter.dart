import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../../../config/forest_palette.dart';
import '../../../config/ui_config.dart';

class ForestLeafLitter {
  static const _colors = [
    ForestPalette.leafGold,
    ForestPalette.leafOrange,
    ForestPalette.leafRust,
    ForestPalette.leafGreen,
  ];

  static void paint(Canvas canvas, Offset point, Random random) {
    final paint = Paint()
      ..color = _colors[random.nextInt(_colors.length)]
          .withValues(alpha: AppOpacity.threeQuarter);
    canvas.save();
    canvas.translate(point.dx, point.dy);
    canvas.rotate(random.nextDouble() * pi);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 7, height: 4),
      paint,
    );
    canvas.restore();
  }
}
