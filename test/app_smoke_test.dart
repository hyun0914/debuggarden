import 'package:debuggarden/ui/app.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_github.dart';

void main() {
  testWidgets('앱이 입력 화면과 서비스명을 보여준다', (tester) async {
    await tester.pumpWidget(
      DebuggardenApp(repository: repositoryFor(FakeGithub())),
    );
    expect(find.text('Debuggarden'), findsOneWidget);
    expect(find.text('Chomp 보러 가기'), findsOneWidget);
  });
}
