import 'dart:io';

import 'package:debuggarden/domain/evolution_rules.dart';
import 'package:debuggarden/domain/github_stats.dart';
import 'package:debuggarden/domain/plant_traits.dart';
import 'package:debuggarden/ui/export/plant_svg.dart';
import 'package:debuggarden/ui/painter/plant_palette.dart';
import 'package:debuggarden/ui/painter/plant_scene.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime.utc(2026, 12, 22);

GithubStats stats({
  String username = 'octocat',
  int? commits = 150,
  String? lang = 'Dart',
  DateTime? lastPush,
}) => GithubStats(
  username: username,
  avatarUrl: '',
  publicRepos: 12,
  followers: 3,
  createdAt: DateTime.utc(2024, 1, 1),
  totalStars: 15,
  primaryLanguage: lang,
  totalCommits: commits,
  lastPushAt: lastPush,
  lastRepoPushAt: null,
  eventsAvailable: true,
  reposAvailable: true,
  reposTruncated: false,
);

String svgFor(GithubStats s) => plantCardSvg(
  stats: s,
  traits: evolve(s, now: now),
);

String hex(int argb) =>
    '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

void main() {
  test('SVG 문서 하나로 시작하고 끝난다', () {
    final svg = svgFor(stats());
    expect(svg, startsWith('<svg xmlns="http://www.w3.org/2000/svg"'));
    expect(svg, endsWith('</svg>'));
    expect('<svg'.allMatches(svg), hasLength(1));
    expect(svg, contains('width="$svgCardWidth" height="$svgCardHeight"'));
  });

  test('유저명, 단계, 희귀도, 품종을 글자로 넣는다', () {
    final svg = svgFor(stats());
    expect(svg, contains('octocat의 Chomp'));
    expect(svg, contains('3단계 · 어린 파리지옥'));
    expect(svg, contains('희귀도 희귀 · Dart 품종'));
    expect(svg, contains('커밋 150 · 스타 15 · 팔로워 3'));
  });

  test('커밋 수를 모르면 근사치와 ? 로 표시한다', () {
    final svg = svgFor(stats(commits: null));
    expect(svg, contains('(근사치)'));
    expect(svg, contains('커밋 ? ·'));
  });

  test('품종 팔레트의 몸 색으로 식물을 칠한다', () {
    // 보통 컨디션: 시들면 몸 색이 바래서 팔레트 원색과 달라진다.
    final recent = now.subtract(const Duration(days: 20));
    final dart = svgFor(stats(lang: 'Dart', lastPush: recent));
    final go = svgFor(stats(lang: 'Go', lastPush: recent));
    final dartBody = hex(paletteFor(Breed.dart).body.toARGB32());
    final goBody = hex(paletteFor(Breed.go).body.toARGB32());
    expect(dart, contains('fill="$dartBody"'));
    expect(dart, isNot(contains('fill="$goBody"')));
    expect(go, contains('fill="$goBody"'));
  });

  test('활기참이 아니면 애니메이션이 없다', () {
    final svg = svgFor(stats(lastPush: now.subtract(const Duration(days: 20))));
    expect(svg, isNot(contains('<style>')));
    expect(svg, isNot(contains('class="f')));
  });

  test('활기참이면 프레임마다 그룹을 두고 CSS로 돌린다', () {
    final svg = svgFor(stats(lastPush: now.subtract(const Duration(days: 1))));
    expect(svg, contains('<style>'));
    expect(svg, contains('@keyframes dg'));
    expect(svg, contains('prefers-reduced-motion'));
    for (var i = 0; i < sceneFrameCount; i++) {
      expect(svg, contains('class="f f$i"'));
    }
  });

  test('글자 속 특수문자를 이스케이프한다', () {
    final svg = svgFor(stats(username: 'a<b>&"c'));
    expect(svg, contains('a&lt;b&gt;&amp;&quot;c의 Chomp'));
    expect(svg, isNot(contains('a<b>')));
  });

  // 눈으로 확인할 때만: DEBUGGARDEN_SVG_PREVIEW=<폴더> flutter test test/ui/plant_svg_test.dart
  final previewDir = Platform.environment['DEBUGGARDEN_SVG_PREVIEW'];
  test('미리보기 파일 쓰기', () {
    final dir = Directory(previewDir!)..createSync(recursive: true);
    File('${dir.path}/lively.svg').writeAsStringSync(
      svgFor(stats(lastPush: now.subtract(const Duration(days: 1)))),
    );
  }, skip: previewDir == null);
}
