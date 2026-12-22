import 'package:debuggarden/domain/plant_traits.dart';
import 'package:debuggarden/ui/app.dart';
import 'package:debuggarden/ui/painter/plant_scene.dart';
import 'package:debuggarden/ui/plant_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_github.dart';

void main() {
  testWidgets('갤러리가 예외 없이 그려진다', (tester) async {
    tester.view.physicalSize = const Size(1200, 8000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      DebuggardenApp(
        repository: repositoryFor(FakeGithub()),
        initialRoute: '/?gallery',
        animateGallery: false,
      ),
    );
    // 단계×컨디션 20 + 스타 10 + 덩굴·나이 6 + 단계×품종 + 풀옵션(품종마다 1)
    final breeds = Breed.values.length;
    final stages = GrowthStage.values.length;
    expect(
      find.byType(PlantView),
      findsNWidgets(36 + breeds * stages + breeds),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('아주 작은 크기에서도 예외 없이 그린다', (tester) async {
    await tester.pumpWidget(
      const Center(
        child: PlantView(
          look: PlantAppearance(stage: GrowthStage.legendaryMonster),
          size: 10,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('활기참은 애니메이션이 돌고, dispose 후 정리된다', (tester) async {
    await tester.pumpWidget(
      const Center(
        child: PlantView(
          look: PlantAppearance(
            stage: GrowthStage.adult,
            condition: Condition.lively,
          ),
        ),
      ),
    );
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(PlantView.frameDuration * 3);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('animate: false면 움직이지 않는다', (tester) async {
    await tester.pumpWidget(
      const Center(
        child: PlantView(
          look: PlantAppearance(
            stage: GrowthStage.adult,
            condition: Condition.lively,
          ),
          animate: false,
        ),
      ),
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('애니메이션 줄이기 설정이면 움직이지 않는다', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Center(
          child: PlantView(
            look: PlantAppearance(
              stage: GrowthStage.adult,
              condition: Condition.lively,
            ),
          ),
        ),
      ),
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('보통 컨디션은 움직이지 않는다', (tester) async {
    await tester.pumpWidget(
      const Center(
        child: PlantView(look: PlantAppearance(stage: GrowthStage.adult)),
      ),
    );
    expect(tester.hasRunningAnimations, isFalse);
  });
}
