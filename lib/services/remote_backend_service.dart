import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:pool/pool.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'remote_avatar_cache.dart';

class RemoteProfile {
  const RemoteProfile({
    required this.id,
    required this.name,
    this.friendIds = const <String>[],
    this.avatarBase64,
    this.avatarHash,
    this.avatarSourceHash,
    this.backgroundColorValue,
  });

  final String id;
  final String name;
  final List<String> friendIds;
  final String? avatarBase64;

  /// Хэш аватара: по нему картинка берётся из локального кэша, а не
  /// скачивается заново вместе с каждым списком профилей.
  final String? avatarHash;

  /// Только для своего профиля: MD5 аватара в том виде, в каком его
  /// загрузило устройство. Сервер хранит уменьшенную копию с другим
  /// [avatarHash], и по этому полю видно, что оригинал уже там.
  final String? avatarSourceHash;
  final int? backgroundColorValue;

  factory RemoteProfile.fromJson(Map<String, dynamic> json) {
    return tryParse(json) ??
        (throw const FormatException('Profile without a string id.'));
  }

  /// Разбор без исключений: запись без строкового id даёт `null`, остальные
  /// поля неожиданного типа заменяются значениями по умолчанию. Так одна
  /// битая запись не роняет весь список.
  static RemoteProfile? tryParse(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final id = raw['id'];
    if (id is! String || id.isEmpty) {
      return null;
    }
    final name = raw['name'];
    final friendIds = raw['friendIds'];
    final avatarBase64 = raw['avatarBase64'];
    final avatarHash = raw['avatarHash'];
    final avatarSourceHash = raw['avatarSourceHash'];
    final color = raw['backgroundColorValue'];
    return RemoteProfile(
      id: id,
      name: name is String ? name : (name?.toString() ?? ''),
      friendIds: friendIds is List
          ? friendIds.whereType<String>().toList()
          : const <String>[],
      avatarBase64: avatarBase64 is String ? avatarBase64 : null,
      avatarHash: avatarHash is String && avatarHash.isNotEmpty
          ? avatarHash
          : null,
      avatarSourceHash:
          avatarSourceHash is String && avatarSourceHash.isNotEmpty
          ? avatarSourceHash
          : null,
      backgroundColorValue: color is num
          ? color.toInt()
          : color is String
          ? int.tryParse(color)
          : null,
    );
  }

  RemoteProfile withAvatar(String? avatarBase64) {
    return RemoteProfile(
      id: id,
      name: name,
      friendIds: friendIds,
      avatarBase64: avatarBase64,
      avatarHash: avatarHash,
      avatarSourceHash: avatarSourceHash,
      backgroundColorValue: backgroundColorValue,
    );
  }

  /// Для кэша списков [includeAvatar] = false: картинка хранится файлом и
  /// подставляется по [avatarHash]. Без хэша её не найти, поэтому тогда
  /// она остаётся в записи.
  Map<String, dynamic> toJson({bool includeAvatar = true}) {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'friendIds': friendIds,
      if (includeAvatar || avatarHash == null) 'avatarBase64': avatarBase64,
      'avatarHash': avatarHash,
      if (avatarSourceHash != null) 'avatarSourceHash': avatarSourceHash,
      'backgroundColorValue': backgroundColorValue,
    };
  }
}

class RemoteTodo {
  const RemoteTodo({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.assignedUserId,
  });

  final String id;
  final String title;
  final bool isCompleted;
  final String assignedUserId;

  factory RemoteTodo.fromJson(Map<String, dynamic> json) {
    return RemoteTodo(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
      assignedUserId: json['assignedUserId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
      'assignedUserId': assignedUserId,
    };
  }
}

class RemoteTask {
  const RemoteTask({
    required this.id,
    required this.title,
    required this.notes,
    required this.date,
    required this.ownerUserId,
    required this.participantIds,
    required this.editableUserIds,
    required this.todos,
    this.completedAt,
  });

  final String id;
  final String title;
  final String notes;
  final DateTime date;
  final String ownerUserId;
  final List<String> participantIds;
  final List<String> editableUserIds;
  final List<RemoteTodo> todos;
  final DateTime? completedAt;

  factory RemoteTask.fromJson(Map<String, dynamic> json) {
    final parsedDate = DateTime.tryParse(json['date'] as String? ?? '');
    final parsedCompletedAt = json['completedAt'] == null
        ? null
        : DateTime.tryParse(json['completedAt'] as String);

    return RemoteTask(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      date: (parsedDate ?? DateTime.now()).toLocal(),
      ownerUserId: json['ownerUserId'] as String? ?? '',
      participantIds:
          (json['participantIds'] as List<dynamic>?)
              ?.map((item) => item as String)
              .toList() ??
          const <String>[],
      editableUserIds:
          (json['editableUserIds'] as List<dynamic>?)
              ?.map((item) => item as String)
              .toList() ??
          const <String>[],
      todos:
          (json['todos'] as List<dynamic>?)
              ?.map((item) => RemoteTodo.fromJson(item as Map<String, dynamic>))
              .toList() ??
          const <RemoteTodo>[],
      completedAt: parsedCompletedAt?.toLocal(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'notes': notes,
      'date': date.toUtc().toIso8601String(),
      'ownerUserId': ownerUserId,
      'participantIds': participantIds,
      'editableUserIds': editableUserIds,
      'todos': todos.map((todo) => todo.toJson()).toList(),
      'completedAt': completedAt?.toUtc().toIso8601String(),
    };
  }
}

class RemoteTaskAnalyticsSnapshot {
  const RemoteTaskAnalyticsSnapshot({
    required this.completed,
    required this.active,
    required this.overdue,
    required this.total,
    required this.efficiency,
    required this.weekdayValues,
  });

  final int completed;
  final int active;
  final int overdue;
  final int total;
  final int efficiency;
  final List<int> weekdayValues;
}

class RemoteFriendRequest {
  const RemoteFriendRequest({required this.profile, required this.createdAt});

  final RemoteProfile profile;
  final DateTime createdAt;

  factory RemoteFriendRequest.fromJson(Map<String, dynamic> json) {
    return tryParse(json) ??
        (throw const FormatException('Friend request without a profile.'));
  }

  static RemoteFriendRequest? tryParse(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final profile = RemoteProfile.tryParse(raw['profile']);
    if (profile == null) {
      return null;
    }
    final createdAt = raw['createdAt'];
    final parsedCreatedAt = createdAt is String
        ? DateTime.tryParse(createdAt)
        : null;
    return RemoteFriendRequest(
      profile: profile,
      createdAt: (parsedCreatedAt ?? DateTime.now()).toLocal(),
    );
  }

  Map<String, dynamic> toJson({bool includeAvatar = true}) {
    return <String, dynamic>{
      'profile': profile.toJson(includeAvatar: includeAvatar),
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }
}

class RemoteAccountState {
  const RemoteAccountState({
    required this.tasks,
    required this.events,
    required this.updatedAt,
    this.version,
  });

  final List<Map<String, dynamic>> tasks;
  final List<Map<String, dynamic>> events;
  final DateTime updatedAt;

  /// Номер сохранения на сервере; `null`, если сервер ещё старой версии.
  final int? version;

  factory RemoteAccountState.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> toMapList(dynamic value) {
      return (value as List<dynamic>? ?? const <dynamic>[])
          .map(
            (item) => Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
          )
          .toList();
    }

    final parsedUpdatedAt =
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now();

