import 'package:flutter/rendering.dart';

import 'pixel_sprite.dart';
import 'plant_palette.dart';
import 'plant_scene.dart';

/// 합성된 [PixelGrid]를 칠한다.
///
/// 칸 크기는 가능하면 정수로 맞춰 픽셀이 번지지 않게 하고, 남는 공간은
/// 가운데 정렬한다.
class PlantPainter extends CustomPainter {
  const PlantPainter({required this.grid, required this.palette});

  final PixelGrid grid;
  final PlantPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final fit = size.shortestSide / grid.width;
    if (fit <= 0) return;
    final cell = fit >= 1 ? fit.floorToDouble() : fit;
    final ox = ((size.width - cell * grid.width) / 2).roundToDouble();
    final oy = ((size.height - cell * grid.height) / 2).roundToDouble();

    final paints = <PixelRole, Paint>{};
    for (var y = 0; y < grid.height; y++) {
      for (var x = 0; x < grid.width; x++) {
        final role = grid[(x, y)];
        if (role == null) continue;
        final paint = paints.putIfAbsent(
          role,
          () => Paint()
            ..color = palette.colorOf(role)
            ..isAntiAlias = false,
        );
        canvas.drawRect(
          Rect.fromLTWH(ox + x * cell, oy + y * cell, cell, cell),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PlantPainter old) =>
      !identical(old.grid, grid) || old.palette != palette;
}
