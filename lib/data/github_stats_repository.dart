import 'dart:async';

import '../domain/github_stats.dart';
import 'github_api_exception.dart';
import 'github_client.dart';
import 'stats_cache.dart';

/// 유저명 하나로 [GithubStats]를 만든다. 캐시 → API 순서.
///
/// 호출 순서: 프로필 → 저장소 → (병렬) 커밋 검색, 이벤트.
/// 프로필은 필수라 실패하면 예외를 던진다. 나머지는 실패해도 가능한 데이터로
/// 결과를 만들고, 무엇이 빠졌는지 플래그로 남긴다.
class GithubStatsRepository {
  GithubStatsRepository({required this._client, required this._cache});

  final GithubClient _client;
  final StatsCache _cache;

  /// 모든 호출이 성공한 결과의 캐시 유지 시간.
  static const completeTtl = Duration(hours: 1);

  /// 일부 호출이 실패한 결과의 캐시 유지 시간. 짧게 둬서 곧 다시 시도하게 한다.
  static const partialTtl = Duration(minutes: 5);

  /// 같은 유저를 동시에 여러 번 요청하면 호출을 한 번만 한다.
  final Map<String, Future<GithubStats>> _inFlight = {};

  /// 실패 시 [GithubApiException]을 던진다.
  Future<GithubStats> load(String rawUsername) {
    final username = rawUsername.trim();
    if (!isValidUsername(username)) {
      return Future.error(InvalidUsernameException(username));
    }
    final key = username.toLowerCase();
    return _inFlight[key] ??= _load(username).whenComplete(() {
      // 블록 본문 필수: `=> remove(key)`는 이 Future 자신을 돌려줘서
      // whenComplete가 자기 자신을 기다리며 멈춘다.
      _inFlight.remove(key);
    });
  }

  Future<GithubStats> _load(String username) async {
    final cached = await _cache.get(username);
    if (cached != null) return cached;

    final user = await _client.fetchUser(username);
    // 이후 호출은 GitHub가 돌려준 정확한 표기(login)로 한다.
    final login = user.login;

    final repos = await _optional(() => _client.fetchRepos(login));
    final (commits, lastPush) = await (
      _optional(() => _client.fetchCommitCount(login)),
      _optional(() => _client.fetchLastPushAt(login)),
    ).wait;

    final aggregate = aggregateRepos(repos.value ?? const []);
    final stats = GithubStats(
      username: login,
      avatarUrl: user.avatarUrl,
      publicRepos: user.publicRepos,
      followers: user.followers,
      createdAt: user.createdAt,
      totalStars: aggregate.totalStars,
      primaryLanguage: aggregate.primaryLanguage,
      totalCommits: commits.value,
      lastPushAt: lastPush.value,
      lastRepoPushAt: aggregate.lastPushedAt,
      eventsAvailable: lastPush.ok,
      reposAvailable: repos.ok,
      reposTruncated: repos.ok && user.publicRepos > GithubClient.perPage,
    );

    final complete = repos.ok && commits.ok && lastPush.ok;
    await _cache.put(stats, ttl: complete ? completeTtl : partialTtl);
    return stats;
  }

  /// 실패를 값으로 바꾼다. 결과가 null일 수 있는 호출이 있어서 성공 여부를 따로 둔다.
  Future<_Result<T>> _optional<T>(Future<T> Function() call) async {
    try {
      return _Result.success(await call());
    } on GithubApiException {
      return const _Result.failure();
    }
  }
}

class _Result<T> {
  const _Result.success(this.value) : ok = true;
  const _Result.failure() : value = null, ok = false;

  final T? value;
  final bool ok;
}
