// 단계·컨디션·외형 속성을 32×32 역할 격자 하나로 합성한다. 순수 Dart.

import '../../domain/plant_traits.dart';
import 'overlays.dart';
import 'pixel_sprite.dart';
import 'sprites.dart';

/// 그림에 필요한 속성만 모은 값. [PlantTraits]에서 만들거나 갤러리에서 직접 만든다.
class PlantAppearance {
  const PlantAppearance({
    required this.stage,
    this.breed = Breed.basic,
    this.condition = Condition.normal,
    this.starAdornment = StarAdornment.none,
    this.vineCount = 1,
    this.ageMark = AgeMark.none,
  });

  factory PlantAppearance.fromTraits(PlantTraits t) => PlantAppearance(
    stage: t.stage,
    breed: t.breed,
    condition: t.condition,
    starAdornment: t.starAdornment,
    vineCount: t.vineCount,
    ageMark: t.ageMark,
  );

  final GrowthStage stage;
  final Breed breed;
  final Condition condition;
  final StarAdornment starAdornment;
  final int vineCount;
  final AgeMark ageMark;

  /// 움직임이 있는 모습인지.
  bool get animated => condition == Condition.lively;
}

/// 애니메이션 프레임 수. 활기참일 때만 프레임이 바뀐다.
const int sceneFrameCount = 4;

/// 활기참: 프레임별 머리 높이 변화 (음수 = 위로).
const List<int> livelyBob = [0, 0, -1, -1];

/// 컨디션별 머리가 처지는 칸 수.
int headDroop(Condition c) => switch (c) {
  Condition.lively || Condition.normal => 0,
  Condition.droopy => 1,
  Condition.withered => 2,
};

/// 역할 격자. null은 투명.
class PixelGrid {
  PixelGrid(this.width, this.height)
    : _cells = List<PixelRole?>.filled(width * height, null);

  final int width;
  final int height;
  final List<PixelRole?> _cells;

  bool contains(int x, int y) => x >= 0 && y >= 0 && x < width && y < height;

  PixelRole? operator [](GridPoint p) =>
      contains(p.$1, p.$2) ? _cells[p.$2 * width + p.$1] : null;

  void set(int x, int y, PixelRole role) {
    if (contains(x, y)) _cells[y * width + x] = role;
  }

  /// [sprite]를 찍고, 찍힌 칸을 [mask]에 기록한다. 캔버스 밖은 잘린다.
  void stamp(
    PixelSprite sprite,
    int left,
    int top, {
    Set<GridPoint>? mask,
    int fromRow = 0,
    int? toRow,
  }) {
    final end = toRow ?? sprite.height;
    for (var y = fromRow; y < end; y++) {
      final row = sprite.rows[y];
      for (var x = 0; x < row.length; x++) {
        final role = PixelRole.fromCode(row[x]);
        if (role == null) continue;
        final gx = left + x, gy = top + y;
        if (!contains(gx, gy)) continue;
        set(gx, gy, role);
        mask?.add((gx, gy));
      }
    }
  }

  /// 디버그·테스트용: 문자 격자로 되돌린다.
  List<String> toRows() => [
    for (var y = 0; y < height; y++)
      [
        for (var x = 0; x < width; x++)
          _cells[y * width + x]?.code ?? transparentCode,
      ].join(),
  ];
}

