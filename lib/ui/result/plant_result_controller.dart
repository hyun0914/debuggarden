import 'package:flutter/foundation.dart';

import '../../data/github_api_exception.dart';
import '../../data/github_stats_repository.dart';
import '../../domain/evolution_rules.dart';
import '../../domain/github_stats.dart';
import '../../domain/plant_traits.dart';

/// 결과 화면 상태.
sealed class ResultState {
  const ResultState();
}

class ResultLoading extends ResultState {
  const ResultLoading();
}

class ResultLoaded extends ResultState {
  const ResultLoaded(this.stats, this.traits, this.computedAt);
  final GithubStats stats;
  final PlantTraits traits;

  /// 규칙을 계산한 시각 ("n일 전" 표시 기준).
  final DateTime computedAt;
}

class ResultFailed extends ResultState {
  const ResultFailed(this.error);
  final GithubApiException error;
}

/// 유저 한 명의 데이터를 불러와 식물 속성까지 계산한다.
class PlantResultController extends ChangeNotifier {
  PlantResultController({
    required this._repository,
    required this.username,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final GithubStatsRepository _repository;
  final DateTime Function() _now;
  final String username;

  ResultState _state = const ResultLoading();
  ResultState get state => _state;

  bool _disposed = false;
  int _generation = 0;

  Future<void> load() async {
    final gen = ++_generation;
    _set(const ResultLoading());
    ResultState next;
    try {
      final stats = await _repository.load(username);
      final now = _now();
      next = ResultLoaded(stats, evolve(stats, now: now), now);
    } on GithubApiException catch (e) {
      next = ResultFailed(e);
    } catch (e) {
      // 예상 못 한 응답 형식 등. 사용자에게는 일반 오류로 보여준다.
      next = ResultFailed(GithubNetworkException(e));
    }
    if (gen == _generation) _set(next);
  }

  void _set(ResultState s) {
    if (_disposed) return;
    _state = s;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
