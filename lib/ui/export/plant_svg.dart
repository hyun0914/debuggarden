// GitHub 프로필 README에 넣을 식물 카드를 SVG 문자열로 만든다.
//
// 웹 화면과 같은 격자(composeScene)와 팔레트를 쓴다. 활기참이면 프레임을
// CSS 애니메이션으로 돌린다. GitHub README의 <img>는 스크립트를 막지만
// SVG 안의 CSS 애니메이션은 돌아간다.

import '../../domain/github_stats.dart';
import '../../domain/plant_traits.dart';
import '../format.dart';
import '../labels.dart';
import '../painter/pixel_sprite.dart';
import '../painter/plant_palette.dart';
import '../painter/plant_scene.dart';
import '../painter/sprites.dart';
import '../plant_view.dart';

/// 카드 크기와 배치 (px).
const int svgCardWidth = 480;
const int svgCardHeight = 200;
const int _plantCell = 5; // 32칸 × 5 = 160
const int _plantLeft = 20;
const int _plantTop = 20;
const int _textLeft = 200;

const String _fontFamily =
    "-apple-system, BlinkMacSystemFont, 'Segoe UI', 'Apple SD Gothic Neo', "
    "'Noto Sans KR', 'Malgun Gothic', sans-serif";

/// [stats]와 [traits]로 카드 SVG를 만든다.
String plantCardSvg({required GithubStats stats, required PlantTraits traits}) {
  final look = PlantAppearance.fromTraits(traits);
  final palette = paletteFor(look.breed).forCondition(look.condition);
  final user = _escape(stats.username);

  final buf = StringBuffer()
    ..write('<svg xmlns="http://www.w3.org/2000/svg" ')
    ..write('width="$svgCardWidth" height="$svgCardHeight" ')
    ..write('viewBox="0 0 $svgCardWidth $svgCardHeight" ')
    ..write('role="img" aria-label="$user의 Chomp: ')
    ..write('${traits.stage.level}단계 ${stageLabel(traits.stage)}">')
    ..write('<title>$user의 Chomp · Debuggarden</title>');

  if (look.animated) buf.write(_animationStyle());

  // 카드 배경과 식물 칸.
  buf
    ..write('<rect x="0.5" y="0.5" width="${svgCardWidth - 1}" ')
    ..write('height="${svgCardHeight - 1}" rx="12" fill="#F6FAF6" ')
    ..write('stroke="#C8E6C9"/>')
    ..write('<rect x="$_plantLeft" y="$_plantTop" ')
    ..write('width="${canvasSize * _plantCell}" ')
    ..write('height="${canvasSize * _plantCell}" rx="8" fill="#E3F1E3"/>');

  _writePlant(buf, look, palette);
  _writeText(buf, stats, traits);

  buf.write('</svg>');
  return buf.toString();
}

/// 프레임 [i]만 [i]번째 1/4 구간에 보이게 한다. 모션 줄이기 설정이면 첫 프레임 고정.
String _animationStyle() {
  final frameMs = PlantView.frameDuration.inMilliseconds;
  final cycleMs = frameMs * sceneFrameCount;
  final visible = 100 / sceneFrameCount;
  final delays = [
    for (var i = 0; i < sceneFrameCount; i++)
      '.f$i{animation-delay:${i * frameMs}ms}',
  ].join();
  return '<style>'
      '.f{opacity:0;animation:dg ${cycleMs}ms steps(1,end) infinite}'
      '@keyframes dg{0%{opacity:1}${_pct(visible)}%{opacity:0}'
      '100%{opacity:0}}'
      '$delays'
      '@media (prefers-reduced-motion:reduce){.f{animation:none}'
      '.f0{opacity:1}}'
      '</style>';
}

