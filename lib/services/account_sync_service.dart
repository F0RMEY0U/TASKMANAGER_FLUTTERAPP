import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../classes/events/event.dart';
import '../classes/events/eventmanager.dart';
import '../classes/notif_strings.dart';
import '../classes/task.dart';
import '../classes/tasks/taskmanager.dart';
import 'account_state_merger.dart';
import 'firebase_auth_service.dart';
import 'image_utils.dart';
import 'local_image_cleanup_service.dart';
import 'profile_service.dart';
import 'realtime_service.dart';
import 'remote_backend_service.dart';

class AccountSyncService {
  AccountSyncService._();

  static final AccountSyncService instance = AccountSyncService._();

  final FirebaseAuthService _firebaseAuth = FirebaseAuthService.instance;
  final RemoteBackendService _remote = RemoteBackendService.instance;
  static const String _firebaseProfileNamePrefix = 'firebase_profile_name_';
  static const String _pendingSyncPrefix = 'account_pending_sync_';
  static const String _syncedVersionPrefix = 'account_synced_version_';
  static const String _syncedBasePrefix = 'account_synced_base_';
  static const int _maxMergeAttempts = 3;
  bool _isApplyingRemoteState = false;
  bool _isPushing = false;
  bool _pushQueued = false;
  int _localRevision = 0;
  final StreamController<void> _remoteStateChanges =
      StreamController<void>.broadcast();

  /// На сервере лежат данные, которые нужно применить на этом устройстве
  /// (после слияния с изменениями другого устройства). Применение требует
  /// BuildContext, поэтому его выполняет главный экран.
  Stream<void> get remoteStateChanges => _remoteStateChanges.stream;

  Future<void> registerAccount(
    BuildContext context, {
    required String name,
    required String email,
    required String password,
  }) async {
    final localProfile = await ProfileService.loadProfile();
    final avatarBase64 = localProfile.avatarBase64?.trim().isNotEmpty == true
        ? localProfile.avatarBase64
        : await ImageUtils.encodeFileToBase64(localProfile.avatarPath);
    final snapshot = await _buildStateSnapshot();
    await _firebaseAuth.createAccountWithEmail(
      name: name,
      email: email,
      password: password,
    );
    var profile = await _exchangeFirebaseUser(
      preferredName: name,
      userNameFallback: name,
      avatarBase64: avatarBase64,
      backgroundColorValue: localProfile.backgroundColorValue,
      tasks: snapshot.tasks,
      events: snapshot.events,
    );
    profile = await _applyPreferredProfileName(profile, name);
    if (!context.mounted) {
      return;
    }
    await restoreFromServer(context, remoteProfile: profile);
  }

  Future<void> loginAccount(
    BuildContext context, {
    required String email,
    required String password,
  }) async {
    final localProfile = await ProfileService.loadProfile();
    final snapshot = await _buildStateSnapshot();
    await _firebaseAuth.signInWithEmail(email: email, password: password);
    final preferredName = await _resolvePreferredFirebaseProfileName(
      localProfile.name,
    );
    var profile = await _exchangeFirebaseUser(
      preferredName: preferredName,
      userNameFallback: '',
      tasks: snapshot.tasks,
      events: snapshot.events,
    );
    profile = await _applyPreferredProfileName(profile, preferredName);
    if (!context.mounted) {
      return;
    }
    await restoreFromServer(context, remoteProfile: profile);
  }

  Future<void> signInWithGoogle(BuildContext context) async {
    final localProfile = await ProfileService.loadProfile();
    final snapshot = await _buildStateSnapshot();
    await _firebaseAuth.signInWithGoogle();
    final preferredName = await _resolvePreferredFirebaseProfileName(
      localProfile.name,
    );
    var profile = await _exchangeFirebaseUser(
      preferredName: preferredName,
      userNameFallback: 'User',
      preserveExistingName: preferredName == null,
      tasks: snapshot.tasks,
      events: snapshot.events,
    );
    profile = await _applyPreferredProfileName(profile, preferredName);
    if (!context.mounted) {
      return;
    }
    await restoreFromServer(context, remoteProfile: profile);
  }

