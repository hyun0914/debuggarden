// 외형 속성·컨디션 오버레이 스프라이트와 단계별 기준점.
// 문자 뜻은 sprites.dart 머리말과 [PixelRole] 참고.
//   F 꽃잎  C 꽃 가운데  Y 꽃가루  E 반짝이  M/N 이끼  X 뿌리  B/V 벌레 몸/날개

import '../../domain/plant_traits.dart';
import 'pixel_sprite.dart';
import 'sprites.dart';

/// 격자 좌표 (x, y).
typedef GridPoint = (int, int);

/// 단계별 스프라이트와 오버레이 기준점. 좌표는 스프라이트 왼쪽 위 기준.
class PlantSpec {
  const PlantSpec({
    required this.sprite,
    required this.headRows,
    required this.flower,
    required this.bug,
  });

  final PixelSprite sprite;

  /// 위에서부터 이 줄 수까지가 머리. 처짐·까딱임 때 이 부분만 움직인다.
  final int headRows;

  /// 꽃 가운데가 놓이는 점.
  final GridPoint flower;

  /// 활기찰 때 벌레가 맴도는 중심점 (입 옆).
  final GridPoint bug;
}

const Map<GrowthStage, PlantSpec> plantSpecs = {
  GrowthStage.seed: PlantSpec(
    sprite: seedSprite,
    headRows: 8,
    flower: (8, 0),
    bug: (12, -2),
  ),
  GrowthStage.sprout: PlantSpec(
    sprite: sproutSprite,
    headRows: 3,
    flower: (12, 3),
    bug: (10, -2),
  ),
  GrowthStage.youngFlytrap: PlantSpec(
    sprite: youngFlytrapSprite,
    headRows: 14,
    flower: (13, 2),
    bug: (17, 5),
  ),
  GrowthStage.adult: PlantSpec(
    sprite: adultSprite,
    headRows: 20,
    flower: (20, 2),
    bug: (24, 7),
  ),
  GrowthStage.legendaryMonster: PlantSpec(
    sprite: legendaryMonsterSprite,
    headRows: 21,
    flower: (24, 4),
    bug: (27, 8),
  ),
};

PlantSpec specFor(GrowthStage stage) => plantSpecs[stage]!;

const budSprite = PixelSprite(['.O.', 'OFO', 'OFO', '.O.']);

const flowerSprite = PixelSprite(['.FFF.', 'FFCFF', 'FCCCF', 'FFCFF', '.FFF.']);

/// 꽃가루 점들의 위치 (꽃 가운데 기준).
const List<GridPoint> pollenOffsets = [(-4, -2), (3, -4), (4, 2), (-3, 3)];

/// 황금 오라 반짝이 모양과 위치 (캔버스 기준, 가운데 점).
const sparkleSprite = PixelSprite(['.E.', 'EAE', '.E.']);
const List<GridPoint> sparklePoints = [(3, 4), (28, 2), (2, 17), (29, 14)];

/// 덩굴. 맨 아랫줄이 흙 윗줄에 닿는다.
const vineSprite = PixelSprite([
  '.DD.',
  'D..D',
  'D...',
  '.D..',
  '..DL',
  '..D.',
  '.D..',
  'LD..',
  '.D..',
  '..D.',
  '..D.',
  '.D..',
]);

const shortVineSprite = PixelSprite([
  '.DD',
  'D.D',
  'D..',
  '.DL',
  '.D.',
  'LD.',
  '.D.',
  '..D',
]);

/// 덩굴 n개일 때 쓰는 스프라이트와 왼쪽 x 좌표 (순서대로 추가).
final List<(PixelSprite, int)> vineSlots = [
  (vineSprite, 0),
  (vineSprite.mirrored(), canvasSize - vineSprite.width),
  (shortVineSprite, 4),
];

/// 이끼: 흙 위 세 줄 (캔버스 27~29행).
const mossSprite = PixelSprite([
  '....M.N..............N.M........',
  '...MMNMM.....M......MMNMM...M...',
  '..MNMMNMM...MNM....MNMMNMM.MNM..',
]);

/// 굵은 뿌리: 줄기 밑동에서 뻗어 흙 위로 드러난 뿌리 (캔버스 28~31행).
const rootsSprite = PixelSprite([
  '...........OOO....OOO...........',
  '.........OOXXXO..OXXXOO.........',
  '......OOOXXXOO....OOXXXOOO......',
  '...OOOXXXXOO........OOXXXXOOO...',
]);

/// 벌레 날갯짓 두 프레임.
const bugFrames = [
  PixelSprite(['V.V', '.B.']),
  PixelSprite(['.V.', 'VBV']),
];

/// 벌레가 맴도는 경로 (기준점에서의 오프셋, 프레임마다 한 칸).
const List<GridPoint> bugPath = [(0, 0), (1, -1), (0, -2), (-1, -1)];
