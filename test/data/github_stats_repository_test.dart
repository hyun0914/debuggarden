import 'package:debuggarden/data/github_api_exception.dart';
import 'package:debuggarden/data/github_client.dart';
import 'package:debuggarden/data/github_stats_repository.dart';
import 'package:debuggarden/data/stats_cache.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../helpers/fake_github.dart';

void main() {
  late FakeGithub gh;
  late MemoryStore store;
  late DateTime now;
  late GithubStatsRepository repo;

  GithubStatsRepository build() => GithubStatsRepository(
    client: GithubClient(httpClient: gh.client),
    cache: StatsCache(store, now: () => now),
  );

  setUp(() {
    gh = FakeGithub();
    store = MemoryStore();
    now = DateTime.utc(2026, 12, 22);
    repo = build();
  });

  test('모두 성공하면 전체 데이터를 집계한다', () async {
    final s = await repo.load('octocat');
    expect(s.username, 'Octocat'); // GitHub가 준 표기
    expect(s.totalStars, 15); // 포크 제외
    expect(s.primaryLanguage, 'Dart');
    expect(s.totalCommits, 321);
    expect(s.lastPushAt, DateTime.utc(2026, 12, 20));
    expect(s.lastRepoPushAt, DateTime.utc(2026, 10, 1));
    expect(s.eventsAvailable, isTrue);
    expect(s.reposAvailable, isTrue);
    expect(s.reposTruncated, isTrue); // public_repos 120 > 100
  });

  test('잘못된 유저명은 호출 없이 InvalidUsernameException', () async {
    await expectLater(
      repo.load('bad name'),
      throwsA(isA<InvalidUsernameException>()),
    );
    expect(gh.calls, isEmpty);
  });

  test('앞뒤 공백은 지운다', () async {
    final s = await repo.load('  octocat ');
    expect(s.username, 'Octocat');
  });

  test('프로필 404 → UserNotFoundException, 나머지는 호출 안 함', () async {
    gh.user = () => http.Response('{}', 404);
    await expectLater(
      repo.load('ghost'),
      throwsA(isA<UserNotFoundException>()),
    );
    expect(gh.calls.keys, ['user']);
  });

  test('프로필이 제한에 걸리면 RateLimitException', () async {
    gh.user = FakeGithub.rateLimited;
    await expectLater(
      repo.load('octocat'),
      throwsA(
        isA<RateLimitException>().having(
          (e) => e.resetAt,
          'resetAt',
          DateTime.utc(2026, 1, 1),
        ),
      ),
    );
  });

  test('커밋 검색만 실패하면 totalCommits null, 나머지는 정상', () async {
    gh.search = FakeGithub.rateLimited;
    final s = await repo.load('octocat');
    expect(s.totalCommits, isNull);
    expect(s.totalStars, 15);
    expect(s.eventsAvailable, isTrue);
  });

  test('이벤트 실패 → eventsAvailable false', () async {
    gh.events = () => http.Response('', 500);
    final s = await repo.load('octocat');
    expect(s.eventsAvailable, isFalse);
    expect(s.lastPushAt, isNull);
  });

  test('이벤트에 푸시가 없으면 eventsAvailable true, lastPushAt null', () async {
    gh.events = () => FakeGithub.ok([]);
    final s = await repo.load('octocat');
    expect(s.eventsAvailable, isTrue);
    expect(s.lastPushAt, isNull);
  });

  test('저장소 실패 → reposAvailable false, 스타 0, 잘림 표시 없음', () async {
    gh.repos = () => http.Response('', 502);
    final s = await repo.load('octocat');
    expect(s.reposAvailable, isFalse);
    expect(s.totalStars, 0);
    expect(s.primaryLanguage, isNull);
    expect(s.reposTruncated, isFalse);
  });

  group('캐시', () {
    test('1시간 안에는 다시 호출하지 않는다 (대소문자 무시)', () async {
      await repo.load('octocat');
      now = now.add(const Duration(minutes: 59));
      await repo.load('OCTOCAT');
      expect(gh.calls['user'], 1);
    });

    test('1시간이 지나면 다시 호출한다', () async {
      await repo.load('octocat');
      now = now.add(const Duration(hours: 1));
      await repo.load('octocat');
      expect(gh.calls['user'], 2);
    });

    test('일부 실패한 결과는 5분만 캐싱한다', () async {
      gh.search = FakeGithub.rateLimited;
      await repo.load('octocat');
      now = now.add(const Duration(minutes: 4));
      await repo.load('octocat');
      expect(gh.calls['user'], 1);
      now = now.add(const Duration(minutes: 1));
      await repo.load('octocat');
      expect(gh.calls['user'], 2);
    });

    test('영구 저장소에 남아서 새로 만든 저장소에서도 읽힌다', () async {
      await repo.load('octocat');
      final fresh = build(); // 메모리 캐시가 빈 새 인스턴스 (새로고침 상황)
      final s = await fresh.load('octocat');
      expect(gh.calls['user'], 1);
      expect(s.totalCommits, 321);
      expect(s.lastPushAt, DateTime.utc(2026, 12, 20));
      expect(s.createdAt, DateTime.utc(2015));
      expect(s.lastRepoPushAt, DateTime.utc(2026, 10, 1));
    });

    test('깨진 캐시 항목은 무시하고 다시 호출한다', () async {
      store.values['stats:v2:octocat'] = '{broken';
      await repo.load('octocat');
      expect(gh.calls['user'], 1);
    });

    test('실패는 캐싱하지 않는다', () async {
      gh.user = () => http.Response('', 500);
      await expectLater(repo.load('octocat'), throwsA(anything));
      gh.user = FakeGithub().user;
      await repo.load('octocat');
      expect(gh.calls['user'], 2);
    });
  });

  test('동시에 같은 유저를 요청하면 한 번만 호출한다', () async {
    await Future.wait([repo.load('octocat'), repo.load('Octocat')]);
    expect(gh.calls['user'], 1);
  });
}
