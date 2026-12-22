// "Chomp는 이렇게 자랐어요" 패널 문구. 기준값은 evolution_rules.dart에서만 읽는다.

import '../../domain/evolution_rules.dart';
import '../../domain/github_stats.dart';
import '../../domain/plant_traits.dart';
import '../format.dart';
import '../labels.dart';

class GrowthNote {
  const GrowthNote(this.title, this.body, {this.next});
  final String title;
  final String body;

  /// 다음 단계까지 남은 것. 이미 최고면 null.
  final String? next;
}

/// [mins]에서 [index] 다음 기준값. 없으면 null.
int? _nextMin(List<int> mins, int index) =>
    index + 1 < mins.length ? mins[index + 1] : null;

List<GrowthNote> growthNotes(GithubStats s, PlantTraits t, DateTime now) {
  final stageIdx = t.stage.index;
  final commits = s.totalCommits;

  // 단계
  final GrowthNote stage;
  if (commits != null) {
    final next = _nextMin(stageMinCommits, stageIdx);
    stage = GrowthNote(
      '성장 단계',
      '커밋 약 ${formatCompact(commits)}개 → ${t.stage.level}단계 '
          '${stageLabel(t.stage)}',
      next: next == null
          ? null
          : '다음 단계까지 커밋 ${formatCompact(next - commits)}개',
    );
  } else {
    final next = _nextMin(stageMinPublicRepos, stageIdx);
    stage = GrowthNote(
      '성장 단계 (근사치)',
      '커밋 수를 불러오지 못해 공개 저장소 ${formatCompact(s.publicRepos)}개로 '
          '정했어요 → ${t.stage.level}단계 ${stageLabel(t.stage)}',
      next: next == null
          ? null
          : '다음 단계까지 저장소 ${formatCompact(next - s.publicRepos)}개',
    );
  }

  // 컨디션
  final GrowthNote condition;
  if (t.conditionUnknown) {
    condition = const GrowthNote('컨디션', '최근 활동을 불러오지 못해 보통으로 두었어요.');
  } else {
    final last = latestPush(s);
    final when = last == null
        ? '최근 $droopyMaxDays일 동안 푸시가 없어요'
        : switch (now.difference(last).inDays) {
            <= 0 => '오늘 푸시했어요',
            final d => '마지막 푸시가 $d일 전이에요',
          };
    condition = GrowthNote(
      '컨디션',
      '$when → ${conditionLabel(t.condition)}',
      next: t.condition == Condition.lively
          ? null
          : '$livelyMaxDays일 안에 푸시하면 활기차져요',
    );
  }

  // 스타
  final GrowthNote star;
  if (!s.reposAvailable) {
    star = const GrowthNote('꽃', '저장소 정보를 불러오지 못해 스타를 세지 못했어요.');
  } else {
    final next = _nextMin(starAdornmentMinStars, t.starAdornment.index);
    star = GrowthNote(
      '꽃',
      '스타 ${formatCompact(s.totalStars)}개 → ${starAdornmentLabel(t.starAdornment)}',
      next: next == null
          ? null
          : '다음 장식까지 스타 ${formatCompact(next - s.totalStars)}개',
    );
  }

  // 덩굴
  final vineNext = _nextMin(vineMinFollowers, t.vineCount - 1);
  final vine = GrowthNote(
    '덩굴',
    '팔로워 ${formatCompact(s.followers)}명 → 덩굴 ${t.vineCount}개',
    next: vineNext == null
        ? null
        : '덩굴 하나 더까지 팔로워 ${formatCompact(vineNext - s.followers)}명',
  );

  // 계정 나이
  final years = fullYearsBetween(s.createdAt, now);
  final ageNext = _nextMin(ageMarkMinYears, t.ageMark.index);
  final age = GrowthNote(
    '계정 나이',
    '${years == 0 ? '가입 1년 미만' : '가입 $years년'} → ${ageMarkLabel(t.ageMark)}',
    next: ageNext == null ? null : '다음 표식까지 ${ageNext - years}년',
  );

  // 품종
  final lang = s.primaryLanguage;
  final breed = GrowthNote('품종', switch ((lang, t.breed)) {
    (null, _) => '주 언어가 없어 기본 품종이에요.',
    // 언어 이름 뒤 조사(은/는)가 어색해지지 않게 화살표 문장으로 쓴다.
    (final l?, Breed.basic) => '주 언어 $l → 기본 품종 (전용 품종 준비 중)',
    (final l?, final b) => '주 언어 $l → ${breedLabel(b)} 품종',
  });

  // 희귀도
  final rarityIdx = t.rarity.index;
  final rarityNext = rarityIdx + 1 < rarityMinScores.length
      ? rarityMinScores[rarityIdx + 1]
      : null;
  final rarity = GrowthNote(
    '희귀도',
    '점수 ${t.rarityScore.toStringAsFixed(1)} → ${rarityLabel(t.rarity)}\n'
        '(단계×$rarityStageWeight + 스타÷$rarityStarDivisor(최대 $rarityStarCap개) '
        '+ 팔로워÷$rarityFollowerDivisor(최대 $rarityFollowerCap명))',
    next: rarityNext == null
        ? null
        : '${rarityLabel(Rarity.values[rarityIdx + 1])}까지 '
              '${(rarityNext - t.rarityScore).toStringAsFixed(1)}점',
  );

  return [stage, condition, star, vine, age, breed, rarity];
}