    return RemoteAccountState(
      tasks: toMapList(json['tasks']),
      events: toMapList(json['events']),
      updatedAt: parsedUpdatedAt.toLocal(),
      version: (json['version'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'tasks': tasks,
      'events': events,
      'updatedAt': updatedAt.toUtc().toIso8601String(),
      'version': version,
    };
  }
}

/// Ошибка API с HTTP-статусом. Текст сообщения такой же, как у прежнего
/// `Exception(message)`, поэтому экраны показывают ошибки как раньше.
class RemoteApiException implements Exception {
  const RemoteApiException(this.statusCode, this.message, {this.body});

  final int statusCode;
  final String message;
  final Map<String, dynamic>? body;

  @override
  String toString() => 'Exception: $message';
}

/// Сервер отказался сохранять данные: другое устройство успело сохранить
/// свою версию раньше.
class AccountStateConflictException implements Exception {
  const AccountStateConflictException(this.remoteVersion);

  final int? remoteVersion;

  @override
  String toString() => 'Exception: Account data was changed on another device.';
}

/// Снимок ссылается на картинки, которых на сервере нет (например, их
/// удалили как неиспользуемые): их нужно загрузить заново.
class MissingAccountImagesException implements Exception {
  const MissingAccountImagesException(this.hashes);

  final List<String> hashes;

  @override
  String toString() => 'Exception: Some images of the snapshot are not uploaded.';
}

class _AccessToken {
  const _AccessToken(this.token, this.expiresAt);

  final String token;
  final DateTime expiresAt;

  bool get isFresh =>
      expiresAt.difference(DateTime.now()) > const Duration(minutes: 1);
}

class RemoteTodoDraft {
  RemoteTodoDraft({required this.title, required this.assignedUserId})
    : id = DateTime.now().microsecondsSinceEpoch.toString();

  final String id;
  final String title;
  final String assignedUserId;
}

class RemoteBackendService {
  RemoteBackendService._();

  static final RemoteBackendService instance = RemoteBackendService._();
  static const String _currentUserKey = 'remote_current_user_id';
  static const String _sessionTokensKey = 'remote_session_tokens';
  static const String _installationIdKey = 'remote_installation_id';
  static const String _defaultHostedBaseUrl = 'https://api.taskmanger.digital';
  static const String _configuredBaseUrl = String.fromEnvironment(
    'TASKMANAGER_API_URL',
  );
  static const String _cachePrefix = 'remote_cache_v2_';

  /// Прежнее место аватаров (Base64 в настройках); переносится в файлы.
  static const String _legacyAvatarPrefix = 'remote_avatar_';
  static const String _avatarFilesMigrationKey = 'avatar_files_migration_v1';
  static const String _knownFriendsPrefix = 'remote_known_friends_';
  static const Duration _cacheRefreshInterval = Duration(seconds: 30);
  static const int _profileIdsPerRequest = 100;
  final ValueNotifier<int> revision = ValueNotifier<int>(0);
  final Uuid _uuid = const Uuid();
  HttpClient _client = _createHttpClient();

  final RemoteAvatarCache _avatarCache = RemoteAvatarCache();

  /// Не больше четырёх аватаров качается одновременно.
  final Pool _avatarDownloads = Pool(4);

  /// Одинаковые запросы `id:hash` ждут одну загрузку.
  final Map<String, Future<String?>> _avatarLoads = <String, Future<String?>>{};
  Future<void>? _avatarHousekeeping;

  /// Короткие токены доступа по профилям. Живут только в памяти: долгий
  /// токен сессии хранится в настройках и обменивается на новый при старте.
  final Map<String, _AccessToken> _accessTokens = <String, _AccessToken>{};
  final Map<String, Future<_AccessToken?>> _refreshesInFlight =
      <String, Future<_AccessToken?>>{};

  /// Пока сервер старой версии не умеет выдавать JWT, запросы идут с долгим
  /// токеном сессии, как раньше.
  DateTime? _refreshUnsupportedUntil;

  static HttpClient _createHttpClient() {
    final client = HttpClient();
    client.autoUncompress = true;
    client.connectionTimeout = const Duration(seconds: 10);
    client.idleTimeout = const Duration(seconds: 20);
    client.maxConnectionsPerHost = 8;
    return client;
  }

  void _resetHttpClient() {
    _client.close(force: true);
    _client = _createHttpClient();
  }

  String _cacheDataKey(String key) => '$_cachePrefix${key}_data';
  String _cacheCheckedAtKey(String key) => '$_cachePrefix${key}_checked_at';

  String _profileCacheKey(String userId) => 'profile_$userId';
  String _profilesByIdsCacheKey(List<String> sortedIds) =>
      'profiles_${sha1.convert(utf8.encode(sortedIds.join(','))).toString().substring(0, 16)}';
  String _friendsCacheKey(String userId) => 'friends_$userId';
  String _incomingRequestsCacheKey(String userId) =>
      'incoming_requests_$userId';
  String _outgoingRequestsCacheKey(String userId) =>
      'outgoing_requests_$userId';
  String _tasksCacheKey(String userId) => 'tasks_$userId';
  bool _isCacheRefreshDue(String? checkedAtRaw) {
    if (checkedAtRaw == null || checkedAtRaw.trim().isEmpty) {
      return true;
    }

    final checkedAt = DateTime.tryParse(checkedAtRaw)?.toLocal();
    if (checkedAt == null) {
      return true;
    }

    return DateTime.now().difference(checkedAt) >= _cacheRefreshInterval;
  }

  Future<void> _saveCacheRaw(String cacheKey, String raw) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheDataKey(cacheKey), raw);
    await prefs.setString(
      _cacheCheckedAtKey(cacheKey),
      DateTime.now().toIso8601String(),
    );
  }

  Future<void> _touchCache(String cacheKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cacheCheckedAtKey(cacheKey),
      DateTime.now().toIso8601String(),
    );
  }

  Future<void> _invalidateRemoteCache() async {
    await _removePrefsWhere((key) => key.startsWith(_cachePrefix));
  }

  Future<void> _removePrefsWhere(bool Function(String key) test) async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where(test).toList();

    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  Future<void> clearObsoleteAccountStateCache() async {
    await _removePrefsWhere(
      (key) => key.startsWith('${_cachePrefix}account_state_'),
    );
  }

