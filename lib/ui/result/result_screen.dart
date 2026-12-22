import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../data/github_api_exception.dart';
import '../../data/github_stats_repository.dart';
import '../../domain/plant_traits.dart';
import '../export/card_capture.dart';
import '../export/download.dart';
import '../painter/plant_scene.dart';
import '../plant_view.dart';
import '../routes.dart';
import 'growth_notes.dart';
import 'plant_card.dart';
import 'plant_result_controller.dart';

/// `?user=` 결과 화면.
class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.username,
    required this.repository,
    this.now,
    this.savePng,
  });

  final String username;
  final GithubStatsRepository repository;

  /// 테스트용 시계.
  final DateTime Function()? now;

  /// 테스트용 PNG 저장 함수. null이면 브라우저 다운로드.
  final PngSaver? savePng;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final PlantResultController _controller = PlantResultController(
    repository: widget.repository,
    username: widget.username,
    now: widget.now,
  )..load();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goHome() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacementNamed(homeRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final state = _controller.state;
        final title = switch (state) {
          ResultLoaded(:final stats) =>
            '${stats.username}의 Chomp · Debuggarden',
          _ => 'Debuggarden',
        };
        return Title(
          title: title,
          color: Theme.of(context).colorScheme.primary,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Debuggarden'),
              leading: IconButton(
                tooltip: '다른 유저 보기',
                icon: const Icon(Icons.arrow_back),
                onPressed: _goHome,
              ),
            ),
            body: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.sizeOf(context).width < 480 ? 8 : 24,
                  vertical: 24,
                ),
                child: switch (state) {
                  ResultLoading() => _Loading(username: widget.username),
                  ResultLoaded() => _Loaded(
                    state: state,
                    onHome: _goHome,
                    savePng: widget.savePng ?? _browserDownload,
                  ),
                  ResultFailed(:final error) => _Failed(
                    error: error,
                    username: widget.username,
                    now: widget.now ?? DateTime.now,
                    onRetry: _controller.load,
                    onHome: _goHome,
                  ),
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.username});
  final String username;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const PlantView(
          look: PlantAppearance(
            stage: GrowthStage.seed,
            condition: Condition.lively,
          ),
          size: 160,
        ),
        const SizedBox(height: 16),
        const SizedBox.square(
          dimension: 28,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
        const SizedBox(height: 12),
        Text(
          '$username의 Chomp를 키우는 중…',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'GitHub에서 공개 활동을 모으고 있어요',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Colors.black54),
        ),
      ],
    );
  }
}

/// 모바일 브라우저면 공유 시트(사진 앱 저장), 아니면 파일 다운로드.
Future<SaveOutcome> _browserDownload(Uint8List bytes, String filename) =>
    downloadBytes(
      bytes,
      filename: filename,
      mimeType: 'image/png',
      preferShare:
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android,
    );

class _Loaded extends StatefulWidget {
  const _Loaded({
    required this.state,
    required this.onHome,
    required this.savePng,
  });
  final ResultLoaded state;
  final VoidCallback onHome;
  final PngSaver savePng;

  @override
  State<_Loaded> createState() => _LoadedState();
}

class _LoadedState extends State<_Loaded> {
  final _cardKey = GlobalKey();
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await captureBoundaryPng(_cardKey);
      final outcome = await widget.savePng(
        bytes,
        cardFilename(widget.state.stats.username),
      );
      final message = switch (outcome) {
        SaveOutcome.downloaded => '카드를 PNG로 저장했어요.',
        SaveOutcome.shared => '카드를 공유했어요.',
        SaveOutcome.cancelled => null,
      };
      if (message != null) {
        messenger.showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('저장하지 못했어요. 다시 시도해 주세요.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final state = widget.state;

    // 저장 영역: 카드 + 그림자가 들어갈 여백 + 배경. 화면에서는 배경과 같은 색.
    // 좁은 화면에서는 비율 그대로 줄인다 (저장은 원래 크기로 된다).
    final card = FittedBox(
      fit: BoxFit.scaleDown,
      child: RepaintBoundary(
        key: _cardKey,
        child: ColoredBox(
          color: bg,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: PlantCard(
              stats: state.stats,
              traits: state.traits,
              now: state.computedAt,
            ),
          ),
        ),
      ),
    );

    final actions = Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.download),
          label: const Text('PNG로 저장'),
        ),
        OutlinedButton.icon(
          onPressed: widget.onHome,
          icon: const Icon(Icons.search),
          label: const Text('다른 유저 보기'),
        ),
      ],
    );

    final notes = _GrowthPanel(
      notes: growthNotes(state.stats, state.traits, state.computedAt),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final left = Column(
          mainAxisSize: MainAxisSize.min,
          children: [card, const SizedBox(height: 4), actions],
        );
        if (constraints.maxWidth >= wideLayoutMinWidth) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              left,
              const SizedBox(width: 24),
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: SizedBox(width: _GrowthPanel.width, child: notes),
              ),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            left,
            const SizedBox(height: 28),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _GrowthPanel.width),
              child: notes,
            ),
          ],
        );
      },
    );
  }
}