  Future<bool> bootstrapFromFirebaseSession(BuildContext context) async {
    if (!_firebaseAuth.isSignedIn) {
      return false;
    }

    final localProfile = await ProfileService.loadProfile();
    final preferredName = await _resolvePreferredFirebaseProfileName(
      localProfile.name,
    );
    var profile = await _exchangeFirebaseUser(
      preferredName: preferredName,
      userNameFallback: 'User',
      preserveExistingName: preferredName == null,
    );
    profile = await _applyPreferredProfileName(profile, preferredName);
    if (!context.mounted) {
      return false;
    }
    await restoreFromServer(context, remoteProfile: profile);
    return true;
  }

  Future<void> signOut({bool clearLocalState = true}) async {
    await _rememberCurrentFirebaseProfileName();
    await _clearPendingLocalState();
    await _forgetSyncedState();
    await RealtimeService.instance.stop();
    await _remote.revokeLocalSessions();
    await _firebaseAuth.signOut();
    await _remote.clearLocalAuthState();

    if (clearLocalState) {
      await TaskManager().clearAllTasks();
      await EventManager().clearAllEvents();
      await ProfileService.clearProfile();
      await LocalImageCleanupService.cleanupOrphanedImages(
        minimumAge: Duration.zero,
      );
    }
  }

  /// Загружает личные данные с сервера и заменяет ими локальные. С
  /// [onlyIfChanged] ничего не скачивается, если версия на сервере та же.
  Future<void> restoreFromServer(
    BuildContext context, {
    RemoteProfile? remoteProfile,
    bool onlyIfChanged = false,
  }) async {
    final profile = remoteProfile ?? await _remote.loadCurrentProfile();
    if (profile == null) {
      return;
    }

    if (await _hasPendingLocalState()) {
      await pushLocalState();
    }

    final state = await _remote.fetchAccountState(
      knownVersion: onlyIfChanged ? await _loadSyncedVersion() : null,
    );
    if (state == null) {
      return;
    }
    // Разбор ниже меняет элементы на месте, поэтому серверный вид
    // фиксируется до него.
    final remoteSnapshot = AccountSnapshot(
      tasks: state.tasks.map(Map<String, dynamic>.from).toList(),
      events: state.events.map(Map<String, dynamic>.from).toList(),
    );

    _isApplyingRemoteState = true;
    try {
      await _applyRemoteProfile(profile, fallbackBackgroundColor: 0xFFE9E1F6);
      final tasks = await _deserializeTasks(state.tasks);
      final events = await _deserializeEvents(state.events);
      if (!context.mounted) {
        return;
      }
      final strings = NotificationStrings.from(context);

      await TaskManager().replaceAllTasks(context, tasks);
      await EventManager().replaceAllEvents(events, strings: strings);
      await _rememberSyncedState(
        version: state.version,
        local: await _buildStateSnapshot(),
        remote: remoteSnapshot,
      );
      unawaited(LocalImageCleanupService.cleanupOrphanedImages());
    } finally {
      _isApplyingRemoteState = false;
    }
  }

  /// Другое устройство сохранило данные: здешние несохранённые правки
  /// сливаются с ними при отправке, иначе свежая версия просто загружается.
  Future<void> pullRemoteChanges(BuildContext context, {int? version}) async {
    final knownVersion = await _loadSyncedVersion();
    if (version != null && knownVersion != null && version <= knownVersion) {
      return;
    }
    if (await _hasPendingLocalState()) {
      await pushLocalState();
      return;
    }
    if (!context.mounted) {
      return;
    }
    await restoreFromServer(context, onlyIfChanged: true);
  }

