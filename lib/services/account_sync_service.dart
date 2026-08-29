import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../classes/events/event.dart';
import '../classes/events/eventmanager.dart';
import '../classes/notif_strings.dart';
import '../classes/task.dart';
import '../classes/tasks/taskmanager.dart';
import 'firebase_auth_service.dart';
import 'image_utils.dart';
import 'local_image_cleanup_service.dart';
import 'profile_service.dart';
import 'remote_backend_service.dart';

class AccountSyncService {
  AccountSyncService._();

  static final AccountSyncService instance = AccountSyncService._();

  final FirebaseAuthService _firebaseAuth = FirebaseAuthService.instance;
  final RemoteBackendService _remote = RemoteBackendService.instance;
  static const String _firebaseProfileNamePrefix = 'firebase_profile_name_';
  static const String _pendingSyncPrefix = 'account_pending_sync_';
  bool _isApplyingRemoteState = false;
  bool _isPushing = false;
  bool _pushQueued = false;
  int _localRevision = 0;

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
      userEmailFallback: email,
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
      userEmailFallback: email,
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
      userEmailFallback: '',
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
      userEmailFallback: '',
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

  Future<void> restoreFromServer(
    BuildContext context, {
    RemoteProfile? remoteProfile,
  }) async {
    final profile = remoteProfile ?? await _remote.loadCurrentProfile();
    if (profile == null) {
      return;
    }

    if (await _hasPendingLocalState()) {
      await pushLocalState();
    }

    final state = await _remote.fetchAccountState(forceRefresh: true);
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
      unawaited(LocalImageCleanupService.cleanupOrphanedImages());
    } finally {
      _isApplyingRemoteState = false;
    }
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

      await _remote.updateProfileAppearance(
        userId: remoteProfile.id,
        avatarBase64: avatarBase64,
        backgroundColorValue: localProfile.backgroundColorValue,
      );

      final snapshot = await _buildStateSnapshot();
      await _remote.saveAccountState(
        tasks: snapshot.tasks,
        events: snapshot.events,
      );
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
    final firebaseUid = _firebaseAuth.currentUser?.uid.trim();
    if (firebaseUid != null && firebaseUid.isNotEmpty) {
      return '${_pendingSyncPrefix}firebase_$firebaseUid';
    }

    final remoteUserId = (await _remote.loadCurrentUserId())?.trim();
    if (remoteUserId == null || remoteUserId.isEmpty) {
      return null;
    }

    return '${_pendingSyncPrefix}remote_$remoteUserId';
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
    required String userEmailFallback,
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

    return _remote.exchangeFirebaseSession(
      idToken: idToken,
      name: resolvedName,
      email: (firebaseUser.email ?? userEmailFallback).trim(),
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

  Future<
    ({List<Map<String, dynamic>> tasks, List<Map<String, dynamic>> events})
  >
  _buildStateSnapshot() async {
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

    return (tasks: tasks, events: events);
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
