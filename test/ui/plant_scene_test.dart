import 'package:debuggarden/domain/plant_traits.dart';
import 'package:debuggarden/ui/painter/overlays.dart';
import 'package:debuggarden/ui/painter/pixel_sprite.dart';
import 'package:debuggarden/ui/painter/plant_palette.dart';
import 'package:debuggarden/ui/painter/plant_scene.dart';
import 'package:debuggarden/ui/painter/sprites.dart';
import 'package:flutter_test/flutter_test.dart';

int count(PixelGrid g, PixelRole role) {
  var n = 0;
  for (var y = 0; y < g.height; y++) {
    for (var x = 0; x < g.width; x++) {
      if (g[(x, y)] == role) n++;
    }
  }
  return n;
}

/// 가운데 열에서 위에서 처음 만나는 칸의 행 (머리 꼭대기).
int topRowAtCenter(PixelGrid g) {
  final x = g.width ~/ 2;
  for (var y = 0; y < g.height; y++) {
    if (g[(x, y)] != null) return y;
  }
  return -1;
}

PixelGrid scene({
  GrowthStage stage = GrowthStage.adult,
  Condition condition = Condition.normal,
  StarAdornment star = StarAdornment.none,
  int vines = 1,
  AgeMark age = AgeMark.none,
  int frame = 0,
}) => composeScene(
  PlantAppearance(
    stage: stage,
    condition: condition,
    starAdornment: star,
    vineCount: vines,
    ageMark: age,
  ),
  frame: frame,
);

