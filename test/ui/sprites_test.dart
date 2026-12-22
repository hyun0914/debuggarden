import 'package:debuggarden/domain/plant_traits.dart';
import 'package:debuggarden/ui/painter/pixel_sprite.dart';
import 'package:debuggarden/ui/painter/plant_palette.dart';
import 'package:debuggarden/ui/painter/sprites.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final all = {
    'soil': soilSprite,
    for (final s in GrowthStage.values) s.name: spriteForStage(s),
  };

  group('스프라이트 격자', () {
    all.forEach((name, sprite) {
      test('$name: 모든 행 길이가 같다', () {
        for (final row in sprite.rows) {
          expect(row.length, sprite.width, reason: '"$row"');
        }
      });

      test('$name: 알려진 문자만 쓴다', () {
        for (final ch in sprite.rows.join().split('')) {
          expect(
            ch == transparentCode || PixelRole.fromCode(ch) != null,
            isTrue,
            reason: '모르는 문자 "$ch"',
          );
        }
      });

      test('$name: 캔버스 안에 들어간다', () {
        expect(sprite.width, lessThanOrEqualTo(canvasSize));
        expect(sprite.height, lessThanOrEqualTo(plantBaselineRow + 1));
      });
    });

    test('흙은 캔버스 너비 전체, 3줄', () {
      expect(soilSprite.width, canvasSize);
      expect(soilSprite.height, 3);
    });

    test('식물 스프라이트에는 흙 색이 없다', () {
      for (final s in GrowthStage.values) {
        final text = spriteForStage(s).rows.join();
        expect(text.contains(PixelRole.soil.code), isFalse, reason: s.name);
        expect(text.contains(PixelRole.soilDark.code), isFalse, reason: s.name);
      }
    });

    test('단계가 오를수록 작아지지 않는다', () {
      for (var i = 1; i < GrowthStage.values.length; i++) {
        final prev = spriteForStage(GrowthStage.values[i - 1]);
        final cur = spriteForStage(GrowthStage.values[i]);
        expect(cur.width, greaterThanOrEqualTo(prev.width));
        expect(cur.height, greaterThanOrEqualTo(prev.height));
      }
    });

    test('3단계부터는 얼굴(흰자·눈동자)과 이빨이 있다', () {
      for (final s in GrowthStage.values.skip(2)) {
        final text = spriteForStage(s).rows.join();
        for (final role in [
          PixelRole.eyeWhite,
          PixelRole.pupil,
          PixelRole.teeth,
        ]) {
          expect(text.contains(role.code), isTrue, reason: '${s.name} $role');
        }
      }
    });
  });

  group('팔레트', () {
    test('모든 품종에 팔레트가 있다', () {
      for (final b in Breed.values) {
        expect(breedPalettes[b], isNotNull, reason: b.name);
      }
    });

    test('품종마다 몸 색이 서로 다르다', () {
      final bodies = Breed.values.map((b) => paletteFor(b).body).toSet();
      expect(bodies.length, Breed.values.length);
    });

    test('문자 코드가 겹치지 않는다', () {
      final codes = PixelRole.values.map((r) => r.code).toSet();
      expect(codes.length, PixelRole.values.length);
      expect(codes.contains(transparentCode), isFalse);
    });
  });
}
