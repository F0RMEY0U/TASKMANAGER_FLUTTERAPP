import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';
import '../classes/task.dart';
import '../classes/todo.dart';
import '../notifications/notifications.dart';
import '../classes/repeat_settings.dart';
import 'notif_strings.dart';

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
    final String encoded =
    jsonEncode(_tasks.map((task) => task.toJson()).toList());
    await _prefs.setString(_storageKey, encoded);
    _changeController.add(true);
    notifyListeners(); // Добавим уведомление здесь для надежности
  }

  void notifyChanges() {
    _changeController.add(true);
  }

  Future<void> markTaskCompleted(BuildContext context, String taskId, bool isCompleted) async {
    final idParts = taskId.split('_');
    final baseTaskId = idParts.first;

    Task? baseTask;
    try {
      baseTask = _tasks.firstWhere((t) => t.id == baseTaskId);
    } catch (e) {
      baseTask = null;
    }

    if (baseTask != null &&
        idParts.length > 1 &&
        idParts.last.length > 10) {
      final occurrenceDateString = idParts.sublist(1).join('_');
      final occurrenceDate = DateTime.tryParse(occurrenceDateString);

      if (occurrenceDate != null) {
        if (isCompleted) {
          if (!baseTask.completedOccurrences
              .any((d) => DateUtils.isSameDay(d, occurrenceDate))) {
            baseTask.completedOccurrences.add(occurrenceDate);
          }
          await _scheduleNextNotification(context, baseTask);
        } else {
          baseTask.completedOccurrences
              .removeWhere((d) => DateUtils.isSameDay(d, occurrenceDate));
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
    if (task.repeatSettings != null &&
        task.repeatSettings!.repeatType != RepeatType.none) {
      await _scheduleNextNotification(context, task);
    } else if (task.notificationSetting != null) {
      // Создаем NotificationStrings из контекста
      final strings = NotificationStrings.from(context);
      await LocalNotifications.showTaskNotification(
        taskId: task.id,
        taskTitle: task.title,
        taskDescription: task.notes,
        taskTime: task.date,
        notificationSetting: task.notificationSetting!,
        strings: strings, // Передаем локализованные строки
      );
    }
    await saveTasks();
  }

  void notifyListeners() {
    _changeController.add(true);
  }

  final StreamController<bool> _changeController =
  StreamController<bool>.broadcast();
  Stream<bool> get onChange => _changeController.stream;

  // =======================================================================
  // ИЗМЕНЕНИЕ №1: Логика отображения задач исправлена
  // =======================================================================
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
            task.date.isBefore(now) ? now : task.date);

        int validOccurrencesCount = 0;
        DateTime preSearchDate = DateUtils.dateOnly(task.date);
        while (preSearchDate.isBefore(searchDate)) {
          if (_isDateValidForRepeat(
              preSearchDate, task.date, task.repeatSettings!)) {
            validOccurrencesCount++;
          }
          preSearchDate = preSearchDate.add(const Duration(days: 1));
        }

        while (!upcomingFound &&
            searchDate.isBefore(now.add(const Duration(days: 365 * 2)))) {
          if (task.repeatSettings!.endCondition == EndCondition.date &&
              searchDate.isAfter(task.repeatSettings!.endDate!)) {
            break;
          }

          if (_isDateValidForRepeat(
              searchDate, task.date, task.repeatSettings!)) {
            validOccurrencesCount++;
            if (task.repeatSettings!.endCondition == EndCondition.count &&
                validOccurrencesCount > task.repeatSettings!.endCount!) {
              break;
            }

            bool isCompleted = task.completedOccurrences
                .any((d) => DateUtils.isSameDay(d, searchDate));
            bool isSkipped = task.skippedOccurrences
                .any((d) => DateUtils.isSameDay(d, searchDate));
            if (!isCompleted && !isSkipped) {
              final nextOccurrenceDate = DateTime(searchDate.year,
                  searchDate.month, searchDate.day, task.date.hour, task.date.minute);
              occurrencesToShow
                  .add(_createTaskInstance(task, nextOccurrenceDate, false));
              upcomingFound = true;
            }
          }
          searchDate = searchDate.add(const Duration(days: 1));
        }

        for (final completedDate in task.completedOccurrences) {
          // ИСПРАВЛЕНИЕ ЗДЕСЬ: Добавляем проверку, не была ли эта выполненная задача удалена (пропущена)
          bool isSkipped = task.skippedOccurrences.any((d) => DateUtils.isSameDay(d, completedDate));
          if (!isSkipped && completedDate.isAfter(now.subtract(const Duration(days: 7)))) {
            if (_isDateValidForRepeat(
                completedDate, task.date, task.repeatSettings!)) {
              occurrencesToShow
                  .add(_createTaskInstance(task, completedDate, true));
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
    final lookAheadLimit = now.add(const Duration(days: 365));
    final lookBehindLimit = now.subtract(const Duration(days: 30));

    for (final task in _tasks) {
      if (task.repeatSettings == null ||
          task.repeatSettings!.repeatType == RepeatType.none) {
        if (!task.isCompleted || task.date.isAfter(lookBehindLimit)) {
          allOccurrences.add(task);
        }
      } else {
        DateTime searchDate = DateUtils.dateOnly(
            task.date.isBefore(lookBehindLimit) ? lookBehindLimit : task.date);

        int validOccurrencesCount = 0;
        DateTime preSearchDate = DateUtils.dateOnly(task.date);
        while (preSearchDate.isBefore(searchDate)) {
          if (_isDateValidForRepeat(
              preSearchDate, task.date, task.repeatSettings!)) {
            validOccurrencesCount++;
          }
          preSearchDate = preSearchDate.add(const Duration(days: 1));
        }

        while (searchDate.isBefore(lookAheadLimit)) {
          if (task.repeatSettings!.endCondition == EndCondition.date &&
              searchDate.isAfter(task.repeatSettings!.endDate!)) {
            break;
          }

          if (_isDateValidForRepeat(
              searchDate, task.date, task.repeatSettings!)) {
            validOccurrencesCount++;
            if (task.repeatSettings!.endCondition == EndCondition.count &&
                validOccurrencesCount > task.repeatSettings!.endCount!) {
              break;
            }

            bool isSkipped = task.skippedOccurrences
                .any((d) => DateUtils.isSameDay(d, searchDate));
            if (!isSkipped) {
              bool isCompleted = task.completedOccurrences
                  .any((d) => DateUtils.isSameDay(d, searchDate));
              final occurrenceDate = DateTime(searchDate.year,
                  searchDate.month, searchDate.day, task.date.hour, task.date.minute);
              allOccurrences
                  .add(_createTaskInstance(task, occurrenceDate, isCompleted));
            }
          }
          searchDate = searchDate.add(const Duration(days: 1));
        }
      }
    }
    allOccurrences.sort((a, b) => a.date.compareTo(b.date));
    return allOccurrences;
  }

  Task _createTaskInstance(
      Task baseTask, DateTime occurrenceDate, bool isCompleted) {
    return Task(
      id: '${baseTask.id}_${occurrenceDate.toIso8601String()}',
      title: baseTask.title,
      notes: baseTask.notes,
      date: occurrenceDate,
      todos: baseTask.todos
          .map((t) =>
          TodoItem(id: t.id, title: t.title, isCompleted: isCompleted))
          .toList(),
      manuallyCompleted: isCompleted,
      notificationSetting: baseTask.notificationSetting,
      repeatSettings: baseTask.repeatSettings,
      completedOccurrences: baseTask.completedOccurrences,
      skippedOccurrences: baseTask.skippedOccurrences,
      notificationOverrides: baseTask.notificationOverrides,
      color: baseTask.color,
      backgroundImagePath: baseTask.backgroundImagePath,
    );
  }

  bool _isDateValidForRepeat(
      DateTime dateToCheck, DateTime startDate, RepeatSettings settings) {
    dateToCheck = DateUtils.dateOnly(dateToCheck);
    startDate = DateUtils.dateOnly(startDate);

    if (dateToCheck.isBefore(startDate)) return false;

    switch (settings.repeatType) {
      case RepeatType.daily:
        return dateToCheck.difference(startDate).inDays % settings.interval ==
            0;
      case RepeatType.weekly:
        if (!settings.weekDays.contains(dateToCheck.weekday)) return false;

        DateTime startOfWeekForStartDate =
        startDate.subtract(Duration(days: startDate.weekday - 1));
        DateTime startOfWeekForDateToCheck =
        dateToCheck.subtract(Duration(days: dateToCheck.weekday - 1));
        int weekDifference =
        (startOfWeekForDateToCheck.difference(startOfWeekForStartDate).inDays / 7)
            .round();
        return weekDifference % settings.interval == 0;
      case RepeatType.monthly:
        if (dateToCheck.day != startDate.day) return false;
        int monthDiff = (dateToCheck.year - startDate.year) * 12 +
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

  Future<void> deleteTask(BuildContext context, String taskId, {bool deleteAllSeries = false}) async {
    final baseTaskId = taskId.split('_').first;
    Task? task;
    try {
      task = _tasks.firstWhere((t) => t.id == baseTaskId);
    } catch (e) {
      return;
    }

    final isRepeatingInstance = taskId.contains('_') &&
        task.repeatSettings != null &&
        task.repeatSettings!.repeatType != RepeatType.none;

    await LocalNotifications.cancelNotification(taskId);
    await LocalNotifications.cancelNotification(baseTaskId);

    if (deleteAllSeries || !isRepeatingInstance) {
      _tasks.removeWhere((t) => t.id == baseTaskId);
    } else {
      final idParts = taskId.split('_');
      if (idParts.length > 1) {
        final occurrenceDateString = idParts.sublist(1).join('_');
        final occurrenceDate = DateTime.tryParse(occurrenceDateString);

        if (occurrenceDate != null) {
          task.completedOccurrences.removeWhere((d) => DateUtils.isSameDay(d, occurrenceDate));

          if (!task.skippedOccurrences.any((d) => DateUtils.isSameDay(d, occurrenceDate))) {
            task.skippedOccurrences.add(occurrenceDate);
          }
        }
      }
      await _scheduleNextNotification(context, task);
    }
    await saveTasks();
  }

  Future<void> updateTaskNotification(
      BuildContext context, String taskId, String? notificationSetting) async {
    final idParts = taskId.split('_');
    final baseTaskId = idParts.first;
    final task = _tasks.firstWhere((t) => t.id == baseTaskId);

    if (idParts.length > 1) {
      final occurrenceDateString = idParts.sublist(1).join('_');
      final occurrenceDate = DateTime.tryParse(occurrenceDateString);
      if (occurrenceDate != null) {
        final dateKey = DateUtils.dateOnly(occurrenceDate).toIso8601String();
        task.notificationOverrides[dateKey] = notificationSetting;
      }
    } else {
      task.notificationSetting = notificationSetting;
    }

    await _scheduleNextNotification(context, task);
    await saveTasks();
  }

  Future<DateTime?> _findNextOccurrenceDate(Task baseTask) async {
    final now = DateTime.now();
    DateTime searchDate = DateUtils.dateOnly(
        baseTask.date.isBefore(now) ? now : baseTask.date);
    int validOccurrencesCount = 0;

    DateTime preSearchDate = DateUtils.dateOnly(baseTask.date);
    while (preSearchDate.isBefore(searchDate)) {
      if (_isDateValidForRepeat(
          preSearchDate, baseTask.date, baseTask.repeatSettings!)) {
        validOccurrencesCount++;
      }
      preSearchDate = preSearchDate.add(const Duration(days: 1));
    }

    while (searchDate.isBefore(now.add(const Duration(days: 365 * 2)))) {
      if (baseTask.repeatSettings!.endCondition == EndCondition.date &&
          searchDate.isAfter(baseTask.repeatSettings!.endDate!)) {
        return null;
      }

      if (_isDateValidForRepeat(
          searchDate, baseTask.date, baseTask.repeatSettings!)) {
        validOccurrencesCount++;
        if (baseTask.repeatSettings!.endCondition == EndCondition.count &&
            validOccurrencesCount > baseTask.repeatSettings!.endCount!) {
          return null;
        }

        bool isCompleted = baseTask.completedOccurrences
            .any((d) => DateUtils.isSameDay(d, searchDate));
        bool isSkipped = baseTask.skippedOccurrences
            .any((d) => DateUtils.isSameDay(d, searchDate));

        if (!isCompleted && !isSkipped) {
          return DateTime(searchDate.year, searchDate.month, searchDate.day,
              baseTask.date.hour, baseTask.date.minute);
        }
      }
      searchDate = searchDate.add(const Duration(days: 1));
    }
    return null;
  }

  Future<void> _scheduleNextNotification(BuildContext context, Task baseTask) async {
    await LocalNotifications.cancelNotification(baseTask.id);

    final nextOccurrenceDate = await _findNextOccurrenceDate(baseTask);

    if (nextOccurrenceDate != null) {
      final settingForNext =
      baseTask.getNotificationSettingForDate(nextOccurrenceDate);

      if (settingForNext != null) {
        // Создаем NotificationStrings из контекста
        final strings = NotificationStrings.from(context);
        await LocalNotifications.showTaskNotification(
          taskId: baseTask.id,
          taskTitle: baseTask.title,
          taskDescription: baseTask.notes,
          taskTime: nextOccurrenceDate,
          notificationSetting: settingForNext,
          strings: strings, // Передаем локализованные строки
        );
      }
    }
  }

  void dispose() {
    _changeController.close();
  }
}