void main() {
  test('모든 조합이 예외 없이 합성된다', () {
    for (final s in GrowthStage.values) {
      for (final c in Condition.values) {
        for (final a in StarAdornment.values) {
          for (final m in AgeMark.values) {
            for (final v in [1, 2, 3]) {
              for (var f = 0; f < sceneFrameCount; f++) {
                final g = scene(
                  stage: s,
                  condition: c,
                  star: a,
                  vines: v,
                  age: m,
                  frame: f,
                );
                expect(g.width, canvasSize);
              }
            }
          }
        }
      }
    }
  });

  group('컨디션', () {
    for (final s in GrowthStage.values.skip(2)) {
      test('${s.name}: 처짐은 흰자가 줄고, 시듦은 흰자·눈동자가 없다', () {
        final normal = count(scene(stage: s), PixelRole.eyeWhite);
        final droopy = count(
          scene(stage: s, condition: Condition.droopy),
          PixelRole.eyeWhite,
        );
        final withered = scene(stage: s, condition: Condition.withered);
        expect(droopy, lessThan(normal));
        expect(droopy, greaterThan(0));
        expect(count(withered, PixelRole.eyeWhite), 0);
        expect(count(withered, PixelRole.pupil), 0);
      });

      test('${s.name}: 처짐 1칸, 시듦 2칸 머리가 내려간다', () {
        final base = topRowAtCenter(scene(stage: s));
        expect(
          topRowAtCenter(scene(stage: s, condition: Condition.droopy)),
          base + 1,
        );
        expect(
          topRowAtCenter(scene(stage: s, condition: Condition.withered)),
          base + 2,
        );
      });
    }

    test('활기참에만 벌레가 있다', () {
      for (final c in Condition.values) {
        final bugs = count(scene(condition: c), PixelRole.bug);
        expect(bugs > 0, c == Condition.lively, reason: c.name);
      }
    });

    test('활기참은 프레임마다 모습이 바뀐다', () {
      final frames = {
        for (var f = 0; f < sceneFrameCount; f++)
          scene(condition: Condition.lively, frame: f).toRows().join('\n'),
      };
      expect(frames.length, greaterThan(1));
    });

    test('보통은 프레임과 무관하게 같다', () {
      final frames = {
        for (var f = 0; f < sceneFrameCount; f++)
          scene(frame: f).toRows().join('\n'),
      };
      expect(frames.length, 1);
    });

    for (final s in GrowthStage.values.skip(1)) {
      test('${s.name}: 머리가 들려도 머리와 줄기 사이에 틈이 없다', () {
        final upFrame = livelyBob.indexWhere((d) => d < 0);
        final g = scene(stage: s, condition: Condition.lively, frame: upFrame);
        final x = g.width ~/ 2;
        final top = topRowAtCenter(g);
        for (var y = top; y <= plantBaselineRow; y++) {
          expect(g[(x, y)], isNotNull, reason: '($x, $y) 비어 있음');
        }
      });
    }

    test('팔레트: 활기참·보통은 그대로, 처짐·시듦은 몸 색이 바랜다', () {
      final p = paletteFor(Breed.basic);
      expect(identical(p.forCondition(Condition.lively), p), isTrue);
      expect(identical(p.forCondition(Condition.normal), p), isTrue);
      expect(p.forCondition(Condition.droopy).body, isNot(p.body));
      expect(p.forCondition(Condition.withered).body, isNot(p.body));
    });
  });

  group('스타 장식', () {
    test('단계별로 누적된다', () {
      for (final a in StarAdornment.values) {
        final g = scene(star: a);
        final i = a.index;
        expect(count(g, PixelRole.petal) > 0, i >= 1, reason: a.name);
        expect(count(g, PixelRole.flowerCenter) > 0, i >= 2, reason: a.name);
        expect(count(g, PixelRole.pollen) > 0, i >= 3, reason: a.name);
        expect(count(g, PixelRole.aura) > 0, i >= 4, reason: a.name);
      }
    });

    test('오라는 흙 위에만 생긴다', () {
      final g = scene(star: StarAdornment.goldenAura);
      final soilTop = canvasSize - soilSprite.height;
      for (var y = soilTop; y < canvasSize; y++) {
        for (var x = 0; x < canvasSize; x++) {
          expect(g[(x, y)], isNot(PixelRole.aura));
        }
      }
    });
  });

  group('덩굴', () {
    test('개수가 늘수록 덩굴 픽셀이 늘어난다', () {
      // 작은 단계에서 비교해야 식물에 가리지 않는다.
      int vinePixels(int n) =>
          count(scene(stage: GrowthStage.seed, vines: n), PixelRole.bodyDark);
      expect(vinePixels(2), greaterThan(vinePixels(1)));
      expect(vinePixels(3), greaterThan(vinePixels(2)));
    });

    test('덩굴 자리는 3개 준비돼 있다', () {
      expect(vineSlots.length, 3);
    });
  });

  group('계정 나이', () {
    test('이끼는 1년 이상, 뿌리는 5년 이상', () {
      for (final a in AgeMark.values) {
        final g = scene(age: a);
        expect(count(g, PixelRole.moss) > 0, a != AgeMark.none, reason: a.name);
        expect(
          count(g, PixelRole.root) > 0,
          a == AgeMark.thickRoots,
          reason: a.name,
        );
      }
    });
  });

  group('오버레이 스프라이트', () {
    final sprites = {
      'bud': budSprite,
      'flower': flowerSprite,
      'sparkle': sparkleSprite,
      'vine': vineSprite,
      'shortVine': shortVineSprite,
      'moss': mossSprite,
      'roots': rootsSprite,
      for (var i = 0; i < bugFrames.length; i++) 'bug$i': bugFrames[i],
    };
    sprites.forEach((name, s) {
      test('$name: 행 길이가 같고 알려진 문자만 쓴다', () {
        for (final row in s.rows) {
          expect(row.length, s.width, reason: '"$row"');
          for (final ch in row.split('')) {
            expect(
              ch == transparentCode || PixelRole.fromCode(ch) != null,
              isTrue,
              reason: ch,
            );
          }
        }
      });
    });

    test('모든 단계에 기준점이 있고 headRows가 범위 안이다', () {
      for (final s in GrowthStage.values) {
        final spec = specFor(s);
        expect(spec.headRows, inInclusiveRange(1, spec.sprite.height));
      }
    });
  });

  test('PlantAppearance.fromTraits는 속성을 그대로 옮긴다', () {
    const t = PlantTraits(
      stage: GrowthStage.adult,
      stageApproximate: false,
      condition: Condition.droopy,
      conditionUnknown: false,
      starAdornment: StarAdornment.flower,
      vineCount: 2,
      ageMark: AgeMark.moss,
      breed: Breed.rust,
      rarity: Rarity.epic,
      rarityScore: 50,
    );
    final look = PlantAppearance.fromTraits(t);
    expect(look.stage, t.stage);
    expect(look.condition, t.condition);
    expect(look.starAdornment, t.starAdornment);
    expect(look.vineCount, t.vineCount);
    expect(look.ageMark, t.ageMark);
    expect(look.breed, t.breed);
  });
}
