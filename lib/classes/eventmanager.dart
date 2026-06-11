import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';
import 'event.dart';
import 'notif_strings.dart';
import 'repeat_settings.dart';
import '../notifications/notifications.dart';

DateTime addDays(DateTime date, int days) {
  return DateTime(date.year, date.month, date.day + days);
}

class EventManager {
  static final EventManager _instance = EventManager._internal();

  factory EventManager() => _instance;

  EventManager._internal();

  final List<Event> _events = [];
  static const String _storageKey = 'events';
  late SharedPreferences _prefs;
  bool _isInitialized = false;

  final StreamController<bool> _changeController =
      StreamController<bool>.broadcast();

  Stream<bool> get onChange => _changeController.stream;

  Future<void> init() async {
    if (_isInitialized) {
      return;
    }
    _prefs = await SharedPreferences.getInstance();
    _isInitialized = true;
    await loadEvents();
    _changeController.add(true);
  }

  Future<void> _ensureInitialized() async {
    if (_isInitialized) {
      return;
    }
    await init();
  }

  Future<void> loadEvents() async {
    await _ensureInitialized();
    final String? eventsJson = _prefs.getString(_storageKey);
    if (eventsJson != null) {
      final List<dynamic> decoded = jsonDecode(eventsJson);
      _events.clear();
      _events.addAll(decoded.map((item) => Event.fromJson(item)));
    }
  }

  Future<void> saveEvents() async {
    await _ensureInitialized();
    final String encoded = jsonEncode(
      _events.map((event) => event.toJson()).toList(),
    );
    await _prefs.setString(_storageKey, encoded);
    _changeController.add(true);
  }

  Future<void> clearAllEvents() async {
    await _ensureInitialized();
    for (final event in _events) {
      await LocalNotifications.cancelNotifications(event.id);
    }
    _events.clear();
    await _prefs.remove(_storageKey);
    _changeController.add(true);
  }

  Future<void> addEvent(
    Event event, {
    required NotificationStrings strings,
  }) async {
    _events.add(event);
    await saveEvents();
    await _scheduleNextNotification(event, strings: strings);
  }

  Future<void> updateEventDetails(
    String eventId,
    Map<String, dynamic> updates,
  ) async {
    final idParts = eventId.split('_');
    final baseEventId = idParts.first;

    try {
      final baseEvent = _events.firstWhere((e) => e.id == baseEventId);
      bool isInstance =
          idParts.length > 1 && DateTime.tryParse(idParts.last) != null;

      if (isInstance) {
        final occurrenceDate = DateUtils.dateOnly(DateTime.parse(idParts.last));

        if (updates.containsKey('color')) {
          final newColor = updates['color'];
          if (newColor == baseEvent.color) {
            baseEvent.colorOverrides.remove(occurrenceDate);
          } else {
            baseEvent.colorOverrides[occurrenceDate] = newColor;
          }
        }
        if (updates.containsKey('backgroundImagePath')) {
          final newPath = updates['backgroundImagePath'];
          if (newPath == baseEvent.backgroundImagePath) {
            baseEvent.backgroundImageOverrides.remove(occurrenceDate);
          } else {
            baseEvent.backgroundImageOverrides[occurrenceDate] = newPath;
          }
        }
      } else {
        if (updates.containsKey('color')) {
          baseEvent.color = updates['color'];
          baseEvent.colorOverrides.clear();
        }
        if (updates.containsKey('backgroundImagePath')) {
          baseEvent.backgroundImagePath = updates['backgroundImagePath'];
          baseEvent.backgroundImageOverrides.clear();
        }
      }
      await saveEvents();
    } catch (e) {
      // exception
    }
  }

  Future<void> deleteEvent(
    String eventId, {
    bool deleteAllSeries = false,
    required NotificationStrings strings,
  }) async {
    await LocalNotifications.cancelNotifications(eventId);

    final baseEventId = eventId.split('_').first;
    Event? event;
    try {
      event = _events.firstWhere((e) => e.id == baseEventId);
    } catch (e) {
      return;
    }

    final isRepeatingInstance =
        eventId.contains('_') &&
        event.repeatSettings != null &&
        event.repeatSettings!.repeatType != RepeatType.none;

    if (deleteAllSeries || !isRepeatingInstance) {
      await LocalNotifications.cancelNotifications(baseEventId);
      _events.removeWhere((e) => e.id == baseEventId);
    } else {
      final idParts = eventId.split('_');
      final occurrenceDate = DateTime.tryParse(idParts.last);
      if (occurrenceDate != null &&
          !event.skippedOccurrences.any(
            (d) => DateUtils.isSameDay(d, occurrenceDate),
          )) {
        event.skippedOccurrences.add(occurrenceDate);
      }
      await _scheduleNextNotification(event, strings: strings);
    }
    await saveEvents();
  }

