import 'package:debuggarden/domain/evolution_rules.dart';
import 'package:debuggarden/domain/github_stats.dart';
import 'package:debuggarden/ui/result/growth_notes.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime.utc(2026, 12, 22);

GithubStats stats({
  int? commits = 150,
  int repos = 12,
  int stars = 15,
  int followers = 3,
  String? lang = 'Dart',
  DateTime? lastPush,
  bool events = true,
  bool reposOk = true,
  DateTime? created,
}) => GithubStats(
  username: 'u',
  avatarUrl: '',
  publicRepos: repos,
  followers: followers,
  createdAt: created ?? DateTime.utc(2024, 1, 1),
  totalStars: stars,
  primaryLanguage: lang,
  totalCommits: commits,
  lastPushAt: lastPush,
  lastRepoPushAt: null,
  eventsAvailable: events,
  reposAvailable: reposOk,
  reposTruncated: false,
);

Map<String, GrowthNote> notesFor(GithubStats s) => {
  for (final n in growthNotes(s, evolve(s, now: now), now)) n.title: n,
};

void main() {
  test('다음 단계까지 남은 커밋을 규칙 파일 기준값으로 계산한다', () {
    final n = notesFor(stats(commits: 150))['성장 단계']!;
    expect(n.body, contains('3단계'));
    expect(n.next, '다음 단계까지 커밋 ${stageMinCommits[3] - 150}개');
  });

  test('최고 단계면 next 없음', () {
    expect(notesFor(stats(commits: 999999))['성장 단계']!.next, isNull);
  });

  test('커밋 수가 없으면 저장소 기준(근사치) 문구', () {
    final n = notesFor(stats(commits: null, repos: 12))['성장 단계 (근사치)']!;
    expect(n.next, '다음 단계까지 저장소 ${stageMinPublicRepos[3] - 12}개');
  });

  test('컨디션: 오늘 푸시 / n일 전 / 없음 / 알 수 없음', () {
    expect(notesFor(stats(lastPush: now))['컨디션']!.body, contains('오늘'));
    final d10 = notesFor(
      stats(lastPush: now.subtract(const Duration(days: 10))),
    )['컨디션']!;
    expect(d10.body, contains('10일 전'));
    expect(d10.next, contains('$livelyMaxDays일 안에'));
    expect(notesFor(stats())['컨디션']!.body, contains('$droopyMaxDays일 동안'));
    expect(
      notesFor(stats(events: false, reposOk: false))['컨디션']!.body,
      contains('불러오지 못해'),
    );
  });

  test('품종: 전용 품종 / 없는 언어 / 언어 없음', () {
    expect(notesFor(stats(lang: 'Dart'))['품종']!.body, contains('Dart 품종'));
    expect(
      notesFor(stats(lang: 'Haskell'))['품종']!.body,
      contains('전용 품종 준비 중'),
    );
    expect(notesFor(stats(lang: null))['품종']!.body, contains('주 언어가 없어'));
  });

  test('저장소 실패 시 꽃 문구', () {
    expect(notesFor(stats(reposOk: false))['꽃']!.body, contains('불러오지 못해'));
  });

  test('희귀도: 공식과 다음 등급까지 점수', () {
    final n = notesFor(stats(commits: 150, stars: 0, followers: 0))['희귀도']!;
    // 3단계 → 30점 → 희귀, 에픽까지 15점
    expect(n.body, contains('30.0'));
    expect(n.body, contains('단계×$rarityStageWeight'));
    expect(n.next, '에픽까지 15.0점');
  });

  test('항목 7개', () {
    expect(growthNotes(stats(), evolve(stats(), now: now), now).length, 7);
  });
}
