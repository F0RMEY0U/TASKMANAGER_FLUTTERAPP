import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class RemoteProfile {
  const RemoteProfile({
    required this.id,
    required this.name,
    this.friendIds = const <String>[],
    this.avatarBase64,
    this.backgroundColorValue,
  });

  final String id;
  final String name;
  final List<String> friendIds;
  final String? avatarBase64;
  final int? backgroundColorValue;

  factory RemoteProfile.fromJson(Map<String, dynamic> json) {
    return RemoteProfile(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      friendIds:
          (json['friendIds'] as List<dynamic>?)
              ?.map((item) => item as String)
              .toList() ??
          const <String>[],
      avatarBase64: json['avatarBase64'] as String?,
      backgroundColorValue: json['backgroundColorValue'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'friendIds': friendIds,
      'avatarBase64': avatarBase64,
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
    final parsedCreatedAt = DateTime.tryParse(
      json['createdAt'] as String? ?? '',
    );
    return RemoteFriendRequest(
      profile: RemoteProfile.fromJson(
        (json['profile'] as Map<String, dynamic>? ?? const <String, dynamic>{}),
      ),
      createdAt: (parsedCreatedAt ?? DateTime.now()).toLocal(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'profile': profile.toJson(),
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }
}

class RemoteAccountState {
  const RemoteAccountState({
    required this.tasks,
    required this.events,
    required this.updatedAt,
  });

  final List<Map<String, dynamic>> tasks;
  final List<Map<String, dynamic>> events;
  final DateTime updatedAt;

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
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'tasks': tasks,
      'events': events,
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }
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
  static const Duration _cacheRefreshInterval = Duration(seconds: 30);
  final ValueNotifier<int> revision = ValueNotifier<int>(0);
  final Uuid _uuid = const Uuid();
  HttpClient _client = _createHttpClient();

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

  String _profilesCacheKey() => 'profiles';
  String _profileCacheKey(String userId) => 'profile_$userId';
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
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs
        .getKeys()
        .where((key) => key.startsWith(_cachePrefix))
        .toList();

    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  Future<void> clearObsoleteAccountStateCache() async {
    final prefs = await SharedPreferences.getInstance();
    final obsoleteKeys = prefs
        .getKeys()
        .where((key) => key.startsWith('${_cachePrefix}account_state_'))
        .toList();

    for (final key in obsoleteKeys) {
      await prefs.remove(key);
    }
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

  String _encodeProfiles(List<RemoteProfile> profiles) {
    return jsonEncode(profiles.map((profile) => profile.toJson()).toList());
  }

  List<RemoteProfile> _decodeProfiles(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => RemoteProfile.fromJson(
            Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
          ),
        )
        .toList();
  }

  String _encodeProfile(RemoteProfile profile) => jsonEncode(profile.toJson());

  RemoteProfile _decodeProfile(String raw) {
    return RemoteProfile.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map<dynamic, dynamic>),
    );
  }

  String _encodeFriendRequests(List<RemoteFriendRequest> requests) {
    return jsonEncode(requests.map((request) => request.toJson()).toList());
  }

  List<RemoteFriendRequest> _decodeFriendRequests(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => RemoteFriendRequest.fromJson(
            Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
          ),
        )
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
    final token = await _loadCurrentAccessToken();
    return token != null && token.trim().isNotEmpty;
  }

  Future<String?> loadCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  Future<String?> _loadCurrentAccessToken() async {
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
    await _invalidateRemoteCache();
    _markChanged();
  }

  Future<void> ping() async {
    await _request('GET', '/health');
  }

  Future<RemoteProfile?> loadCurrentProfile() async {
    final userId = await loadCurrentUserId();
    if (userId == null || userId.isEmpty) {
      return null;
    }

    final token = await _loadCurrentAccessToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    return fetchProfile(userId);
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
    final profile = RemoteProfile.fromJson(
      json['profile'] as Map<String, dynamic>,
    );
    final accessToken = json['accessToken'] as String? ?? '';
    if (accessToken.trim().isEmpty) {
      throw Exception('Server did not return an access token.');
    }

    await _saveSessionToken(userId: profile.id, token: accessToken);
    await _invalidateRemoteCache();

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
    String? email,
    bool preserveExistingName = false,
    String? avatarBase64,
    int? backgroundColorValue,
    List<Map<String, dynamic>> tasks = const <Map<String, dynamic>>[],
    List<Map<String, dynamic>> events = const <Map<String, dynamic>>[],
  }) async {
    final existingAccessToken = await _loadCurrentAccessToken();
    final json = await _request(
      'POST',
      '/auth/firebase/exchange',
      optionalAccessToken: existingAccessToken,
      bodyJson: {
        'idToken': idToken,
        'deviceId': await _loadOrCreateInstallationId(),
        'name': name.trim(),
        if (preserveExistingName) 'preserveExistingName': true,
        if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        if (avatarBase64 != null && avatarBase64.trim().isNotEmpty)
          'avatarBase64': avatarBase64.trim(),
        if (backgroundColorValue != null)
          'backgroundColorValue': backgroundColorValue,
        'tasks': tasks,
        'events': events,
      },
    );
    final profile = RemoteProfile.fromJson(
      json['profile'] as Map<String, dynamic>,
    );
    final accessToken = json['accessToken'] as String? ?? '';
    if (accessToken.trim().isEmpty) {
      throw Exception('Server did not return an access token.');
    }

    await _saveSessionToken(userId: profile.id, token: accessToken);
    await _invalidateRemoteCache();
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
    final profile = RemoteProfile.fromJson(
      json['profile'] as Map<String, dynamic>,
    );
    final accessToken = json['accessToken'] as String? ?? '';
    if (accessToken.trim().isEmpty) {
      throw Exception('Server did not return an access token.');
    }

    await _saveSessionToken(userId: profile.id, token: accessToken);
    await _invalidateRemoteCache();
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
    final profile = RemoteProfile.fromJson(
      json['profile'] as Map<String, dynamic>,
    );
    final accessToken = json['accessToken'] as String? ?? '';
    if (accessToken.trim().isEmpty) {
      throw Exception('Server did not return an access token.');
    }

    await _saveSessionToken(userId: profile.id, token: accessToken);
    await _invalidateRemoteCache();
    await saveCurrentUserId(profile.id);
    return profile;
  }

  Future<List<RemoteProfile>> fetchProfiles({bool forceRefresh = false}) async {
    return _loadCachedCollection<List<RemoteProfile>>(
      cacheKey: _profilesCacheKey(),
      forceRefresh: forceRefresh,
      parse: _decodeProfiles,
      encode: _encodeProfiles,
      fetchRemote: () async {
        final json = await _request('GET', '/profiles');
        final items = json['profiles'] as List<dynamic>? ?? const <dynamic>[];
        return items
            .map((item) => RemoteProfile.fromJson(item as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<RemoteProfile> fetchProfile(
    String userId, {
    bool forceRefresh = false,
  }) async {
    return _loadCachedCollection<RemoteProfile>(
      cacheKey: _profileCacheKey(userId),
      forceRefresh: forceRefresh,
      parse: _decodeProfile,
      encode: _encodeProfile,
      fetchRemote: () async {
        final json = await _request('GET', '/profiles/$userId');
        return RemoteProfile.fromJson(json['profile'] as Map<String, dynamic>);
      },
    );
  }

  Future<List<RemoteProfile>> fetchFriends(
    String userId, {
    bool forceRefresh = false,
  }) async {
    return _loadCachedCollection<List<RemoteProfile>>(
      cacheKey: _friendsCacheKey(userId),
      forceRefresh: forceRefresh,
      parse: _decodeProfiles,
      encode: _encodeProfiles,
      fetchRemote: () async {
        final json = await _request('GET', '/profiles/$userId/friends');
        final items = json['friends'] as List<dynamic>? ?? const <dynamic>[];
        return items
            .map((item) => RemoteProfile.fromJson(item as Map<String, dynamic>))
            .toList();
      },
    );
  }

  Future<List<RemoteFriendRequest>> fetchIncomingFriendRequests({
    bool forceRefresh = false,
  }) async {
    final currentUserId = await loadCurrentUserId() ?? 'current';
    return _loadCachedCollection<List<RemoteFriendRequest>>(
      cacheKey: _incomingRequestsCacheKey(currentUserId),
      forceRefresh: forceRefresh,
      parse: _decodeFriendRequests,
      encode: _encodeFriendRequests,
      fetchRemote: () async {
        final json = await _request(
          'GET',
          '/friends/requests/incoming',
          requiresAuth: true,
        );
        final items = json['requests'] as List<dynamic>? ?? const <dynamic>[];
        return items
            .map(
              (item) =>
                  RemoteFriendRequest.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      },
    );
  }

  Future<List<RemoteFriendRequest>> fetchOutgoingFriendRequests({
    bool forceRefresh = false,
  }) async {
    final currentUserId = await loadCurrentUserId() ?? 'current';
    return _loadCachedCollection<List<RemoteFriendRequest>>(
      cacheKey: _outgoingRequestsCacheKey(currentUserId),
      forceRefresh: forceRefresh,
      parse: _decodeFriendRequests,
      encode: _encodeFriendRequests,
      fetchRemote: () async {
        final json = await _request(
          'GET',
          '/friends/requests/outgoing',
          requiresAuth: true,
        );
        final items = json['requests'] as List<dynamic>? ?? const <dynamic>[];
        return items
            .map(
              (item) =>
                  RemoteFriendRequest.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      },
    );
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
    await _invalidateRemoteCacheAndMarkChanged();
  }

  Future<void> deleteCurrentProfile() async {
    final currentUserId = await loadCurrentUserId();
    if (currentUserId == null || currentUserId.isEmpty) {
      await clearLocalAuthState();
      return;
    }

    final accessToken = await _loadCurrentAccessToken();
    if (accessToken == null || accessToken.trim().isEmpty) {
      await clearLocalAuthState();
      return;
    }

    await _request('POST', '/profiles/delete', requiresAuth: true);

    final prefs = await SharedPreferences.getInstance();
    final tokens = await _loadSessionTokens();
    tokens.remove(currentUserId);
    if (tokens.isEmpty) {
      await prefs.remove(_sessionTokensKey);
    } else {
      await _saveSessionTokens(tokens);
    }
    await prefs.remove(_currentUserKey);
    await _invalidateRemoteCache();
    _markChanged();
  }

  Future<RemoteAccountState> fetchAccountState({
    bool forceRefresh = false,
  }) async {
    final json = await _request(
      'GET',
      '/account/state',
      requiresAuth: true,
      streamJsonResponse: true,
    );
    return RemoteAccountState.fromJson(
      json['state'] as Map<String, dynamic>? ?? const <String, dynamic>{},
    );
  }

  Future<void> saveAccountState({
    required List<Map<String, dynamic>> tasks,
    required List<Map<String, dynamic>> events,
  }) async {
    await _request(
      'POST',
      '/account/state',
      requiresAuth: true,
      bodyJson: {'tasks': tasks, 'events': events},
      discardResponseBody: true,
    );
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

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? queryParameters,
    Map<String, dynamic>? bodyJson,
    bool requiresAuth = false,
    String? optionalAccessToken,
    bool streamJsonResponse = false,
    bool discardResponseBody = false,
  }) async {
    final uri = _buildUri(path, queryParameters: queryParameters);

    try {
      final request = await _client.openUrl(method, uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(HttpHeaders.acceptEncodingHeader, 'gzip');
      request.persistentConnection = true;

      final providedAccessToken = optionalAccessToken?.trim();
      if (requiresAuth) {
        final accessToken = providedAccessToken?.isNotEmpty == true
            ? providedAccessToken
            : await _loadCurrentAccessToken();
        if (accessToken == null || accessToken.trim().isEmpty) {
          throw Exception(
            'The active backend profile is not managed on this device.',
          );
        }
        request.headers.set(
          HttpHeaders.authorizationHeader,
          'Bearer $accessToken',
        );
      } else if (providedAccessToken?.isNotEmpty == true) {
        request.headers.set(
          HttpHeaders.authorizationHeader,
          'Bearer $providedAccessToken',
        );
      }

      if (bodyJson != null) {
        request.headers.contentType = ContentType.json;
        final jsonSink = JsonUtf8Encoder().startChunkedConversion(
          _NonClosingHttpRequestSink(request),
        );
        jsonSink.add(bodyJson);
        jsonSink.close();
      }

      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final raw = await response.transform(utf8.decoder).join();
        throw Exception(_extractErrorMessage(raw, response.statusCode));
      }
      if (discardResponseBody) {
        await response.drain<void>();
        return <String, dynamic>{};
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