  Future<void> markEventCompleted(
    String eventId,
    bool completed, {
    required NotificationStrings strings,
  }) async {
    final idParts = eventId.split('_');
    final baseEventId = idParts.first;
    Event? baseEvent;
    try {
      baseEvent = _events.firstWhere((e) => e.id == baseEventId);
    } catch (e) {
      return;
    }

    if (idParts.length > 1 && DateTime.tryParse(idParts.last) != null) {
      final occurrenceDate = DateTime.parse(idParts.last);
      if (completed) {
        if (!baseEvent.completedOccurrences.any(
          (d) => DateUtils.isSameDay(d, occurrenceDate),
        )) {
          baseEvent.completedOccurrences.add(occurrenceDate);
        }
      } else {
        baseEvent.completedOccurrences.removeWhere(
          (d) => DateUtils.isSameDay(d, occurrenceDate),
        );
      }
    } else {
      baseEvent.isCompleted = completed;
    }

    if (completed) {
      await LocalNotifications.cancelNotification(eventId);
    }
    await _scheduleNextNotification(baseEvent, strings: strings);
    await saveEvents();
  }

  List<Event> getAllEvents() {
    final List<Event> allOccurrences = [];
    final now = DateTime.now();

    for (final event in _events) {
      if (event.repeatSettings == null ||
          event.repeatSettings!.repeatType == RepeatType.none) {
        allOccurrences.add(event);
      } else {
        DateTime searchDate = DateUtils.dateOnly(event.date);
        int validOccurrencesCount = 0;

        while (searchDate.isBefore(now.add(const Duration(days: 365 * 5)))) {
          if (event.repeatSettings!.endCondition == EndCondition.date &&
              searchDate.isAfter(event.repeatSettings!.endDate!)) {
            break;
          }
          if (_isDateValidForRepeat(
            searchDate,
            event.date,
            event.repeatSettings!,
          )) {
            validOccurrencesCount++;
            if (event.repeatSettings!.endCondition == EndCondition.count &&
                validOccurrencesCount > event.repeatSettings!.endCount!) {
              break;
            }

            bool isSkipped = event.skippedOccurrences.any(
              (d) => DateUtils.isSameDay(d, searchDate),
            );
            if (!isSkipped) {
              bool isCompleted = event.completedOccurrences.any(
                (d) => DateUtils.isSameDay(d, searchDate),
              );
              allOccurrences.add(
                _createEventInstance(event, searchDate, isCompleted),
              );
            }
          }
          searchDate = addDays(searchDate, 1);
        }
      }
    }
    allOccurrences.sort((a, b) => a.eventDateTime.compareTo(b.eventDateTime));
    return allOccurrences;
  }

  List<Event> getStoredEvents() {
    return List.unmodifiable(_events);
  }

  Future<void> replaceAllEvents(
    List<Event> events, {
    required NotificationStrings strings,
  }) async {
    await _ensureInitialized();
    for (final event in _events) {
      await LocalNotifications.cancelNotifications(event.id);
    }
    _events
      ..clear()
      ..addAll(events);
    await saveEvents();
    for (final event in _events) {
      await _scheduleNextNotification(
        event,
        strings: strings,
        allowImmediateNotifications: false,
      );
    }
  }

