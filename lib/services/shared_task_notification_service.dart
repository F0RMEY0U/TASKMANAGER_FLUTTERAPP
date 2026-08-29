import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../classes/notif_strings.dart';
import '../notifications/notifications.dart';
import 'remote_backend_service.dart';

class SharedTaskNotificationService {
  SharedTaskNotificationService._();

  static final SharedTaskNotificationService instance =
      SharedTaskNotificationService._();

  static const String _settingsKey = 'shared_task_notification_settings';
  static const String _trackedTaskIdsKey =
      'shared_task_notification_tracked_ids';
  static const String _scheduledSignaturesKey =
      'shared_task_notification_signatures';

  static String get defaultNotificationSetting {
    final options = LocalNotifications.getDefaultNotificationOptions();
    if (options.length >= 3) {
      return options[2];
    }
    return 'За 1 час';
  }

  String resolveNotificationSetting(
    String taskId,
    Map<String, String> settings,
  ) {
    if (!settings.containsKey(taskId)) {
      return defaultNotificationSetting;
    }
    return settings[taskId]?.trim() ?? '';
  }

  Future<Map<String, String>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return _loadStringMap(prefs, _settingsKey);
  }

  Future<void> saveSetting({
    required String taskId,
    required String notificationSetting,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final settings = _loadStringMap(prefs, _settingsKey);
    settings[taskId] = notificationSetting.trim();
    await prefs.setString(_settingsKey, jsonEncode(settings));
  }

  Future<void> removeTaskState(String taskId) async {
    final prefs = await SharedPreferences.getInstance();
    final settings = _loadStringMap(prefs, _settingsKey)..remove(taskId);
    final trackedTaskIds =
        prefs.getStringList(_trackedTaskIdsKey)?.toSet() ?? <String>{};
    trackedTaskIds.remove(taskId);
    final signatures = _loadStringMap(prefs, _scheduledSignaturesKey)
      ..remove(taskId);

    await LocalNotifications.cancelNotifications(
      _notificationKeyForTask(taskId),
    );
    await _saveStringMap(prefs, _settingsKey, settings);

    if (trackedTaskIds.isEmpty) {
      await prefs.remove(_trackedTaskIdsKey);
    } else {
      await prefs.setStringList(
        _trackedTaskIdsKey,
        trackedTaskIds.toList()..sort(),
      );
    }

    await _saveStringMap(prefs, _scheduledSignaturesKey, signatures);
  }

  Future<void> syncForCurrentProfile({
    required NotificationStrings strings,
  }) async {
    final service = RemoteBackendService.instance;
    final currentProfile = await service.loadCurrentProfile();
    if (currentProfile == null) {
      await cancelAllTracked();
      return;
    }

    final tasks = await service.fetchTasks(currentProfile.id);
    await syncTasks(tasks: tasks, strings: strings);
  }

  Future<void> syncTasks({
    required List<RemoteTask> tasks,
    required NotificationStrings strings,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final settings = _loadStringMap(prefs, _settingsKey);
    final trackedTaskIds =
        prefs.getStringList(_trackedTaskIdsKey)?.toSet() ?? <String>{};
    final signatures = _loadStringMap(prefs, _scheduledSignaturesKey);
    final liveTaskIds = tasks.map((task) => task.id).toSet();
    final nextTrackedTaskIds = <String>{};
    final service = RemoteBackendService.instance;
    final now = DateTime.now();

    for (final staleTaskId in trackedTaskIds.difference(liveTaskIds)) {
      await LocalNotifications.cancelNotifications(
        _notificationKeyForTask(staleTaskId),
      );
      signatures.remove(staleTaskId);
    }

    for (final task in tasks) {
      final notificationKey = _notificationKeyForTask(task.id);
      final notificationSetting = resolveNotificationSetting(task.id, settings);
      final isCompleted = service.isTaskCompleted(task);

      if (notificationSetting.isEmpty ||
          isCompleted ||
          !task.date.isAfter(now)) {
        await LocalNotifications.cancelNotifications(notificationKey);
        signatures.remove(task.id);
        continue;
      }

      nextTrackedTaskIds.add(task.id);
      final nextSignature = _buildSignature(
        task: task,
        notificationSetting: notificationSetting,
      );

      if (signatures[task.id] == nextSignature) {
        continue;
      }

      await LocalNotifications.showTaskNotification(
        taskId: notificationKey,
        taskTitle: task.title,
        taskDescription: task.notes.trim().isEmpty
            ? 'Shared task'
            : task.notes.trim(),
        taskTime: task.date,
        notificationSetting: notificationSetting,
        strings: strings,
        allowImmediateNotifications: false,
      );
      signatures[task.id] = nextSignature;
    }

    await prefs.setStringList(
      _trackedTaskIdsKey,
      nextTrackedTaskIds.toList()..sort(),
    );
    await prefs.setString(_scheduledSignaturesKey, jsonEncode(signatures));
  }

  Future<void> cancelAllTracked() async {
    final prefs = await SharedPreferences.getInstance();
    final trackedTaskIds =
        prefs.getStringList(_trackedTaskIdsKey) ?? const <String>[];
    for (final taskId in trackedTaskIds) {
      await LocalNotifications.cancelNotifications(
        _notificationKeyForTask(taskId),
      );
    }
    await prefs.remove(_trackedTaskIdsKey);
    await prefs.remove(_scheduledSignaturesKey);
  }

  Map<String, String> _loadStringMap(SharedPreferences prefs, String key) {
    final raw = prefs.getString(key);
    if (raw == null || raw.trim().isEmpty) {
      return <String, String>{};
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return <String, String>{};
      }
      return decoded.map(
        (mapKey, value) => MapEntry(mapKey, value?.toString() ?? ''),
      );
    } catch (_) {
      return <String, String>{};
    }
  }

  Future<void> _saveStringMap(
    SharedPreferences prefs,
    String key,
    Map<String, String> values,
  ) async {
    if (values.isEmpty) {
      await prefs.remove(key);
      return;
    }
    await prefs.setString(key, jsonEncode(values));
  }

  String _notificationKeyForTask(String taskId) => 'shared_task_$taskId';

  String _buildSignature({
    required RemoteTask task,
    required String notificationSetting,
  }) {
    return [
      task.title.trim(),
      task.notes.trim(),
      task.date.toUtc().toIso8601String(),
      notificationSetting,
    ].join('|');
  }
}
