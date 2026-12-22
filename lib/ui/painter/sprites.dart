// 단계별 스프라이트 격자. 파일 에셋 없이 코드로만 정의한다.
//
// 문자 하나가 픽셀 하나이고, 문자는 팔레트 역할([PixelRole])을 가리킨다.
//   .  투명          O  외곽선         K  눈동자
//   D  몸 어두움      G  몸 기본        L  몸 밝음
//   R  입 안          P  목구멍(입 안 어두움)
//   T  이빨          W  흰자
// 흙(S, Z)은 [soilSprite]에만 쓴다.

import '../../domain/plant_traits.dart';
import 'pixel_sprite.dart';

/// 캔버스 크기 (정사각형, 픽셀 단위).
const int canvasSize = 32;

/// 식물 스프라이트의 맨 아랫줄이 놓이는 행. 흙 속에 한 줄 묻힌다.
const int plantBaselineRow = 30;

/// 모든 단계가 공유하는 흙 무더기. 캔버스 맨 아래 3줄.
const soilSprite = PixelSprite([
  '.....OOOOOOOOOOOOOOOOOOOOOO.....',
  '..OOOSSSZSSSSSSSSZSSSSSSSZSSOOO.',
  'OOSSSSSSSSSZSSSSSSSSSSZSSSSSSSOO',
]);

/// 1단계: 씨앗. 흙 위로 얼굴만 빼꼼.
const seedSprite = PixelSprite([
  '...OOOO...',
  '..OLLGGO..',
  '.OLGGGGDO.',
  'OLGKGGKGDO',
  'OGGGGGGGDO',
  'OGGGGGGDDO',
  '.ODDDDDDO.',
  '..OOOOOO..',
]);

/// 2단계: 새싹. 잎 두 장과 아직 닫힌 작은 덫.
const sproutSprite = PixelSprite([
  '.....OOO.....',
  '....OLGGO....',
  '....OGGDO....',
  '.....ODO.....',
  'OOO..ODO..OOO',
  'OLGO.ODO.OGGO',
  '.OLGOODOOGDO.',
  '..OGGGDGGDO..',
  '...OOODOOO...',
  '.....ODO.....',
  '.....ODO.....',
  '.....ODO.....',
]);

/// 3단계: 어린 파리지옥. 눈이 생기고 이빨이 난 작은 덫.
const youngFlytrapSprite = PixelSprite([
  '......OOOOO......',
  '....OOLLGGGOO....',
  '...OLGGGGGGGDO...',
  '...OLGWWGWWGDO...',
  '..OLGGWKGWKGGDO..',
  '..OGGGGGGGGGGDO..',
  '..ODDDDDDDDDDDO..',
  '..ORTTRRRRRTTRO..',
  '..ORRRPPPPPRRRO..',
  '..ORRRRTTTRRRRO..',
  '..ODDDDDDDDDDDO..',
  '...OGGGGGGGGDO...',
  '....OODDDDDOO....',
  '......OOOOO......',
  '.......ODO.......',
  'OOO....ODO....OOO',
  'OLGOO..ODO..OOGDO',
  '.OOGGOOODOOOGGOO.',
  '...OOOOODOOOOO...',
  '.......ODO.......',
]);

/// 4단계: 성체 식충식물. 크게 벌린 입과 두 줄 이빨.
const adultSprite = PixelSprite([
  '.........OOOOOOO.........',
  '.......OOLLLGGGGOO.......',
  '......OLLGGGGGGGGGO......',
  '.....OLGGGGGGGGGGGDO.....',
  '....OLGGWWWGGGWWWGGDO....',
  '....OLGGWWKGGGWWKGGDO....',
  '...OLGGGWWKGGGWWKGGGDO...',
  '...OGGGGGGGGGGGGGGGGDO...',
  '...ODDDDDDDDDDDDDDDDDO...',
  '...ORTTTRRRTTTRRRTTTRO...',
  '...ORRTRRRRRTRRRRRTRRO...',
  '...ORRPPPPPPPPPPPPPRRO...',
  '...ORRRRRTRRRRRTRRRRRO...',
  '...ORRRRTTTRRRTTTRRRRO...',
  '...ODDDDDDDDDDDDDDDDDO...',
  '...OGGGGGGGGGGGGGGGGDO...',
  '....OGGGGGGGGGGGGGGDO....',
  '.....OODGGGGGGGGGDOO.....',
  '.......OODDDDDDDOO.......',
  '.........OOOOOOO.........',
  'OOO.......ODDDO.......OOO',
  'OLGOO.....ODDDO.....OOGDO',
  '.OLGGOO...ODDDO...OOGGDO.',
  '..OLGGGOO.ODDDO.OOGGGDO..',
  '...OOGGGGOODDDOOGGGGOO...',
  '.....OOOOOODDDOOOOOO.....',
  '..........ODDDO..........',
]);

/// 5단계: 전설의 괴물 식물. 가시 왕관, 성난 눈썹, 송곳니, 굵은 줄기.
const legendaryMonsterSprite = PixelSprite([
  '......O...O...O...O...O......',
  '.....OLO.OLO.OLO.OLO.OLO.....',
  '....OOLOOOLOOOLOOOLOOOLOO....',
  '...OLGGGGGGGGGGGGGGGGGGGDO...',
  '...OLGGGOOGGGGGGGGGOOGGGDO...',
  '...OLGGGWWOOGGGGGOOWWGGGDO...',
  '...OLGGGWWWKGGGGGKWWWGGGDO...',
  '...OGGGGWWWKGGGGGKWWWGGGDO...',
  '...OGGGGGGGGGGGGGGGGGGGGDO...',
  '...ODDDDDDDDDDDDDDDDDDDDDO...',
  '...ORTTTRRTTTRRRTTTRRTTTRO...',
  '...ORRTRRRRTRRRRRTRRRRTRRO...',
  '...ORRPPPPPPPPPPPPPPPPPRRO...',
  '...ORRPPPPPPPPPPPPPPPPPRRO...',
  '...ORRRRRTRRRRTRRRRTRRRRRO...',
  '...ORRRRTTTRRTTTRRTTTRRRRO...',
  '...ODDDDDDDDDDDDDDDDDDDDDO...',
  '...OGGGGGGGGGGGGGGGGGGGGDO...',
  '....OGGGGGGGGGGGGGGGGGGDO....',
  '.....OODGGGGGGGGGGGGGDOO.....',
  '.......OODDDDDDDDDDDOO.......',
  '.........OOOOOOOOOOO.........',
  'OOOO.......ODDDDDO.......OOOO',
  'OLLGOOO....ODDDDDO....OOOGGDO',
  '.OLLGGGOOO.ODDDDDO.OOOGGGGDO.',
  '..OOLGGGGGOODDDDDOOGGGGGDOO..',
  '....OOOOOOOODDDDDOOOOOOOO....',
  '..........ODDDDDDDO..........',
]);

/// 단계 → 스프라이트.
PixelSprite spriteForStage(GrowthStage stage) => switch (stage) {
  GrowthStage.seed => seedSprite,
  GrowthStage.sprout => sproutSprite,
  GrowthStage.youngFlytrap => youngFlytrapSprite,
  GrowthStage.adult => adultSprite,
  GrowthStage.legendaryMonster => legendaryMonsterSprite,
};
