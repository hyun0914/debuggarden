/// GitHub 공개 데이터를 집계한 결과. 진화 규칙의 입력이다.
class GithubStats {
  const GithubStats({
    required this.username,
    required this.avatarUrl,
    required this.publicRepos,
    required this.followers,
    required this.createdAt,
    required this.totalStars,
    required this.primaryLanguage,
    required this.totalCommits,
    required this.lastPushAt,
    required this.lastRepoPushAt,
    required this.eventsAvailable,
    required this.reposAvailable,
    required this.reposTruncated,
  });

  final String username;
  final String avatarUrl;
  final int publicRepos;
  final int followers;
  final DateTime createdAt;

  /// 포크가 아닌 저장소의 스타 합계.
  final int totalStars;

  /// 포크가 아닌 저장소의 주 언어. 없으면 null.
  final String? primaryLanguage;

  /// 커밋 검색 결과(근사치). 검색이 실패하거나 제한에 걸리면 null.
  final int? totalCommits;

  /// 이벤트 API에서 찾은 마지막 PushEvent 시각. 없으면 null.
  ///
  /// 이벤트 API는 최근 30일치만 주므로, 그보다 오래된 푸시는 알 수 없다.
  final DateTime? lastPushAt;

  /// 포크가 아닌 본인 저장소들의 `pushed_at` 중 가장 최근 값. 없으면 null.
  ///
  /// 이벤트 API의 30일 한계를 보완하는 보조 기준이다. 다른 사람 저장소에
  /// 푸시한 활동은 들어가지 않고, 협업자가 내 저장소에 푸시한 것은 들어간다.
  final DateTime? lastRepoPushAt;

  /// 이벤트 API 호출에 성공했는지. false면 [lastPushAt]을 믿을 수 없다.
  final bool eventsAvailable;

  /// 저장소 목록 호출에 성공했는지. false면 스타·주 언어를 믿을 수 없다.
  final bool reposAvailable;

  /// 저장소가 100개를 넘어 첫 페이지만 집계했는지.
  final bool reposTruncated;
}

/// 집계에 필요한 저장소 정보만 담은 요약.
class RepoSummary {
  const RepoSummary({
    required this.stars,
    required this.language,
    required this.fork,
    this.pushedAt,
  });

  final int stars;
  final String? language;
  final bool fork;

  /// 저장소에 마지막으로 푸시된 시각. 빈 저장소면 null.
  final DateTime? pushedAt;
}

/// [RepoSummary] 목록을 집계한 값.
class RepoAggregate {
  const RepoAggregate({
    required this.totalStars,
    required this.primaryLanguage,
    required this.lastPushedAt,
  });

  final int totalStars;
  final String? primaryLanguage;
  final DateTime? lastPushedAt;
}

/// 포크가 아닌 저장소만으로 스타 합계, 주 언어(최빈값), 마지막 푸시 시각을 구한다.
///
/// 포크는 만들 때 원본의 `pushed_at`을 물려받을 수 있어 푸시 시각에서도 뺀다.
///
/// 주 언어 개수가 같으면 목록에서 먼저 나온 언어를 고른다.
RepoAggregate aggregateRepos(Iterable<RepoSummary> repos) {
  var stars = 0;
  DateTime? lastPushed;
  final counts = <String, int>{}; // 삽입 순서 유지
  for (final repo in repos) {
    if (repo.fork) continue;
    stars += repo.stars;
    final pushed = repo.pushedAt;
    if (pushed != null && (lastPushed == null || pushed.isAfter(lastPushed))) {
      lastPushed = pushed;
    }
    final lang = repo.language;
    if (lang != null && lang.isNotEmpty) {
      counts[lang] = (counts[lang] ?? 0) + 1;
    }
  }

  String? primary;
  var best = 0;
  counts.forEach((lang, count) {
    if (count > best) {
      best = count;
      primary = lang;
    }
  });
  return RepoAggregate(
    totalStars: stars,
    primaryLanguage: primary,
    lastPushedAt: lastPushed,
  );
}
