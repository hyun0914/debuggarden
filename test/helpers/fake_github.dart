import 'dart:convert';

import 'package:debuggarden/data/github_client.dart';
import 'package:debuggarden/data/github_stats_repository.dart';
import 'package:debuggarden/data/stats_cache.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// 경로별 가짜 GitHub. 응답을 바꿔 끼우고 호출 횟수를 센다.
class FakeGithub {
  final calls = <String, int>{};
  http.Response Function()? user;
  http.Response Function()? repos;
  http.Response Function()? search;
  http.Response Function()? events;

  FakeGithub() {
    user = () => ok({
      'login': 'Octocat',
      'avatar_url': 'https://a/1',
      'public_repos': 120,
      'followers': 15,
      'created_at': '2015-01-01T00:00:00Z',
    });
    repos = () => ok([
      {
        'stargazers_count': 10,
        'language': 'Dart',
        'fork': false,
        'pushed_at': '2026-10-01T00:00:00Z',
      },
      {'stargazers_count': 5, 'language': 'Dart', 'fork': false},
      {'stargazers_count': 999, 'language': 'Go', 'fork': true},
    ]);
    search = () => ok({'total_count': 321, 'items': []});
    events = () => ok([
      {'type': 'PushEvent', 'created_at': '2026-12-20T00:00:00Z'},
    ]);
  }

  static http.Response ok(Object body) => http.Response(jsonEncode(body), 200);

  static http.Response rateLimited() => http.Response(
    '',
    403,
    headers: {'x-ratelimit-remaining': '0', 'x-ratelimit-reset': '1767225600'},
  );

  MockClient get client => MockClient((req) async {
    final p = req.url.path;
    final key = p.startsWith('/search')
        ? 'search'
        : p.endsWith('/repos')
        ? 'repos'
        : p.endsWith('/events/public')
        ? 'events'
        : 'user';
    calls[key] = (calls[key] ?? 0) + 1;
    return switch (key) {
      'search' => search!(),
      'repos' => repos!(),
      'events' => events!(),
      _ => user!(),
    };
  });
}

/// [gh]를 쓰는 저장소. 캐시는 메모리.
GithubStatsRepository repositoryFor(
  FakeGithub gh, {
  KeyValueStore? store,
  DateTime Function()? now,
}) => GithubStatsRepository(
  client: GithubClient(httpClient: gh.client),
  cache: StatsCache(store ?? MemoryStore(), now: now),
);
