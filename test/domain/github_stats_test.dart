import 'package:debuggarden/domain/github_stats.dart';
import 'package:flutter_test/flutter_test.dart';

RepoSummary repo(
  int stars,
  String? lang, {
  bool fork = false,
  DateTime? pushedAt,
}) => RepoSummary(stars: stars, language: lang, fork: fork, pushedAt: pushedAt);

void main() {
  group('aggregateRepos', () {
    test('빈 목록 → 스타 0, 언어 없음', () {
      final a = aggregateRepos([]);
      expect(a.totalStars, 0);
      expect(a.primaryLanguage, isNull);
    });

    test('포크 저장소는 스타와 언어에서 제외', () {
      final a = aggregateRepos([
        repo(5, 'Dart'),
        repo(1000, 'Python', fork: true),
        repo(1000, 'Python', fork: true),
      ]);
      expect(a.totalStars, 5);
      expect(a.primaryLanguage, 'Dart');
    });

    test('language null은 최빈값 계산에서 제외', () {
      final a = aggregateRepos([repo(0, null), repo(0, null), repo(1, 'Go')]);
      expect(a.primaryLanguage, 'Go');
      expect(a.totalStars, 1);
    });

    test('최빈 언어를 고른다', () {
      final a = aggregateRepos([
        repo(0, 'Go'),
        repo(0, 'Rust'),
        repo(0, 'Rust'),
      ]);
      expect(a.primaryLanguage, 'Rust');
    });

    test('동률이면 먼저 나온 언어', () {
      final a = aggregateRepos([
        repo(0, 'Go'),
        repo(0, 'Rust'),
        repo(0, 'Rust'),
        repo(0, 'Go'),
      ]);
      expect(a.primaryLanguage, 'Go');
    });

    test('마지막 푸시: 포크 제외, 가장 최근 값', () {
      final a = aggregateRepos([
        repo(0, null, pushedAt: DateTime.utc(2026, 1, 1)),
        repo(0, null, pushedAt: DateTime.utc(2026, 6, 1)),
        repo(0, null),
        repo(0, null, fork: true, pushedAt: DateTime.utc(2026, 12, 1)),
      ]);
      expect(a.lastPushedAt, DateTime.utc(2026, 6, 1));
    });

    test('푸시 기록이 없으면 null', () {
      expect(aggregateRepos([repo(0, null)]).lastPushedAt, isNull);
    });

    test('전부 포크면 언어 없음', () {
      final a = aggregateRepos([repo(3, 'Dart', fork: true)]);
      expect(a.primaryLanguage, isNull);
      expect(a.totalStars, 0);
    });
  });
}