  Future<void> syncLocalState({bool markLocalDirty = false}) async {
    if (markLocalDirty) {
      await _markPendingLocalState();
    }
    if (!await _hasPendingLocalState()) {
      return;
    }
    await pushLocalState();
  }

  Future<void> pushLocalState() async {
    if (_isApplyingRemoteState) {
      return;
    }

    if (_isPushing) {
      _pushQueued = true;
      return;
    }

    _isPushing = true;
    final pushRevision = _localRevision;
    try {
      final remoteProfile = await _remote.loadCurrentProfile();
      if (remoteProfile == null) {
        return;
      }

      final localProfile = await ProfileService.loadProfile();
      final trimmedName = localProfile.name.trim();
      final effectiveName = trimmedName.isEmpty
          ? remoteProfile.name
          : trimmedName;

      if (effectiveName != remoteProfile.name) {
        await _remote.updateProfileName(
          userId: remoteProfile.id,
          name: effectiveName,
        );
      }

      final avatarBase64 = localProfile.avatarBase64?.trim().isNotEmpty == true
          ? localProfile.avatarBase64
          : await ImageUtils.encodeFileToBase64(localProfile.avatarPath);

      // Аватар до 1 МБ уходит на сервер только тогда, когда он изменился.
      final avatarChanged =
          avatarBase64 != null &&
          avatarBase64.trim().isNotEmpty &&
          md5.convert(utf8.encode(avatarBase64.trim())).toString() !=
              remoteProfile.avatarHash;
      final colorChanged =
          localProfile.backgroundColorValue !=
          remoteProfile.backgroundColorValue;
      if (avatarChanged || colorChanged) {
        await _remote.updateProfileAppearance(
          userId: remoteProfile.id,
          avatarBase64: avatarChanged ? avatarBase64 : null,
          backgroundColorValue: localProfile.backgroundColorValue,
        );
      }

      await _saveSnapshot(await _buildStateSnapshot());
      if (pushRevision == _localRevision && !_pushQueued) {
        await _clearPendingLocalState();
      }
    } finally {
      _isPushing = false;
      if (_pushQueued) {
        _pushQueued = false;
        unawaited(pushLocalState().catchError((_) {}));
      }
    }
  }

  /// Сохраняет снимок с проверкой версии. Если другое устройство успело
  /// сохранить своё, изменения сливаются, а результат при необходимости
  /// применяется на этом устройстве.
  Future<void> _saveSnapshot(AccountSnapshot snapshot) async {
    try {
      final version = await _remote.saveAccountState(
        tasks: snapshot.tasks,
        events: snapshot.events,
        baseVersion: await _loadSyncedVersion(),
      );
      await _rememberSyncedState(
        version: version,
        local: snapshot,
        remote: snapshot,
      );
      return;
    } on AccountStateConflictException {
      // Ниже: слияние со свежей версией сервера.
    }

    for (var attempt = 0; attempt < _maxMergeAttempts; attempt++) {
      final remote = await _remote.fetchAccountState();
      if (remote == null) {
        continue;
      }
      final merged = AccountStateMerger.merge(
        local: snapshot,
        remote: AccountSnapshot(tasks: remote.tasks, events: remote.events),
        base: await _loadSyncedBase(),
      );
      try {
        final version = await _remote.saveAccountState(
          tasks: merged.tasks,
          events: merged.events,
          baseVersion: remote.version,
        );
        await _rememberSyncedState(
          version: version,
          local: merged,
          remote: merged,
        );
        final changedHere =
            !AccountStateMerger.sameItems(merged.tasks, snapshot.tasks) ||
            !AccountStateMerger.sameItems(merged.events, snapshot.events);
        if (changedHere) {
          _remoteStateChanges.add(null);
        }
        return;
      } on AccountStateConflictException {
        continue;
      }
    }
    throw const AccountStateConflictException(null);
  }

