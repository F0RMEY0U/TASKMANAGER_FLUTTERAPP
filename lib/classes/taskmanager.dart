import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';
import '../classes/task.dart';
import '../classes/todo.dart';
import '../notifications/notifications.dart';
import '../classes/repeat_settings.dart';
import 'notif_strings.dart';

DateTime addDays(DateTime date, int days) {
  return DateTime(date.year, date.month, date.day + days);
}

class TaskManager {
  static final TaskManager _instance = TaskManager._internal();

  factory TaskManager() => _instance;

  TaskManager._internal();

  final List<Task> _tasks = [];
  static const String _storageKey = 'tasks';
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await loadTasks();
    _changeController.add(true);
  }

  Future<void> loadTasks() async {
    final String? tasksJson = _prefs.getString(_storageKey);
    if (tasksJson != null) {
      final List<dynamic> decoded = jsonDecode(tasksJson);
      _tasks.clear();
      _tasks.addAll(decoded.map((item) => Task.fromJson(item)));
    }
  }

  Future<void> saveTasks() async {
    final String encoded = jsonEncode(
      _tasks.map((task) => task.toJson()).toList(),
    );
    await _prefs.setString(_storageKey, encoded);
    _changeController.add(true);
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
        if (isCompleted) {
          if (!baseTask.completedOccurrences.any(
            (d) => DateUtils.isSameDay(d, occurrenceDate),
          )) {
            baseTask.completedOccurrences.add(occurrenceDate);
          }
          await _scheduleNextNotification(context, baseTask);
        } else {
          baseTask.completedOccurrences.removeWhere(
            (d) => DateUtils.isSameDay(d, occurrenceDate),
          );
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
      notificationSetting: notificationSettingForDate,
      repeatSettings: baseTask.repeatSettings,
      completedOccurrences: baseTask.completedOccurrences,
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
          task.completedOccurrences.removeWhere(
            (d) => DateUtils.isSameDay(d, occurrenceDate),
          );

          if (!task.skippedOccurrences.any(
            (d) => DateUtils.isSameDay(d, occurrenceDate),
          )) {
            task.skippedOccurrences.add(occurrenceDate);
          }
        }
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
    Task baseTask,
  ) async {
    await LocalNotifications.cancelNotification(baseTask.id);
    final strings = NotificationStrings.from(context);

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