String _pct(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

/// 모든 프레임에서 같은 칸은 한 번만 그리고, 달라지는 칸만 프레임별로 그린다.
void _writePlant(StringBuffer buf, PlantAppearance look, PlantPalette palette) {
  final frames = look.animated
      ? [for (var f = 0; f < sceneFrameCount; f++) composeScene(look, frame: f)]
      : [composeScene(look)];

  final base = PixelGrid(canvasSize, canvasSize);
  final layers = [
    for (var i = 0; i < frames.length; i++) PixelGrid(canvasSize, canvasSize),
  ];
  for (var y = 0; y < canvasSize; y++) {
    for (var x = 0; x < canvasSize; x++) {
      final first = frames.first[(x, y)];
      final same = frames.every((g) => g[(x, y)] == first);
      if (same) {
        if (first != null) base.set(x, y, first);
        continue;
      }
      for (var i = 0; i < frames.length; i++) {
        final role = frames[i][(x, y)];
        if (role != null) layers[i].set(x, y, role);
      }
    }
  }

  buf.write(
    '<g shape-rendering="crispEdges" '
    'transform="translate($_plantLeft $_plantTop)">',
  );
  _writeGrid(buf, base, palette);
  if (frames.length > 1) {
    for (var i = 0; i < layers.length; i++) {
      buf.write('<g class="f f$i">');
      _writeGrid(buf, layers[i], palette);
      buf.write('</g>');
    }
  }
  buf.write('</g>');
}

/// 같은 색이 가로로 이어지는 칸은 사각형 하나로 합친다.
void _writeGrid(StringBuffer buf, PixelGrid grid, PlantPalette palette) {
  for (var y = 0; y < grid.height; y++) {
    var x = 0;
    while (x < grid.width) {
      final role = grid[(x, y)];
      if (role == null) {
        x++;
        continue;
      }
      final color = _hex(palette, role);
      var end = x + 1;
      while (end < grid.width) {
        final next = grid[(end, y)];
        if (next == null || _hex(palette, next) != color) break;
        end++;
      }
      buf.write(
        '<rect x="${x * _plantCell}" y="${y * _plantCell}" '
        'width="${(end - x) * _plantCell}" height="$_plantCell" '
        'fill="$color"/>',
      );
      x = end;
    }
  }
}

String _hex(PlantPalette palette, PixelRole role) {
  final argb = palette.colorOf(role).toARGB32();
  return '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

void _writeText(StringBuffer buf, GithubStats stats, PlantTraits traits) {
  final user = stats.username; // _text가 이스케이프한다.
  final stage =
      '${traits.stage.level}단계 · ${stageLabel(traits.stage)}'
      '${traits.stageApproximate ? ' (근사치)' : ''}';
  final condition = traits.conditionUnknown
      ? '컨디션 알 수 없음'
      : '컨디션 ${conditionLabel(traits.condition)}';
  final commits = stats.totalCommits == null
      ? '?'
      : formatCompact(stats.totalCommits!);
  final stars = stats.reposAvailable ? formatCompact(stats.totalStars) : '?';

  buf
    ..write('<g font-family="$_fontFamily" fill="#1D2B1F">')
    ..write(_text(_textLeft, 48, '$user의 Chomp', size: 20, weight: 700))
    ..write(_text(_textLeft, 74, stage, size: 14, fill: '#2E7D32', weight: 600))
    ..write(
      _text(
        _textLeft,
        100,
        '희귀도 ${rarityLabel(traits.rarity)} · '
        '${breedLabel(traits.breed)} 품종',
        size: 13,
      ),
    )
    ..write(_text(_textLeft, 120, condition, size: 13))
    ..write(
      _text(
        _textLeft,
        146,
        '커밋 $commits · 스타 $stars · 팔로워 ${formatCompact(stats.followers)}',
        size: 12,
        fill: '#4A5A4C',
      ),
    )
    ..write(
      _text(
        svgCardWidth - 16,
        svgCardHeight - 16,
        'Debuggarden',
        size: 11,
        fill: '#6B7F6D',
        weight: 600,
        anchor: 'end',
      ),
    )
    ..write('</g>');
}

String _text(
  int x,
  int y,
  String content, {
  required int size,
  int weight = 400,
  String? fill,
  String anchor = 'start',
}) {
  final fillAttr = fill == null ? '' : ' fill="$fill"';
  final anchorAttr = anchor == 'start' ? '' : ' text-anchor="$anchor"';
  return '<text x="$x" y="$y" font-size="$size" font-weight="$weight"'
      '$fillAttr$anchorAttr>${_escape(content)}</text>';
}

String _escape(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
