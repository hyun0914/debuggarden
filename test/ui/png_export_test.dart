import 'dart:typed_data';

import 'package:debuggarden/ui/app.dart';
import 'package:debuggarden/ui/export/card_capture.dart';
import 'package:debuggarden/ui/export/download.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_github.dart';

final now = DateTime.utc(2026, 12, 22);

const pngSignature = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openResult(WidgetTester tester, PngSaver saver) async {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DebuggardenApp(
      repository: repositoryFor(FakeGithub(), now: () => now),
      initialRoute: '/?user=octocat',
      now: () => now,
      savePng: saver,
    ),
  );
  await settle(tester);
}

/// 실제 이미지 인코딩은 테스트 가짜 시간에서 끝나지 않아 runAsync로 기다린다.
Future<void> tapSave(WidgetTester tester) async {
  await tester.tap(find.text('PNG로 저장'));
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
  await settle(tester);
}

void main() {
  testWidgets('저장하면 카드 PNG를 유저명 파일 이름으로 넘긴다', (tester) async {
    Uint8List? saved;
    String? name;
    await openResult(tester, (bytes, filename) async {
      saved = bytes;
      name = filename;
      return SaveOutcome.downloaded;
    });

    await tapSave(tester);

    expect(name, 'debuggarden-Octocat.png');
    expect(saved, isNotNull);
    expect(saved!.sublist(0, 8), pngSignature);
    expect(find.text('카드를 PNG로 저장했어요.'), findsOneWidget);
  });

  testWidgets('저장 실패 시 안내 문구', (tester) async {
    await openResult(tester, (_, _) async => throw Exception('blocked'));
    await tapSave(tester);
    expect(find.text('저장하지 못했어요. 다시 시도해 주세요.'), findsOneWidget);
    // 다시 누를 수 있게 버튼이 돌아온다
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('PNG로 저장'),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(button.onPressed, isNotNull);
  });

  testWidgets('공유 시트를 닫으면 아무 안내도 띄우지 않는다', (tester) async {
    await openResult(tester, (_, _) async => SaveOutcome.cancelled);
    await tapSave(tester);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('공유하면 공유 안내', (tester) async {
    await openResult(tester, (_, _) async => SaveOutcome.shared);
    await tapSave(tester);
    expect(find.text('카드를 공유했어요.'), findsOneWidget);
  });

  test('파일 이름', () {
    expect(cardFilename('octocat'), 'debuggarden-octocat.png');
  });

  test('웹이 아닌 환경의 다운로드는 UnsupportedError', () {
    expect(
      downloadBytes(Uint8List(0), filename: 'a.png', mimeType: 'image/png'),
      throwsUnsupportedError,
    );
  });
}
