import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/github_stats.dart';
import 'github_api_exception.dart';
import 'github_dto.dart';

/// 인증 없는 GitHub REST API 클라이언트. 토큰을 절대 보내지 않는다.
class GithubClient {
  GithubClient({http.Client? httpClient, Uri? baseUri})
    : _http = httpClient ?? http.Client(),
      _base = baseUri ?? Uri.parse('https://api.github.com');

  final http.Client _http;
  final Uri _base;

  static const _headers = {
    'Accept': 'application/vnd.github+json',
    'X-GitHub-Api-Version': '2022-11-28',
  };

  /// 한 페이지에 받는 최대 개수 (API 상한).
  static const perPage = 100;

  Future<UserDto> fetchUser(String username) async {
    final json = await _getJson(['users', username], username: username);
    return UserDto.fromJson(json as Map<String, dynamic>);
  }

  /// 본인 소유 저장소 첫 페이지 (최대 [perPage]개).
  Future<List<RepoSummary>> fetchRepos(String username) async {
    final json = await _getJson(
      ['users', username, 'repos'],
      query: {'per_page': '$perPage', 'type': 'owner'},
      username: username,
    );
    return [
      for (final r in json as List<dynamic>)
        repoSummaryFromJson(r as Map<String, dynamic>),
    ];
  }

  /// 공개 저장소 기본 브랜치 기준 커밋 수 근사치.
  Future<int> fetchCommitCount(String username) async {
    final json = await _getJson(
      ['search', 'commits'],
      query: {'q': 'author:$username', 'per_page': '1'},
    );
    return commitCountFromJson(json as Map<String, dynamic>);
  }

  /// 최근 공개 이벤트 첫 페이지에서 마지막 푸시 시각.
  Future<DateTime?> fetchLastPushAt(String username) async {
    final json = await _getJson(
      ['users', username, 'events', 'public'],
      query: {'per_page': '$perPage'},
      username: username,
    );
    return lastPushAtFromEvents(json as List<dynamic>);
  }

  void close() => _http.close();

  /// [username]을 주면 404를 [UserNotFoundException]으로 바꾼다.
  Future<Object?> _getJson(
    List<String> path, {
    Map<String, String>? query,
    String? username,
  }) async {
    final uri = _base.replace(
      pathSegments: [..._base.pathSegments.where((s) => s.isNotEmpty), ...path],
      queryParameters: query,
    );

    final http.Response res;
    try {
      res = await _http.get(uri, headers: _headers);
    } catch (e) {
      throw GithubNetworkException(e);
    }

    if (res.statusCode == 200) {
      try {
        return jsonDecode(res.body);
      } on FormatException catch (e) {
        throw GithubNetworkException(e);
      }
    }
    if (res.statusCode == 404 && username != null) {
      throw UserNotFoundException(username);
    }
    if (isRateLimited(res)) {
      throw RateLimitException(resetAt: parseRateLimitReset(res.headers));
    }
    throw GithubHttpException(res.statusCode);
  }
}

/// 403/429 중 호출 제한 때문인 응답인지.
///
/// 429는 항상 제한으로 본다. 403은 `x-ratelimit-remaining: 0`이거나
/// 본문에 "rate limit" 문구가 있을 때만 (2차 제한 포함).
bool isRateLimited(http.Response res) {
  if (res.statusCode == 429) return true;
  if (res.statusCode != 403) return false;
  if (res.headers['x-ratelimit-remaining'] == '0') return true;
  return res.body.toLowerCase().contains('rate limit');
}

/// `x-ratelimit-reset`(UTC epoch 초)을 시각으로. 없거나 잘못되면 null.
DateTime? parseRateLimitReset(Map<String, String> headers) {
  final seconds = int.tryParse(headers['x-ratelimit-reset'] ?? '');
  if (seconds == null) return null;
  return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
}

/// GitHub 유저명 규칙: 영숫자와 하이픈, 1~39자, 하이픈으로 시작·끝나지 않고
/// 연속 하이픈 없음.
final _usernamePattern = RegExp(
  r'^[A-Za-z0-9](?:[A-Za-z0-9]|-(?=[A-Za-z0-9])){0,38}$',
);

bool isValidUsername(String username) => _usernamePattern.hasMatch(username);
