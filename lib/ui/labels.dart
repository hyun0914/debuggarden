// 도메인 enum의 화면 표시 이름.

import '../domain/plant_traits.dart';

String stageLabel(GrowthStage stage) => switch (stage) {
  GrowthStage.seed => '씨앗',
  GrowthStage.sprout => '새싹',
  GrowthStage.youngFlytrap => '어린 파리지옥',
  GrowthStage.adult => '성체 식충식물',
  GrowthStage.legendaryMonster => '전설의 괴물 식물',
};

String breedLabel(Breed breed) => switch (breed) {
  Breed.basic => '기본',
  Breed.dart => 'Dart',
  Breed.python => 'Python',
  Breed.javascript => 'JavaScript',
  Breed.rust => 'Rust',
  Breed.go => 'Go',
  Breed.kotlin => 'Kotlin',
  Breed.swift => 'Swift',
  Breed.java => 'Java',
  Breed.cFamily => 'C 계열',
  Breed.php => 'PHP',
};

String conditionLabel(Condition c) => switch (c) {
  Condition.lively => '활기참',
  Condition.normal => '보통',
  Condition.droopy => '처짐',
  Condition.withered => '시듦',
};

String starAdornmentLabel(StarAdornment s) => switch (s) {
  StarAdornment.none => '장식 없음',
  StarAdornment.bud => '꽃봉오리',
  StarAdornment.flower => '꽃',
  StarAdornment.flowerWithPollen => '꽃+꽃가루',
  StarAdornment.goldenAura => '황금 오라',
};

String ageMarkLabel(AgeMark a) => switch (a) {
  AgeMark.none => '표식 없음',
  AgeMark.moss => '이끼',
  AgeMark.thickRoots => '굵은 뿌리',
};

String rarityLabel(Rarity r) => switch (r) {
  Rarity.common => '일반',
  Rarity.rare => '희귀',
  Rarity.epic => '에픽',
  Rarity.legendary => '전설',
};
