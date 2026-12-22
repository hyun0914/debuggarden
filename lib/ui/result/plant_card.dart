import 'package:flutter/material.dart';

import '../../data/github_client.dart';
import '../../domain/evolution_rules.dart';
import '../../domain/github_stats.dart';
import '../../domain/plant_traits.dart';
import '../format.dart';
import '../labels.dart';
import '../painter/plant_scene.dart';
import '../plant_view.dart';

/// 식물 + 스탯 카드. PNG 저장 대상이 되는 영역이다.
class PlantCard extends StatelessWidget {
  const PlantCard({
    super.key,
    required this.stats,
    required this.traits,
    required this.now,
    this.animate = true,
  });

  final GithubStats stats;
  final PlantTraits traits;
  final DateTime now;
  final bool animate;

  static const double width = 360;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final notes = _notes();

    return Container(
      width: width,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: rarityColor(traits.rarity), width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'Debuggarden',
                style: text.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              RarityBadge(rarity: traits.rarity),
            ],
          ),
          const SizedBox(height: 12),
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFEFF5EF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: PlantView(
                look: PlantAppearance.fromTraits(traits),
                size: 256,
                animate: animate,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Avatar(url: stats.avatarUrl),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${stats.username}의 Chomp',
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${traits.stage.level}단계 · ${stageLabel(traits.stage)}'
                      '${traits.stageApproximate ? ' (근사치)' : ''}',
                      style: text.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Chip(
                traits.conditionUnknown
                    ? '컨디션 알 수 없음'
                    : conditionLabel(traits.condition),
              ),
              _Chip('${breedLabel(traits.breed)} 품종'),
              if (traits.starAdornment != StarAdornment.none)
                _Chip(starAdornmentLabel(traits.starAdornment)),
              if (traits.ageMark != AgeMark.none)
                _Chip(ageMarkLabel(traits.ageMark)),
              _Chip('덩굴 ${traits.vineCount}개'),
            ],
          ),
          const SizedBox(height: 16),
          _StatGrid(
            items: [
              ('커밋(근사)', _commits()),
              (
                '스타',
                stats.reposAvailable ? formatCompact(stats.totalStars) : '?',
              ),
              ('팔로워', formatCompact(stats.followers)),
              ('공개 저장소', formatCompact(stats.publicRepos)),
              ('주 언어', stats.primaryLanguage ?? '없음'),
              ('계정 나이', _accountAge()),
              ('마지막 푸시', _lastPush()),
              ('희귀도 점수', traits.rarityScore.toStringAsFixed(1)),
            ],
          ),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final n in notes)
              Text(
                '※ $n',
                style: text.bodySmall?.copyWith(color: Colors.black54),
              ),
          ],
        ],
      ),
    );
  }

  String _commits() {
    final c = stats.totalCommits;
    return c == null ? '?' : formatCompact(c);
  }

  String _accountAge() {
    final years = fullYearsBetween(stats.createdAt, now);
    return years == 0 ? '1년 미만' : '$years년';
  }

  String _lastPush() {
    if (traits.conditionUnknown) return '?';
    final last = latestPush(stats);
    if (last == null) return '기록 없음';
    final days = now.difference(last).inDays;
    return days <= 0 ? '오늘' : '$days일 전';
  }

  List<String> _notes() => [
    if (stats.totalCommits == null) '커밋 수를 불러오지 못해 공개 저장소 수로 단계를 정했어요.',
    if (!stats.reposAvailable) '저장소 정보를 불러오지 못해 스타·주 언어가 빠졌어요.',
    if (stats.reposTruncated) '저장소가 많아 처음 ${GithubClient.perPage}개만 집계했어요.',
    if (traits.conditionUnknown) '최근 활동을 불러오지 못했어요.',
  ];
}

Color rarityColor(Rarity r) => switch (r) {
  Rarity.common => const Color(0xFF9E9E9E),
  Rarity.rare => const Color(0xFF1E88E5),
  Rarity.epic => const Color(0xFF8E24AA),
  Rarity.legendary => const Color(0xFFFFA000),
};

class RarityBadge extends StatelessWidget {
  const RarityBadge({super.key, required this.rarity});
  final Rarity rarity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: rarityColor(rarity),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        rarityLabel(rarity),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.items});
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) => Wrap(
        runSpacing: 8,
        children: [
          for (final (label, value) in items)
            SizedBox(
              width: constraints.maxWidth / 2,
              child: Row(
                children: [
                  Text(
                    label,
                    style: text.bodySmall?.copyWith(color: Colors.black54),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      value,
                      style: text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    const size = 40.0;
    const fallback = CircleAvatar(
      radius: size / 2,
      child: Icon(Icons.person, size: 22),
    );
    if (url.isEmpty) return fallback;
    return ClipOval(
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
