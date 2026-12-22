// 파비콘과 PWA 앱 아이콘을 스프라이트로 다시 만든다.
//
// 실행: flutter test tool/generate_icons.dart
// (앱과 같은 스프라이트·팔레트·painter로 그리려고 Flutter 테스트 러너를 쓴다.)
// 결과는 web/favicon.png, web/icons/*.png 를 덮어쓴다.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:debuggarden/domain/plant_traits.dart';
import 'package:debuggarden/ui/painter/overlays.dart';
import 'package:debuggarden/ui/painter/plant_painter.dart';
import 'package:debuggarden/ui/painter/plant_palette.dart';
import 'package:debuggarden/ui/painter/plant_scene.dart';
import 'package:debuggarden/ui/painter/sprites.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// 아이콘 배경 (앱 배경보다 조금 진한 연두).
const iconBackground = Color(0xFFE3F1E3);

/// 아이콘에 쓰는 장면: 꽃 핀 성체, 덩굴 2개, 보통 컨디션(벌레 없음).
const iconLook = PlantAppearance(
  stage: GrowthStage.adult,
  starAdornment: StarAdornment.flower,
  vineCount: 2,
);

/// 파비콘: 어린 파리지옥 머리만 16×16 격자에.
PixelGrid faviconGrid() {
  final spec = specFor(GrowthStage.youngFlytrap);
  const size = 16;
  final grid = PixelGrid(size, size);
  final left = (size - spec.sprite.width) ~/ 2;
  final top = (size - spec.headRows) ~/ 2;
  grid.stamp(spec.sprite, left, top, toRow: spec.headRows);
  return grid;
}

class _Icon {
  const _Icon(this.path, this.size, this.cell, {this.background});
  final String path;
  final int size;

  /// 격자 한 칸의 픽셀 수 (정수여야 번지지 않는다).
  final int cell;
  final Color? background;
}

Future<void> _render(WidgetTester tester, _Icon icon, PixelGrid grid) async {
  final key = GlobalKey();
  final art = (grid.width * icon.cell).toDouble();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: key,
          child: SizedBox.square(
            dimension: icon.size.toDouble(),
            child: ColoredBox(
              color: icon.background ?? const Color(0x00000000),
              child: Center(
                child: SizedBox.square(
                  dimension: art,
                  child: CustomPaint(
                    painter: PlantPainter(
                      grid: grid,
                      palette: paletteFor(Breed.basic),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File(icon.path).writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('아이콘 생성', (tester) async {
    tester.view.physicalSize = const Size(600, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // 파비콘: 16칸 × 2px = 32px, 투명 배경.
    await _render(tester, const _Icon('web/favicon.png', 32, 2), faviconGrid());

    final scene = composeScene(iconLook);
    assert(scene.width == canvasSize);
    // 일반 아이콘: 가장자리에 여백을 조금 둔다. 32칸 × 5px = 160 / 192.
    // maskable: 원형으로 잘려도 보이게 안전 영역(가운데 80%) 안에 작게.
    const icons = [
      _Icon('web/icons/Icon-192.png', 192, 5, background: iconBackground),
      _Icon('web/icons/Icon-512.png', 512, 14, background: iconBackground),
      _Icon(
        'web/icons/Icon-maskable-192.png',
        192,
        4,
        background: iconBackground,
      ),
      _Icon(
        'web/icons/Icon-maskable-512.png',
        512,
        11,
        background: iconBackground,
      ),
    ];
    for (final icon in icons) {
      await _render(tester, icon, scene);
    }
  });
}
