import 'dart:convert';

import 'package:debuggarden/data/github_api_exception.dart';
import 'package:debuggarden/data/github_client.dart';
import 'package:debuggarden/data/github_dto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

GithubClient clientReturning(http.Response response, {List<Uri>? seen}) =>
    GithubClient(
      httpClient: MockClient((req) async {
        seen?.add(req.url);
        return response;
      }),
    );

void main() {
  group('유저명 검사', () {
    for (final ok in ['a', 'octocat', 'a-b', 'A1-b2-c3', 'x' * 39]) {
      test('"$ok" 허용', () => expect(isValidUsername(ok), isTrue));
    }
    for (final bad in [
      '',
      '-a',
      'a-',
      'a--b',
      'a b',
      'a/b',
      '../x',
      'x' * 40,
      '한글',
    ]) {
      test('"$bad" 거부', () => expect(isValidUsername(bad), isFalse));
    }
  });

  group('제한 판별', () {
    test('429는 항상 제한', () {
      expect(isRateLimited(http.Response('', 429)), isTrue);
    });
    test('403 + remaining 0 → 제한', () {
      final res = http.Response(
        '',
        403,
        headers: {'x-ratelimit-remaining': '0'},
      );
      expect(isRateLimited(res), isTrue);
    });
    test('403 + 본문에 rate limit 문구 → 제한 (2차 제한)', () {
      final res = http.Response(
        '{"message":"You have exceeded a secondary rate limit."}',
        403,
      );
      expect(isRateLimited(res), isTrue);
    });
    test('다른 403은 제한 아님', () {
      final res = http.Response(
        '{"message":"Forbidden"}',
        403,
        headers: {'x-ratelimit-remaining': '12'},
      );
      expect(isRateLimited(res), isFalse);
    });
    test('reset 헤더 파싱', () {
      expect(
        parseRateLimitReset({'x-ratelimit-reset': '1767225600'}),
        DateTime.utc(2026, 1, 1),
      );
      expect(parseRateLimitReset({}), isNull);
      expect(parseRateLimitReset({'x-ratelimit-reset': 'abc'}), isNull);
    });
  });

  group('GithubClient', () {
    test('프로필 파싱과 요청 URL', () async {
      final seen = <Uri>[];
      final client = clientReturning(
        http.Response(
          jsonEncode({
            'login': 'Octocat',
            'avatar_url': 'https://a/1',
            'public_repos': 8,
            'followers': 3,
            'created_at': '2011-01-25T18:44:36Z',
          }),
          200,
        ),
        seen: seen,
      );
      final user = await client.fetchUser('octocat');
      expect(user.login, 'Octocat');
      expect(user.publicRepos, 8);
      expect(user.createdAt, DateTime.utc(2011, 1, 25, 18, 44, 36));
      expect(seen.single.toString(), 'https://api.github.com/users/octocat');
    });

    test('저장소 요청은 per_page=100, type=owner', () async {
      final seen = <Uri>[];
      final client = clientReturning(http.Response('[]', 200), seen: seen);
      await client.fetchRepos('octocat');
      expect(seen.single.path, '/users/octocat/repos');
      expect(seen.single.queryParameters, {'per_page': '100', 'type': 'owner'});
    });

    test('커밋 검색은 q=author:유저, per_page=1', () async {
      final seen = <Uri>[];
      final client = clientReturning(
        http.Response('{"total_count": 1234, "items": []}', 200),
        seen: seen,
      );
      expect(await client.fetchCommitCount('octocat'), 1234);
      expect(seen.single.path, '/search/commits');
      expect(seen.single.queryParameters['q'], 'author:octocat');
      expect(seen.single.queryParameters['per_page'], '1');
    });

    test('404 → UserNotFoundException', () {
      final client = clientReturning(http.Response('{}', 404));
      expect(client.fetchUser('nobody'), throwsA(isA<UserNotFoundException>()));
    });

    test('403 제한 → RateLimitException(resetAt)', () async {
      final client = clientReturning(
        http.Response(
          '',
          403,
          headers: {
            'x-ratelimit-remaining': '0',
            'x-ratelimit-reset': '1767225600',
          },
        ),
      );
      final e = await client
          .fetchUser('x')
          .then<Object?>((_) => null, onError: (Object e) => e);
      expect(e, isA<RateLimitException>());
      expect((e as RateLimitException).resetAt, DateTime.utc(2026, 1, 1));
    });

    test('500 → GithubHttpException', () {
      final client = clientReturning(http.Response('', 500));
      expect(client.fetchUser('x'), throwsA(isA<GithubHttpException>()));
    });

    test('네트워크 오류 → GithubNetworkException', () {
      final client = GithubClient(
        httpClient: MockClient((_) => throw http.ClientException('offline')),
      );
      expect(client.fetchUser('x'), throwsA(isA<GithubNetworkException>()));
    });

    test('깨진 JSON → GithubNetworkException', () {
      final client = clientReturning(http.Response('not json', 200));
      expect(client.fetchUser('x'), throwsA(isA<GithubNetworkException>()));
    });
  });

  group('DTO', () {
    test('repo: 누락 필드는 기본값', () {
      final r = repoSummaryFromJson({});
      expect(r.stars, 0);
      expect(r.language, isNull);
      expect(r.fork, isFalse);
      expect(r.pushedAt, isNull);
    });

    test('repo: pushed_at 파싱', () {
      final r = repoSummaryFromJson({'pushed_at': '2026-03-04T05:06:07Z'});
      expect(r.pushedAt, DateTime.utc(2026, 3, 4, 5, 6, 7));
    });

    test('이벤트: 가장 최근 PushEvent 시각, 다른 타입은 무시', () {
      final t = lastPushAtFromEvents([
        {'type': 'WatchEvent', 'created_at': '2026-12-21T00:00:00Z'},
        {'type': 'PushEvent', 'created_at': '2026-12-10T00:00:00Z'},
        {'type': 'PushEvent', 'created_at': '2026-12-15T00:00:00Z'},
        {'type': 'PushEvent'},
      ]);
      expect(t, DateTime.utc(2026, 12, 15));
    });

    test('이벤트: PushEvent 없으면 null', () {
      expect(lastPushAtFromEvents([]), isNull);
      expect(
        lastPushAtFromEvents([
          {'type': 'IssuesEvent', 'created_at': '2026-12-21T00:00:00Z'},
        ]),
        isNull,
      );
    });
  });
}