  Event _createEventInstance(
    Event baseEvent,
    DateTime occurrenceDate,
    bool isCompleted,
  ) {
    final newTime = DateTime(
      occurrenceDate.year,
      occurrenceDate.month,
      occurrenceDate.day,
      baseEvent.time.hour,
      baseEvent.time.minute,
    );
    DateTime? newEndTime;
    if (baseEvent.endTime != null) {
      final duration = baseEvent.endTime!.difference(baseEvent.time);
      newEndTime = newTime.add(duration);
    }

    final dateOnly = DateUtils.dateOnly(occurrenceDate);

    final String? notificationOverride =
        baseEvent.notificationOverrides[dateOnly];
    final int? colorOverride = baseEvent.colorOverrides[dateOnly];

    final hasBackgroundOverride = baseEvent.backgroundImageOverrides
        .containsKey(dateOnly);
    final String? backgroundOverride =
        baseEvent.backgroundImageOverrides[dateOnly];

    return baseEvent.copyWith(
      id: '${baseEvent.id}_${occurrenceDate.toIso8601String()}',
      date: occurrenceDate,
      time: newTime,
      endTime: newEndTime,
      isCompleted: isCompleted,
      notificationSetting:
          notificationOverride ?? baseEvent.notificationSetting,
      color: colorOverride ?? baseEvent.color,
      backgroundImagePath: hasBackgroundOverride
          ? backgroundOverride
          : baseEvent.backgroundImagePath,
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

  Future<void> updateEventNotification(
    String eventId,
    String notificationSetting, {
    required NotificationStrings strings,
  }) async {
    final idParts = eventId.split('_');
    final baseEventId = idParts.first;
    Event? baseEvent;

    try {
      baseEvent = _events.firstWhere((e) => e.id == baseEventId);
    } catch (e) {
      return;
    }

    if (idParts.length > 1 && DateTime.tryParse(idParts.last) != null) {
      final occurrenceDate = DateUtils.dateOnly(DateTime.parse(idParts.last));

      if (notificationSetting == baseEvent.notificationSetting) {
        baseEvent.notificationOverrides.remove(occurrenceDate);
      } else {
        baseEvent.notificationOverrides[occurrenceDate] = notificationSetting;
      }

      final specificInstance = _createEventInstance(
        baseEvent,
        occurrenceDate,
        false,
      );

      if (specificInstance.notificationSetting.isNotEmpty &&
          specificInstance.eventDateTime.isAfter(DateTime.now())) {
        await LocalNotifications.showEventNotification(
          eventId: specificInstance.id,
          eventTitle: specificInstance.title,
          startTime: specificInstance.eventDateTime,
          endTime: specificInstance.endTime,
          notificationSetting: specificInstance.notificationSetting,
          strings: strings,
        );
      } else {
        await LocalNotifications.cancelNotification(specificInstance.id);
      }
    } else {
      baseEvent.notificationSetting = notificationSetting;
      baseEvent.notificationOverrides.clear();
      await _scheduleNextNotification(baseEvent, strings: strings);
    }

    await saveEvents();
  }

  Future<void> _scheduleNextNotification(
    Event baseEvent, {
    required NotificationStrings strings,
    bool allowImmediateNotifications = true,
  }) async {
    await LocalNotifications.cancelNotification(baseEvent.id);

    if (baseEvent.repeatSettings == null ||
        (baseEvent.notificationSetting.isEmpty &&
            baseEvent.notificationOverrides.isEmpty)) {
      if (baseEvent.repeatSettings == null &&
          baseEvent.notificationSetting.isNotEmpty &&
          !baseEvent.isCompleted &&
          baseEvent.eventDateTime.isAfter(DateTime.now())) {
        await LocalNotifications.showEventNotification(
          eventId: baseEvent.id,
          eventTitle: baseEvent.title,
          startTime: baseEvent.eventDateTime,
          endTime: baseEvent.endTime,
          notificationSetting: baseEvent.notificationSetting,
          strings: strings,
          allowImmediateNotifications: allowImmediateNotifications,
        );
      }
      return;
    }

    final nextOccurrence = getAllEvents().firstWhere(
      (e) =>
          e.id.startsWith(baseEvent.id) &&
          !e.isCompleted &&
          e.eventDateTime.isAfter(DateTime.now()) &&
          e.notificationSetting.isNotEmpty,
      orElse: () => baseEvent.copyWith(id: 'not_found'),
    );

    if (nextOccurrence.id != 'not_found') {
      await LocalNotifications.showEventNotification(
        eventId: nextOccurrence.id,
        eventTitle: nextOccurrence.title,
        startTime: nextOccurrence.eventDateTime,
        endTime: nextOccurrence.endTime,
        notificationSetting: nextOccurrence.notificationSetting,
        strings: strings,
        allowImmediateNotifications: allowImmediateNotifications,
      );
    }
  }

  void dispose() {
    _changeController.close();
  }
}
