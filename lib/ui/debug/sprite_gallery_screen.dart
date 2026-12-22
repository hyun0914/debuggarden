import 'package:flutter/material.dart';

import '../../domain/plant_traits.dart';
import '../labels.dart';
import '../painter/plant_scene.dart';
import '../plant_view.dart';

/// 디버그 전용: 단계·품종·컨디션·외형 속성 조합을 한 화면에 보여준다.
class SpriteGalleryScreen extends StatelessWidget {
  const SpriteGalleryScreen({super.key, this.animate = true});

  /// 테스트에서는 끈다 (무한 애니메이션 방지).
  final bool animate;

  static List<_Section> get _sections => [
    _Section('단계 × 컨디션', [
      for (final c in Condition.values)
        _Row(conditionLabel(c), [
          for (final s in GrowthStage.values)
            _Cell(stageLabel(s), PlantAppearance(stage: s, condition: c)),
        ]),
    ]),
    _Section('스타 장식 (성체)', [
      _Row('', [
        for (final a in StarAdornment.values)
          _Cell(
            starAdornmentLabel(a),
            PlantAppearance(stage: GrowthStage.adult, starAdornment: a),
          ),
      ]),
      _Row('', [
        for (final a in StarAdornment.values)
          _Cell(
            starAdornmentLabel(a),
            PlantAppearance(stage: GrowthStage.seed, starAdornment: a),
          ),
      ]),
    ]),
    _Section('덩굴 · 계정 나이 (어린 파리지옥)', [
      _Row('', [
        for (final n in [1, 2, 3])
          _Cell(
            '덩굴 $n개',
            PlantAppearance(stage: GrowthStage.youngFlytrap, vineCount: n),
          ),
        for (final a in AgeMark.values)
          _Cell(
            ageMarkLabel(a),
            PlantAppearance(stage: GrowthStage.youngFlytrap, ageMark: a),
          ),
      ]),
    ]),
    _Section('단계 × 품종', [
      for (final b in Breed.values)
        _Row(breedLabel(b), [
          for (final s in GrowthStage.values)
            _Cell(stageLabel(s), PlantAppearance(stage: s, breed: b)),
        ]),
    ]),
    _Section('풀옵션', [
      _Row('', [
        for (final b in Breed.values)
          _Cell(
            breedLabel(b),
            PlantAppearance(
              stage: GrowthStage.legendaryMonster,
              breed: b,
              condition: Condition.lively,
              starAdornment: StarAdornment.goldenAura,
              vineCount: 3,
              ageMark: AgeMark.thickRoots,
            ),
          ),
      ]),
    ]),
  ];

  static const double _tile = 128;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('스프라이트 갤러리 (디버그)')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final section in _sections) ...[
                Text(section.title, style: textTheme.titleLarge),
                const SizedBox(height: 8),
                for (final row in section.rows) ...[
                  if (row.label.isNotEmpty)
                    Text(row.label, style: textTheme.titleSmall),
                  Row(
                    children: [
                      for (final cell in row.cells)
                        Padding(
                          padding: const EdgeInsets.only(right: 12, bottom: 8),
                          child: Column(
                            children: [
                              ColoredBox(
                                color: const Color(0xFFEFF5EF),
                                child: PlantView(
                                  look: cell.look,
                                  size: _tile,
                                  animate: animate,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(cell.label, style: textTheme.bodySmall),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Section {
  const _Section(this.title, this.rows);
  final String title;
  final List<_Row> rows;
}

class _Row {
  const _Row(this.label, this.cells);
  final String label;
  final List<_Cell> cells;
}

class _Cell {
  const _Cell(this.label, this.look);
  final String label;
  final PlantAppearance look;
}
