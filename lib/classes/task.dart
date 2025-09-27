import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'todo.dart';
import 'repeat_settings.dart';

class Task {
  String id;
  String title;
  String notes;
  DateTime date;
  List<TodoItem> todos;
  bool manuallyCompleted;
  String? notificationSetting;
  RepeatSettings? repeatSettings;
  List<DateTime> completedOccurrences;
  List<DateTime> skippedOccurrences;
  Map<String, String?> notificationOverrides;
  int? color;
  String? backgroundImagePath;
  Map<String, int?> colorOverrides;
  Map<String, String?> backgroundImageOverrides;

  Task({
    String? id,
    required this.title,
    this.notes = '',
    required this.date,
    List<TodoItem>? todos,
    this.manuallyCompleted = false,
    this.notificationSetting,
    this.repeatSettings,
    List<DateTime>? completedOccurrences,
    List<DateTime>? skippedOccurrences,
    Map<String, String?>? notificationOverrides,
    this.color,
    this.backgroundImagePath,
    Map<String, int?>? colorOverrides,
    Map<String, String?>? backgroundImageOverrides,
  }) : id = id ?? const Uuid().v4(),
       todos = todos ?? [],
       completedOccurrences = completedOccurrences ?? [],
       skippedOccurrences = skippedOccurrences ?? [],
       notificationOverrides = notificationOverrides ?? {},
       colorOverrides = colorOverrides ?? {},
       backgroundImageOverrides = backgroundImageOverrides ?? {};

  bool get allTodosCompleted {
    return todos.isNotEmpty && todos.every((todo) => todo.isCompleted);
  }

  bool get isCompleted {
    return manuallyCompleted;
  }

  String? getNotificationSettingForDate(DateTime forDate) {
    final dateKey = DateUtils.dateOnly(forDate).toIso8601String();
    if (notificationOverrides.containsKey(dateKey)) {
      return notificationOverrides[dateKey];
    }
    return notificationSetting;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'notes': notes,
      'date': date.toIso8601String(),
      'todos': todos.map((todo) => todo.toJson()).toList(),
      'manuallyCompleted': manuallyCompleted,
      'notificationSetting': notificationSetting,
      'repeatSettings': repeatSettings?.toJson(),
      'completedOccurrences': completedOccurrences
          .map((d) => d.toIso8601String())
          .toList(),
      'skippedOccurrences': skippedOccurrences
          .map((d) => d.toIso8601String())
          .toList(),
      'notificationOverrides': notificationOverrides,
      'color': color,
      'backgroundImagePath': backgroundImagePath,
      'colorOverrides': colorOverrides,
      'backgroundImageOverrides': backgroundImageOverrides,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      notes: json['notes'] as String,
      date: DateTime.parse(json['date'] as String),
      todos: (json['todos'] as List<dynamic>)
          .map((todo) => TodoItem.fromJson(todo as Map<String, dynamic>))
          .toList(),
      manuallyCompleted: json['manuallyCompleted'] ?? false,
      notificationSetting: json['notificationSetting'] as String?,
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
      notificationOverrides: json['notificationOverrides'] != null
          ? Map<String, String?>.from(json['notificationOverrides'])
          : {},
      color: json['color'] as int?,
      backgroundImagePath: json['backgroundImagePath'] as String?,
      // --- ЧТЕНИЕ НОВЫХ ПОЛЕЙ ИЗ JSON ---
      colorOverrides: json['colorOverrides'] != null
          ? Map<String, int?>.from(json['colorOverrides'])
          : {},
      backgroundImageOverrides: json['backgroundImageOverrides'] != null
          ? Map<String, String?>.from(json['backgroundImageOverrides'])
          : {},
    );
  }

  Task copyWith({
    String? id,
    String? title,
    String? notes,
    DateTime? date,
    List<TodoItem>? todos,
    bool? manuallyCompleted,
    String? notificationSetting,
    RepeatSettings? repeatSettings,
    List<DateTime>? completedOccurrences,
    List<DateTime>? skippedOccurrences,
    Map<String, String?>? notificationOverrides,
    int? color,
    String? backgroundImagePath,
    Map<String, int?>? colorOverrides,
    Map<String, String?>? backgroundImageOverrides,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      date: date ?? this.date,
      todos: todos ?? this.todos,
      manuallyCompleted: manuallyCompleted ?? this.manuallyCompleted,
      notificationSetting: notificationSetting ?? this.notificationSetting,
      repeatSettings: repeatSettings ?? this.repeatSettings,
      completedOccurrences: completedOccurrences ?? this.completedOccurrences,
      skippedOccurrences: skippedOccurrences ?? this.skippedOccurrences,
      notificationOverrides:
          notificationOverrides ?? this.notificationOverrides,
      color: color ?? this.color,
      backgroundImagePath: backgroundImagePath ?? this.backgroundImagePath,
      colorOverrides: colorOverrides ?? this.colorOverrides,
      backgroundImageOverrides:
          backgroundImageOverrides ?? this.backgroundImageOverrides,
    );
  }
}
