import 'package:flutter/widgets.dart';

import 'painter/plant_painter.dart';
import 'painter/plant_palette.dart';
import 'painter/plant_scene.dart';

/// 식물 한 그루를 정사각형으로 그리는 위젯. 활기참이면 움직인다.
class PlantView extends StatefulWidget {
  const PlantView({
    super.key,
    required this.look,
    this.size = 256,
    this.animate = true,
  });

  final PlantAppearance look;
  final double size;

  /// false면 첫 프레임으로 고정 (PNG 저장, 테스트용).
  final bool animate;

  /// 프레임 하나의 길이.
  static const frameDuration = Duration(milliseconds: 250);

  @override
  State<PlantView> createState() => _PlantViewState();
}

class _PlantViewState extends State<PlantView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: PlantView.frameDuration * sceneFrameCount,
  );

  /// 프레임별 합성 결과 캐시. 모습이 바뀌면 비운다.
  final Map<int, PixelGrid> _frames = {};

  @override
  void didUpdateWidget(PlantView old) {
    super.didUpdateWidget(old);
    if (!_sameLook(old.look, widget.look)) _frames.clear();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  void _syncAnimation() {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final run = widget.animate && widget.look.animated && !reduceMotion;
    if (run && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!run && _controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  PixelGrid _grid(int frame) =>
      _frames.putIfAbsent(frame, () => composeScene(widget.look, frame: frame));

  @override
  Widget build(BuildContext context) {
    _syncAnimation();
    final palette = paletteFor(widget.look.breed)
        .forCondition(widget.look.condition);
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final frame = (_controller.value * sceneFrameCount).floor();
          return CustomPaint(
            painter: PlantPainter(grid: _grid(frame), palette: palette),
          );
        },
      ),
    );
  }
}

bool _sameLook(PlantAppearance a, PlantAppearance b) =>
    a.stage == b.stage &&
    a.breed == b.breed &&
    a.condition == b.condition &&
    a.starAdornment == b.starAdornment &&
    a.vineCount == b.vineCount &&
    a.ageMark == b.ageMark;