  Future<String?> _syncScope() async {
    final firebaseUid = _firebaseAuth.currentUser?.uid.trim();
    if (firebaseUid != null && firebaseUid.isNotEmpty) {
      return 'firebase_$firebaseUid';
    }

    final remoteUserId = (await _remote.loadCurrentUserId())?.trim();
    if (remoteUserId == null || remoteUserId.isEmpty) {
      return null;
    }

    return 'remote_$remoteUserId';
  }

  Future<int?> _loadSyncedVersion() async {
    final scope = await _syncScope();
    if (scope == null) {
      return null;
    }
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_syncedVersionPrefix$scope');
  }

  Future<AccountStateBase> _loadSyncedBase() async {
    final scope = await _syncScope();
    if (scope == null) {
      return const AccountStateBase();
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_syncedBasePrefix$scope');
    if (raw == null || raw.isEmpty) {
      return const AccountStateBase();
    }
    try {
      return AccountStateBase.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const AccountStateBase();
    }
  }

  Future<void> _rememberSyncedState({
    required int? version,
    required AccountSnapshot local,
    required AccountSnapshot remote,
  }) async {
    final scope = await _syncScope();
    if (scope == null) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    if (version != null) {
      await prefs.setInt('$_syncedVersionPrefix$scope', version);
    }
    await prefs.setString(
      '$_syncedBasePrefix$scope',
      jsonEncode(AccountStateBase.of(local: local, remote: remote).toJson()),
    );
  }

  Future<void> _forgetSyncedState() async {
    final scope = await _syncScope();
    if (scope == null) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_syncedVersionPrefix$scope');
    await prefs.remove('$_syncedBasePrefix$scope');
  }

  Future<void> _markPendingLocalState() async {
    if (_isApplyingRemoteState) {
      return;
    }

    final key = await _pendingSyncKey();
    if (key == null) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, true);
    _localRevision++;
  }

  Future<bool> _hasPendingLocalState() async {
    final key = await _pendingSyncKey();
    if (key == null) {
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? false;
  }

  Future<void> _clearPendingLocalState() async {
    final key = await _pendingSyncKey();
    if (key == null) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  Future<String?> _pendingSyncKey() async {
    final scope = await _syncScope();
    return scope == null ? null : '$_pendingSyncPrefix$scope';
  }

  Future<void> _applyRemoteProfile(
    RemoteProfile profile, {
    required int fallbackBackgroundColor,
    String? preferredAvatarBase64,
  }) async {
    final avatarBase64 = (profile.avatarBase64?.trim().isNotEmpty == true)
        ? profile.avatarBase64
        : preferredAvatarBase64;
    final avatarPath = await ImageUtils.saveBase64Image(
      avatarBase64,
      prefix: 'profile_avatar',
    );

    await ProfileService.saveProfileSnapshot(
      name: profile.name,
      backgroundColorValue:
          profile.backgroundColorValue ?? fallbackBackgroundColor,
      avatarPath: avatarPath,
      avatarBase64: avatarPath == null ? avatarBase64 : null,
    );
  }

  Future<RemoteProfile> _exchangeFirebaseUser({
    String? preferredName,
    required String userNameFallback,
    bool preserveExistingName = false,
    String? avatarBase64,
    int? backgroundColorValue,
    List<Map<String, dynamic>> tasks = const <Map<String, dynamic>>[],
    List<Map<String, dynamic>> events = const <Map<String, dynamic>>[],
  }) async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) {
      throw Exception('No Firebase user is currently signed in.');
    }

    final idToken = await _firebaseAuth.getFreshIdToken();
    final trimmedPreferredName = preferredName?.trim() ?? '';
    final firebaseDisplayName = (firebaseUser.displayName ?? '').trim();
    final resolvedName = trimmedPreferredName.isNotEmpty
        ? trimmedPreferredName
        : firebaseDisplayName.isNotEmpty
        ? firebaseDisplayName
        : userNameFallback.trim();
    if (resolvedName.isEmpty) {
      throw Exception('Account name is missing.');
    }

    // Email сервер берёт только из проверенного токена Firebase.
    return _remote.exchangeFirebaseSession(
      idToken: idToken,
      name: resolvedName,
      preserveExistingName: preserveExistingName,
      avatarBase64: avatarBase64,
      backgroundColorValue: backgroundColorValue,
      tasks: tasks,
      events: events,
    );
  }

