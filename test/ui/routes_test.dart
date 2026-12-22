import 'package:debuggarden/ui/routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('라우트', () {
    test('userRoute ↔ userFromRoute 왕복', () {
      expect(userRoute('octocat'), '/?user=octocat');
      expect(userFromRoute(userRoute('octo-cat')), 'octo-cat');
    });
    test('user 없음/빈 값 → null', () {
      expect(userFromRoute('/'), isNull);
      expect(userFromRoute('/?user='), isNull);
      expect(userFromRoute('/?user=%20'), isNull);
      expect(userFromRoute(null), isNull);
    });
    test('다른 쿼리와 함께 있어도 읽는다', () {
      expect(userFromRoute('/?utm=x&user=octocat'), 'octocat');
    });
    test('gallery 판별', () {
      expect(isGalleryRoute('/?gallery'), isTrue);
      expect(isGalleryRoute('/?user=a'), isFalse);
    });
  });

  group('입력 정리', () {
    const cases = {
      'octocat': 'octocat',
      '  octocat  ': 'octocat',
      '@octocat': 'octocat',
      'github.com/octocat': 'octocat',
      'https://github.com/octocat': 'octocat',
      'https://www.github.com/octocat/': 'octocat',
      'https://github.com/octocat/hello-world': 'octocat',
      'HTTPS://GITHUB.COM/Octocat?tab=repositories': 'Octocat',
      '': '',
    };
    cases.forEach((input, expected) {
      test('"$input" → "$expected"', () {
        expect(normalizeUsernameInput(input), expected);
      });
    });
  });
}
