import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../../../config/forest_palette.dart';
import '../../../config/ui_config.dart';

class ForestGrassTuft {
  static void paint(Canvas canvas, Offset base, Random random) {
    final paint = Paint()
      ..color = ForestPalette.canopyBright.withValues(alpha: AppOpacity.overlay)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (int blade = 0; blade < 3; blade++) {
      final angle =
          -pi / 2 + (blade - 1) * 0.4 + (random.nextDouble() - 0.5) * 0.2;
      final length = 8 + random.nextDouble() * 7;
      final tip = base + Offset(cos(angle), sin(angle)) * length;
      canvas.drawLine(base, tip, paint);
    }
  }
}
