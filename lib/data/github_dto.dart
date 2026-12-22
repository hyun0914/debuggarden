// GitHub REST 응답 JSON에서 필요한 값만 꺼낸다.

import '../domain/github_stats.dart';

/// `GET /users/{username}` 중 쓰는 값.
class UserDto {
  const UserDto({
    required this.login,
    required this.avatarUrl,
    required this.publicRepos,
    required this.followers,
    required this.createdAt,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) => UserDto(
    login: json['login'] as String,
    avatarUrl: json['avatar_url'] as String? ?? '',
    publicRepos: json['public_repos'] as int? ?? 0,
    followers: json['followers'] as int? ?? 0,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  final String login;
  final String avatarUrl;
  final int publicRepos;
  final int followers;
  final DateTime createdAt;
}

/// `GET /users/{username}/repos` 항목 하나를 [RepoSummary]로.
RepoSummary repoSummaryFromJson(Map<String, dynamic> json) => RepoSummary(
  stars: json['stargazers_count'] as int? ?? 0,
  language: json['language'] as String?,
  fork: json['fork'] as bool? ?? false,
  pushedAt: DateTime.tryParse(json['pushed_at'] as String? ?? ''),
);

/// `GET /search/commits` 응답의 `total_count`.
int commitCountFromJson(Map<String, dynamic> json) =>
    json['total_count'] as int? ?? 0;

/// 이벤트 목록에서 가장 최근 PushEvent의 시각. 없으면 null.
DateTime? lastPushAtFromEvents(List<dynamic> events) {
  DateTime? latest;
  for (final e in events) {
    if (e is! Map<String, dynamic> || e['type'] != 'PushEvent') continue;
    final raw = e['created_at'];
    if (raw is! String) continue;
    final t = DateTime.tryParse(raw);
    if (t != null && (latest == null || t.isAfter(latest))) latest = t;
  }
  return latest;
}