/// [look]을 [frame]번째 프레임으로 합성한다.
PixelGrid composeScene(PlantAppearance look, {int frame = 0}) {
  final grid = PixelGrid(canvasSize, canvasSize);
  final plantMask = <GridPoint>{};
  final f = frame % sceneFrameCount;

  // 1) 흙, 이끼, 뿌리
  grid.stamp(soilSprite, 0, canvasSize - soilSprite.height);
  if (look.ageMark.index >= AgeMark.moss.index) {
    grid.stamp(mossSprite, 0, canvasSize - soilSprite.height - 2);
  }
  if (look.ageMark == AgeMark.thickRoots) {
    grid.stamp(rootsSprite, 0, canvasSize - rootsSprite.height);
  }

  // 2) 덩굴 (식물 뒤)
  final vines = look.vineCount.clamp(0, vineSlots.length);
  for (var i = 0; i < vines; i++) {
    final (sprite, left) = vineSlots[i];
    final bottom = canvasSize - soilSprite.height - 1;
    grid.stamp(sprite, left, bottom - sprite.height + 1);
  }

  // 3) 식물: 몸 → (까딱일 때) 줄기 연장 → 머리
  final spec = specFor(look.stage);
  final sprite = switch (look.condition) {
    Condition.droopy => halfCloseEyes(spec.sprite),
    Condition.withered => closeEyes(spec.sprite),
    _ => spec.sprite,
  };
  final left = (canvasSize - sprite.width) ~/ 2;
  final top = plantBaselineRow - sprite.height + 1;
  final shift = headDroop(look.condition) + (look.animated ? livelyBob[f] : 0);

  grid.stamp(sprite, left, top, fromRow: spec.headRows, mask: plantMask);
  if (shift < 0 && spec.headRows < sprite.height) {
    final neck = neckRow(sprite, spec.headRows);
    for (var k = 1; k <= -shift; k++) {
      grid.stamp(neck, left, top + spec.headRows - k, mask: plantMask);
    }
  }
  grid.stamp(sprite, left, top + shift, toRow: spec.headRows, mask: plantMask);

  // 4) 꽃 (머리를 따라 움직인다)
  final (fx, fy) = spec.flower;
  final flowerX = left + fx, flowerY = top + fy + shift;
  switch (look.starAdornment) {
    case StarAdornment.none:
      break;
    case StarAdornment.bud:
      _stampCentered(grid, budSprite, flowerX, flowerY, plantMask);
    case StarAdornment.flower ||
        StarAdornment.flowerWithPollen ||
        StarAdornment.goldenAura:
      _stampCentered(grid, flowerSprite, flowerX, flowerY, plantMask);
  }
  if (look.starAdornment.index >= StarAdornment.flowerWithPollen.index) {
    for (final (dx, dy) in pollenOffsets) {
      grid.set(flowerX + dx, flowerY + dy, PixelRole.pollen);
    }
  }

  // 5) 황금 오라: 식물 외곽 바로 바깥 빈칸 + 반짝이
  if (look.starAdornment == StarAdornment.goldenAura) {
    final soilTop = canvasSize - soilSprite.height;
    final ring = <GridPoint>{};
    for (final (x, y) in plantMask) {
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          final p = (x + dx, y + dy);
          if (p.$2 < soilTop && grid.contains(p.$1, p.$2) && grid[p] == null) {
            ring.add(p);
          }
        }
      }
    }
    for (final (x, y) in ring) {
      grid.set(x, y, PixelRole.aura);
    }
    for (final (x, y) in sparklePoints) {
      _stampCentered(grid, sparkleSprite, x, y, null, onlyEmpty: true);
    }
  }

  // 6) 활기참: 입 옆을 맴도는 벌레
  if (look.animated) {
    final (bx, by) = spec.bug;
    final (dx, dy) = bugPath[f % bugPath.length];
    final bug = bugFrames[f % bugFrames.length];
    grid.stamp(bug, left + bx + dx - 1, top + by + shift + dy);
  }

  return grid;
}

void _stampCentered(
  PixelGrid grid,
  PixelSprite sprite,
  int cx,
  int cy,
  Set<GridPoint>? mask, {
  bool onlyEmpty = false,
}) {
  final left = cx - sprite.width ~/ 2, top = cy - sprite.height ~/ 2;
  if (!onlyEmpty) {
    grid.stamp(sprite, left, top, mask: mask);
    return;
  }
  for (var y = 0; y < sprite.height; y++) {
    for (var x = 0; x < sprite.width; x++) {
      final role = PixelRole.fromCode(sprite.rows[y][x]);
      if (role != null && grid[(left + x, top + y)] == null) {
        grid.set(left + x, top + y, role);
      }
    }
  }
}

bool _isEye(String c) =>
    c == PixelRole.eyeWhite.code || c == PixelRole.pupil.code;

/// 눈을 반쯤 감긴다: 흰자가 있는 열마다 맨 위 눈 픽셀을 눈꺼풀(몸 어두움)로.
PixelSprite halfCloseEyes(PixelSprite s) {
  final rows = [for (final r in s.rows) r.split('')];
  for (var x = 0; x < s.width; x++) {
    final eyeRows = [
      for (var y = 0; y < s.height; y++)
        if (_isEye(rows[y][x])) y,
    ];
    final hasWhite = eyeRows.any((y) => rows[y][x] == PixelRole.eyeWhite.code);
    if (eyeRows.length >= 2 && hasWhite) {
      rows[eyeRows.first][x] = PixelRole.bodyDark.code;
    }
  }
  return PixelSprite([for (final r in rows) r.join()]);
}

/// 눈을 감긴다: 눈 픽셀을 몸 색으로 덮고, 열마다 맨 아래만 선으로 남긴다.
PixelSprite closeEyes(PixelSprite s) {
  final rows = [for (final r in s.rows) r.split('')];
  for (var x = 0; x < s.width; x++) {
    final eyeRows = [
      for (var y = 0; y < s.height; y++)
        if (_isEye(rows[y][x])) y,
    ];
    if (eyeRows.isEmpty) continue;
    for (final y in eyeRows) {
      rows[y][x] = PixelRole.body.code;
    }
    rows[eyeRows.last][x] = PixelRole.outline.code;
  }
  return PixelSprite([for (final r in rows) r.join()]);
}

/// 머리가 위로 들릴 때 생기는 틈을 메울 한 줄: 머리 아랫줄 폭 안의 줄기 픽셀만.
PixelSprite neckRow(PixelSprite s, int headRows) {
  final headBottom = s.rows[headRows - 1];
  final stemTop = s.rows[headRows];
  final first = headBottom.indexOf(RegExp(r'[^.]'));
  final last = headBottom.lastIndexOf(RegExp(r'[^.]'));
  return PixelSprite([
    [
      for (var x = 0; x < s.width; x++)
        (x >= first && x <= last) ? stemTop[x] : transparentCode,
    ].join(),
  ]);
}