  Future<String?> _resolvePreferredFirebaseProfileName(
    String? localName,
  ) async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) {
      return null;
    }

    try {
      final remoteProfile = await _remote.loadCurrentProfile();
      final remoteName = remoteProfile?.name.trim() ?? '';
      if (remoteName.isNotEmpty) {
        return remoteName;
      }
    } catch (_) {}

    final cachedName = await _loadFirebaseProfileName(firebaseUser.uid);
    if (cachedName != null && cachedName.isNotEmpty) {
      return cachedName;
    }

    final trimmedLocalName = localName?.trim() ?? '';
    if (trimmedLocalName.isNotEmpty) {
      return trimmedLocalName;
    }

    return null;
  }

  Future<void> _rememberCurrentFirebaseProfileName() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) {
      return;
    }

    final localProfile = await ProfileService.loadProfile();
    var name = localProfile.name.trim();
    if (name.isEmpty) {
      try {
        final remoteProfile = await _remote.loadCurrentProfile();
        name = remoteProfile?.name.trim() ?? '';
      } catch (_) {}
    }

    if (name.isNotEmpty) {
      await _saveFirebaseProfileName(firebaseUser.uid, name);
    }
  }

  Future<RemoteProfile> _applyPreferredProfileName(
    RemoteProfile profile,
    String? preferredName,
  ) async {
    final trimmedPreferredName = preferredName?.trim() ?? '';
    final firebaseUser = _firebaseAuth.currentUser;

    if (trimmedPreferredName.isEmpty) {
      final remoteName = profile.name.trim();
      if (firebaseUser != null && remoteName.isNotEmpty) {
        await _saveFirebaseProfileName(firebaseUser.uid, remoteName);
      }
      return profile;
    }

    if (firebaseUser != null) {
      await _saveFirebaseProfileName(firebaseUser.uid, trimmedPreferredName);
    }

    if (profile.name.trim() != trimmedPreferredName) {
      try {
        await _remote.updateProfileName(
          userId: profile.id,
          name: trimmedPreferredName,
        );
      } catch (_) {}
    }

    return RemoteProfile(
      id: profile.id,
      name: trimmedPreferredName,
      friendIds: profile.friendIds,
      avatarBase64: profile.avatarBase64,
      backgroundColorValue: profile.backgroundColorValue,
    );
  }

  Future<String?> _loadFirebaseProfileName(String firebaseUid) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_firebaseProfileNamePrefix$firebaseUid')?.trim();
  }

  Future<void> _saveFirebaseProfileName(String firebaseUid, String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_firebaseProfileNamePrefix$firebaseUid',
      trimmedName,
    );
  }

  Future<AccountSnapshot> _buildStateSnapshot() async {
    final encodedImages = <String, Future<String?>>{};

    Future<String?> encodeImageOnce(String? path) {
      final normalizedPath = path?.trim() ?? '';
      if (normalizedPath.isEmpty) {
        return Future<String?>.value(null);
      }
      return encodedImages.putIfAbsent(normalizedPath, () async {
        final encoded = await ImageUtils.encodeFileToBase64(normalizedPath);
        if (encoded == null) {
          throw StateError('Unable to read a referenced local image.');
        }
        return encoded;
      });
    }

    final tasks = <Map<String, dynamic>>[];
    for (final task in TaskManager().getStoredTasks()) {
      tasks.add(await _serializeTask(task, encodeImageOnce));
    }

    final events = <Map<String, dynamic>>[];
    for (final event in EventManager().getStoredEvents()) {
      events.add(await _serializeEvent(event, encodeImageOnce));
    }

    return AccountSnapshot(tasks: tasks, events: events);
  }

  Future<Map<String, dynamic>> _serializeTask(
    Task task,
    Future<String?> Function(String? path) encodeImage,
  ) async {
    final json = Map<String, dynamic>.from(task.toJson());
    json.remove('backgroundImagePath');
    json.remove('backgroundImageOverrides');

    final backgroundImageBase64 = await encodeImage(task.backgroundImagePath);
    if (backgroundImageBase64 != null && backgroundImageBase64.isNotEmpty) {
      json['backgroundImageBase64'] = backgroundImageBase64;
    }

    final overrideBase64 = <String, String?>{};
    for (final entry in task.backgroundImageOverrides.entries) {
      overrideBase64[entry.key] = entry.value == null
          ? null
          : await encodeImage(entry.value);
    }
    json['backgroundImageOverrideBase64'] = overrideBase64;
    return json;
  }

  Future<Map<String, dynamic>> _serializeEvent(
    Event event,
    Future<String?> Function(String? path) encodeImage,
  ) async {
    final json = Map<String, dynamic>.from(event.toJson());
    json.remove('backgroundImagePath');
    json.remove('backgroundImageOverrides');

    final backgroundImageBase64 = await encodeImage(event.backgroundImagePath);
    if (backgroundImageBase64 != null && backgroundImageBase64.isNotEmpty) {
      json['backgroundImageBase64'] = backgroundImageBase64;
    }

    final overrideBase64 = <String, String?>{};
    for (final entry in event.backgroundImageOverrides.entries) {
      overrideBase64[entry.key.toIso8601String()] = entry.value == null
          ? null
          : await encodeImage(entry.value);
    }
    json['backgroundImageOverrideBase64'] = overrideBase64;
    return json;
  }

  Future<List<Task>> _deserializeTasks(
    List<Map<String, dynamic>> rawTasks,
  ) async {
    final tasks = <Task>[];
    for (final item in rawTasks) {
      final rawBackgroundImage = item.remove('backgroundImageBase64');
      final rawOverrideImages = item.remove('backgroundImageOverrideBase64');
      final json = Map<String, dynamic>.from(item);
      final backgroundImageBase64 = rawBackgroundImage is String
          ? rawBackgroundImage
          : null;
      final legacyBackgroundImage = json.remove('backgroundImagePath');

      final legacyOverrides = Map<String, dynamic>.from(
        json.remove('backgroundImageOverrides') as Map? ??
            const <String, dynamic>{},
      );
      final overridePaths = <String, String?>{};

      String? backgroundImagePath;
      if (backgroundImageBase64 != null && backgroundImageBase64.isNotEmpty) {
        backgroundImagePath = await ImageUtils.saveBase64Image(
          backgroundImageBase64,
          prefix: 'task_bg',
        );
      }
      backgroundImagePath ??= await _adoptExistingImagePath(
        legacyBackgroundImage,
      );
      if (backgroundImagePath != null) {
        json['backgroundImagePath'] = backgroundImagePath;
      }

      final overrideBase64 = Map<String, dynamic>.from(
        rawOverrideImages as Map? ?? const <String, dynamic>{},
      );
      for (final entry in overrideBase64.entries) {
        if (entry.value == null) {
          final legacyValue = legacyOverrides[entry.key];
          if (legacyOverrides.containsKey(entry.key) && legacyValue != null) {
            final adoptedPath = await _adoptExistingImagePath(legacyValue);
            if (adoptedPath != null) {
              overridePaths[entry.key] = adoptedPath;
            }
          } else {
            overridePaths[entry.key] = null;
          }
          continue;
        }
        if (entry.value is! String || (entry.value as String).isEmpty) {
          continue;
        }
        final savedPath = await ImageUtils.saveBase64Image(
          entry.value as String,
          prefix: 'task_bg_override',
        );
        if (savedPath != null) {
          overridePaths[entry.key] = savedPath;
        }
      }
      for (final entry in legacyOverrides.entries) {
        if (overridePaths.containsKey(entry.key)) {
          continue;
        }
        if (entry.value == null) {
          overridePaths[entry.key] = null;
          continue;
        }
        final adoptedPath = await _adoptExistingImagePath(entry.value);
        if (adoptedPath != null) {
          overridePaths[entry.key] = adoptedPath;
        }
      }
      json['backgroundImageOverrides'] = overridePaths;

      tasks.add(Task.fromJson(json));
    }
    return tasks;
  }

  Future<List<Event>> _deserializeEvents(
    List<Map<String, dynamic>> rawEvents,
  ) async {
    final events = <Event>[];
    for (final item in rawEvents) {
      final rawBackgroundImage = item.remove('backgroundImageBase64');
      final rawOverrideImages = item.remove('backgroundImageOverrideBase64');
      final json = Map<String, dynamic>.from(item);
      final backgroundImageBase64 = rawBackgroundImage is String
          ? rawBackgroundImage
          : null;
      final legacyBackgroundImage = json.remove('backgroundImagePath');

      final legacyOverrides = Map<String, dynamic>.from(
        json.remove('backgroundImageOverrides') as Map? ??
            const <String, dynamic>{},
      );
      final overridePaths = <String, String?>{};

      String? backgroundImagePath;
      if (backgroundImageBase64 != null && backgroundImageBase64.isNotEmpty) {
        backgroundImagePath = await ImageUtils.saveBase64Image(
          backgroundImageBase64,
          prefix: 'event_bg',
        );
      }
      backgroundImagePath ??= await _adoptExistingImagePath(
        legacyBackgroundImage,
      );
      if (backgroundImagePath != null) {
        json['backgroundImagePath'] = backgroundImagePath;
      }

      final overrideBase64 = Map<String, dynamic>.from(
        rawOverrideImages as Map? ?? const <String, dynamic>{},
      );
      for (final entry in overrideBase64.entries) {
        if (entry.value == null) {
          final legacyValue = legacyOverrides[entry.key];
          if (legacyOverrides.containsKey(entry.key) && legacyValue != null) {
            final adoptedPath = await _adoptExistingImagePath(legacyValue);
            if (adoptedPath != null) {
              overridePaths[entry.key] = adoptedPath;
            }
          } else {
            overridePaths[entry.key] = null;
          }
          continue;
        }
        if (entry.value is! String || (entry.value as String).isEmpty) {
          continue;
        }
        final savedPath = await ImageUtils.saveBase64Image(
          entry.value as String,
          prefix: 'event_bg_override',
        );
        if (savedPath != null) {
          overridePaths[entry.key] = savedPath;
        }
      }
      for (final entry in legacyOverrides.entries) {
        if (overridePaths.containsKey(entry.key)) {
          continue;
        }
        if (entry.value == null) {
          overridePaths[entry.key] = null;
          continue;
        }
        final adoptedPath = await _adoptExistingImagePath(entry.value);
        if (adoptedPath != null) {
          overridePaths[entry.key] = adoptedPath;
        }
      }
      json['backgroundImageOverrides'] = overridePaths;

      events.add(Event.fromJson(json));
    }
    return events;
  }

  Future<String?> _adoptExistingImagePath(Object? rawPath) async {
    if (rawPath is! String || rawPath.trim().isEmpty) {
      return null;
    }

    try {
      final path = rawPath.trim();
      if (!await ImageUtils.isOwnedImagePath(path)) {
        return null;
      }
      if (await FileSystemEntity.type(path, followLinks: false) !=
          FileSystemEntityType.file) {
        return null;
      }
      final file = File(path);
      if (!await file.exists()) {
        return null;
      }
      return await ImageUtils.adoptImageFile(path) ?? path;
    } catch (_) {
      return null;
    }
  }
}