  Future<T> _loadCachedCollection<T>({
    required String cacheKey,
    required T Function(String raw) parse,
    required Future<T> Function() fetchRemote,
    required String Function(T value) encode,
    bool forceRefresh = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final cachedRaw = prefs.getString(_cacheDataKey(cacheKey));
    final checkedAtRaw = prefs.getString(_cacheCheckedAtKey(cacheKey));

    if (!forceRefresh && cachedRaw != null && cachedRaw.trim().isNotEmpty) {
      try {
        final cachedValue = parse(cachedRaw);
        if (_isCacheRefreshDue(checkedAtRaw)) {
          unawaited(
            _refreshCachedCollection(
              cacheKey: cacheKey,
              previousRaw: cachedRaw,
              fetchRemote: fetchRemote,
              encode: encode,
            ).then<void>((_) {}).catchError((_) {}),
          );
        }
        return cachedValue;
      } catch (_) {
        await prefs.remove(_cacheDataKey(cacheKey));
        await prefs.remove(_cacheCheckedAtKey(cacheKey));
      }
    }

    try {
      return await _refreshCachedCollection(
        cacheKey: cacheKey,
        previousRaw: cachedRaw,
        fetchRemote: fetchRemote,
        encode: encode,
      );
    } catch (_) {
      if (cachedRaw != null && cachedRaw.trim().isNotEmpty) {
        await _touchCache(cacheKey);
        return parse(cachedRaw);
      }
      rethrow;
    }
  }

  Future<T> _refreshCachedCollection<T>({
    required String cacheKey,
    required String? previousRaw,
    required Future<T> Function() fetchRemote,
    required String Function(T value) encode,
  }) async {
    final value = await fetchRemote();
    final raw = encode(value);
    await _saveCacheRaw(cacheKey, raw);
    if (previousRaw != null && previousRaw != raw) {
      _markChanged();
    }
    return value;
  }

  Future<void> _invalidateRemoteCacheAndMarkChanged() async {
    await _invalidateRemoteCache();
    _markChanged();
  }

  // Кэши списков хранятся без картинок: аватары лежат файлами в
  // RemoteAvatarCache и подставляются после чтения кэша.
  String _encodeProfiles(List<RemoteProfile> profiles) {
    return jsonEncode(
      profiles.map((profile) => profile.toJson(includeAvatar: false)).toList(),
    );
  }

  List<RemoteProfile> _decodeProfiles(String raw) {
    return _profilesFromJson(jsonDecode(raw));
  }

  /// Битые записи пропускаются, остальные профили остаются в списке.
  List<RemoteProfile> _profilesFromJson(dynamic value) {
    if (value is! List) {
      return <RemoteProfile>[];
    }
    return value
        .map(RemoteProfile.tryParse)
        .whereType<RemoteProfile>()
        .toList();
  }

  String _encodeProfile(RemoteProfile profile) =>
      jsonEncode(profile.toJson(includeAvatar: false));

  RemoteProfile _decodeProfile(String raw) {
    return RemoteProfile.tryParse(jsonDecode(raw)) ??
        (throw const FormatException('Cached profile is damaged.'));
  }

  String _encodeFriendRequests(List<RemoteFriendRequest> requests) {
    return jsonEncode(
      requests.map((request) => request.toJson(includeAvatar: false)).toList(),
    );
  }

  List<RemoteFriendRequest> _decodeFriendRequests(String raw) {
    return _friendRequestsFromJson(jsonDecode(raw));
  }

  List<RemoteFriendRequest> _friendRequestsFromJson(dynamic value) {
    if (value is! List) {
      return <RemoteFriendRequest>[];
    }
    return value
        .map(RemoteFriendRequest.tryParse)
        .whereType<RemoteFriendRequest>()
        .toList();
  }

  String _encodeTasks(List<RemoteTask> tasks) {
    return jsonEncode(tasks.map((task) => task.toJson()).toList());
  }

  List<RemoteTask> _decodeTasks(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => RemoteTask.fromJson(
            Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
          ),
        )
        .toList();
  }

  String get baseUrl {
    final configured = _configuredBaseUrl.trim();
    if (configured.isNotEmpty) {
      return _normalizeBaseUrl(configured);
    }

    if (kReleaseMode) {
      return _defaultHostedBaseUrl;
    }

    if (kIsWeb) {
      return 'http://127.0.0.1:8080';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return _defaultHostedBaseUrl;
      default:
        return 'http://127.0.0.1:8080';
    }
  }

  String _normalizeBaseUrl(String raw) {
    var result = raw.trim();
    if (!result.startsWith('http://') && !result.startsWith('https://')) {
      result = 'https://$result';
    }
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }

  Future<String> _loadOrCreateInstallationId() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_installationIdKey)?.trim();
    if (saved != null && saved.isNotEmpty) {
      return saved;
    }

