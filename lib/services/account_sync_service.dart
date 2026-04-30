import 'dart:async';

import 'package:flutter/material.dart';

import '../classes/event.dart';
import '../classes/eventmanager.dart';
import '../classes/notif_strings.dart';
import '../classes/task.dart';
import '../classes/taskmanager.dart';
import 'firebase_auth_service.dart';
import 'image_utils.dart';
import 'profile_service.dart';
import 'remote_backend_service.dart';

class AccountSyncService {
  AccountSyncService._();

  static final AccountSyncService instance = AccountSyncService._();

  final FirebaseAuthService _firebaseAuth = FirebaseAuthService.instance;
  final RemoteBackendService _remote = RemoteBackendService.instance;
  bool _isApplyingRemoteState = false;
  bool _isPushing = false;
  bool _pushQueued = false;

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
    final profile = await _exchangeFirebaseUser(
      userNameFallback: name,
      userEmailFallback: email,
      avatarBase64: avatarBase64,
      backgroundColorValue: localProfile.backgroundColorValue,
      tasks: snapshot.tasks,
      events: snapshot.events,
    );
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
    final snapshot = await _buildStateSnapshot();
    await _firebaseAuth.signInWithEmail(
      email: email,
      password: password,
    );
    final profile = await _exchangeFirebaseUser(
      userNameFallback: '',
      userEmailFallback: email,
      tasks: snapshot.tasks,
      events: snapshot.events,
    );
    if (!context.mounted) {
      return;
    }
    await restoreFromServer(context, remoteProfile: profile);
  }

  Future<void> signInWithGoogle(BuildContext context) async {
    final snapshot = await _buildStateSnapshot();
    await _firebaseAuth.signInWithGoogle();
    final profile = await _exchangeFirebaseUser(
      userNameFallback: 'TaskManager User',
      userEmailFallback: '',
      tasks: snapshot.tasks,
      events: snapshot.events,
    );
    if (!context.mounted) {
      return;
    }
    await restoreFromServer(context, remoteProfile: profile);
  }

  Future<bool> bootstrapFromFirebaseSession(BuildContext context) async {
    if (!_firebaseAuth.isSignedIn) {
      return false;
    }

    final profile = await _exchangeFirebaseUser(
      userNameFallback: 'TaskManager User',
      userEmailFallback: '',
    );
    if (!context.mounted) {
      return false;
    }
    await restoreFromServer(context, remoteProfile: profile);
    return true;
  }

  Future<void> signOut({
    bool clearLocalState = true,
  }) async {
    await _firebaseAuth.signOut();
    await _remote.clearLocalAuthState();

    if (clearLocalState) {
      await TaskManager().clearAllTasks();
      await EventManager().clearAllEvents();
      await ProfileService.clearProfile();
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

    final state = await _remote.fetchAccountState(forceRefresh: true);
    _isApplyingRemoteState = true;
    try {
      await _applyRemoteProfile(
        profile,
        fallbackBackgroundColor: 0xFFE9E1F6,
      );
      final tasks = await _deserializeTasks(state.tasks);
      final events = await _deserializeEvents(state.events);
      if (!context.mounted) {
        return;
      }
      final strings = NotificationStrings.from(context);

      await TaskManager().replaceAllTasks(context, tasks);
      await EventManager().replaceAllEvents(
        events,
        strings: strings,
      );
    } finally {
      _isApplyingRemoteState = false;
    }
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
    try {
      final remoteProfile = await _remote.loadCurrentProfile();
      if (remoteProfile == null) {
        return;
      }

      final localProfile = await ProfileService.loadProfile();
      final trimmedName = localProfile.name.trim();
      final effectiveName =
          trimmedName.isEmpty ? remoteProfile.name : trimmedName;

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
    } finally {
      _isPushing = false;
      if (_pushQueued) {
        _pushQueued = false;
        unawaited(pushLocalState());
      }
    }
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
      avatarBase64: avatarBase64,
    );
  }

  Future<RemoteProfile> _exchangeFirebaseUser({
    required String userNameFallback,
    required String userEmailFallback,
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
    final resolvedName = (firebaseUser.displayName ?? '').trim().isNotEmpty
        ? firebaseUser.displayName!.trim()
        : userNameFallback.trim();
    if (resolvedName.isEmpty) {
      throw Exception('Account name is missing.');
    }

    return _remote.exchangeFirebaseSession(
      idToken: idToken,
      name: resolvedName,
      email: (firebaseUser.email ?? userEmailFallback).trim(),
      avatarBase64: avatarBase64,
      backgroundColorValue: backgroundColorValue,
      tasks: tasks,
      events: events,
    );
  }

  Future<({List<Map<String, dynamic>> tasks, List<Map<String, dynamic>> events})>
      _buildStateSnapshot() async {
    final tasks = <Map<String, dynamic>>[];
    for (final task in TaskManager().getStoredTasks()) {
      tasks.add(await _serializeTask(task));
    }

    final events = <Map<String, dynamic>>[];
    for (final event in EventManager().getStoredEvents()) {
      events.add(await _serializeEvent(event));
    }

    return (tasks: tasks, events: events);
  }

  Future<Map<String, dynamic>> _serializeTask(Task task) async {
    final json = Map<String, dynamic>.from(task.toJson());
    final backgroundImageBase64 =
        await ImageUtils.encodeFileToBase64(task.backgroundImagePath);
    if (backgroundImageBase64 != null && backgroundImageBase64.isNotEmpty) {
      json['backgroundImageBase64'] = backgroundImageBase64;
    }

    final overrideBase64 = <String, String?>{};
    for (final entry in task.backgroundImageOverrides.entries) {
      overrideBase64[entry.key] = await ImageUtils.encodeFileToBase64(
        entry.value,
      );
    }
    json['backgroundImageOverrideBase64'] = overrideBase64;
    return json;
  }

  Future<Map<String, dynamic>> _serializeEvent(Event event) async {
    final json = Map<String, dynamic>.from(event.toJson());
    final backgroundImageBase64 =
        await ImageUtils.encodeFileToBase64(event.backgroundImagePath);
    if (backgroundImageBase64 != null && backgroundImageBase64.isNotEmpty) {
      json['backgroundImageBase64'] = backgroundImageBase64;
    }

    final overrideBase64 = <String, String?>{};
    for (final entry in event.backgroundImageOverrides.entries) {
      overrideBase64[entry.key.toIso8601String()] =
          await ImageUtils.encodeFileToBase64(entry.value);
    }
    json['backgroundImageOverrideBase64'] = overrideBase64;
    return json;
  }

  Future<List<Task>> _deserializeTasks(List<Map<String, dynamic>> rawTasks) async {
    final tasks = <Task>[];
    for (final item in rawTasks) {
      final json = Map<String, dynamic>.from(item);
      final backgroundImageBase64 = json['backgroundImageBase64'] as String?;
      if (backgroundImageBase64 != null && backgroundImageBase64.isNotEmpty) {
        json['backgroundImagePath'] = await ImageUtils.saveBase64Image(
          backgroundImageBase64,
          prefix: 'task_bg',
        );
      }

      final overrideBase64 = Map<String, dynamic>.from(
        json['backgroundImageOverrideBase64'] as Map? ?? const <String, dynamic>{},
      );
      if (overrideBase64.isNotEmpty) {
        final overridePaths = <String, String?>{};
        for (final entry in overrideBase64.entries) {
          overridePaths[entry.key] = await ImageUtils.saveBase64Image(
            entry.value as String?,
            prefix: 'task_bg_override',
          );
        }
        json['backgroundImageOverrides'] = overridePaths;
      }

      tasks.add(Task.fromJson(json));
    }
    return tasks;
  }

  Future<List<Event>> _deserializeEvents(
    List<Map<String, dynamic>> rawEvents,
  ) async {
    final events = <Event>[];
    for (final item in rawEvents) {
      final json = Map<String, dynamic>.from(item);
      final backgroundImageBase64 = json['backgroundImageBase64'] as String?;
      if (backgroundImageBase64 != null && backgroundImageBase64.isNotEmpty) {
        json['backgroundImagePath'] = await ImageUtils.saveBase64Image(
          backgroundImageBase64,
          prefix: 'event_bg',
        );
      }

      final overrideBase64 = Map<String, dynamic>.from(
        json['backgroundImageOverrideBase64'] as Map? ?? const <String, dynamic>{},
      );
      if (overrideBase64.isNotEmpty) {
        final overridePaths = <String, String?>{};
        for (final entry in overrideBase64.entries) {
          overridePaths[entry.key] = await ImageUtils.saveBase64Image(
            entry.value as String?,
            prefix: 'event_bg_override',
          );
        }
        json['backgroundImageOverrides'] = overridePaths;
      }

      events.add(Event.fromJson(json));
    }
    return events;
  }
}
