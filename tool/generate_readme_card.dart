// GitHub 프로필 README용 식물 카드(SVG)를 만든다.
//
// 실행:
//   flutter test tool/generate_readme_card.dart \
//     --dart-define=GITHUB_USER=octocat \
//     --dart-define=OUTPUT=debuggarden.svg
//
// 앱과 같은 팔레트(dart:ui의 Color)를 쓰려고 Flutter 테스트 러너로 돌린다.
// testWidgets가 아닌 test를 써서 실제 네트워크 호출을 막지 않게 한다.
// GitHub API는 웹 앱과 똑같이 토큰 없이 부른다.
//
// 일부 호출이 실패한 결과(근사치)는, 이미 파일이 있으면 덮어쓰지 않는다.
// 호출 제한에 잠깐 걸린 날 식물이 근사치로 바뀌었다 돌아오는 걸 막기 위해서다.

import 'dart:io';

import 'package:debuggarden/data/github_client.dart';
import 'package:debuggarden/data/github_stats_repository.dart';
import 'package:debuggarden/data/stats_cache.dart';
import 'package:debuggarden/domain/evolution_rules.dart';
import 'package:debuggarden/domain/github_stats.dart';
import 'package:debuggarden/ui/export/plant_svg.dart';
import 'package:flutter_test/flutter_test.dart';

const _username = String.fromEnvironment('GITHUB_USER');
const _output = String.fromEnvironment(
  'OUTPUT',
  defaultValue: 'debuggarden.svg',
);

/// 모든 호출이 성공해 근사치 없이 만든 결과인지.
bool isComplete(GithubStats s) =>
    s.totalCommits != null && s.eventsAvailable && s.reposAvailable;

void main() {
  test('README 카드 생성', () async {
    if (_username.isEmpty) {
      fail('--dart-define=GITHUB_USER=<유저명> 을 넣어 주세요.');
    }

    final client = GithubClient();
    try {
      final repo = GithubStatsRepository(
        client: client,
        cache: StatsCache(MemoryStore()),
      );
      final stats = await repo.load(_username);
      final file = File(_output);

      if (!isComplete(stats) && file.existsSync()) {
        stderr.writeln(
          '일부 데이터를 불러오지 못해 기존 $_output 을 그대로 둡니다. '
          '(커밋 ${stats.totalCommits != null}, 이벤트 ${stats.eventsAvailable}, '
          '저장소 ${stats.reposAvailable})',
        );
        return;
      }

      final traits = evolve(stats, now: DateTime.now().toUtc());
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(plantCardSvg(stats: stats, traits: traits));
      stdout.writeln(
        '${stats.username}: ${traits.stage.level}단계, '
        '${traits.condition.name}, ${traits.rarity.name} → $_output',
      );
    } finally {
      client.close();
    }
  }, timeout: const Timeout(Duration(minutes: 2)));
}