/// 이 너비 이상이면 카드 옆에 성장 기록을 둔다.
const double wideLayoutMinWidth = 860;

class _GrowthPanel extends StatelessWidget {
  const _GrowthPanel({required this.notes});
  final List<GrowthNote> notes;

  static const double width = 380;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Chomp는 이렇게 자랐어요',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        for (final n in notes)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n.title,
                  style: text.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(n.body, style: text.bodyMedium),
                if (n.next != null)
                  Text(
                    '→ ${n.next}',
                    style: text.bodySmall?.copyWith(color: Colors.black54),
                  ),
              ],
            ),
          ),
        Text(
          '공개 데이터 기준이며 1시간마다 새로 집계해요.',
          style: text.bodySmall?.copyWith(color: Colors.black45),
        ),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({
    required this.error,
    required this.username,
    required this.now,
    required this.onRetry,
    required this.onHome,
  });

  final GithubApiException error;
  final String username;
  final DateTime Function() now;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (title, detail, canRetry) = errorMessage(error, username, now());
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PlantView(
            look: PlantAppearance(
              stage: GrowthStage.sprout,
              condition: Condition.withered,
            ),
            size: 160,
            animate: false,
          ),
          const SizedBox(height: 16),
          Text(title, style: text.titleLarge, textAlign: TextAlign.center),
          if (detail != null) ...[
            const SizedBox(height: 8),
            Text(detail, style: text.bodyMedium, textAlign: TextAlign.center),
          ],
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              if (canRetry)
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('다시 시도'),
                ),
              OutlinedButton.icon(
                onPressed: onHome,
                icon: const Icon(Icons.search),
                label: const Text('다른 유저 보기'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 오류 → (제목, 설명, 다시 시도 버튼 여부).
(String, String?, bool) errorMessage(
  GithubApiException error,
  String username,
  DateTime now,
) => switch (error) {
  UserNotFoundException() => (
    '"$username" 유저를 찾을 수 없어요',
    '유저명 철자를 확인해 주세요.',
    false,
  ),
  InvalidUsernameException() => (
    '올바른 GitHub 유저명이 아니에요',
    '영문, 숫자, 하이픈(-)만 쓸 수 있고 39자 이하예요.',
    false,
  ),
  RateLimitException(:final resetAt) => (
    'GitHub 호출 한도를 넘었어요',
    '잠시 후 다시 시도해 주세요.${_resetHint(resetAt, now)}',
    true,
  ),
  GithubHttpException(:final statusCode) => (
    'GitHub에서 데이터를 받지 못했어요',
    '응답 코드 $statusCode. 잠시 후 다시 시도해 주세요.',
    true,
  ),
  GithubNetworkException() => (
    '연결에 문제가 있어요',
    '인터넷 연결을 확인한 뒤 다시 시도해 주세요.',
    true,
  ),
};

String _resetHint(DateTime? resetAt, DateTime now) {
  if (resetAt == null) return '';
  final local = resetAt.toLocal();
  final minutes = (resetAt.difference(now).inSeconds / 60).ceil();
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  if (minutes <= 0) return '\n이제 다시 시도할 수 있어요.';
  return '\n약 $minutes분 뒤($hh:$mm)에 풀려요.';
}
