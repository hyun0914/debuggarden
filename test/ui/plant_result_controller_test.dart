import 'package:debuggarden/data/github_api_exception.dart';
import 'package:debuggarden/domain/plant_traits.dart';
import 'package:debuggarden/ui/result/plant_result_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../helpers/fake_github.dart';

void main() {
  final now = DateTime.utc(2026, 12, 22);

  PlantResultController controllerFor(
    FakeGithub gh, [
    String user = 'octocat',
  ]) => PlantResultController(
    repository: repositoryFor(gh, now: () => now),
    username: user,
    now: () => now,
  );

  test('처음에는 로딩, 성공하면 속성까지 계산한다', () async {
    final c = controllerFor(FakeGithub());
    expect(c.state, isA<ResultLoading>());
    await c.load();
    final s = c.state as ResultLoaded;
    expect(s.stats.username, 'Octocat');
    expect(s.traits.stage, GrowthStage.youngFlytrap); // 커밋 321
    expect(s.traits.condition, Condition.lively); // 2일 전 푸시
    expect(s.computedAt, now);
  });

  test('404 → ResultFailed(UserNotFound)', () async {
    final gh = FakeGithub()..user = () => http.Response('{}', 404);
    final c = controllerFor(gh, 'ghost');
    await c.load();
    expect((c.state as ResultFailed).error, isA<UserNotFoundException>());
  });

  test('다시 시도하면 로딩을 거쳐 성공한다', () async {
    final gh = FakeGithub()..user = () => http.Response('', 500);
    final c = controllerFor(gh);
    await c.load();
    expect(c.state, isA<ResultFailed>());

    gh.user = FakeGithub().user;
    final seen = <Type>[];
    c.addListener(() => seen.add(c.state.runtimeType));
    await c.load();
    expect(seen, [ResultLoading, ResultLoaded]);
  });

  test('예상 못 한 응답 형식도 오류 상태로 바꾼다', () async {
    final gh = FakeGithub()..user = () => FakeGithub.ok({'login': 1});
    final c = controllerFor(gh);
    await c.load();
    expect((c.state as ResultFailed).error, isA<GithubNetworkException>());
  });

  test('dispose 뒤에 응답이 와도 알림을 보내지 않는다', () async {
    final c = controllerFor(FakeGithub());
    final future = c.load();
    c.dispose();
    await future; // 예외 없이 끝나야 한다
  });
}
