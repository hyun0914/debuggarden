import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/github_stats.dart';

/// 문자열 키-값 저장소. 테스트에서 메모리 구현으로 바꿔 끼운다.
abstract interface class KeyValueStore {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

/// `shared_preferences`(웹에서는 localStorage) 기반 저장소.
class SharedPrefsStore implements KeyValueStore {
  SharedPrefsStore([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// 메모리 전용 저장소 (테스트용).
class MemoryStore implements KeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}

/// 유저명별 [GithubStats] 캐시. 메모리 + 영구 저장소 2단.
///
/// 항목마다 만료 시각을 저장하므로 TTL은 넣을 때 정한다.
class StatsCache {
  StatsCache(this._store, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final KeyValueStore _store;
  final DateTime Function() _now;
  final Map<String, _Entry> _memory = {};

  /// 저장 형식이 바뀌면 올려서 옛 항목을 무시한다.
  static const _keyPrefix = 'stats:v2:';

  static String _key(String username) => '$_keyPrefix${username.toLowerCase()}';

  Future<GithubStats?> get(String username) async {
    final key = _key(username);
    var entry = _memory[key];
    if (entry == null) {
      final raw = await _store.getString(key);
      if (raw != null) {
        entry = _Entry.tryDecode(raw);
        if (entry == null) {
          await _store.remove(key); // 깨진 항목
        } else {
          _memory[key] = entry;
        }
      }
    }
    if (entry == null) return null;
    if (!_now().isBefore(entry.expiresAt)) {
      _memory.remove(key);
      await _store.remove(key);
      return null;
    }
    return entry.stats;
  }

  Future<void> put(GithubStats stats, {required Duration ttl}) async {
    final key = _key(stats.username);
    final entry = _Entry(stats, _now().add(ttl));
    _memory[key] = entry;
    try {
      await _store.setString(key, entry.encode());
    } catch (_) {
      // 저장소가 꽉 찼거나 막혀 있어도 메모리 캐시는 유지한다.
    }
  }
}

class _Entry {
  _Entry(this.stats, this.expiresAt);

  final GithubStats stats;
  final DateTime expiresAt;

  String encode() => jsonEncode({
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    'stats': statsToJson(stats),
  });

  static _Entry? tryDecode(String raw) {
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return _Entry(
        statsFromJson(json['stats'] as Map<String, dynamic>),
        DateTime.parse(json['expiresAt'] as String),
      );
    } catch (_) {
      return null;
    }
  }
}

Map<String, Object?> statsToJson(GithubStats s) => {
  'username': s.username,
  'avatarUrl': s.avatarUrl,
  'publicRepos': s.publicRepos,
  'followers': s.followers,
  'createdAt': s.createdAt.toUtc().toIso8601String(),
  'totalStars': s.totalStars,
  'primaryLanguage': s.primaryLanguage,
  'totalCommits': s.totalCommits,
  'lastPushAt': s.lastPushAt?.toUtc().toIso8601String(),
  'lastRepoPushAt': s.lastRepoPushAt?.toUtc().toIso8601String(),
  'eventsAvailable': s.eventsAvailable,
  'reposAvailable': s.reposAvailable,
  'reposTruncated': s.reposTruncated,
};

GithubStats statsFromJson(Map<String, dynamic> j) => GithubStats(
  username: j['username'] as String,
  avatarUrl: j['avatarUrl'] as String,
  publicRepos: j['publicRepos'] as int,
  followers: j['followers'] as int,
  createdAt: DateTime.parse(j['createdAt'] as String),
  totalStars: j['totalStars'] as int,
  primaryLanguage: j['primaryLanguage'] as String?,
  totalCommits: j['totalCommits'] as int?,
  lastPushAt: _date(j['lastPushAt']),
  lastRepoPushAt: _date(j['lastRepoPushAt']),
  eventsAvailable: j['eventsAvailable'] as bool,
  reposAvailable: j['reposAvailable'] as bool,
  reposTruncated: j['reposTruncated'] as bool,
);

DateTime? _date(Object? raw) =>
    raw == null ? null : DateTime.parse(raw as String);
