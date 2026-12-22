import 'package:debuggarden/data/github_api_exception.dart';
import 'package:debuggarden/ui/app.dart';
import 'package:debuggarden/ui/format.dart';
import 'package:debuggarden/ui/result/plant_card.dart';
import 'package:debuggarden/ui/result/result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../helpers/fake_github.dart';

final now = DateTime.utc(2026, 12, 22);

Widget app(FakeGithub gh, {String? route}) => DebuggardenApp(
  repository: repositoryFor(gh, now: () => now),
  initialRoute: route,
  now: () => now,
);

Finder inCard(Finder f) =>
    find.descendant(of: find.byType(PlantCard), matching: f);

/// 결과 화면의 식물은 활기차면 계속 움직이므로 pumpAndSettle 대신 몇 번 pump.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(() {});

  group('입력 화면', () {
    testWidgets('빈 입력은 안내 문구', (tester) async {
      await tester.pumpWidget(app(FakeGithub()));
      await tester.tap(find.text('Chomp 보러 가기'));
      await tester.pump();
      expect(find.text('GitHub 유저명을 입력해 주세요.'), findsOneWidget);
    });

    testWidgets('형식이 틀리면 호출 없이 안내 문구', (tester) async {
      final gh = FakeGithub();
      await tester.pumpWidget(app(gh));
      await tester.enterText(find.byType(TextField), 'bad name!');
      await tester.tap(find.text('Chomp 보러 가기'));
      await tester.pump();
      expect(find.textContaining('하이픈'), findsOneWidget);
      expect(gh.calls, isEmpty);
    });

    testWidgets('제출하면 결과 화면으로 가고, 뒤로 가기로 돌아온다', (tester) async {
      await tester.pumpWidget(app(FakeGithub()));
      await tester.enterText(
        find.byType(TextField),
        'https://github.com/octocat',
      );
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await settle(tester);
      expect(find.byType(PlantCard), findsOneWidget);
      expect(find.text('Octocat의 Chomp'), findsOneWidget);

      await tester.tap(find.byTooltip('다른 유저 보기'));
      await settle(tester);
      expect(find.text('Chomp 보러 가기'), findsOneWidget);
    });
  });

  group('결과 화면', () {
    testWidgets('?user= 링크로 바로 열린다', (tester) async {
      await tester.pumpWidget(app(FakeGithub(), route: '/?user=octocat'));
      expect(find.textContaining('키우는 중'), findsOneWidget);
      await settle(tester);
      expect(find.byType(PlantCard), findsOneWidget);
      expect(inCard(find.textContaining('3단계')), findsOneWidget);
      expect(find.text('321'), findsOneWidget); // 커밋
      expect(find.text('15'), findsWidgets); // 스타·팔로워
      expect(find.textContaining('처음 100개만'), findsOneWidget);

      // 공유 링크로 들어와도 뒤로 가면 입력 화면
      await tester.tap(find.byTooltip('다른 유저 보기'));
      await settle(tester);
      expect(find.text('Chomp 보러 가기'), findsOneWidget);
    });

    testWidgets('커밋 검색이 막히면 근사치 표시', (tester) async {
      final gh = FakeGithub()..search = FakeGithub.rateLimited;
      await tester.pumpWidget(app(gh, route: '/?user=octocat'));
      await settle(tester);
      expect(inCard(find.textContaining('(근사치)')), findsOneWidget);
      expect(find.textContaining('공개 저장소 수로'), findsOneWidget);
    });

    testWidgets('없는 유저 → 안내, 다시 시도 버튼 없음', (tester) async {
      final gh = FakeGithub()..user = () => http.Response('{}', 404);
      await tester.pumpWidget(app(gh, route: '/?user=ghost'));
      await settle(tester);
      expect(find.text('"ghost" 유저를 찾을 수 없어요'), findsOneWidget);
      expect(find.text('다시 시도'), findsNothing);
    });

    testWidgets('잘못된 형식의 ?user= → 형식 안내', (tester) async {
      await tester.pumpWidget(app(FakeGithub(), route: '/?user=a--b'));
      await settle(tester);
      expect(find.text('올바른 GitHub 유저명이 아니에요'), findsOneWidget);
    });

    testWidgets('제한 초과 → 안내와 풀리는 시각, 다시 시도로 회복', (tester) async {
      final gh = FakeGithub()..user = FakeGithub.rateLimited;
      await tester.pumpWidget(app(gh, route: '/?user=octocat'));
      await settle(tester);
      expect(find.text('GitHub 호출 한도를 넘었어요'), findsOneWidget);

      gh.user = FakeGithub().user;
      await tester.tap(find.text('다시 시도'));
      await settle(tester);
      expect(find.byType(PlantCard), findsOneWidget);
    });
  });

  group('오류 문구', () {
    test('제한 초과: 남은 분과 시각', () {
      final reset = now.add(const Duration(minutes: 7, seconds: 10));
      final (_, detail, retry) = errorMessage(
        RateLimitException(resetAt: reset),
        'x',
        now,
      );
      expect(detail, contains('약 8분 뒤'));
      expect(retry, isTrue);
    });

    test('제한 초과: 시각이 이미 지났으면 바로 가능', () {
      final (_, detail, _) = errorMessage(
        RateLimitException(resetAt: now.subtract(const Duration(minutes: 1))),
        'x',
        now,
      );
      expect(detail, contains('이제 다시 시도'));
    });

    test('제한 초과: 헤더 없음', () {
      final (_, detail, _) = errorMessage(const RateLimitException(), 'x', now);
      expect(detail, '잠시 후 다시 시도해 주세요.');
    });

    test('네트워크·HTTP 오류는 다시 시도 가능', () {
      expect(errorMessage(const GithubHttpException(502), 'x', now).$3, isTrue);
      expect(
        errorMessage(const GithubNetworkException('x'), 'x', now).$3,
        isTrue,
      );
    });
  });

  group('숫자 형식', () {
    test('천 단위 쉼표', () {
      expect(formatCount(0), '0');
      expect(formatCount(999), '999');
      expect(formatCount(1000), '1,000');
      expect(formatCount(1234567), '1,234,567');
    });
    test('큰 수는 만·억으로 줄인다', () {
      expect(formatCompact(99999), '99,999');
      expect(formatCompact(100000), '10만');
      expect(formatCompact(334921), '33.4만');
      expect(formatCompact(269982), '26.9만');
      expect(formatCompact(1234567), '123만');
      expect(formatCompact(99999999), '9,999만');
      expect(formatCompact(100000000), '1억');
      expect(formatCompact(488822692), '4.8억');
      expect(formatCompact(123456789012), '1,234억');
    });
  });

  group('반응형', () {
    Future<void> openAt(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(FakeGithub(), route: '/?user=octocat'));
      await settle(tester);
    }

    testWidgets('휴대폰 폭(360)에서도 넘치지 않고, 성장 기록은 카드 아래', (tester) async {
      await openAt(tester, const Size(360, 800));
      expect(tester.takeException(), isNull);
      final card = tester.getRect(find.byType(PlantCard));
      expect(card.right, lessThanOrEqualTo(360));
      final panel = tester.getTopLeft(find.text('Chomp는 이렇게 자랐어요'));
      expect(panel.dy, greaterThan(card.bottom));
    });

    testWidgets('넓은 화면에서는 성장 기록이 카드 옆', (tester) async {
      await openAt(tester, const Size(1280, 1000));
      expect(tester.takeException(), isNull);
      final card = tester.getRect(find.byType(PlantCard));
      final panel = tester.getTopLeft(find.text('Chomp는 이렇게 자랐어요'));
      expect(panel.dx, greaterThan(card.right));
    });
  });
}
