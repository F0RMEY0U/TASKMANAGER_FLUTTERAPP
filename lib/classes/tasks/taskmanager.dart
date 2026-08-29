import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../notifications/notifications.dart';
import '../notif_strings.dart';
import '../repeat_settings.dart';
import '../task.dart';
import '../todo.dart';

DateTime addDays(DateTime date, int days) {
  return DateTime(date.year, date.month, date.day + days);
}

class TaskAnalyticsSnapshot {
  const TaskAnalyticsSnapshot({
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

class TaskManager {
  static final TaskManager _instance = TaskManager._internal();

  factory TaskManager() => _instance;

  TaskManager._internal();

  final List<Task> _tasks = [];
  static const String _storageKey = 'tasks_v2';
  static const String _legacyStorageKey = 'tasks';
  late final SharedPreferencesAsync _prefs;
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) {
      return;
    }
    _prefs = SharedPreferencesAsync();
    await _migrateLegacyStorage();
    _isInitialized = true;
    await loadTasks();
    _changeController.add(true);
  }

  Future<void> _migrateLegacyStorage() async {
    final migratedTasks = await _prefs.getString(_storageKey);
    final legacyPrefs = await SharedPreferences.getInstance();
    final legacyTasks = legacyPrefs.getString(_legacyStorageKey);

    if (migratedTasks == null && legacyTasks != null) {
      await _prefs.setString(_storageKey, legacyTasks);
    }
    if (legacyTasks != null) {
      await legacyPrefs.remove(_legacyStorageKey);
    }
  }

  Future<void> _ensureInitialized() async {
    if (_isInitialized) {
      return;
    }
    await init();
  }

  Future<void> loadTasks() async {
    await _ensureInitialized();
    final String? tasksJson = await _prefs.getString(_storageKey);
    if (tasksJson != null) {
      final List<dynamic> decoded = jsonDecode(tasksJson);
      _tasks.clear();
      _tasks.addAll(decoded.map((item) => Task.fromJson(item)));
    }
  }

  Future<void> saveTasks() async {
    await _ensureInitialized();
    final String encoded = jsonEncode(
      _tasks.map((task) => task.toJson()).toList(),
    );
    await _prefs.setString(_storageKey, encoded);
    notifyListeners();
  }

  Future<void> clearAllTasks() async {
    await _ensureInitialized();
    for (final task in _tasks) {
      await LocalNotifications.cancelNotifications(task.id);
    }
    _tasks.clear();
    await _prefs.remove(_storageKey);
    notifyListeners();
  }

  void notifyChanges() {
    _changeController.add(true);
  }

  Future<void> markTaskCompleted(
    BuildContext context,
    String taskId,
    bool isCompleted,
  ) async {
    final idParts = taskId.split('_');
    final baseTaskId = idParts.first;

    Task? baseTask;
    try {
      baseTask = _tasks.firstWhere((t) => t.id == baseTaskId);
    } catch (e) {
      baseTask = null;
    }

    if (baseTask != null && idParts.length > 1 && idParts.last.length > 10) {
      final occurrenceDateString = idParts.sublist(1).join('_');
      final occurrenceDate = DateTime.tryParse(occurrenceDateString);

      if (occurrenceDate != null) {
        final dateKey = DateUtils.dateOnly(occurrenceDate).toIso8601String();
        if (isCompleted) {
          if (!baseTask.completedOccurrences.any(
            (d) => DateUtils.isSameDay(d, occurrenceDate),
          )) {
            baseTask.completedOccurrences.add(occurrenceDate);
          }
          baseTask.completedOccurrenceMoments[dateKey] = DateTime.now();
          await _scheduleNextNotification(context, baseTask);
        } else {
          baseTask.completedOccurrences.removeWhere(
            (d) => DateUtils.isSameDay(d, occurrenceDate),
          );
          baseTask.completedOccurrenceMoments.remove(dateKey);
          await _scheduleNextNotification(context, baseTask);
        }
      }
    } else {
      Task? task;
      try {
        task = _tasks.firstWhere((t) => t.id == taskId);
      } catch (e) {
        task = null;
      }
      if (task != null) {
        task.manuallyCompleted = isCompleted;
        task.completedAt = isCompleted ? DateTime.now() : null;
        if (isCompleted) {
          await LocalNotifications.cancelNotification(taskId);
        }
      }
    }
    await saveTasks();
  }

  Future<void> addTask(BuildContext context, Task task) async {
    _tasks.add(task);
    await _scheduleNextNotification(context, task);
    await saveTasks();
  }

  void notifyListeners() {
    _changeController.add(true);
  }

  final StreamController<bool> _changeController =
      StreamController<bool>.broadcast();

  Stream<bool> get onChange => _changeController.stream;

  List<Task> getStoredTasks() {
    return List.unmodifiable(_tasks);
  }

  Future<void> replaceAllTasks(BuildContext context, List<Task> tasks) async {
    await _ensureInitialized();
    for (final task in _tasks) {
      await LocalNotifications.cancelNotifications(task.id);
    }
    _tasks
      ..clear()
      ..addAll(tasks);
    for (final task in _tasks) {
      // ignore: use_build_context_synchronously
      await _scheduleNextNotification(
        context,
        task,
        allowImmediateNotifications: false,
      );
    }
    await saveTasks();
  }

  TaskAnalyticsSnapshot getAllTimeAnalytics() {
    if (_tasks.isEmpty) {
      return const TaskAnalyticsSnapshot(
        completed: 0,
        active: 0,
        overdue: 0,
        total: 0,
        efficiency: 0,
        weekdayValues: <int>[0, 0, 0, 0, 0, 0, 0],
      );
    }

    final now = DateTime.now();
    final currentTasks = getAllTasks();

    var completed = 0;
    var active = 0;
    var overdue = 0;
    final weekdayValues = List<int>.filled(7, 0);

    for (final task in _tasks) {
      if (task.repeatSettings == null ||
          task.repeatSettings!.repeatType == RepeatType.none) {
        if (task.manuallyCompleted) {
          final completedMoment = task.completedAt ?? task.date;
          completed++;
          weekdayValues[completedMoment.weekday - 1]++;
        }
        continue;
      }

      for (final occurrenceDate in task.completedOccurrences) {
        final dateKey = DateUtils.dateOnly(occurrenceDate).toIso8601String();
        final completedMoment =
            task.completedOccurrenceMoments[dateKey] ?? occurrenceDate;
        completed++;
        weekdayValues[completedMoment.weekday - 1]++;
      }
    }

    for (final task in currentTasks) {
      if (task.isCompleted) continue;
      if (task.date.isBefore(now)) {
        overdue++;
      } else {
        active++;
      }
    }

    final total = completed + active + overdue;
    final efficiency = total > 0 ? ((completed / total) * 100).round() : 0;

    return TaskAnalyticsSnapshot(
      completed: completed,
      active: active,
      overdue: overdue,
      total: total,
      efficiency: efficiency,
      weekdayValues: weekdayValues,
    );
  }

  List<Task> getAllTasks() {
    final List<Task> occurrencesToShow = [];
    final now = DateTime.now();

    for (final task in _tasks) {
      if (task.repeatSettings == null ||
          task.repeatSettings!.repeatType == RepeatType.none) {
        occurrencesToShow.add(task);
      } else {
        bool upcomingFound = false;
        DateTime searchDate = DateUtils.dateOnly(
          task.date.isBefore(now) ? now : task.date,
        );

        int validOccurrencesCount = 0;
        if (task.repeatSettings!.endCondition == EndCondition.count) {
          DateTime preSearchDate = DateUtils.dateOnly(task.date);
          while (preSearchDate.isBefore(searchDate)) {
            if (_isDateValidForRepeat(
              preSearchDate,
              task.date,
              task.repeatSettings!,
            )) {
              validOccurrencesCount++;
            }
            preSearchDate = addDays(preSearchDate, 1);
          }
        }

        while (!upcomingFound &&
            searchDate.isBefore(now.add(const Duration(days: 365 * 5)))) {
          if (task.repeatSettings!.endCondition == EndCondition.date &&
              searchDate.isAfter(task.repeatSettings!.endDate!)) {
            break;
          }

          if (_isDateValidForRepeat(
            searchDate,
            task.date,
            task.repeatSettings!,
          )) {
            validOccurrencesCount++;
            if (task.repeatSettings!.endCondition == EndCondition.count &&
                validOccurrencesCount > task.repeatSettings!.endCount!) {
              break;
            }

            bool isCompleted = task.completedOccurrences.any(
              (d) => DateUtils.isSameDay(d, searchDate),
            );
            bool isSkipped = task.skippedOccurrences.any(
              (d) => DateUtils.isSameDay(d, searchDate),
            );
            if (!isCompleted && !isSkipped) {
              final nextOccurrenceDate = DateTime(
                searchDate.year,
                searchDate.month,
                searchDate.day,
                task.date.hour,
                task.date.minute,
              );
              occurrencesToShow.add(
                _createTaskInstance(task, nextOccurrenceDate, false),
              );
              upcomingFound = true;
            }
          }
          searchDate = addDays(searchDate, 1);
        }

        for (final completedDate in task.completedOccurrences) {
          bool isSkipped = task.skippedOccurrences.any(
            (d) => DateUtils.isSameDay(d, completedDate),
          );
          if (!isSkipped &&
              completedDate.isAfter(now.subtract(const Duration(days: 7)))) {
            if (_isDateValidForRepeat(
              completedDate,
              task.date,
              task.repeatSettings!,
            )) {
              occurrencesToShow.add(
                _createTaskInstance(task, completedDate, true),
              );
            }
          }
        }
      }
    }

    occurrencesToShow.sort((a, b) => a.date.compareTo(b.date));
    return occurrencesToShow;
  }

  List<Task> getAllTasksForCalendar() {
    final List<Task> allOccurrences = [];
    final now = DateTime.now();
    final lookAheadLimit = now.add(const Duration(days: 365 * 5));
    final lookBehindLimit = now.subtract(const Duration(days: 30));

    for (final task in _tasks) {
      if (task.repeatSettings == null ||
          task.repeatSettings!.repeatType == RepeatType.none) {
        if (!task.isCompleted || task.date.isAfter(lookBehindLimit)) {
          allOccurrences.add(task);
        }
      } else {
        DateTime searchDate = DateUtils.dateOnly(
          task.date.isBefore(lookBehindLimit) ? lookBehindLimit : task.date,
        );

        int validOccurrencesCount = 0;
        DateTime preSearchDate = DateUtils.dateOnly(task.date);
        while (preSearchDate.isBefore(searchDate)) {
          if (_isDateValidForRepeat(
            preSearchDate,
            task.date,
            task.repeatSettings!,
          )) {
            validOccurrencesCount++;
          }
          preSearchDate = addDays(preSearchDate, 1);
        }

        while (searchDate.isBefore(lookAheadLimit)) {
          if (task.repeatSettings!.endCondition == EndCondition.date &&
              searchDate.isAfter(task.repeatSettings!.endDate!)) {
            break;
          }

          if (_isDateValidForRepeat(
            searchDate,
            task.date,
            task.repeatSettings!,
          )) {
            validOccurrencesCount++;
            if (task.repeatSettings!.endCondition == EndCondition.count &&
                validOccurrencesCount > task.repeatSettings!.endCount!) {
              break;
            }

            bool isSkipped = task.skippedOccurrences.any(
              (d) => DateUtils.isSameDay(d, searchDate),
            );
            if (!isSkipped) {
              bool isCompleted = task.completedOccurrences.any(
                (d) => DateUtils.isSameDay(d, searchDate),
              );
              final occurrenceDate = DateTime(
                searchDate.year,
                searchDate.month,
                searchDate.day,
                task.date.hour,
                task.date.minute,
              );
              allOccurrences.add(
                _createTaskInstance(task, occurrenceDate, isCompleted),
              );
            }
          }
          searchDate = addDays(searchDate, 1);
        }
      }
    }
    allOccurrences.sort((a, b) => a.date.compareTo(b.date));
    return allOccurrences;
  }

  List<Task> getTasksInRange(DateTime start, DateTime end) {
    if (end.isBefore(start)) {
      return [];
    }

    final normalizedStart = DateTime(
      start.year,
      start.month,
      start.day,
      start.hour,
      start.minute,
      start.second,
      start.millisecond,
      start.microsecond,
    );
    final normalizedEnd = DateTime(
      end.year,
      end.month,
      end.day,
      end.hour,
      end.minute,
      end.second,
      end.millisecond,
      end.microsecond,
    );
    final rangeStartDate = DateUtils.dateOnly(normalizedStart);
    final rangeEndDate = DateUtils.dateOnly(normalizedEnd);

    final List<Task> occurrences = [];

    for (final task in _tasks) {
      if (task.repeatSettings == null ||
          task.repeatSettings!.repeatType == RepeatType.none) {
        if (!task.date.isBefore(normalizedStart) &&
            !task.date.isAfter(normalizedEnd)) {
          occurrences.add(task);
        }
        continue;
      }

      DateTime searchDate = DateUtils.dateOnly(
        task.date.isAfter(rangeStartDate) ? task.date : rangeStartDate,
      );

      int validOccurrencesCount = 0;
      if (task.repeatSettings!.endCondition == EndCondition.count) {
        DateTime preSearchDate = DateUtils.dateOnly(task.date);
        while (preSearchDate.isBefore(searchDate)) {
          if (_isDateValidForRepeat(
            preSearchDate,
            task.date,
            task.repeatSettings!,
          )) {
            validOccurrencesCount++;
          }
          preSearchDate = addDays(preSearchDate, 1);
        }
      }

      while (!searchDate.isAfter(rangeEndDate)) {
        if (task.repeatSettings!.endCondition == EndCondition.date &&
            searchDate.isAfter(task.repeatSettings!.endDate!)) {
          break;
        }

        if (_isDateValidForRepeat(
          searchDate,
          task.date,
          task.repeatSettings!,
        )) {
          validOccurrencesCount++;
          if (task.repeatSettings!.endCondition == EndCondition.count &&
              validOccurrencesCount > task.repeatSettings!.endCount!) {
            break;
          }

          final isSkipped = task.skippedOccurrences.any(
            (d) => DateUtils.isSameDay(d, searchDate),
          );
          if (!isSkipped) {
            final isCompleted = task.completedOccurrences.any(
              (d) => DateUtils.isSameDay(d, searchDate),
            );
            final occurrenceDate = DateTime(
              searchDate.year,
              searchDate.month,
              searchDate.day,
              task.date.hour,
              task.date.minute,
              task.date.second,
              task.date.millisecond,
              task.date.microsecond,
            );

            if (!occurrenceDate.isBefore(normalizedStart) &&
                !occurrenceDate.isAfter(normalizedEnd)) {
              occurrences.add(
                _createTaskInstance(task, occurrenceDate, isCompleted),
              );
            }
          }
        }
        searchDate = addDays(searchDate, 1);
      }
    }

    occurrences.sort((a, b) => a.date.compareTo(b.date));
    return occurrences;
  }

  Task _createTaskInstance(
    Task baseTask,
    DateTime occurrenceDate,
    bool isCompleted,
  ) {
    final notificationSettingForDate = baseTask.getNotificationSettingForDate(
      occurrenceDate,
    );
    final dateKey = DateUtils.dateOnly(occurrenceDate).toIso8601String();

    final int? colorOverride = baseTask.colorOverrides[dateKey];
    final String? backgroundOverride =
        baseTask.backgroundImageOverrides[dateKey];
    final bool hasBackgroundOverride = baseTask.backgroundImageOverrides
        .containsKey(dateKey);
    final DateTime? completedAt = baseTask.completedOccurrenceMoments[dateKey];

    return Task(
      id: '${baseTask.id}_${occurrenceDate.toIso8601String()}',
      title: baseTask.title,
      notes: baseTask.notes,
      date: occurrenceDate,
      todos: baseTask.todos
          .map(
            (t) => TodoItem(id: t.id, title: t.title, isCompleted: isCompleted),
          )
          .toList(),
      manuallyCompleted: isCompleted,
      completedAt: isCompleted ? (completedAt ?? occurrenceDate) : null,
      notificationSetting: notificationSettingForDate,
      repeatSettings: baseTask.repeatSettings,
      completedOccurrences: baseTask.completedOccurrences,
      completedOccurrenceMoments: baseTask.completedOccurrenceMoments,
      skippedOccurrences: baseTask.skippedOccurrences,
      notificationOverrides: baseTask.notificationOverrides,
      color: colorOverride ?? baseTask.color,
      backgroundImagePath: hasBackgroundOverride
          ? backgroundOverride
          : baseTask.backgroundImagePath,
      colorOverrides: baseTask.colorOverrides,
      backgroundImageOverrides: baseTask.backgroundImageOverrides,
    );
  }

  bool _isDateValidForRepeat(
    DateTime dateToCheck,
    DateTime startDate,
    RepeatSettings settings,
  ) {
    dateToCheck = DateUtils.dateOnly(dateToCheck);
    startDate = DateUtils.dateOnly(startDate);

    if (dateToCheck.isBefore(startDate)) return false;

    switch (settings.repeatType) {
      case RepeatType.daily:
        return dateToCheck.difference(startDate).inDays % settings.interval ==
            0;
      case RepeatType.weekly:
        if (!settings.weekDays.contains(dateToCheck.weekday)) return false;

        DateTime startOfWeekForStartDate = startDate.subtract(
          Duration(days: startDate.weekday - 1),
        );
        DateTime startOfWeekForDateToCheck = dateToCheck.subtract(
          Duration(days: dateToCheck.weekday - 1),
        );
        int weekDifference =
            (startOfWeekForDateToCheck
                .difference(startOfWeekForStartDate)
                .inDays ~/
            7);
        return weekDifference % settings.interval == 0;
      case RepeatType.monthly:
        if (dateToCheck.day != startDate.day) return false;
        int monthDiff =
            (dateToCheck.year - startDate.year) * 12 +
            dateToCheck.month -
            startDate.month;
        return monthDiff % settings.interval == 0;
      case RepeatType.yearly:
        if (dateToCheck.day != startDate.day ||
            dateToCheck.month != startDate.month) {
          return false;
        }
        return (dateToCheck.year - startDate.year) % settings.interval == 0;
      case RepeatType.none:
        return false;
    }
  }

  Future<void> deleteTask(
    BuildContext context,
    String taskId, {
    bool deleteAllSeries = false,
  }) async {
    final baseTaskId = taskId.split('_').first;
    Task? task;
    try {
      task = _tasks.firstWhere((t) => t.id == baseTaskId);
    } catch (e) {
      return;
    }

    final isRepeatingInstance =
        taskId.contains('_') &&
        task.repeatSettings != null &&
        task.repeatSettings!.repeatType != RepeatType.none;

    await LocalNotifications.cancelNotifications(taskId);
    await LocalNotifications.cancelNotifications(baseTaskId);

    if (deleteAllSeries || !isRepeatingInstance) {
      _tasks.removeWhere((t) => t.id == baseTaskId);
    } else {
      final idParts = taskId.split('_');
      if (idParts.length > 1) {
        final occurrenceDateString = idParts.sublist(1).join('_');
        final occurrenceDate = DateTime.tryParse(occurrenceDateString);

        if (occurrenceDate != null) {
          final dateKey = DateUtils.dateOnly(occurrenceDate).toIso8601String();
          task.completedOccurrences.removeWhere(
            (d) => DateUtils.isSameDay(d, occurrenceDate),
          );
          task.completedOccurrenceMoments.remove(dateKey);
          task.notificationOverrides.remove(dateKey);
          task.colorOverrides.remove(dateKey);
          task.backgroundImageOverrides.remove(dateKey);

          if (!task.skippedOccurrences.any(
            (d) => DateUtils.isSameDay(d, occurrenceDate),
          )) {
            task.skippedOccurrences.add(occurrenceDate);
          }
        }
      }
      if (!context.mounted) {
        return;
      }
      await _scheduleNextNotification(context, task);
    }
    await saveTasks();
  }

  Future<void> updateTaskDetails(
    String taskId,
    Map<String, dynamic> updates,
  ) async {
    final idParts = taskId.split('_');
    final baseTaskId = idParts.first;

    try {
      final baseTask = _tasks.firstWhere((t) => t.id == baseTaskId);
      bool isInstance = idParts.length > 1 && idParts.last.length > 10;

      if (isInstance) {
        final occurrenceDateString = idParts.sublist(1).join('_');
        final occurrenceDate = DateTime.tryParse(occurrenceDateString);
        if (occurrenceDate == null) return;

        final dateKey = DateUtils.dateOnly(occurrenceDate).toIso8601String();

        if (updates.containsKey('color')) {
          final newColor = updates['color'];
          if (newColor == baseTask.color) {
            baseTask.colorOverrides.remove(dateKey);
          } else {
            baseTask.colorOverrides[dateKey] = newColor;
          }
        }
        if (updates.containsKey('backgroundImagePath')) {
          final newPath = updates['backgroundImagePath'];
          if (newPath == baseTask.backgroundImagePath) {
            baseTask.backgroundImageOverrides.remove(dateKey);
          } else {
            baseTask.backgroundImageOverrides[dateKey] = newPath;
          }
        }
      } else {
        // It's a base task
        if (updates.containsKey('color')) {
          baseTask.color = updates['color'];
          baseTask.colorOverrides.clear();
        }
        if (updates.containsKey('backgroundImagePath')) {
          baseTask.backgroundImagePath = updates['backgroundImagePath'];
          baseTask.backgroundImageOverrides.clear();
        }
        if (updates.containsKey('notes')) {
          baseTask.notes = updates['notes'];
        }
        if (updates.containsKey('repeatSettings')) {
          baseTask.repeatSettings = updates['repeatSettings'];
        }
      }
      await saveTasks();
    } catch (e) {
      // exception
    }
  }

  Future<void> updateTaskNotification(
    BuildContext context,
    String taskId,
    String? notificationSetting,
  ) async {
    final idParts = taskId.split('_');
    final baseTaskId = idParts.first;
    final task = _tasks.firstWhere((t) => t.id == baseTaskId);

    if (idParts.length > 1) {
      final occurrenceDateString = idParts.sublist(1).join('_');
      final occurrenceDate = DateTime.tryParse(occurrenceDateString);
      if (occurrenceDate != null) {
        final dateKey = DateUtils.dateOnly(occurrenceDate).toIso8601String();

        if (notificationSetting == task.notificationSetting) {
          task.notificationOverrides.remove(dateKey);
        } else {
          task.notificationOverrides[dateKey] = notificationSetting;
        }

        final specificInstance = _createTaskInstance(
          task,
          occurrenceDate,
          false,
        );
        final strings = NotificationStrings.from(context);

        if (specificInstance.notificationSetting != null &&
            specificInstance.date.isAfter(DateTime.now())) {
          await LocalNotifications.showTaskNotification(
            taskId: specificInstance.id,
            taskTitle: specificInstance.title,
            taskDescription: specificInstance.notes,
            taskTime: specificInstance.date,
            notificationSetting: specificInstance.notificationSetting!,
            strings: strings,
          );
        } else {
          await LocalNotifications.cancelNotification(specificInstance.id);
        }
      }
    } else {
      task.notificationSetting = notificationSetting;
      task.notificationOverrides.clear();
      await _scheduleNextNotification(context, task);
    }

    await saveTasks();
  }

  Future<void> _scheduleNextNotification(
    BuildContext context,
    Task baseTask, {
    bool allowImmediateNotifications = true,
  }) async {
    final strings = NotificationStrings.from(context);
    await LocalNotifications.cancelNotification(baseTask.id);

    final Task? nextOccurrenceToNotify = _findNextNotificationOccurrence(
      baseTask,
    );

    if (nextOccurrenceToNotify != null) {
      await LocalNotifications.showTaskNotification(
        taskId: nextOccurrenceToNotify.id,
        taskTitle: nextOccurrenceToNotify.title,
        taskDescription: nextOccurrenceToNotify.notes,
        taskTime: nextOccurrenceToNotify.date,
        notificationSetting: nextOccurrenceToNotify.notificationSetting!,
        strings: strings,
        allowImmediateNotifications: allowImmediateNotifications,
      );
    }
  }

  Task? _findNextNotificationOccurrence(Task baseTask) {
    if (baseTask.repeatSettings == null ||
        baseTask.repeatSettings!.repeatType == RepeatType.none) {
      if (!baseTask.manuallyCompleted &&
          baseTask.date.isAfter(DateTime.now()) &&
          baseTask.notificationSetting != null) {
        return baseTask;
      }
      return null;
    }

    DateTime searchDate = DateUtils.dateOnly(DateTime.now());
    final lookAheadLimit = DateTime.now().add(const Duration(days: 365 * 5));

    int validOccurrencesCount = 0;
    if (baseTask.repeatSettings!.endCondition == EndCondition.count) {
      DateTime preSearchDate = DateUtils.dateOnly(baseTask.date);
      while (preSearchDate.isBefore(searchDate)) {
        if (_isDateValidForRepeat(
          preSearchDate,
          baseTask.date,
          baseTask.repeatSettings!,
        )) {
          validOccurrencesCount++;
        }
        preSearchDate = addDays(preSearchDate, 1);
      }
    }

    while (searchDate.isBefore(lookAheadLimit)) {
      if (baseTask.repeatSettings!.endCondition == EndCondition.date &&
          searchDate.isAfter(baseTask.repeatSettings!.endDate!)) {
        break;
      }

      if (_isDateValidForRepeat(
        searchDate,
        baseTask.date,
        baseTask.repeatSettings!,
      )) {
        validOccurrencesCount++;
        if (baseTask.repeatSettings!.endCondition == EndCondition.count &&
            validOccurrencesCount > baseTask.repeatSettings!.endCount!) {
          break;
        }

        final occurrenceDateTime = DateTime(
          searchDate.year,
          searchDate.month,
          searchDate.day,
          baseTask.date.hour,
          baseTask.date.minute,
        );

        if (occurrenceDateTime.isAfter(DateTime.now())) {
          bool isCompleted = baseTask.completedOccurrences.any(
            (d) => DateUtils.isSameDay(d, searchDate),
          );
          bool isSkipped = baseTask.skippedOccurrences.any(
            (d) => DateUtils.isSameDay(d, searchDate),
          );

          if (!isCompleted && !isSkipped) {
            final instance = _createTaskInstance(
              baseTask,
              occurrenceDateTime,
              false,
            );
            if (instance.notificationSetting != null) {
              return instance;
            }
          }
        }
      }
      searchDate = addDays(searchDate, 1);
    }
    return null;
  }

  void dispose() {
    _changeController.close();
  }
}