    final installationId = _uuid.v4();
    await prefs.setString(_installationIdKey, installationId);
    return installationId;
  }

  Future<Map<String, String>> _loadSessionTokens() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionTokensKey);
    if (raw == null || raw.trim().isEmpty) {
      return <String, String>{};
    }

    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return <String, String>{};
    }

    return decoded.map((key, value) => MapEntry(key, value?.toString() ?? ''))
      ..removeWhere((key, value) => value.trim().isEmpty);
  }

  Future<void> _saveSessionTokens(Map<String, String> tokens) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionTokensKey, jsonEncode(tokens));
  }

  Future<void> _saveSessionToken({
    required String userId,
    required String token,
  }) async {
    final tokens = await _loadSessionTokens();
    tokens[userId] = token.trim();
    await _saveSessionTokens(tokens);
  }

  /// Сохраняет токены из ответа входа или регистрации и возвращает профиль.
  Future<RemoteProfile> _rememberSession(Map<String, dynamic> json) async {
    final profile = RemoteProfile.fromJson(
      json['profile'] as Map<String, dynamic>,
    );
    final sessionToken =
        (json['refreshToken'] ?? json['accessToken']) as String? ?? '';
    if (sessionToken.trim().isEmpty) {
      throw Exception('Server did not return an access token.');
    }

    await _saveSessionToken(userId: profile.id, token: sessionToken);
    _cacheAccessToken(profile.id, json);
    await _invalidateRemoteCache();
    return profile;
  }

  void _cacheAccessToken(String userId, Map<String, dynamic> json) {
    final token = json['jwt'] as String?;
    final expiresAt = DateTime.tryParse(json['jwtExpiresAt'] as String? ?? '');
    if (token != null && token.isNotEmpty && expiresAt != null) {
      _accessTokens[userId] = _AccessToken(token, expiresAt);
    }
  }

  /// Токен для запросов от имени профиля: короткий JWT, который при
  /// необходимости обновляется по долгому токену сессии.
  Future<String?> _accessTokenFor(
    String? userId, {
    bool forceRefresh = false,
  }) async {
    if (userId == null || userId.isEmpty) {
      return null;
    }

    final sessionToken = (await _loadSessionTokens())[userId];
    if (sessionToken == null || sessionToken.trim().isEmpty) {
      return null;
    }

    final cached = _accessTokens[userId];
    if (!forceRefresh && cached != null && cached.isFresh) {
      return cached.token;
    }

    final unsupportedUntil = _refreshUnsupportedUntil;
    if (unsupportedUntil != null && DateTime.now().isBefore(unsupportedUntil)) {
      return sessionToken;
    }

    // Параллельные запросы ждут одно общее обновление. Колбэк ничего не
    // возвращает: удалённое из карты значение — это сам ожидаемый future.
    final refreshed = await (_refreshesInFlight[userId] ??=
        _refreshAccessToken(userId, sessionToken).whenComplete(() {
          _refreshesInFlight.remove(userId);
        }));
    return refreshed?.token ?? sessionToken;
  }

  Future<_AccessToken?> _refreshAccessToken(
    String userId,
    String sessionToken,
  ) async {
    try {
      final json = await _send(
        'POST',
        '/auth/refresh',
        bodyJson: {'refreshToken': sessionToken},
      );
      _cacheAccessToken(userId, json);
      return _accessTokens[userId];
    } on RemoteApiException catch (error) {
      if (error.statusCode == 404) {
        _refreshUnsupportedUntil = DateTime.now().add(
          const Duration(minutes: 10),
        );
        return null;
      }
      rethrow;
    }
  }

  Future<Set<String>> loadManagedProfileIds() async {
    final tokens = await _loadSessionTokens();
    return tokens.keys.toSet();
  }

  Future<bool> hasLocalSession(String userId) async {
    final tokens = await _loadSessionTokens();
    return tokens.containsKey(userId);
  }

  Future<bool> hasStoredSession() async {
    final userId = await loadCurrentUserId();
    if (userId == null || userId.isEmpty) {
      return false;
    }
    final token = await _loadCurrentSessionToken();
    return token != null && token.trim().isNotEmpty;
  }

  Future<String?> loadCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  Future<String?> _loadCurrentSessionToken() async {
    final currentUserId = await loadCurrentUserId();
    if (currentUserId == null || currentUserId.isEmpty) {
      return null;
    }

    final tokens = await _loadSessionTokens();
    return tokens[currentUserId];
  }

  Future<void> saveCurrentUserId(String userId) async {
    final tokens = await _loadSessionTokens();
    if (!tokens.containsKey(userId)) {
      throw Exception(
        'This profile can be viewed, but it is not managed on this device.',
      );
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, userId);
    _markChanged();
  }

  Future<void> clearLocalAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
    await prefs.remove(_sessionTokensKey);
    _accessTokens.clear();
    await _invalidateRemoteCache();
    await _removePrefsWhere(
      (key) =>
          key.startsWith(_legacyAvatarPrefix) ||
          key.startsWith(_knownFriendsPrefix),
    );
    await _avatarCache.clear();
    _markChanged();
  }

  /// Отзывает на сервере сессии этого устройства (перед выходом из аккаунта).
  Future<void> revokeLocalSessions() async {
    final tokens = await _loadSessionTokens();
    for (final token in tokens.values) {
      try {
        await _send(
          'POST',
          '/auth/logout',
          accessToken: token,
        ).timeout(const Duration(seconds: 5));
      } catch (_) {}
    }
  }

  Future<void> ping() async {
    await _request('GET', '/health');
  }

  Future<RemoteProfile?> loadCurrentProfile() async {
    final userId = await loadCurrentUserId();
    if (userId == null || userId.isEmpty) {
      return null;
    }

    final token = await _loadCurrentSessionToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    return fetchProfile(userId, includeAvatarData: true);
  }

  Future<RemoteProfile> createProfile(
    String name, {
    bool makeCurrent = true,
    String? avatarBase64,
    int? backgroundColorValue,
  }) async {
    final json = await _request(
      'POST',
      '/profiles/create',
      bodyJson: {
        'name': name.trim(),
        'deviceId': await _loadOrCreateInstallationId(),
        if (avatarBase64 != null && avatarBase64.trim().isNotEmpty)
          'avatarBase64': avatarBase64.trim(),
        if (backgroundColorValue != null)
          'backgroundColorValue': backgroundColorValue,
      },
    );
    final profile = await _rememberSession(json);

    if (makeCurrent) {
      await saveCurrentUserId(profile.id);
    } else {
      _markChanged();
    }

    return profile;
  }

  Future<RemoteProfile> exchangeFirebaseSession({
    required String idToken,
    required String name,
    bool preserveExistingName = false,
    String? avatarBase64,
    int? backgroundColorValue,
    List<Map<String, dynamic>> tasks = const <Map<String, dynamic>>[],
    List<Map<String, dynamic>> events = const <Map<String, dynamic>>[],
  }) async {
    // Текущий токен сессии позволяет серверу привязать профиль этого
    // устройства к аккаунту Firebase и не заводить новую сессию.
    final existingSessionToken = await _loadCurrentSessionToken();
    final json = await _request(
      'POST',
      '/auth/firebase/exchange',
      optionalAccessToken: existingSessionToken,
      bodyJson: {
        'idToken': idToken,
        'deviceId': await _loadOrCreateInstallationId(),
        'name': name.trim(),
        if (preserveExistingName) 'preserveExistingName': true,
        if (avatarBase64 != null && avatarBase64.trim().isNotEmpty)
          'avatarBase64': avatarBase64.trim(),
        if (backgroundColorValue != null)
          'backgroundColorValue': backgroundColorValue,
        'tasks': tasks,
        'events': events,
      },
    );
    final profile = await _rememberSession(json);
    await saveCurrentUserId(profile.id);
    return profile;
  }

  Future<RemoteProfile> registerAccount({
    required String name,
    required String email,
    required String password,
    String? avatarBase64,
    int? backgroundColorValue,
    List<Map<String, dynamic>> tasks = const <Map<String, dynamic>>[],
    List<Map<String, dynamic>> events = const <Map<String, dynamic>>[],
  }) async {
    final json = await _request(
      'POST',
      '/auth/register',
      bodyJson: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'deviceId': await _loadOrCreateInstallationId(),
        if (avatarBase64 != null && avatarBase64.trim().isNotEmpty)
          'avatarBase64': avatarBase64.trim(),
        if (backgroundColorValue != null)
          'backgroundColorValue': backgroundColorValue,
        'tasks': tasks,
        'events': events,
      },
    );
    final profile = await _rememberSession(json);
    await saveCurrentUserId(profile.id);
    return profile;
  }

  Future<RemoteProfile> loginAccount({
    required String email,
    required String password,
  }) async {
    final json = await _request(
      'POST',
      '/auth/login',
      bodyJson: {
        'email': email.trim(),
        'password': password,
        'deviceId': await _loadOrCreateInstallationId(),
      },
    );
    final profile = await _rememberSession(json);
    await saveCurrentUserId(profile.id);
    return profile;
  }

  /// Поиск по точному имени или id. Сервер старой версии отдаёт всех
  /// пользователей, поэтому совпадение дополнительно проверяется здесь.
  Future<List<RemoteProfile>> searchProfiles(String query) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return const <RemoteProfile>[];
    }

    final json = await _request(
      'GET',
      '/profiles',
      requiresAuth: true,
      queryParameters: {'query': query.trim(), 'avatars': '0'},
    );
    final matches = _profilesFromJson(json['profiles'])
        .where(
          (profile) =>
              profile.name.trim().toLowerCase() == normalized ||
              profile.id.toLowerCase() == normalized,
        )
        .toList();
    return matches;
  }

  /// Профили, которые нужны экрану общих задач: текущий, друзья и все
  /// участники задач. Догружаются только те, кого ещё нет среди друзей.
  Future<Map<String, RemoteProfile>> resolveProfiles({
    required RemoteProfile currentProfile,
    required List<RemoteProfile> friends,
    required List<RemoteTask> tasks,
    bool forceRefresh = false,
  }) async {
    final known = <String, RemoteProfile>{
      currentProfile.id: currentProfile,
      for (final friend in friends) friend.id: friend,
    };
    final missing = <String>{
      for (final task in tasks) ...[
        task.ownerUserId,
        ...task.participantIds,
        for (final todo in task.todos) todo.assignedUserId,
      ],
    }..removeWhere((id) => id.isEmpty || known.containsKey(id));
    if (missing.isEmpty) {
      return known;
    }

    final fetched = await fetchProfilesByIds(
      missing,
      forceRefresh: forceRefresh,
    );
    return {...known, for (final profile in fetched) profile.id: profile};
  }

  Future<List<RemoteProfile>> fetchProfilesByIds(
    Set<String> ids, {
    bool forceRefresh = false,
  }) async {
    final sortedIds = ids.toList()..sort();
    final profiles = await _loadCachedCollection<List<RemoteProfile>>(
      cacheKey: _profilesByIdsCacheKey(sortedIds),
      forceRefresh: forceRefresh,
      parse: _decodeProfiles,
      encode: _encodeProfiles,
      fetchRemote: () async {
        final profiles = <RemoteProfile>[];
        for (
          var start = 0;
          start < sortedIds.length;
          start += _profileIdsPerRequest
        ) {
          final end = math.min(start + _profileIdsPerRequest, sortedIds.length);
          final json = await _request(
            'GET',
            '/profiles',
            requiresAuth: true,
            queryParameters: {
              'ids': sortedIds.sublist(start, end).join(','),
              'avatars': '0',
            },
          );
          profiles.addAll(_profilesFromJson(json['profiles']));
        }
        return profiles.where((profile) => ids.contains(profile.id)).toList();
      },
    );
    return profiles;
  }

  /// Экраны рисуют аватар по адресу ([avatarUrl]). Сама картинка в Base64
  /// ([includeAvatarData]) нужна только для своего профиля: синхронизация
  /// сохраняет её как локальный аватар.
  Future<RemoteProfile> fetchProfile(
    String userId, {
    bool forceRefresh = false,
    bool includeAvatarData = false,
  }) async {
    final profile = await _loadCachedCollection<RemoteProfile>(
      cacheKey: _profileCacheKey(userId),
      forceRefresh: forceRefresh,
      parse: _decodeProfile,
      encode: _encodeProfile,
      fetchRemote: () async {
        final json = await _request(
          'GET',
          '/profiles/$userId',
          queryParameters: {'avatars': '0'},
        );
        return RemoteProfile.tryParse(json['profile']) ??
            (throw const FormatException('Server returned a damaged profile.'));
      },
    );
    return includeAvatarData ? (await _withAvatars([profile])).single : profile;
  }

  Future<List<RemoteProfile>> fetchFriends(
    String userId, {
    bool forceRefresh = false,
  }) async {
    final friends = await _loadCachedCollection<List<RemoteProfile>>(
      cacheKey: _friendsCacheKey(userId),
      forceRefresh: forceRefresh,
      parse: _decodeProfiles,
      encode: _encodeProfiles,
      fetchRemote: () async {
        final json = await _request(
          'GET',
          '/profiles/$userId/friends',
          queryParameters: {'avatars': '0'},
        );
        final friends = _profilesFromJson(json['friends']);
        if (userId == await loadCurrentUserId()) {
          await _forgetRemovedFriends(userId, friends);
        }
        return friends;
      },
    );
    return friends;
  }

  /// Сравнивает свежий список друзей с прежним и стирает с устройства
  /// кэш тех, кто из него пропал. Прежний список хранится отдельно от
  /// кэша запросов, который сбрасывается после каждого изменения.
  Future<void> _forgetRemovedFriends(
    String userId,
    List<RemoteProfile> friends,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_knownFriendsPrefix$userId';
    final currentIds = friends.map((friend) => friend.id).toSet();
    final previousIds = prefs.getStringList(key)?.toSet() ?? <String>{};
    final removedIds = previousIds.difference(currentIds)
      ..removeAll(await loadManagedProfileIds());
    if (removedIds.isNotEmpty) {
      await _forgetProfiles(removedIds);
    }
    await prefs.setStringList(key, currentIds.toList()..sort());
  }

  /// Удаляет закэшированные данные этих профилей: аватар, профиль, его
  /// друзей и общие с ним задачи.
  Future<void> _forgetProfiles(Set<String> profileIds) async {
    await _avatarCache.remove(profileIds);
    final cacheKeys = <String>{
      for (final id in profileIds) ...[
        _profileCacheKey(id),
        _friendsCacheKey(id),
        _tasksCacheKey(id),
      ],
    };
    await _removePrefsWhere(
      (key) => cacheKeys.any(
        (cacheKey) =>
            key == _cacheDataKey(cacheKey) ||
            key == _cacheCheckedAtKey(cacheKey),
      ),
    );
  }

  Future<List<RemoteFriendRequest>> fetchIncomingFriendRequests({
    bool forceRefresh = false,
  }) {
    return _fetchFriendRequests('incoming', forceRefresh: forceRefresh);
  }

  Future<List<RemoteFriendRequest>> fetchOutgoingFriendRequests({
    bool forceRefresh = false,
  }) {
    return _fetchFriendRequests('outgoing', forceRefresh: forceRefresh);
  }

  Future<List<RemoteFriendRequest>> _fetchFriendRequests(
    String direction, {
    required bool forceRefresh,
  }) async {
    final currentUserId = await loadCurrentUserId() ?? 'current';
    final requests = await _loadCachedCollection<List<RemoteFriendRequest>>(
      cacheKey: direction == 'incoming'
          ? _incomingRequestsCacheKey(currentUserId)
          : _outgoingRequestsCacheKey(currentUserId),
      forceRefresh: forceRefresh,
      parse: _decodeFriendRequests,
      encode: _encodeFriendRequests,
      fetchRemote: () async {
        final json = await _request(
          'GET',
          '/friends/requests/$direction',
          requiresAuth: true,
          queryParameters: {'avatars': '0'},
        );
        return _friendRequestsFromJson(json['requests']);
      },
    );
    return requests;
  }

  /// Подставляет аватары из файлового кэша; скачиваются только новые или
  /// изменившиеся картинки.
  Future<List<RemoteProfile>> _withAvatars(List<RemoteProfile> profiles) async {
    await _ensureAvatarHousekeeping();
    return Future.wait(
      profiles.map((profile) async {
        final hash = profile.avatarHash;
        if (hash == null ||
            hash.isEmpty ||
            (profile.avatarBase64?.isNotEmpty ?? false)) {
          return profile;
        }
        return profile.withAvatar(await _loadAvatar(profile.id, hash));
      }),
    );
  }

  Future<String?> _loadAvatar(String profileId, String hash) {
    final key = '$profileId:$hash';
    // Колбэк ничего не возвращает: удалённое значение — сам ожидаемый future.
    return _avatarLoads[key] ??= _readOrDownloadAvatar(profileId, hash)
        .whenComplete(() {
          _avatarLoads.remove(key);
        });
  }

  Future<String?> _readOrDownloadAvatar(String profileId, String hash) async {
    final cached = await _avatarCache.read(profileId, hash);
    if (cached != null) {
      return cached;
    }

    return _avatarDownloads.withResource(() async {
      try {
        final json = await _request('GET', '/profiles/$profileId/avatar');
        final data = json['avatarBase64'];
        final freshHash = json['avatarHash'];
        if (data is! String || data.isEmpty) {
          return null;
        }
        if (freshHash is String && freshHash.isNotEmpty) {
          await _avatarCache.write(profileId, freshHash, data);
        }
        return data;
      } catch (_) {
        // Без картинки экран покажет инициал, как для профиля без аватара.
        return null;
      }
    });
  }

  /// Раз за запуск: перенос старых аватаров из настроек в файлы и удаление
  /// файлов, которые давно не открывались.
  Future<void> _ensureAvatarHousekeeping() {
    return _avatarHousekeeping ??= _runAvatarHousekeeping();
  }

  Future<void> _runAvatarHousekeeping() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!(prefs.getBool(_avatarFilesMigrationKey) ?? false)) {
        await _moveLegacyAvatarsToFiles(prefs);
        await prefs.setBool(_avatarFilesMigrationKey, true);
      }
      await _avatarCache.pruneStale();
    } catch (_) {
      // Кэш аватаров — оптимизация; без него картинки просто скачаются.
    }
  }

  Future<void> _moveLegacyAvatarsToFiles(SharedPreferences prefs) async {
    final legacyKeys = prefs
        .getKeys()
        .where((key) => key.startsWith(_legacyAvatarPrefix))
        .toList();
    for (final key in legacyKeys) {
      try {
        final decoded = jsonDecode(prefs.getString(key) ?? '');
        if (decoded is Map &&
            decoded['hash'] is String &&
            decoded['data'] is String) {
          await _avatarCache.write(
            key.substring(_legacyAvatarPrefix.length),
            decoded['hash'] as String,
            decoded['data'] as String,
          );
        }
      } catch (_) {}
      await prefs.remove(key);
    }

    // Кэшированные списки со встроенными картинками перезагрузятся с сервера
    // уже без них.
    final dataSuffix = '_data';
    final withInlineAvatars = prefs.getKeys().where((key) {
      if (!key.startsWith(_cachePrefix) || !key.endsWith(dataSuffix)) {
        return false;
      }
      return prefs.getString(key)?.contains('"avatarBase64":"') ?? false;
    }).toList();
    for (final key in withInlineAvatars) {
      final cacheKey = key.substring(
        _cachePrefix.length,
        key.length - dataSuffix.length,
      );
      await prefs.remove(key);
      await prefs.remove(_cacheCheckedAtKey(cacheKey));
    }
  }

  Future<void> sendFriendRequest({required String friendId}) async {
    await _request(
      'POST',
      '/friends/request',
      requiresAuth: true,
      bodyJson: {'friendId': friendId},
    );
    await _invalidateRemoteCacheAndMarkChanged();
  }

  Future<void> acceptFriendRequest({required String requesterId}) async {
    await _request(
      'POST',
      '/friends/accept',
      requiresAuth: true,
      bodyJson: {'requesterId': requesterId},
    );
    await _invalidateRemoteCacheAndMarkChanged();
  }

  Future<void> declineFriendRequest({required String requesterId}) async {
    await _request(
      'POST',
      '/friends/decline',
      requiresAuth: true,
      bodyJson: {'requesterId': requesterId},
    );
    await _invalidateRemoteCacheAndMarkChanged();
  }

  Future<void> cancelFriendRequest({required String friendId}) async {
    await _request(
      'POST',
      '/friends/cancel',
      requiresAuth: true,
      bodyJson: {'friendId': friendId},
    );
    await _invalidateRemoteCacheAndMarkChanged();
  }

  Future<void> removeFriend({required String friendId}) async {
    await _request(
      'POST',
      '/friends/remove',
      requiresAuth: true,
      bodyJson: {'friendId': friendId},
    );
    if (!(await loadManagedProfileIds()).contains(friendId)) {
      await _forgetProfiles({friendId});
    }
    final currentUserId = await loadCurrentUserId();
    if (currentUserId != null) {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_knownFriendsPrefix$currentUserId';
      final known = prefs.getStringList(key);
      if (known != null) {
        await prefs.setStringList(key, known..remove(friendId));
      }
    }
    await _invalidateRemoteCacheAndMarkChanged();
  }

  Future<void> deleteCurrentProfile() async {
    final currentUserId = await loadCurrentUserId();
    if (currentUserId == null || currentUserId.isEmpty) {
      await clearLocalAuthState();
      return;
    }

    final sessionToken = await _loadCurrentSessionToken();
    if (sessionToken == null || sessionToken.trim().isEmpty) {
      await clearLocalAuthState();
      return;
    }

    await _request('POST', '/profiles/delete', requiresAuth: true);

    final prefs = await SharedPreferences.getInstance();
    final tokens = await _loadSessionTokens();
    tokens.remove(currentUserId);
    _accessTokens.remove(currentUserId);
    if (tokens.isEmpty) {
      await prefs.remove(_sessionTokensKey);
    } else {
      await _saveSessionTokens(tokens);
    }
    await prefs.remove(_currentUserKey);
    await _invalidateRemoteCache();
    _markChanged();
  }

  /// Личные данные аккаунта. При известной [knownVersion] сервер отвечает
  /// «не изменилось» без тела, и тогда возвращается `null`.
  Future<RemoteAccountState?> fetchAccountState({int? knownVersion}) async {
    final json = await _request(
      'GET',
      '/account/state',
      requiresAuth: true,
      streamJsonResponse: true,
      headers: {
        _accountImagesHeader: 'refs',
        if (knownVersion != null)
          HttpHeaders.ifNoneMatchHeader: '"v$knownVersion"',
      },
    );
    if (json[_notModifiedKey] == true) {
      return null;
    }
    return RemoteAccountState.fromJson(
      json['state'] as Map<String, dynamic>? ?? const <String, dynamic>{},
    );
  }

  /// Сохраняет личные данные и возвращает новую версию. С [baseVersion]
  /// сервер не перезапишет более свежие данные другого устройства и бросит
  /// [AccountStateConflictException].
  Future<int?> saveAccountState({
    required List<Map<String, dynamic>> tasks,
    required List<Map<String, dynamic>> events,
    int? baseVersion,
  }) async {
    try {
      final json = await _request(
        'POST',
        '/account/state',
        requiresAuth: true,
        bodyJson: {
          'tasks': tasks,
          'events': events,
          if (baseVersion != null) 'baseVersion': baseVersion,
        },
      );
      return _versionOf(json['state']);
    } on RemoteApiException catch (error) {
      if (error.statusCode == 409) {
        throw AccountStateConflictException(_versionOf(error.body?['state']));
      }
      final missing = error.body?['missingImages'];
      if (error.statusCode == 422 && missing is List) {
        throw MissingAccountImagesException(
          missing.whereType<String>().toList(),
        );
      }
      rethrow;
    }
  }

  int? _versionOf(dynamic state) {
    return state is Map ? (state['version'] as num?)?.toInt() : null;
  }

  /// Какие из картинок (по SHA-256 файла) уже есть на сервере: ответ —
  /// хэши, под которыми сервер их хранит.
  Future<Map<String, String>> resolveAccountImages(
    Iterable<String> hashes,
  ) async {
    final pending = hashes.toSet().toList();
    final resolved = <String, String>{};
    for (var start = 0; start < pending.length; start += 500) {
      final json = await _request(
        'POST',
        '/account/images/resolve',
        requiresAuth: true,
        bodyJson: {
          'hashes': pending.sublist(
            start,
            (start + 500).clamp(0, pending.length),
          ),
        },
      );
      final images = json['images'];
      if (images is Map) {
        images.forEach((key, value) {
          if (key is String && value is String) {
            resolved[key] = value;
          }
        });
      }
    }
    return resolved;
  }

  /// Загружает фон задачи или события. Сервер уменьшает картинку и
  /// возвращает хэш сохранённой копии.
  Future<String> uploadAccountImage(Uint8List bytes) async {
    final json = await _request(
      'POST',
      '/account/images',
      requiresAuth: true,
      bodyBytes: bytes,
    );
    final image = json['image'];
    final hash = image is Map ? image['hash'] : null;
    if (hash is! String || hash.isEmpty) {
      throw Exception('Unexpected server response');
    }
    return hash;
  }

  /// Картинка по хэшу; `null`, если на сервере её нет.
  Future<Uint8List?> downloadAccountImage(String hash) async {
    try {
      final json = await _request(
        'GET',
        '/account/images/$hash',
        requiresAuth: true,
        bytesResponse: true,
      );
      final bytes = json[_bytesKey];
      return bytes is Uint8List ? bytes : null;
    } on RemoteApiException catch (error) {
      if (error.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }

  Future<List<RemoteTask>> fetchTasks(
    String userId, {
    bool forceRefresh = false,
  }) async {
    return _loadCachedCollection<List<RemoteTask>>(
      cacheKey: _tasksCacheKey(userId),
      forceRefresh: forceRefresh,
      parse: _decodeTasks,
      encode: _encodeTasks,
      fetchRemote: () async {
        final json = await _request(
          'GET',
          '/tasks',
          queryParameters: {'userId': userId},
        );
        final items = json['tasks'] as List<dynamic>? ?? const <dynamic>[];
        return items
            .map((item) => RemoteTask.fromJson(item as Map<String, dynamic>))
            .toList();
      },
    );
  }

  /// Событие «задача изменилась»: перечитывается одна задача, а не все
  /// списки. Задача, которая больше недоступна, убирается из кэша.
  Future<void> applyRemoteTaskChange(String taskId) async {
    RemoteTask? task;
    try {
      final json = await _request('GET', '/tasks/$taskId', requiresAuth: true);
      task = RemoteTask.fromJson(json['task'] as Map<String, dynamic>);
    } on RemoteApiException catch (error) {
      if (error.statusCode != 404) {
        rethrow;
      }
    }
    final updated = task;
    await _updateCachedTasks((tasks) {
      tasks.removeWhere((item) => item.id == taskId);
      if (updated != null) {
        tasks.add(updated);
      }
    });
  }

  Future<void> applyRemoteTaskRemoval(String taskId) {
    return _updateCachedTasks(
      (tasks) => tasks.removeWhere((item) => item.id == taskId),
    );
  }

  Future<void> _updateCachedTasks(
    void Function(List<RemoteTask>) change,
  ) async {
    final userId = await loadCurrentUserId();
    if (userId == null || userId.isEmpty) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final ownKey = _tasksCacheKey(userId);
    final raw = prefs.getString(_cacheDataKey(ownKey));
    if (raw != null && raw.trim().isNotEmpty) {
      final tasks = _decodeTasks(raw);
      change(tasks);
      await _saveCacheRaw(ownKey, _encodeTasks(tasks));
    }

    // Списки «общие задачи с другим человеком» проще перечитать целиком.
    final otherTaskLists = '${_cachePrefix}tasks_';
    await _removePrefsWhere(
      (key) =>
          key.startsWith(otherTaskLists) &&
          !key.startsWith('$_cachePrefix${ownKey}_'),
    );
    _markChanged();
  }

  /// Друзья, профили или пропущенные события: проще перечитать всё.
  Future<void> refreshAfterRemoteChange() {
    return _invalidateRemoteCacheAndMarkChanged();
  }

  /// Адрес картинки аватара. В нём версия, поэтому содержимое по адресу не
  /// меняется и кэшируется навсегда.
  String avatarUrl(String profileId, String hash) =>
      _buildUri('/avatars/$profileId/$hash').toString();

  Uri get eventsUri => _buildUri('/events');

  /// Заголовки для потока событий с действующим токеном текущего профиля.
  Future<Map<String, String>?> eventStreamHeaders({
    bool forceRefresh = false,
  }) async {
    final token = await _accessTokenFor(
      await loadCurrentUserId(),
      forceRefresh: forceRefresh,
    );
    if (token == null || token.isEmpty) {
      return null;
    }
    return <String, String>{
      HttpHeaders.authorizationHeader: 'Bearer $token',
      HttpHeaders.acceptHeader: 'text/event-stream',
      HttpHeaders.cacheControlHeader: 'no-store',
    };
  }

  Future<RemoteTask> createTask({
    required String title,
    required String notes,
    required DateTime date,
    required String ownerUserId,
    required List<String> participantIds,
    required List<RemoteTodoDraft> todos,
  }) async {
    final currentUserId = await loadCurrentUserId();
    if (currentUserId != ownerUserId) {
      throw Exception(
        'Switch to the intended backend profile before creating a shared task.',
      );
    }

    final json = await _request(
      'POST',
      '/tasks/create',
      requiresAuth: true,
      bodyJson: {
        'title': title.trim(),
        'notes': notes.trim(),
        'date': date.toUtc().toIso8601String(),
        'participantIds': participantIds,
        'todos': todos
            .map(
              (todo) => {
                'title': todo.title.trim(),
                'assignedUserId': todo.assignedUserId,
              },
            )
            .toList(),
      },
    );
    final task = RemoteTask.fromJson(json['task'] as Map<String, dynamic>);
    await _invalidateRemoteCacheAndMarkChanged();
    return task;
  }

  Future<RemoteTask> updateTask({
    required String taskId,
    required String title,
    required String notes,
    required DateTime date,
  }) async {
    final json = await _request(
      'POST',
      '/tasks/update',
      requiresAuth: true,
      bodyJson: {
        'taskId': taskId,
        'title': title.trim(),
        'notes': notes.trim(),
        'date': date.toUtc().toIso8601String(),
      },
    );
    final task = RemoteTask.fromJson(json['task'] as Map<String, dynamic>);
    await _invalidateRemoteCacheAndMarkChanged();
    return task;
  }

  Future<void> deleteTask({required String taskId}) async {
    await _request(
      'POST',
      '/tasks/delete',
      requiresAuth: true,
      bodyJson: {'taskId': taskId},
    );
    await _invalidateRemoteCacheAndMarkChanged();
  }

  Future<void> leaveTask({required String taskId}) async {
    await _request(
      'POST',
      '/tasks/leave',
      requiresAuth: true,
      bodyJson: {'taskId': taskId},
    );
    await _invalidateRemoteCacheAndMarkChanged();
  }

  Future<RemoteTask> addTodo({
    required String taskId,
    required String title,
    required String assignedUserId,
  }) async {
    final json = await _request(
      'POST',
      '/tasks/add_todo',
      requiresAuth: true,
      bodyJson: {
        'taskId': taskId,
        'title': title.trim(),
        'assignedUserId': assignedUserId,
      },
    );
    final task = RemoteTask.fromJson(json['task'] as Map<String, dynamic>);
    await _invalidateRemoteCacheAndMarkChanged();
    return task;
  }

  Future<void> toggleTodo({
    required String taskId,
    required String todoId,
    required bool isCompleted,
  }) async {
    await _request(
      'POST',
      '/tasks/toggle_todo',
      requiresAuth: true,
      bodyJson: {
        'taskId': taskId,
        'todoId': todoId,
        'isCompleted': isCompleted,
      },
    );
    await _invalidateRemoteCacheAndMarkChanged();
  }

  Future<void> reassignTodo({
    required String taskId,
    required String todoId,
    required String assignedUserId,
  }) async {
    await _request(
      'POST',
      '/tasks/reassign_todo',
      requiresAuth: true,
      bodyJson: {
        'taskId': taskId,
        'todoId': todoId,
        'assignedUserId': assignedUserId,
      },
    );
    await _invalidateRemoteCacheAndMarkChanged();
  }

  Future<void> updateParticipants({
    required String taskId,
    required List<String> participantIds,
  }) async {
    await _request(
      'POST',
      '/tasks/update_participants',
      requiresAuth: true,
      bodyJson: {'taskId': taskId, 'participantIds': participantIds},
    );
    await _invalidateRemoteCacheAndMarkChanged();
  }

  Future<RemoteTask> updateTaskEditors({
    required String taskId,
    required List<String> editableUserIds,
  }) async {
    final json = await _request(
      'POST',
      '/tasks/update_editors',
      requiresAuth: true,
      bodyJson: {'taskId': taskId, 'editableUserIds': editableUserIds},
    );
    final task = RemoteTask.fromJson(json['task'] as Map<String, dynamic>);
    await _invalidateRemoteCacheAndMarkChanged();
    return task;
  }

  Future<void> updateProfileName({
    required String userId,
    required String name,
  }) async {
    final currentUserId = await loadCurrentUserId();
    if (currentUserId != userId) {
      throw Exception(
        'Switch to the intended backend profile before renaming it.',
      );
    }

    await _request(
      'POST',
      '/profiles/update',
      requiresAuth: true,
      bodyJson: {'name': name.trim()},
    );
    await _invalidateRemoteCacheAndMarkChanged();
  }

  Future<void> updateProfileAppearance({
    required String userId,
    String? avatarBase64,
    int? backgroundColorValue,
  }) async {
    final currentUserId = await loadCurrentUserId();
    if (currentUserId != userId) {
      throw Exception(
        'Switch to the intended backend profile before updating its appearance.',
      );
    }

    await _request(
      'POST',
      '/profiles/update_style',
      requiresAuth: true,
      bodyJson: {
        if (avatarBase64 != null && avatarBase64.trim().isNotEmpty)
          'avatarBase64': avatarBase64.trim(),
        if (backgroundColorValue != null)
          'backgroundColorValue': backgroundColorValue,
      },
    );
    await _invalidateRemoteCacheAndMarkChanged();
  }

  bool isTaskCompleted(RemoteTask task) {
    return task.todos.isNotEmpty &&
        task.todos.every((todo) => todo.isCompleted);
  }

  bool canEditTask({required RemoteTask task, required String? currentUserId}) {
    if (currentUserId == null || currentUserId.isEmpty) {
      return false;
    }
    return task.ownerUserId == currentUserId ||
        task.editableUserIds.contains(currentUserId);
  }

  bool canToggleTodo({
    required RemoteTask task,
    required RemoteTodo todo,
    required String? currentUserId,
  }) {
    if (currentUserId == null || currentUserId.isEmpty) {
      return false;
    }

    return canEditTask(task: task, currentUserId: currentUserId) ||
        todo.assignedUserId == currentUserId;
  }

  RemoteTaskAnalyticsSnapshot buildAnalytics(List<RemoteTask> tasks) {
    final now = DateTime.now();
    var completed = 0;
    var active = 0;
    var overdue = 0;
    final weekdayValues = List<int>.filled(7, 0);

    for (final task in tasks) {
      if (isTaskCompleted(task)) {
        completed++;
        final moment = task.completedAt ?? task.date;
        weekdayValues[moment.weekday - 1]++;
      } else if (task.date.isBefore(now)) {
        overdue++;
      } else {
        active++;
      }
    }

    final total = completed + active + overdue;
    final efficiency = total == 0 ? 0 : ((completed / total) * 100).round();

    return RemoteTaskAnalyticsSnapshot(
      completed: completed,
      active: active,
      overdue: overdue,
      total: total,
      efficiency: efficiency,
      weekdayValues: weekdayValues,
    );
  }

  void _markChanged() {
    revision.value = revision.value + 1;
  }

  Uri _buildUri(String path, {Map<String, String>? queryParameters}) {
    final normalizedBaseUrl = '$baseUrl/';
    final relativePath = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse(
      normalizedBaseUrl,
    ).resolve(relativePath).replace(queryParameters: queryParameters);
  }

  String _extractErrorMessage(String raw, int statusCode) {
    if (raw.trim().isEmpty) {
      return 'Server error $statusCode';
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final error = decoded['error'];
        if (error is String && error.trim().isNotEmpty) {
          return error;
        }
      }
    } catch (_) {}

    return raw;
  }

  static const String _notModifiedKey = '__notModified';
  static const String _bytesKey = '__bytes';

  /// С этим заголовком сервер отдаёт снимок со ссылками на картинки, а не
  /// с самими картинками в Base64.
  static const String _accountImagesHeader = 'X-Account-Images';

  static bool _isJwt(String token) => token.split('.').length == 3;

  /// Запрос от имени текущего профиля. Токен прикладывается всегда, когда
  /// он есть; истёкший короткий токен обновляется, и запрос повторяется.
  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? queryParameters,
    Map<String, dynamic>? bodyJson,
    Uint8List? bodyBytes,
    bool requiresAuth = false,
    String? optionalAccessToken,
    bool streamJsonResponse = false,
    bool bytesResponse = false,
    Map<String, String> headers = const <String, String>{},
  }) async {
    final explicitToken = optionalAccessToken?.trim();
    final hasExplicitToken = explicitToken != null && explicitToken.isNotEmpty;
    final userId = await loadCurrentUserId();
    var accessToken = hasExplicitToken
        ? explicitToken
        : await _accessTokenFor(userId);
    if (requiresAuth && (accessToken == null || accessToken.isEmpty)) {
      throw Exception(
        'The active backend profile is not managed on this device.',
      );
    }

    Future<Map<String, dynamic>> send() => _send(
      method,
      path,
      queryParameters: queryParameters,
      bodyJson: bodyJson,
      bodyBytes: bodyBytes,
      accessToken: accessToken,
      streamJsonResponse: streamJsonResponse,
      bytesResponse: bytesResponse,
      headers: headers,
    );

    try {
      return await send();
    } on RemoteApiException catch (error) {
      final token = accessToken;
      final canRetry =
          error.statusCode == 401 &&
          !hasExplicitToken &&
          token != null &&
          _isJwt(token);
      if (!canRetry) {
        rethrow;
      }
      accessToken = await _accessTokenFor(userId, forceRefresh: true);
      return send();
    }
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? queryParameters,
    Map<String, dynamic>? bodyJson,
    Uint8List? bodyBytes,
    String? accessToken,
    bool streamJsonResponse = false,
    bool bytesResponse = false,
    Map<String, String> headers = const <String, String>{},
  }) async {
    final uri = _buildUri(path, queryParameters: queryParameters);

    try {
      final request = await _client.openUrl(method, uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(HttpHeaders.acceptEncodingHeader, 'gzip');
      request.persistentConnection = true;
      headers.forEach(request.headers.set);

      if (accessToken != null && accessToken.isNotEmpty) {
        request.headers.set(
          HttpHeaders.authorizationHeader,
          'Bearer $accessToken',
        );
      }

      if (bodyJson != null) {
        request.headers.contentType = ContentType.json;
        final jsonSink = JsonUtf8Encoder().startChunkedConversion(
          _NonClosingHttpRequestSink(request),
        );
        jsonSink.add(bodyJson);
        jsonSink.close();
      } else if (bodyBytes != null) {
        request.headers.contentType = ContentType.binary;
        request.contentLength = bodyBytes.length;
        request.add(bodyBytes);
      }

      final response = await request.close();
      if (response.statusCode == HttpStatus.notModified) {
        await response.drain<void>();
        return <String, dynamic>{_notModifiedKey: true};
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final raw = await response.transform(utf8.decoder).join();
        Map<String, dynamic>? body;
        try {
          final decoded = jsonDecode(raw);
          body = decoded is Map<String, dynamic> ? decoded : null;
        } catch (_) {}
        throw RemoteApiException(
          response.statusCode,
          _extractErrorMessage(raw, response.statusCode),
          body: body,
        );
      }

      if (bytesResponse) {
        final builder = BytesBuilder(copy: false);
        await for (final chunk in response) {
          builder.add(chunk);
        }
        return <String, dynamic>{_bytesKey: builder.takeBytes()};
      }

      final dynamic decoded;
      if (streamJsonResponse) {
        final decodedValues = await response
            .transform(utf8.decoder)
            .transform(json.decoder)
            .toList();
        if (decodedValues.length != 1) {
          throw Exception('Unexpected server response');
        }
        decoded = decodedValues.single;
      } else {
        final raw = await response.transform(utf8.decoder).join();
        if (raw.trim().isEmpty) {
          return <String, dynamic>{};
        }
        decoded = jsonDecode(raw);
      }
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception('Unexpected server response');
    } on HandshakeException catch (error) {
      _resetHttpClient();
      throw Exception('Secure connection to $baseUrl failed: $error');
    } on SocketException catch (error) {
      _resetHttpClient();
      final details = error.message.trim();
      throw Exception(
        details.isEmpty
            ? 'Backend unavailable at $baseUrl.'
            : 'Backend unavailable at $baseUrl: $details',
      );
    }
  }
}

class _NonClosingHttpRequestSink implements Sink<List<int>> {
  const _NonClosingHttpRequestSink(this.request);

  final HttpClientRequest request;

  @override
  void add(List<int> data) {
    request.add(data);
  }

  @override
  void close() {}
}
