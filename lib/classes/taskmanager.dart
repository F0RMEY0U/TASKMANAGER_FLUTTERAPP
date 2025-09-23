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
    final String encoded =
    jsonEncode(_tasks.map((task) => task.toJson()).toList());
    await _prefs.setString(_storageKey, encoded);
    _changeController.add(true);
    notifyListeners();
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
            task.date.isBefore(now) ? now : task.date);

        int validOccurrencesCount = 0;
        DateTime preSearchDate = DateUtils.dateOnly(task.date);
        while (preSearchDate.isBefore(searchDate)) {
          if (_isDateValidForRepeat(
              preSearchDate, task.date, task.repeatSettings!)) {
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
          searchDate = addDays(searchDate, 1);
        }

        for (final completedDate in task.completedOccurrences) {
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
            task.date.isBefore(lookBehindLimit) ? lookBehindLimit : task.date);

        int validOccurrencesCount = 0;
        DateTime preSearchDate = DateUtils.dateOnly(task.date);
        while (preSearchDate.isBefore(searchDate)) {
          if (_isDateValidForRepeat(
              preSearchDate, task.date, task.repeatSettings!)) {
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
          searchDate = addDays(searchDate, 1);
        }
      }
    }
    allOccurrences.sort((a, b) => a.date.compareTo(b.date));
    return allOccurrences;
  }

  Task _createTaskInstance(
      Task baseTask, DateTime occurrenceDate, bool isCompleted) {
    // Получаем настройку уведомления для этой конкретной даты.
    // Она может быть либо переопределенной, либо базовой.
    final notificationSettingForDate = baseTask.getNotificationSettingForDate(occurrenceDate);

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
      // Устанавливаем актуальную настройку для этого экземпляра
      notificationSetting: notificationSettingForDate,
      repeatSettings: baseTask.repeatSettings,
      completedOccurrences: baseTask.completedOccurrences,
      skippedOccurrences: baseTask.skippedOccurrences,
      notificationOverrides: baseTask.notificationOverrides,
      color: baseTask.color,
      backgroundImagePath: baseTask.backgroundImagePath,
    );
  }


  bool _isDateValidForRepeat(DateTime dateToCheck, DateTime startDate, RepeatSettings settings) {
    dateToCheck = DateUtils.dateOnly(dateToCheck);
    startDate = DateUtils.dateOnly(startDate);

    if (dateToCheck.isBefore(startDate)) return false;

    switch (settings.repeatType) {
      case RepeatType.daily:
        return dateToCheck.difference(startDate).inDays % settings.interval == 0;
      case RepeatType.weekly:
        if (!settings.weekDays.contains(dateToCheck.weekday)) return false;

        DateTime startOfWeekForStartDate = startDate.subtract(Duration(days: startDate.weekday - 1));
        DateTime startOfWeekForDateToCheck = dateToCheck.subtract(Duration(days: dateToCheck.weekday - 1));
        int weekDifference = (startOfWeekForDateToCheck.difference(startOfWeekForStartDate).inDays ~/ 7);
        return weekDifference % settings.interval == 0;
      case RepeatType.monthly:
        if (dateToCheck.day != startDate.day) return false;
        int monthDiff = (dateToCheck.year - startDate.year) * 12 + dateToCheck.month - startDate.month;
        return monthDiff % settings.interval == 0;
      case RepeatType.yearly:
        if (dateToCheck.day != startDate.day || dateToCheck.month != startDate.month) return false;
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

        if (notificationSetting == task.notificationSetting) {
          // Если новая настройка совпадает с базовой, удаляем переопределение
          task.notificationOverrides.remove(dateKey);
        } else {
          task.notificationOverrides[dateKey] = notificationSetting;
        }
      }
    } else {
      task.notificationSetting = notificationSetting;
      // При изменении базовой настройки, есть смысл очистить все переопределения
      task.notificationOverrides.clear();
    }

    await _scheduleNextNotification(context, task);
    await saveTasks();
  }

  Future<void> _scheduleNextNotification(BuildContext context, Task baseTask) async {
    await LocalNotifications.cancelNotification(baseTask.id);
    final strings = NotificationStrings.from(context);

    if (baseTask.repeatSettings == null || baseTask.repeatSettings!.repeatType == RepeatType.none) {
      if (baseTask.notificationSetting != null &&
          !baseTask.manuallyCompleted &&
          baseTask.date.isAfter(DateTime.now())) {
        await LocalNotifications.showTaskNotification(
          taskId: baseTask.id,
          taskTitle: baseTask.title,
          taskDescription: baseTask.notes,
          taskTime: baseTask.date,
          notificationSetting: baseTask.notificationSetting!,
          strings: strings,
        );
      }
      return;
    }

    final dummyTask = _createTaskInstance(baseTask, DateTime(0), false);
    final nextOccurrence = getAllTasks().firstWhere(
          (t) =>
      t.id.startsWith(baseTask.id) &&
          !t.isCompleted &&
          t.date.isAfter(DateTime.now()),
      orElse: () => dummyTask,
    );

    if (nextOccurrence.id != dummyTask.id && nextOccurrence.notificationSetting != null) {
      await LocalNotifications.showTaskNotification(
        taskId: nextOccurrence.id,
        taskTitle: nextOccurrence.title,
        taskDescription: nextOccurrence.notes,
        taskTime: nextOccurrence.date,
        notificationSetting: nextOccurrence.notificationSetting!,
        strings: strings,
      );
    }
  }

  void dispose() {
    _changeController.close();
  }
}
