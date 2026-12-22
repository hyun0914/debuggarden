import 'package:debuggarden/domain/evolution_rules.dart';
import 'package:debuggarden/domain/github_stats.dart';
import 'package:debuggarden/domain/plant_traits.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime.utc(2026, 12, 22, 12);

GithubStats stats({
  int publicRepos = 0,
  int followers = 0,
  DateTime? createdAt,
  int totalStars = 0,
  String? primaryLanguage,
  int? totalCommits = 0,
  DateTime? lastPushAt,
  DateTime? lastRepoPushAt,
  bool eventsAvailable = true,
  bool reposAvailable = true,
}) => GithubStats(
  username: 'tester',
  avatarUrl: '',
  publicRepos: publicRepos,
  followers: followers,
  createdAt: createdAt ?? now,
  totalStars: totalStars,
  primaryLanguage: primaryLanguage,
  totalCommits: totalCommits,
  lastPushAt: lastPushAt,
  lastRepoPushAt: lastRepoPushAt,
  eventsAvailable: eventsAvailable,
  reposAvailable: reposAvailable,
  reposTruncated: false,
);

void main() {
  group('성장 단계 (커밋 수)', () {
    const cases = {
      0: GrowthStage.seed,
      19: GrowthStage.seed,
      20: GrowthStage.sprout,
      99: GrowthStage.sprout,
      100: GrowthStage.youngFlytrap,
      499: GrowthStage.youngFlytrap,
      500: GrowthStage.adult,
      1999: GrowthStage.adult,
      2000: GrowthStage.legendaryMonster,
      1000000: GrowthStage.legendaryMonster,
    };
    cases.forEach((commits, expected) {
      test('$commits개 → $expected', () {
        expect(stageForCommits(commits), expected);
      });
    });

    test('음수는 씨앗', () => expect(stageForCommits(-1), GrowthStage.seed));
    test('level은 1~5', () {
      expect(GrowthStage.seed.level, 1);
      expect(GrowthStage.legendaryMonster.level, 5);
    });
  });

  group('성장 단계 (대체 기준: 공개 저장소 수)', () {
    const cases = {
      0: GrowthStage.seed,
      2: GrowthStage.seed,
      3: GrowthStage.sprout,
      9: GrowthStage.sprout,
      10: GrowthStage.youngFlytrap,
      24: GrowthStage.youngFlytrap,
      25: GrowthStage.adult,
      59: GrowthStage.adult,
      60: GrowthStage.legendaryMonster,
    };
    cases.forEach((repos, expected) {
      test('$repos개 → $expected', () {
        expect(stageForPublicRepos(repos), expected);
      });
    });
  });

  group('컨디션', () {
    Condition daysAgo(int days) =>
        conditionFor(now.subtract(Duration(days: days)), now: now);

    test('오늘 푸시 → 활기참', () => expect(daysAgo(0), Condition.lively));
    test('7일 전 → 활기참', () => expect(daysAgo(7), Condition.lively));
    test('8일 전 → 보통', () => expect(daysAgo(8), Condition.normal));
    test('30일 전 → 보통', () => expect(daysAgo(30), Condition.normal));
    test('31일 전 → 처짐', () => expect(daysAgo(31), Condition.droopy));
    test('90일 전 → 처짐', () => expect(daysAgo(90), Condition.droopy));
    test('91일 전 → 시듦', () => expect(daysAgo(91), Condition.withered));
    test('푸시 없음 → 시듦', () {
      expect(conditionFor(null, now: now), Condition.withered);
    });
    test('7일 23시간 전은 아직 7일 → 활기참', () {
      final t = now.subtract(const Duration(days: 7, hours: 23));
      expect(conditionFor(t, now: now), Condition.lively);
    });
  });

  group('스타 장식', () {
    const cases = {
      0: StarAdornment.none,
      1: StarAdornment.bud,
      9: StarAdornment.bud,
      10: StarAdornment.flower,
      99: StarAdornment.flower,
      100: StarAdornment.flowerWithPollen,
      999: StarAdornment.flowerWithPollen,
      1000: StarAdornment.goldenAura,
    };
    cases.forEach((stars, expected) {
      test('$stars개 → $expected', () {
        expect(starAdornmentFor(stars), expected);
      });
    });
  });

  group('덩굴 개수', () {
    const cases = {0: 1, 9: 1, 10: 2, 99: 2, 100: 3, 100000: 3};
    cases.forEach((followers, expected) {
      test('팔로워 $followers명 → $expected개', () {
        expect(vineCountFor(followers), expected);
      });
    });
  });

  group('계정 나이', () {
    test('가입 당일 → 없음', () {
      expect(ageMarkFor(now, now: now), AgeMark.none);
    });
    test('1년 하루 전 → 없음', () {
      expect(ageMarkFor(DateTime.utc(2025, 12, 23), now: now), AgeMark.none);
    });
    test('딱 1년 → 이끼', () {
      expect(ageMarkFor(DateTime.utc(2025, 12, 22), now: now), AgeMark.moss);
    });
    test('5년 하루 전 → 이끼', () {
      expect(ageMarkFor(DateTime.utc(2021, 12, 23), now: now), AgeMark.moss);
    });
    test('딱 5년 → 굵은 뿌리', () {
      expect(
        ageMarkFor(DateTime.utc(2021, 12, 22), now: now),
        AgeMark.thickRoots,
      );
    });
    test('윤일 가입자는 평년 2월 28일엔 아직 1년 미만', () {
      final created = DateTime.utc(2024, 2, 29);
      expect(fullYearsBetween(created, DateTime.utc(2025, 2, 28)), 0);
      expect(fullYearsBetween(created, DateTime.utc(2025, 3, 1)), 1);
    });
    test('미래 가입일은 0년', () {
      expect(fullYearsBetween(DateTime.utc(2030), now), 0);
    });
  });

  group('품종', () {
    test('Dart → dart', () => expect(breedFor('Dart'), Breed.dart));
    test('Python → python', () => expect(breedFor('Python'), Breed.python));
    test('JavaScript/TypeScript → javascript', () {
      expect(breedFor('JavaScript'), Breed.javascript);
      expect(breedFor('TypeScript'), Breed.javascript);
    });
    test('Rust → rust', () => expect(breedFor('Rust'), Breed.rust));
    test('Go → go', () => expect(breedFor('Go'), Breed.go));
    test('Kotlin → kotlin', () => expect(breedFor('Kotlin'), Breed.kotlin));
    test('Swift → swift', () => expect(breedFor('Swift'), Breed.swift));
    test('Java → java', () => expect(breedFor('Java'), Breed.java));
    test('C/C++/C# → cFamily', () {
      expect(breedFor('C'), Breed.cFamily);
      expect(breedFor('C++'), Breed.cFamily);
      expect(breedFor('C#'), Breed.cFamily);
    });
    test('PHP → php', () => expect(breedFor('PHP'), Breed.php));
    test('목록 밖 언어 → basic', () => expect(breedFor('Haskell'), Breed.basic));
    test('언어 이름은 GitHub 표기 그대로 (대소문자 구분)', () {
      expect(breedFor('kotlin'), Breed.basic);
    });
    test('null → basic', () => expect(breedFor(null), Breed.basic));
  });

  group('희귀도', () {
    test('점수 공식', () {
      // 3*10 + 200/20 + 50/10 = 45
      expect(rarityScore(GrowthStage.youngFlytrap, 200, 50), 45);
    });
    test('스타·팔로워 상한 적용', () {
      // 5*10 + 1000/20 + 500/10 = 150
      expect(rarityScore(GrowthStage.legendaryMonster, 99999, 99999), 150);
    });
    test('임계값 경계', () {
      expect(rarityFor(0), Rarity.common);
      expect(rarityFor(29.9), Rarity.common);
      expect(rarityFor(30), Rarity.rare);
      expect(rarityFor(44.9), Rarity.rare);
      expect(rarityFor(45), Rarity.epic);
      expect(rarityFor(59.9), Rarity.epic);
      expect(rarityFor(60), Rarity.legendary);
    });
  });

  group('evolve 통합', () {
    test('커밋 수가 있으면 커밋 기준, 근사치 아님', () {
      final t = evolve(stats(totalCommits: 150, publicRepos: 100), now: now);
      expect(t.stage, GrowthStage.youngFlytrap);
      expect(t.stageApproximate, isFalse);
    });
    test('커밋 수가 없으면 저장소 수 기준, 근사치 표시', () {
      final t = evolve(stats(totalCommits: null, publicRepos: 25), now: now);
      expect(t.stage, GrowthStage.adult);
      expect(t.stageApproximate, isTrue);
    });
    test('이벤트·저장소 둘 다 못 불러오면 기본 컨디션 + unknown 표시', () {
      final t = evolve(
        stats(eventsAvailable: false, reposAvailable: false),
        now: now,
      );
      expect(t.condition, unknownActivityCondition);
      expect(t.conditionUnknown, isTrue);
    });
    test('이벤트만 실패하면 저장소 pushed_at으로 판단', () {
      final t = evolve(
        stats(
          eventsAvailable: false,
          lastRepoPushAt: now.subtract(const Duration(days: 3)),
        ),
        now: now,
      );
      expect(t.condition, Condition.lively);
      expect(t.conditionUnknown, isFalse);
    });
    test('이벤트에 푸시가 없어도 저장소 pushed_at이 60일 전이면 처짐', () {
      final t = evolve(
        stats(lastRepoPushAt: now.subtract(const Duration(days: 60))),
        now: now,
      );
      expect(t.condition, Condition.droopy);
    });
    test('둘 다 있으면 더 최근 값을 쓴다', () {
      final t = evolve(
        stats(
          lastPushAt: now.subtract(const Duration(days: 20)),
          lastRepoPushAt: now.subtract(const Duration(days: 2)),
        ),
        now: now,
      );
      expect(t.condition, Condition.lively);
      final t2 = evolve(
        stats(
          lastPushAt: now.subtract(const Duration(days: 2)),
          lastRepoPushAt: now.subtract(const Duration(days: 200)),
        ),
        now: now,
      );
      expect(t2.condition, Condition.lively);
    });
    test('저장소 pushed_at이 90일을 넘으면 시듦', () {
      final t = evolve(
        stats(lastRepoPushAt: now.subtract(const Duration(days: 91))),
        now: now,
      );
      expect(t.condition, Condition.withered);
    });
    test('모든 속성이 채워진다', () {
      final t = evolve(
        stats(
          totalCommits: 2500,
          followers: 120,
          createdAt: DateTime.utc(2015, 1, 1),
          totalStars: 1500,
          primaryLanguage: 'Rust',
          lastPushAt: now.subtract(const Duration(days: 2)),
        ),
        now: now,
      );
      expect(t.stage, GrowthStage.legendaryMonster);
      expect(t.condition, Condition.lively);
      expect(t.conditionUnknown, isFalse);
      expect(t.starAdornment, StarAdornment.goldenAura);
      expect(t.vineCount, 3);
      expect(t.ageMark, AgeMark.thickRoots);
      expect(t.breed, Breed.rust);
      // 50 + 50 + 12 = 112
      expect(t.rarityScore, 112);
      expect(t.rarity, Rarity.legendary);
    });
  });
}
