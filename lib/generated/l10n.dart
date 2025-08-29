// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `English`
  String get localeName {
    return Intl.message('English', name: 'localeName', desc: '', args: []);
  }

  /// `Add Event`
  String get addEvent {
    return Intl.message('Add Event', name: 'addEvent', desc: '', args: []);
  }

  /// `Add Task`
  String get addTask {
    return Intl.message('Add Task', name: 'addTask', desc: '', args: []);
  }

  /// `Language`
  String get appLanguage {
    return Intl.message('Language', name: 'appLanguage', desc: '', args: []);
  }

  /// `Auto-night mode`
  String get autoThemeChange {
    return Intl.message(
      'Auto-night mode',
      name: 'autoThemeChange',
      desc: '',
      args: [],
    );
  }

  /// `Calendar`
  String get calendar {
    return Intl.message('Calendar', name: 'calendar', desc: '', args: []);
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Completed`
  String get completed {
    return Intl.message('Completed', name: 'completed', desc: '', args: []);
  }

  /// `Daily`
  String get daily {
    return Intl.message('Daily', name: 'daily', desc: '', args: []);
  }

  /// `Dark Theme`
  String get darkTheme {
    return Intl.message('Dark Theme', name: 'darkTheme', desc: '', args: []);
  }

  /// `To`
  String get darkThemeOffTime {
    return Intl.message('To', name: 'darkThemeOffTime', desc: '', args: []);
  }

  /// `From`
  String get darkThemeOnTime {
    return Intl.message('From', name: 'darkThemeOnTime', desc: '', args: []);
  }

  /// `Date`
  String get date {
    return Intl.message('Date', name: 'date', desc: '', args: []);
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `Description`
  String get description {
    return Intl.message('Description', name: 'description', desc: '', args: []);
  }

  /// `Done`
  String get done {
    return Intl.message('Done', name: 'done', desc: '', args: []);
  }

  /// `Edit`
  String get edit {
    return Intl.message('Edit', name: 'edit', desc: '', args: []);
  }

  /// `English`
  String get english {
    return Intl.message('English', name: 'english', desc: '', args: []);
  }

  /// `Title`
  String get eventName {
    return Intl.message('Title', name: 'eventName', desc: '', args: []);
  }

  /// `Events`
  String get events {
    return Intl.message('Events', name: 'events', desc: '', args: []);
  }

  /// `Incomplete`
  String get incomplete {
    return Intl.message('Incomplete', name: 'incomplete', desc: '', args: []);
  }

  /// `Language`
  String get language {
    return Intl.message('Language', name: 'language', desc: '', args: []);
  }

  /// `Monthly`
  String get monthly {
    return Intl.message('Monthly', name: 'monthly', desc: '', args: []);
  }

  /// `Never`
  String get never {
    return Intl.message('Never', name: 'never', desc: '', args: []);
  }

  /// `No events yet`
  String get noEvents {
    return Intl.message('No events yet', name: 'noEvents', desc: '', args: []);
  }

  /// `No tasks yet`
  String get noTasks {
    return Intl.message('No tasks yet', name: 'noTasks', desc: '', args: []);
  }

  /// `Notification`
  String get notification {
    return Intl.message(
      'Notification',
      name: 'notification',
      desc: '',
      args: [],
    );
  }

  /// `Repeat`
  String get repeat {
    return Intl.message('Repeat', name: 'repeat', desc: '', args: []);
  }

  /// `Russian`
  String get russian {
    return Intl.message('Russian', name: 'russian', desc: '', args: []);
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Settings`
  String get settings {
    return Intl.message('Settings', name: 'settings', desc: '', args: []);
  }

  /// `Title`
  String get taskName {
    return Intl.message('Title', name: 'taskName', desc: '', args: []);
  }

  /// `Tasks`
  String get tasks {
    return Intl.message('Tasks', name: 'tasks', desc: '', args: []);
  }

  /// `Time`
  String get time {
    return Intl.message('Time', name: 'time', desc: '', args: []);
  }

  /// `Today`
  String get today {
    return Intl.message('Today', name: 'today', desc: '', args: []);
  }

  /// `Ukrainian`
  String get ukrainian {
    return Intl.message('Ukrainian', name: 'ukrainian', desc: '', args: []);
  }

  /// `Weekly`
  String get weekly {
    return Intl.message('Weekly', name: 'weekly', desc: '', args: []);
  }

  /// `Overdue`
  String get overdue {
    return Intl.message('Overdue', name: 'overdue', desc: '', args: []);
  }

  /// `Overdue by {days} {dayWord}`
  String overdueBy(Object days, Object dayWord) {
    return Intl.message(
      'Overdue by $days $dayWord',
      name: 'overdueBy',
      desc: '',
      args: [days, dayWord],
    );
  }

  /// `Less than an hour`
  String get lessThanAnHour {
    return Intl.message(
      'Less than an hour',
      name: 'lessThanAnHour',
      desc: '',
      args: [],
    );
  }

  /// `{hours} {hourWord}`
  String remainingHours(Object hours, Object hourWord) {
    return Intl.message(
      '$hours $hourWord',
      name: 'remainingHours',
      desc: '',
      args: [hours, hourWord],
    );
  }

  /// `{days} {dayWord}`
  String remainingDays(Object days, Object dayWord) {
    return Intl.message(
      '$days $dayWord',
      name: 'remainingDays',
      desc: '',
      args: [days, dayWord],
    );
  }

  /// `day`
  String get day {
    return Intl.message('day', name: 'day', desc: '', args: []);
  }

  /// `days`
  String get days {
    return Intl.message('days', name: 'days', desc: '', args: []);
  }

  /// `days`
  String get days_plural {
    return Intl.message('days', name: 'days_plural', desc: '', args: []);
  }

  /// `hour`
  String get hour {
    return Intl.message('hour', name: 'hour', desc: '', args: []);
  }

  /// `hours`
  String get hours {
    return Intl.message('hours', name: 'hours', desc: '', args: []);
  }

  /// `hours`
  String get hours_plural {
    return Intl.message('hours', name: 'hours_plural', desc: '', args: []);
  }

  /// `In Progress`
  String get inProgress {
    return Intl.message('In Progress', name: 'inProgress', desc: '', args: []);
  }

  /// `Completed:`
  String get completedTasks {
    return Intl.message(
      'Completed:',
      name: 'completedTasks',
      desc: '',
      args: [],
    );
  }

  /// `Task Progress`
  String get taskProgress {
    return Intl.message(
      'Task Progress',
      name: 'taskProgress',
      desc: '',
      args: [],
    );
  }

  /// `{completed}/{total} tasks completed`
  String tasksCompleted(Object completed, Object total) {
    return Intl.message(
      '$completed/$total tasks completed',
      name: 'tasksCompleted',
      desc: '',
      args: [completed, total],
    );
  }

  /// `Notes`
  String get notes {
    return Intl.message('Notes', name: 'notes', desc: '', args: []);
  }

  /// `Add notes to the task`
  String get addNotesPlaceholder {
    return Intl.message(
      'Add notes to the task',
      name: 'addNotesPlaceholder',
      desc: '',
      args: [],
    );
  }

  /// `No notes`
  String get noNotes {
    return Intl.message('No notes', name: 'noNotes', desc: '', args: []);
  }

  /// `To-Do List`
  String get todoList {
    return Intl.message('To-Do List', name: 'todoList', desc: '', args: []);
  }

  /// `Add`
  String get addTodo {
    return Intl.message('Add', name: 'addTodo', desc: '', args: []);
  }

  /// `New Item`
  String get newTodo {
    return Intl.message('New Item', name: 'newTodo', desc: '', args: []);
  }

  /// `Enter text`
  String get newTodoPlaceholder {
    return Intl.message(
      'Enter text',
      name: 'newTodoPlaceholder',
      desc: '',
      args: [],
    );
  }

  /// `Cannot delete the last to-do item`
  String get cannotDeleteLastTodo {
    return Intl.message(
      'Cannot delete the last to-do item',
      name: 'cannotDeleteLastTodo',
      desc: '',
      args: [],
    );
  }

  /// `Delete Task?`
  String get deleteTask {
    return Intl.message('Delete Task?', name: 'deleteTask', desc: '', args: []);
  }

  /// `Do you want to delete this task?`
  String get confirmDeleteTask {
    return Intl.message(
      'Do you want to delete this task?',
      name: 'confirmDeleteTask',
      desc: '',
      args: [],
    );
  }

  /// `Remove all tasks?`
  String get deleteAllTasks {
    return Intl.message(
      'Remove all tasks?',
      name: 'deleteAllTasks',
      desc: '',
      args: [],
    );
  }

  /// `Edit Task`
  String get editTask {
    return Intl.message('Edit Task', name: 'editTask', desc: '', args: []);
  }

  /// `Task name`
  String get editTaskPlaceholder {
    return Intl.message(
      'Task name',
      name: 'editTaskPlaceholder',
      desc: '',
      args: [],
    );
  }

  /// `Mark as Completed`
  String get markAsCompleted {
    return Intl.message(
      'Mark as Completed',
      name: 'markAsCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Create Task`
  String get createTask {
    return Intl.message('Create Task', name: 'createTask', desc: '', args: []);
  }

  /// `Task name`
  String get taskNamePlaceholder {
    return Intl.message(
      'Task name',
      name: 'taskNamePlaceholder',
      desc: '',
      args: [],
    );
  }

  /// `Date and Time`
  String get dateAndTime {
    return Intl.message(
      'Date and Time',
      name: 'dateAndTime',
      desc: '',
      args: [],
    );
  }

  /// `Repeat Settings`
  String get repeatSettings {
    return Intl.message(
      'Repeat Settings',
      name: 'repeatSettings',
      desc: '',
      args: [],
    );
  }

  /// `Notification Settings`
  String get notificationSettings {
    return Intl.message(
      'Notification Settings',
      name: 'notificationSettings',
      desc: '',
      args: [],
    );
  }

  /// `Create Task`
  String get createTaskButton {
    return Intl.message(
      'Create Task',
      name: 'createTaskButton',
      desc: '',
      args: [],
    );
  }

  /// `Enter task name`
  String get enterTaskName {
    return Intl.message(
      'Enter task name',
      name: 'enterTaskName',
      desc: '',
      args: [],
    );
  }

  /// `Add at least one to-do item`
  String get addAtLeastOneTodo {
    return Intl.message(
      'Add at least one to-do item',
      name: 'addAtLeastOneTodo',
      desc: '',
      args: [],
    );
  }

  /// `Error creating task`
  String get errorCreatingTask {
    return Intl.message(
      'Error creating task',
      name: 'errorCreatingTask',
      desc: '',
      args: [],
    );
  }

  /// `January`
  String get january {
    return Intl.message('January', name: 'january', desc: '', args: []);
  }

  /// `February`
  String get february {
    return Intl.message('February', name: 'february', desc: '', args: []);
  }

  /// `March`
  String get march {
    return Intl.message('March', name: 'march', desc: '', args: []);
  }

  /// `April`
  String get april {
    return Intl.message('April', name: 'april', desc: '', args: []);
  }

  /// `May`
  String get may {
    return Intl.message('May', name: 'may', desc: '', args: []);
  }

  /// `June`
  String get june {
    return Intl.message('June', name: 'june', desc: '', args: []);
  }

  /// `July`
  String get july {
    return Intl.message('July', name: 'july', desc: '', args: []);
  }

  /// `August`
  String get august {
    return Intl.message('August', name: 'august', desc: '', args: []);
  }

  /// `September`
  String get september {
    return Intl.message('September', name: 'september', desc: '', args: []);
  }

  /// `October`
  String get october {
    return Intl.message('October', name: 'october', desc: '', args: []);
  }

  /// `November`
  String get november {
    return Intl.message('November', name: 'november', desc: '', args: []);
  }

  /// `December`
  String get december {
    return Intl.message('December', name: 'december', desc: '', args: []);
  }

  /// `Annually`
  String get yearly {
    return Intl.message('Annually', name: 'yearly', desc: '', args: []);
  }

  /// `Design`
  String get design {
    return Intl.message('Design', name: 'design', desc: '', args: []);
  }

  /// `Select Image`
  String get selectBackgroundImage {
    return Intl.message(
      'Select Image',
      name: 'selectBackgroundImage',
      desc: '',
      args: [],
    );
  }

  /// `Image Selected`
  String get imageSelected {
    return Intl.message(
      'Image Selected',
      name: 'imageSelected',
      desc: '',
      args: [],
    );
  }

  /// `Custom`
  String get customColor {
    return Intl.message('Custom', name: 'customColor', desc: '', args: []);
  }

  /// `Reset`
  String get reset {
    return Intl.message('Reset', name: 'reset', desc: '', args: []);
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ru'),
      Locale.fromSubtags(languageCode: 'uk'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
