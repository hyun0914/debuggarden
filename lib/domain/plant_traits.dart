/// 성장 단계. 순서가 곧 단계(1~5)다.
enum GrowthStage {
  seed,
  sprout,
  youngFlytrap,
  adult,
  legendaryMonster;

  /// 1부터 시작하는 단계 번호.
  int get level => index + 1;
}

/// 최근 활동에 따른 컨디션.
enum Condition { lively, normal, droopy, withered }

/// 스타 합계에 따른 장식.
enum StarAdornment { none, bud, flower, flowerWithPollen, goldenAura }

/// 계정 나이에 따른 표식.
enum AgeMark { none, moss, thickRoots }

/// 주 언어에 따른 품종(팔레트).
enum Breed {
  dart,
  python,
  javascript,
  rust,
  go,
  kotlin,
  swift,
  java,
  cFamily,
  php,
  basic,
}

/// 희귀도.
enum Rarity { common, rare, epic, legendary }

/// 진화 규칙의 출력. UI는 이 값만 보고 그린다.
class PlantTraits {
  const PlantTraits({
    required this.stage,
    required this.stageApproximate,
    required this.condition,
    required this.conditionUnknown,
    required this.starAdornment,
    required this.vineCount,
    required this.ageMark,
    required this.breed,
    required this.rarity,
    required this.rarityScore,
  });

  final GrowthStage stage;

  /// 커밋 수 대신 공개 저장소 수로 단계를 정했는지 ("근사치" 표시용).
  final bool stageApproximate;

  final Condition condition;

  /// 이벤트 API를 못 불러와 컨디션을 기본값으로 둔 경우 true.
  final bool conditionUnknown;

  final StarAdornment starAdornment;
  final int vineCount;
  final AgeMark ageMark;
  final Breed breed;
  final Rarity rarity;
  final double rarityScore;
}
