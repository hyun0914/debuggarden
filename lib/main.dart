import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'data/github_client.dart';
import 'data/github_stats_repository.dart';
import 'data/stats_cache.dart';
import 'ui/app.dart';

void main() {
  // `#/` 없이 `/?user=이름` 형태의 주소를 쓴다.
  usePathUrlStrategy();
  final repository = GithubStatsRepository(
    client: GithubClient(),
    cache: StatsCache(SharedPrefsStore()),
  );
  runApp(DebuggardenApp(repository: repository));
}
