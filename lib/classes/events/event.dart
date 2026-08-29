import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../repeat_settings.dart';

class Event {
  String id;
  String title;
  DateTime date;
  DateTime time;
  DateTime? endTime;
  String notificationSetting;
  bool isCompleted;
  int color;
  String? backgroundImagePath;

  RepeatSettings? repeatSettings;
  List<DateTime> completedOccurrences;
  List<DateTime> skippedOccurrences;
  Map<DateTime, String> notificationOverrides;
  Map<DateTime, int?> colorOverrides;
  Map<DateTime, String?> backgroundImageOverrides;

  Event({
    String? id,
    required this.title,
    required this.date,
    required this.time,
    this.endTime,
    this.notificationSetting = 'За 10 минут',
    this.isCompleted = false,
    int? color,
    this.backgroundImagePath,
    this.repeatSettings,
    List<DateTime>? completedOccurrences,
    List<DateTime>? skippedOccurrences,
    Map<DateTime, String>? notificationOverrides,
    Map<DateTime, int?>? colorOverrides,
    Map<DateTime, String?>? backgroundImageOverrides,
  }) : id = id ?? const Uuid().v4(),
       color = color ?? Colors.blue.toARGB32(),
       completedOccurrences = completedOccurrences ?? [],
       skippedOccurrences = skippedOccurrences ?? [],
       notificationOverrides = notificationOverrides ?? {},
       colorOverrides = colorOverrides ?? {},
       backgroundImageOverrides = backgroundImageOverrides ?? {};

  DateTime get eventDateTime {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  String get timeString {
    final startTimeString =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    if (endTime != null) {
      final endTimeString =
          '${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}';
      return '$startTimeString - $endTimeString';
    }
    return startTimeString;
  }

  bool get isOverdue {
    return !isCompleted && eventDateTime.isBefore(DateTime.now());
  }

  String get summary {
    String summaryText = timeString;
    if (repeatSettings != null &&
        repeatSettings!.repeatType != RepeatType.none) {
      summaryText += ', ${repeatSettings!.summary.toLowerCase()}';
    }
    return summaryText;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'time': time.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'notificationSetting': notificationSetting,
      'isCompleted': isCompleted,
      'color': color,
      'backgroundImagePath': backgroundImagePath,
      'repeatSettings': repeatSettings?.toJson(),
      'completedOccurrences': completedOccurrences
          .map((d) => d.toIso8601String())
          .toList(),
      'skippedOccurrences': skippedOccurrences
          .map((d) => d.toIso8601String())
          .toList(),
      'notificationOverrides': notificationOverrides.map(
        (key, value) => MapEntry(key.toIso8601String(), value),
      ),
      'colorOverrides': colorOverrides.map(
        (key, value) => MapEntry(key.toIso8601String(), value),
      ),
      'backgroundImageOverrides': backgroundImageOverrides.map(
        (key, value) => MapEntry(key.toIso8601String(), value),
      ),
    };
  }

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String,
      title: json['title'] as String,
      date: DateTime.parse(json['date'] as String),
      time: DateTime.parse(json['time'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      notificationSetting:
          json['notificationSetting'] as String? ?? 'За 10 минут',
      isCompleted: json['isCompleted'] as bool? ?? false,
      color: json['color'] as int? ?? Colors.blue.toARGB32(),
      backgroundImagePath: json['backgroundImagePath'] as String?,
      repeatSettings: json['repeatSettings'] != null
          ? RepeatSettings.fromJson(json['repeatSettings'])
          : null,
      completedOccurrences:
          (json['completedOccurrences'] as List<dynamic>?)
              ?.map((d) => DateTime.parse(d as String))
              .toList() ??
          [],
      skippedOccurrences:
          (json['skippedOccurrences'] as List<dynamic>?)
              ?.map((d) => DateTime.parse(d as String))
              .toList() ??
          [],
      notificationOverrides:
          (json['notificationOverrides'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(DateTime.parse(key), value as String),
          ) ??
          {},
      colorOverrides:
          (json['colorOverrides'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(DateTime.parse(key), value as int?),
          ) ??
          {},
      backgroundImageOverrides:
          (json['backgroundImageOverrides'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(DateTime.parse(key), value as String?),
          ) ??
          {},
    );
  }

  Event copyWith({
    String? id,
    String? title,
    DateTime? date,
    DateTime? time,
    DateTime? endTime,
    String? notificationSetting,
    bool? isCompleted,
    int? color,
    String? backgroundImagePath,
    RepeatSettings? repeatSettings,
    List<DateTime>? completedOccurrences,
    List<DateTime>? skippedOccurrences,
    Map<DateTime, String>? notificationOverrides,
    Map<DateTime, int?>? colorOverrides,
    Map<DateTime, String?>? backgroundImageOverrides,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      time: time ?? this.time,
      endTime: endTime ?? this.endTime,
      notificationSetting: notificationSetting ?? this.notificationSetting,
      isCompleted: isCompleted ?? this.isCompleted,
      color: color ?? this.color,
      backgroundImagePath: backgroundImagePath ?? this.backgroundImagePath,
      repeatSettings: repeatSettings ?? this.repeatSettings,
      completedOccurrences: completedOccurrences ?? this.completedOccurrences,
      skippedOccurrences: skippedOccurrences ?? this.skippedOccurrences,
      notificationOverrides:
          notificationOverrides ?? this.notificationOverrides,
      colorOverrides: colorOverrides ?? this.colorOverrides,
      backgroundImageOverrides:
          backgroundImageOverrides ?? this.backgroundImageOverrides,
    );
  }
}
