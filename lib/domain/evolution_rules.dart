// 진화 규칙. 기준 숫자는 모두 이 파일에만 둔다.
// 다른 파일(UI 포함)에서 기준값을 하드코딩하지 않는다.

import 'github_stats.dart';
import 'plant_traits.dart';

// ---------------------------------------------------------------------------
// 기준값
// ---------------------------------------------------------------------------

/// 단계별 최소 커밋 수 (단계 1~5).
const List<int> stageMinCommits = [0, 20, 100, 500, 2000];

/// 커밋 수를 모를 때 쓰는 대체 기준: 단계별 최소 공개 저장소 수.
const List<int> stageMinPublicRepos = [0, 3, 10, 25, 60];

/// 컨디션: 마지막 푸시로부터 지난 일수의 상한 (이하이면 해당 컨디션).
const int livelyMaxDays = 7;
const int normalMaxDays = 30;
const int droopyMaxDays = 90;

/// 푸시 정보를 하나도 못 불렀을 때(이벤트·저장소 둘 다 실패) 쓰는 컨디션.
const Condition unknownActivityCondition = Condition.normal;

/// 스타 장식별 최소 스타 합계 (none, bud, flower, flowerWithPollen, goldenAura).
const List<int> starAdornmentMinStars = [0, 1, 10, 100, 1000];

/// 덩굴 개수(1, 2, 3개)별 최소 팔로워 수.
const List<int> vineMinFollowers = [0, 10, 100];

/// 계정 나이 표식(none, moss, thickRoots)별 최소 연수.
const List<int> ageMarkMinYears = [0, 1, 5];

/// 주 언어 → 품종. 목록에 없으면 [Breed.basic].
const Map<String, Breed> languageBreeds = {
  'Dart': Breed.dart,
  'Python': Breed.python,
  'JavaScript': Breed.javascript,
  'TypeScript': Breed.javascript,
  'Rust': Breed.rust,
  'Go': Breed.go,
  'Kotlin': Breed.kotlin,
  'Swift': Breed.swift,
  'Java': Breed.java,
  'C': Breed.cFamily,
  'C++': Breed.cFamily,
  'C#': Breed.cFamily,
  'PHP': Breed.php,
};

/// 희귀도 점수 공식의 계수와 상한.
const int rarityStageWeight = 10;
const int rarityStarCap = 1000;
const int rarityStarDivisor = 20;
const int rarityFollowerCap = 500;
const int rarityFollowerDivisor = 10;

/// 희귀도별 최소 점수 (common, rare, epic, legendary).
const List<double> rarityMinScores = [0, 30, 45, 60];

// ---------------------------------------------------------------------------
// 규칙
// ---------------------------------------------------------------------------

/// [stats]로 식물의 모든 속성을 정한다. [now]는 테스트를 위해 주입한다.
PlantTraits evolve(GithubStats stats, {required DateTime now}) {
  final commits = stats.totalCommits;
  final stage = commits != null
      ? stageForCommits(commits)
      : stageForPublicRepos(stats.publicRepos);
  final score = rarityScore(stage, stats.totalStars, stats.followers);

  return PlantTraits(
    stage: stage,
    stageApproximate: commits == null,
    condition: activityKnown(stats)
        ? conditionFor(latestPush(stats), now: now)
        : unknownActivityCondition,
    conditionUnknown: !activityKnown(stats),
    starAdornment: starAdornmentFor(stats.totalStars),
    vineCount: vineCountFor(stats.followers),
    ageMark: ageMarkFor(stats.createdAt, now: now),
    breed: breedFor(stats.primaryLanguage),
    rarity: rarityFor(score),
    rarityScore: score,
  );
}

GrowthStage stageForCommits(int commits) =>
    GrowthStage.values[_tier(commits, stageMinCommits)];

GrowthStage stageForPublicRepos(int repos) =>
    GrowthStage.values[_tier(repos, stageMinPublicRepos)];

/// 푸시 정보를 하나라도 불러왔는지.
bool activityKnown(GithubStats stats) =>
    stats.eventsAvailable || stats.reposAvailable;

/// 이벤트의 마지막 푸시와 저장소 `pushed_at` 중 더 최근 값.
DateTime? latestPush(GithubStats stats) {
  final a = stats.lastPushAt;
  final b = stats.lastRepoPushAt;
  if (a == null) return b;
  if (b == null) return a;
  return a.isAfter(b) ? a : b;
}

/// 마지막 푸시 시각으로 컨디션을 정한다. null이면 최근 90일 푸시가 없는 것.
Condition conditionFor(DateTime? lastPushAt, {required DateTime now}) {
  if (lastPushAt == null) return Condition.withered;
  final days = now.difference(lastPushAt).inDays;
  if (days <= livelyMaxDays) return Condition.lively;
  if (days <= normalMaxDays) return Condition.normal;
  if (days <= droopyMaxDays) return Condition.droopy;
  return Condition.withered;
}

StarAdornment starAdornmentFor(int stars) =>
    StarAdornment.values[_tier(stars, starAdornmentMinStars)];

int vineCountFor(int followers) => _tier(followers, vineMinFollowers) + 1;

AgeMark ageMarkFor(DateTime createdAt, {required DateTime now}) =>
    AgeMark.values[_tier(fullYearsBetween(createdAt, now), ageMarkMinYears)];

Breed breedFor(String? language) => languageBreeds[language] ?? Breed.basic;

double rarityScore(GrowthStage stage, int stars, int followers) =>
    stage.level * rarityStageWeight +
    _clamp(stars, rarityStarCap) / rarityStarDivisor +
    _clamp(followers, rarityFollowerCap) / rarityFollowerDivisor;

Rarity rarityFor(double score) {
  var result = Rarity.common;
  for (var i = 0; i < rarityMinScores.length; i++) {
    if (score >= rarityMinScores[i]) result = Rarity.values[i];
  }
  return result;
}

/// [from]부터 [to]까지 꽉 찬 햇수 (달력 기준, 생일 계산과 같다).
int fullYearsBetween(DateTime from, DateTime to) {
  final a = from.toUtc();
  final b = to.toUtc();
  var years = b.year - a.year;
  final beforeAnniversary =
      b.month < a.month || (b.month == a.month && b.day < a.day);
  if (beforeAnniversary) years--;
  return years < 0 ? 0 : years;
}

/// [value]가 넘은 마지막 최소값의 인덱스. 음수는 0으로 본다.
int _tier(int value, List<int> mins) {
  var tier = 0;
  for (var i = 0; i < mins.length; i++) {
    if (value >= mins[i]) tier = i;
  }
  return tier;
}

int _clamp(int value, int cap) => value < 0 ? 0 : (value > cap ? cap : value);
