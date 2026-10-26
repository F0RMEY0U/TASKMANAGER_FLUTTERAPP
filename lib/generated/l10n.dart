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

  /// `Light`
  String get darkThemeOffTime {
    return Intl.message('Light', name: 'darkThemeOffTime', desc: '', args: []);
  }

  /// `Dark`
  String get darkThemeOnTime {
    return Intl.message('Dark', name: 'darkThemeOnTime', desc: '', args: []);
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

  /// `Event`
  String get event {
    return Intl.message('Event', name: 'event', desc: '', args: []);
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

  /// `No events for today`
  String get noEventsForToday {
    return Intl.message(
      'No events for today',
      name: 'noEventsForToday',
      desc: '',
      args: [],
    );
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

  /// `<1 hour`
  String get lessThanAnHour {
    return Intl.message('<1 hour', name: 'lessThanAnHour', desc: '', args: []);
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

  /// `Completed`
  String get completedTasks {
    return Intl.message(
      'Completed',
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

  /// `Delete Task`
  String get deleteTask {
    return Intl.message('Delete Task', name: 'deleteTask', desc: '', args: []);
  }

  /// `Delete Event`
  String get deleteEvent {
    return Intl.message(
      'Delete Event',
      name: 'deleteEvent',
      desc: '',
      args: [],
    );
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

  /// `Do you want to delete this event?`
  String get confirmDeleteEvent {
    return Intl.message(
      'Do you want to delete this event?',
      name: 'confirmDeleteEvent',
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

  /// `Remove all events?`
  String get deleteAllEvents {
    return Intl.message(
      'Remove all events?',
      name: 'deleteAllEvents',
      desc: '',
      args: [],
    );
  }

  /// `All Events`
  String get allEvents {
    return Intl.message('All Events', name: 'allEvents', desc: '', args: []);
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

  /// `Create Event`
  String get createEventButton {
    return Intl.message(
      'Create Event',
      name: 'createEventButton',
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

  /// `Background Image`
  String get backgroundImage {
    return Intl.message(
      'Background Image',
      name: 'backgroundImage',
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
  String get custom {
    return Intl.message('Custom', name: 'custom', desc: '', args: []);
  }

  /// `Reset`
  String get reset {
    return Intl.message('Reset', name: 'reset', desc: '', args: []);
  }

  /// `Deadline:`
  String get deadline {
    return Intl.message('Deadline:', name: 'deadline', desc: '', args: []);
  }

  /// `Choose new image`
  String get newImage {
    return Intl.message(
      'Choose new image',
      name: 'newImage',
      desc: '',
      args: [],
    );
  }

  /// `Delete image`
  String get deleteImage {
    return Intl.message(
      'Delete image',
      name: 'deleteImage',
      desc: '',
      args: [],
    );
  }

  /// `No Color`
  String get noColor {
    return Intl.message('No Color', name: 'noColor', desc: '', args: []);
  }

  /// `Color and background`
  String get colorAndBackground {
    return Intl.message(
      'Color and background',
      name: 'colorAndBackground',
      desc: '',
      args: [],
    );
  }

  /// `Mon`
  String get monday {
    return Intl.message('Mon', name: 'monday', desc: '', args: []);
  }

  /// `Tue`
  String get tuesday {
    return Intl.message('Tue', name: 'tuesday', desc: '', args: []);
  }

  /// `Wed`
  String get wednesday {
    return Intl.message('Wed', name: 'wednesday', desc: '', args: []);
  }

  /// `Thu`
  String get thursday {
    return Intl.message('Thu', name: 'thursday', desc: '', args: []);
  }

  /// `Fri`
  String get friday {
    return Intl.message('Fri', name: 'friday', desc: '', args: []);
  }

  /// `Sat`
  String get saturday {
    return Intl.message('Sat', name: 'saturday', desc: '', args: []);
  }

  /// `Sun`
  String get sunday {
    return Intl.message('Sun', name: 'sunday', desc: '', args: []);
  }

  /// `M`
  String get mondayOneLetter {
    return Intl.message('M', name: 'mondayOneLetter', desc: '', args: []);
  }

  /// `T`
  String get tuesdayOneLetter {
    return Intl.message('T', name: 'tuesdayOneLetter', desc: '', args: []);
  }

  /// `W`
  String get wednesdayOneLetter {
    return Intl.message('W', name: 'wednesdayOneLetter', desc: '', args: []);
  }

  /// `T`
  String get thursdayOneLetter {
    return Intl.message('T', name: 'thursdayOneLetter', desc: '', args: []);
  }

  /// `F`
  String get fridayOneLetter {
    return Intl.message('F', name: 'fridayOneLetter', desc: '', args: []);
  }

  /// `S`
  String get saturdayOneLetter {
    return Intl.message('S', name: 'saturdayOneLetter', desc: '', args: []);
  }

  /// `S`
  String get sundayOneLetter {
    return Intl.message('S', name: 'sundayOneLetter', desc: '', args: []);
  }

  /// `January`
  String get calendarJanuary {
    return Intl.message('January', name: 'calendarJanuary', desc: '', args: []);
  }

  /// `February`
  String get calendarFebruary {
    return Intl.message(
      'February',
      name: 'calendarFebruary',
      desc: '',
      args: [],
    );
  }

  /// `March`
  String get calendarMarch {
    return Intl.message('March', name: 'calendarMarch', desc: '', args: []);
  }

  /// `April`
  String get calendarApril {
    return Intl.message('April', name: 'calendarApril', desc: '', args: []);
  }

  /// `May`
  String get calendarMay {
    return Intl.message('May', name: 'calendarMay', desc: '', args: []);
  }

  /// `June`
  String get calendarJune {
    return Intl.message('June', name: 'calendarJune', desc: '', args: []);
  }

  /// `July`
  String get calendarJuly {
    return Intl.message('July', name: 'calendarJuly', desc: '', args: []);
  }

  /// `August`
  String get calendarAugust {
    return Intl.message('August', name: 'calendarAugust', desc: '', args: []);
  }

  /// `September`
  String get calendarSeptember {
    return Intl.message(
      'September',
      name: 'calendarSeptember',
      desc: '',
      args: [],
    );
  }

  /// `October`
  String get calendarOctober {
    return Intl.message('October', name: 'calendarOctober', desc: '', args: []);
  }

  /// `November`
  String get calendarNovember {
    return Intl.message(
      'November',
      name: 'calendarNovember',
      desc: '',
      args: [],
    );
  }

  /// `December`
  String get calendarDecember {
    return Intl.message(
      'December',
      name: 'calendarDecember',
      desc: '',
      args: [],
    );
  }

  /// `Unable to create task`
  String get addTaskErr {
    return Intl.message(
      'Unable to create task',
      name: 'addTaskErr',
      desc: '',
      args: [],
    );
  }

  /// `Unable to create event`
  String get addEventErr {
    return Intl.message(
      'Unable to create event',
      name: 'addEventErr',
      desc: '',
      args: [],
    );
  }

  /// `You cannot create tasks for past dates`
  String get addTaskPastDate {
    return Intl.message(
      'You cannot create tasks for past dates',
      name: 'addTaskPastDate',
      desc: '',
      args: [],
    );
  }

  /// `You cannot create events for past dates`
  String get addEventPastDate {
    return Intl.message(
      'You cannot create events for past dates',
      name: 'addEventPastDate',
      desc: '',
      args: [],
    );
  }

  /// `ok`
  String get ok {
    return Intl.message('ok', name: 'ok', desc: '', args: []);
  }

  /// `Event added!`
  String get eventAdded {
    return Intl.message('Event added!', name: 'eventAdded', desc: '', args: []);
  }

  /// `Change notifications`
  String get changeNotifications {
    return Intl.message(
      'Change notifications',
      name: 'changeNotifications',
      desc: '',
      args: [],
    );
  }

  /// `Change color`
  String get changeColor {
    return Intl.message(
      'Change color',
      name: 'changeColor',
      desc: '',
      args: [],
    );
  }

  /// `Choose color`
  String get chooseColor {
    return Intl.message(
      'Choose color',
      name: 'chooseColor',
      desc: '',
      args: [],
    );
  }

  /// `Change background`
  String get changeBackground {
    return Intl.message(
      'Change background',
      name: 'changeBackground',
      desc: '',
      args: [],
    );
  }

  /// `Notifications are off`
  String get offNotifications {
    return Intl.message(
      'Notifications are off',
      name: 'offNotifications',
      desc: '',
      args: [],
    );
  }

  /// `Started`
  String get eventStarted {
    return Intl.message('Started', name: 'eventStarted', desc: '', args: []);
  }

  /// `Ended`
  String get eventEnded {
    return Intl.message('Ended', name: 'eventEnded', desc: '', args: []);
  }

  /// `The end time cannot be earlier than the start time`
  String get endTimeCondition {
    return Intl.message(
      'The end time cannot be earlier than the start time',
      name: 'endTimeCondition',
      desc: '',
      args: [],
    );
  }

  /// `End`
  String get endTime {
    return Intl.message('End', name: 'endTime', desc: '', args: []);
  }

  /// `at`
  String get eventDate {
    return Intl.message('at', name: 'eventDate', desc: '', args: []);
  }

  /// `Congratulations!`
  String get congrats {
    return Intl.message(
      'Congratulations!',
      name: 'congrats',
      desc: '',
      args: [],
    );
  }

  /// `You've completed the task`
  String get completedTask {
    return Intl.message(
      'You\'ve completed the task',
      name: 'completedTask',
      desc: '',
      args: [],
    );
  }

  /// `Continue`
  String get continueReward {
    return Intl.message('Continue', name: 'continueReward', desc: '', args: []);
  }

  /// `Doesn't repeat`
  String get noRepeat {
    return Intl.message(
      'Doesn\'t repeat',
      name: 'noRepeat',
      desc: '',
      args: [],
    );
  }

  /// `Repeats every {interval, plural, =1{day} other{{interval} days}}.`
  String repeatDailySummary(num interval) {
    return Intl.message(
      'Repeats every ${Intl.plural(interval, one: 'day', other: '$interval days')}.',
      name: 'repeatDailySummary',
      desc: '',
      args: [interval],
    );
  }

  /// `Repeats every {interval, plural, =1{week} other{{interval} weeks}} on {days}.`
  String repeatWeeklySummary(num interval, Object days) {
    return Intl.message(
      'Repeats every ${Intl.plural(interval, one: 'week', other: '$interval weeks')} on $days.',
      name: 'repeatWeeklySummary',
      desc: '',
      args: [interval, days],
    );
  }

  /// `Repeats every {interval, plural, =1{month} other{{interval} months}}.`
  String repeatMonthlySummary(num interval) {
    return Intl.message(
      'Repeats every ${Intl.plural(interval, one: 'month', other: '$interval months')}.',
      name: 'repeatMonthlySummary',
      desc: '',
      args: [interval],
    );
  }

  /// `Repeats every {interval, plural, =1{year} other{{interval} years}}.`
  String repeatYearlySummary(num interval) {
    return Intl.message(
      'Repeats every ${Intl.plural(interval, one: 'year', other: '$interval years')}.',
      name: 'repeatYearlySummary',
      desc: '',
      args: [interval],
    );
  }

  /// `Duration`
  String get durationRepeat {
    return Intl.message('Duration', name: 'durationRepeat', desc: '', args: []);
  }

  /// `No repeat`
  String get noRepeatLabel {
    return Intl.message('No repeat', name: 'noRepeatLabel', desc: '', args: []);
  }

  /// `Daily`
  String get repeatDaily {
    return Intl.message('Daily', name: 'repeatDaily', desc: '', args: []);
  }

  /// `Weekly`
  String get repeatWeekly {
    return Intl.message('Weekly', name: 'repeatWeekly', desc: '', args: []);
  }

  /// `Monthly`
  String get repeatMonthly {
    return Intl.message('Monthly', name: 'repeatMonthly', desc: '', args: []);
  }

  /// `Yearly`
  String get repeatYearly {
    return Intl.message('Yearly', name: 'repeatYearly', desc: '', args: []);
  }

  /// `Every`
  String every(int count) {
    return Intl.message('Every', name: 'every', desc: '', args: [count]);
  }

  /// `Infinity`
  String get infinity {
    return Intl.message('Infinity', name: 'infinity', desc: '', args: []);
  }

  /// `Specified number of times`
  String get specifiedTimes {
    return Intl.message(
      'Specified number of times',
      name: 'specifiedTimes',
      desc: '',
      args: [],
    );
  }

  /// `Number of repetitions`
  String get repeatTimes {
    return Intl.message(
      'Number of repetitions',
      name: 'repeatTimes',
      desc: '',
      args: [],
    );
  }

  /// `Until`
  String get until {
    return Intl.message('Until', name: 'until', desc: '', args: []);
  }

  /// `End date`
  String get endDate {
    return Intl.message('End date', name: 'endDate', desc: '', args: []);
  }

  /// `Choose a date`
  String get chooseDate {
    return Intl.message(
      'Choose a date',
      name: 'chooseDate',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{day} other{days}}`
  String repeatDailyInterval(num count) {
    return Intl.plural(
      count,
      one: 'day',
      other: 'days',
      name: 'repeatDailyInterval',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{week} other{weeks}}`
  String repeatWeeklyInterval(num count) {
    return Intl.plural(
      count,
      one: 'week',
      other: 'weeks',
      name: 'repeatWeeklyInterval',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{month} other{months}}`
  String repeatMonthlyInterval(num count) {
    return Intl.plural(
      count,
      one: 'month',
      other: 'months',
      name: 'repeatMonthlyInterval',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{year} other{years}}`
  String repeatYearlyInterval(num count) {
    return Intl.plural(
      count,
      one: 'year',
      other: 'years',
      name: 'repeatYearlyInterval',
      desc: '',
      args: [count],
    );
  }

  /// `Enable notifications`
  String get turnOnNotifications {
    return Intl.message(
      'Enable notifications',
      name: 'turnOnNotifications',
      desc: '',
      args: [],
    );
  }

  /// `15 minutes before`
  String get fifteen_min {
    return Intl.message(
      '15 minutes before',
      name: 'fifteen_min',
      desc: '',
      args: [],
    );
  }

  /// `30 minutes before`
  String get thirty_min {
    return Intl.message(
      '30 minutes before',
      name: 'thirty_min',
      desc: '',
      args: [],
    );
  }

  /// `1 hour before`
  String get one_hour {
    return Intl.message('1 hour before', name: 'one_hour', desc: '', args: []);
  }

  /// `1 day before`
  String get one_day {
    return Intl.message('1 day before', name: 'one_day', desc: '', args: []);
  }

  /// `minutes`
  String get notif_minutes {
    return Intl.message('minutes', name: 'notif_minutes', desc: '', args: []);
  }

  /// `hours`
  String get notif_hours {
    return Intl.message('hours', name: 'notif_hours', desc: '', args: []);
  }

  /// `days`
  String get notif_days {
    return Intl.message('days', name: 'notif_days', desc: '', args: []);
  }

  /// `weeks`
  String get notif_weeks {
    return Intl.message('weeks', name: 'notif_weeks', desc: '', args: []);
  }

  /// `Reminder`
  String get notificationReminderTitle {
    return Intl.message(
      'Reminder',
      name: 'notificationReminderTitle',
      desc: '',
      args: [],
    );
  }

  /// `Scheduled for`
  String get notificationScheduledFor {
    return Intl.message(
      'Scheduled for',
      name: 'notificationScheduledFor',
      desc: '',
      args: [],
    );
  }

  /// `Urgent Reminder`
  String get notificationUrgentReminderTitle {
    return Intl.message(
      'Urgent Reminder',
      name: 'notificationUrgentReminderTitle',
      desc: '',
      args: [],
    );
  }

  /// `Time`
  String get notificationTime {
    return Intl.message('Time', name: 'notificationTime', desc: '', args: []);
  }

  /// `Time to start`
  String get notificationTimeToStart {
    return Intl.message(
      'Time to start',
      name: 'notificationTimeToStart',
      desc: '',
      args: [],
    );
  }

  /// `Started`
  String get notificationStarted {
    return Intl.message(
      'Started',
      name: 'notificationStarted',
      desc: '',
      args: [],
    );
  }

  /// `Task overdue`
  String get notificationTaskOverdue {
    return Intl.message(
      'Task overdue',
      name: 'notificationTaskOverdue',
      desc: '',
      args: [],
    );
  }

  /// `Event will start`
  String get notificationEventWillStart {
    return Intl.message(
      'Event will start',
      name: 'notificationEventWillStart',
      desc: '',
      args: [],
    );
  }

  /// `Event started`
  String get notificationEventStarted {
    return Intl.message(
      'Event started',
      name: 'notificationEventStarted',
      desc: '',
      args: [],
    );
  }

  /// `Event ended`
  String get notificationEventEnded {
    return Intl.message(
      'Event ended',
      name: 'notificationEventEnded',
      desc: '',
      args: [],
    );
  }

  /// `End time`
  String get notificationEndTime {
    return Intl.message(
      'End time',
      name: 'notificationEndTime',
      desc: '',
      args: [],
    );
  }

  /// `{value} {translatedUnit} before`
  String translatedUnit(Object value, Object translatedUnit) {
    return Intl.message(
      '$value $translatedUnit before',
      name: 'translatedUnit',
      desc: '',
      args: [value, translatedUnit],
    );
  }

  /// `Select time`
  String get selectTime {
    return Intl.message('Select time', name: 'selectTime', desc: '', args: []);
  }

  /// `Support me`
  String get supportMe {
    return Intl.message('Support me', name: 'supportMe', desc: '', args: []);
  }

  /// `Patreon`
  String get patreon {
    return Intl.message('Patreon', name: 'patreon', desc: '', args: []);
  }

  /// `Become a patreon`
  String get patreonSub {
    return Intl.message(
      'Become a patreon',
      name: 'patreonSub',
      desc: '',
      args: [],
    );
  }

  /// `Watch Ad`
  String get watchAd {
    return Intl.message('Watch Ad', name: 'watchAd', desc: '', args: []);
  }

  /// `Support for free`
  String get supportAd {
    return Intl.message(
      'Support for free',
      name: 'supportAd',
      desc: '',
      args: [],
    );
  }

  /// `FIRST LAUNCH`
  String get firstLaunch {
    return Intl.message(
      'FIRST LAUNCH',
      name: 'firstLaunch',
      desc: '',
      args: [],
    );
  }

  /// `Choose a name for your profile. You can update the photo and style later inside the profile page.`
  String get subtitleProfile {
    return Intl.message(
      'Choose a name for your profile. You can update the photo and style later inside the profile page.',
      name: 'subtitleProfile',
      desc: '',
      args: [],
    );
  }

  /// `What should we call you?`
  String get inputLabel {
    return Intl.message(
      'What should we call you?',
      name: 'inputLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enter your name`
  String get enterName {
    return Intl.message(
      'Enter your name',
      name: 'enterName',
      desc: '',
      args: [],
    );
  }

  /// `This name will be shown in your profile and analytics.`
  String get helper {
    return Intl.message(
      'This name will be shown in your profile and analytics.',
      name: 'helper',
      desc: '',
      args: [],
    );
  }

  /// `Continue`
  String get continueButton {
    return Intl.message('Continue', name: 'continueButton', desc: '', args: []);
  }

  /// `Your name`
  String get previewName {
    return Intl.message('Your name', name: 'previewName', desc: '', args: []);
  }

  /// `Once you continue, the main app will open with your profile ready.`
  String get previewSubtitle {
    return Intl.message(
      'Once you continue, the main app will open with your profile ready.',
      name: 'previewSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Profile`
  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
  }

  /// `My profile`
  String get defaultName {
    return Intl.message('My profile', name: 'defaultName', desc: '', args: []);
  }

  /// `Edit name`
  String get editName {
    return Intl.message('Edit name', name: 'editName', desc: '', args: []);
  }

  /// `Profile style`
  String get profileStyle {
    return Intl.message(
      'Profile style',
      name: 'profileStyle',
      desc: '',
      args: [],
    );
  }

  /// `Change avatar`
  String get changeAvatar {
    return Intl.message(
      'Change avatar',
      name: 'changeAvatar',
      desc: '',
      args: [],
    );
  }

  /// `Choose how your name appears on the profile.`
  String get nameDialogSubtitle {
    return Intl.message(
      'Choose how your name appears on the profile.',
      name: 'nameDialogSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Analytics`
  String get analyticsTitle {
    return Intl.message(
      'Analytics',
      name: 'analyticsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Active`
  String get activeLabel {
    return Intl.message('Active', name: 'activeLabel', desc: '', args: []);
  }

  /// `Efficiency`
  String get efficiency {
    return Intl.message('Efficiency', name: 'efficiency', desc: '', args: []);
  }

  /// `Completed tasks chart`
  String get completedChartTitle {
    return Intl.message(
      'Completed tasks chart',
      name: 'completedChartTitle',
      desc: '',
      args: [],
    );
  }

  /// `The chart shows which weekdays had the most completed tasks.`
  String get completedChartHint {
    return Intl.message(
      'The chart shows which weekdays had the most completed tasks.',
      name: 'completedChartHint',
      desc: '',
      args: [],
    );
  }

  /// `There are no completed tasks yet.`
  String get noCompletedTasks {
    return Intl.message(
      'There are no completed tasks yet.',
      name: 'noCompletedTasks',
      desc: '',
      args: [],
    );
  }

  /// `Completed {completed} of {total} tasks`
  String reportHeadline(Object completed, Object total) {
    return Intl.message(
      'Completed $completed of $total tasks',
      name: 'reportHeadline',
      desc: '',
      args: [completed, total],
    );
  }

  /// `Shared task stats appear here after you connect this profile to social features.`
  String get sharedTaskAppear {
    return Intl.message(
      'Shared task stats appear here after you connect this profile to social features.',
      name: 'sharedTaskAppear',
      desc: '',
      args: [],
    );
  }

  /// `Create your profile first.`
  String get createFirst {
    return Intl.message(
      'Create your profile first.',
      name: 'createFirst',
      desc: '',
      args: [],
    );
  }

  /// `Remove friend`
  String get removeFriend {
    return Intl.message(
      'Remove friend',
      name: 'removeFriend',
      desc: '',
      args: [],
    );
  }

  /// `Remove {profileName} from your friends list?`
  String removeFriendDesc(Object profileName) {
    return Intl.message(
      'Remove $profileName from your friends list?',
      name: 'removeFriendDesc',
      desc: '',
      args: [profileName],
    );
  }

  /// `Remove`
  String get remove {
    return Intl.message('Remove', name: 'remove', desc: '', args: []);
  }

  /// `Friends`
  String get friends {
    return Intl.message('Friends', name: 'friends', desc: '', args: []);
  }

  /// `Profile Setup`
  String get profileSetup {
    return Intl.message(
      'Profile Setup',
      name: 'profileSetup',
      desc: '',
      args: [],
    );
  }

  /// `Create`
  String get createProfile {
    return Intl.message('Create', name: 'createProfile', desc: '', args: []);
  }

  /// `Sign in`
  String get signIn {
    return Intl.message('Sign in', name: 'signIn', desc: '', args: []);
  }

  /// `Email`
  String get email {
    return Intl.message('Email', name: 'email', desc: '', args: []);
  }

  /// `Password (min.8)`
  String get password {
    return Intl.message(
      'Password (min.8)',
      name: 'password',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get passwordSignIn {
    return Intl.message('Password', name: 'passwordSignIn', desc: '', args: []);
  }

  /// `Confirm password`
  String get confirmPassword {
    return Intl.message(
      'Confirm password',
      name: 'confirmPassword',
      desc: '',
      args: [],
    );
  }

  /// `Create account`
  String get createAccount {
    return Intl.message(
      'Create account',
      name: 'createAccount',
      desc: '',
      args: [],
    );
  }

  /// `Sign in`
  String get signInAccount {
    return Intl.message('Sign in', name: 'signInAccount', desc: '', args: []);
  }

  /// `Your current local profile and tasks on this device will be used as the initial state for the new account.(if they exist)`
  String get createAccountSubtitle {
    return Intl.message(
      'Your current local profile and tasks on this device will be used as the initial state for the new account.(if they exist)',
      name: 'createAccountSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `After sign-in, the app will restore the synced account state for this user.`
  String get signInSubtitle {
    return Intl.message(
      'After sign-in, the app will restore the synced account state for this user.',
      name: 'signInSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `or`
  String get or {
    return Intl.message('or', name: 'or', desc: '', args: []);
  }

  /// `Continue with Google`
  String get continueGoogle {
    return Intl.message(
      'Continue with Google',
      name: 'continueGoogle',
      desc: '',
      args: [],
    );
  }

  /// `Profile ID`
  String get profileID {
    return Intl.message('Profile ID', name: 'profileID', desc: '', args: []);
  }

  /// `Sign out`
  String get signOut {
    return Intl.message('Sign out', name: 'signOut', desc: '', args: []);
  }

  /// `Delete profile`
  String get deleteProfile {
    return Intl.message(
      'Delete profile',
      name: 'deleteProfile',
      desc: '',
      args: [],
    );
  }

  /// `Unknown user`
  String get unknownUser {
    return Intl.message(
      'Unknown user',
      name: 'unknownUser',
      desc: '',
      args: [],
    );
  }

  /// `Friends: {friendsLength} - Shared tasks: {tasksLength}`
  String remoteFTNum(Object friendsLength, Object tasksLength) {
    return Intl.message(
      'Friends: $friendsLength - Shared tasks: $tasksLength',
      name: 'remoteFTNum',
      desc: '',
      args: [friendsLength, tasksLength],
    );
  }

  /// `No friends yet. Tap the add icon in the top right to search by name or profile ID.`
  String get noFriends {
    return Intl.message(
      'No friends yet. Tap the add icon in the top right to search by name or profile ID.',
      name: 'noFriends',
      desc: '',
      args: [],
    );
  }

  /// `No friends yet.`
  String get noFriendsRemote {
    return Intl.message(
      'No friends yet.',
      name: 'noFriendsRemote',
      desc: '',
      args: [],
    );
  }

  /// `Shared tasks`
  String get sharedTasks {
    return Intl.message(
      'Shared tasks',
      name: 'sharedTasks',
      desc: '',
      args: [],
    );
  }

  /// `Shared workspace`
  String get sharedWorkspace {
    return Intl.message(
      'Shared workspace',
      name: 'sharedWorkspace',
      desc: '',
      args: [],
    );
  }

  /// `Collaborative tasks, shared owners, and live todo progress.`
  String get sharedWorkspaceSub {
    return Intl.message(
      'Collaborative tasks, shared owners, and live todo progress.',
      name: 'sharedWorkspaceSub',
      desc: '',
      args: [],
    );
  }

  /// `View only`
  String get viewOnly {
    return Intl.message('View only', name: 'viewOnly', desc: '', args: []);
  }

  /// `Owner`
  String get owner {
    return Intl.message('Owner', name: 'owner', desc: '', args: []);
  }

  /// `Editor`
  String get canEdit {
    return Intl.message('Editor', name: 'canEdit', desc: '', args: []);
  }

  /// `Owner: {nameForUser}`
  String ownerLabel(Object nameForUser) {
    return Intl.message(
      'Owner: $nameForUser',
      name: 'ownerLabel',
      desc: '',
      args: [nameForUser],
    );
  }

  /// `Visible Shared Tasks`
  String get visibleShared {
    return Intl.message(
      'Visible Shared Tasks',
      name: 'visibleShared',
      desc: '',
      args: [],
    );
  }

  /// `No shared tasks for this user.`
  String get noShared {
    return Intl.message(
      'No shared tasks for this user.',
      name: 'noShared',
      desc: '',
      args: [],
    );
  }

  /// `todo completed`
  String get remoteTodo {
    return Intl.message(
      'todo completed',
      name: 'remoteTodo',
      desc: '',
      args: [],
    );
  }

  /// `{ProfileName} is now your friend.`
  String snackFriend(Object ProfileName) {
    return Intl.message(
      '$ProfileName is now your friend.',
      name: 'snackFriend',
      desc: '',
      args: [ProfileName],
    );
  }

  /// `The ad is still loading, please try again in a second`
  String get adLoad {
    return Intl.message(
      'The ad is still loading, please try again in a second',
      name: 'adLoad',
      desc: '',
      args: [],
    );
  }

  /// `Profile ID copied`
  String get idCopied {
    return Intl.message(
      'Profile ID copied',
      name: 'idCopied',
      desc: '',
      args: [],
    );
  }

  /// `This action cannot be undone.`
  String get unDone {
    return Intl.message(
      'This action cannot be undone.',
      name: 'unDone',
      desc: '',
      args: [],
    );
  }

  /// `This will delete your current profile, remove local tasks and events on this device, and if social features are connected it will also be deleted.\n\nYou will return to the start screen and can create a new profile again.`
  String get deleteSubtitle {
    return Intl.message(
      'This will delete your current profile, remove local tasks and events on this device, and if social features are connected it will also be deleted.\n\nYou will return to the start screen and can create a new profile again.',
      name: 'deleteSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred while deleting the account`
  String get errorDelete {
    return Intl.message(
      'An error occurred while deleting the account',
      name: 'errorDelete',
      desc: '',
      args: [],
    );
  }

  /// `For security purposes, please log out and log back in before deleting.`
  String get securityPurpose {
    return Intl.message(
      'For security purposes, please log out and log back in before deleting.',
      name: 'securityPurpose',
      desc: '',
      args: [],
    );
  }

  /// `Appearance`
  String get appearance {
    return Intl.message('Appearance', name: 'appearance', desc: '', args: []);
  }

  /// `Account`
  String get account {
    return Intl.message('Account', name: 'account', desc: '', args: []);
  }

  /// `Grid`
  String get grid {
    return Intl.message('Grid', name: 'grid', desc: '', args: []);
  }

  /// `List`
  String get list {
    return Intl.message('List', name: 'list', desc: '', args: []);
  }

  /// `Carousel`
  String get carousel {
    return Intl.message('Carousel', name: 'carousel', desc: '', args: []);
  }

  /// `Display mode`
  String get viewModeTitle {
    return Intl.message(
      'Display mode',
      name: 'viewModeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Set password`
  String get setPassword {
    return Intl.message(
      'Set password',
      name: 'setPassword',
      desc: '',
      args: [],
    );
  }

  /// `Choose a strong password to protect your account`
  String get strongPass {
    return Intl.message(
      'Choose a strong password to protect your account',
      name: 'strongPass',
      desc: '',
      args: [],
    );
  }

  /// `Passwords do not match`
  String get notMatchPass {
    return Intl.message(
      'Passwords do not match',
      name: 'notMatchPass',
      desc: '',
      args: [],
    );
  }

  /// `Weak`
  String get weak {
    return Intl.message('Weak', name: 'weak', desc: '', args: []);
  }

  /// `Medium`
  String get medium {
    return Intl.message('Medium', name: 'medium', desc: '', args: []);
  }

  /// `Good`
  String get good {
    return Intl.message('Good', name: 'good', desc: '', args: []);
  }

  /// `Strong`
  String get strong {
    return Intl.message('Strong', name: 'strong', desc: '', args: []);
  }

  /// `Show`
  String get show {
    return Intl.message('Show', name: 'show', desc: '', args: []);
  }

  /// `Hide`
  String get hide {
    return Intl.message('Hide', name: 'hide', desc: '', args: []);
  }

  /// `Password has been added to this account.`
  String get addPass {
    return Intl.message(
      'Password has been added to this account.',
      name: 'addPass',
      desc: '',
      args: [],
    );
  }

  /// `Email/password sign-in is not enabled yet.`
  String get notEnabled {
    return Intl.message(
      'Email/password sign-in is not enabled yet.',
      name: 'notEnabled',
      desc: '',
      args: [],
    );
  }

  /// `This email is already connected to another account.`
  String get alreadyInUse {
    return Intl.message(
      'This email is already connected to another account.',
      name: 'alreadyInUse',
      desc: '',
      args: [],
    );
  }

  /// `A password is already set for this account.`
  String get passSet {
    return Intl.message(
      'A password is already set for this account.',
      name: 'passSet',
      desc: '',
      args: [],
    );
  }

  /// `Choose a stronger password.`
  String get weakPass {
    return Intl.message(
      'Choose a stronger password.',
      name: 'weakPass',
      desc: '',
      args: [],
    );
  }

  /// `Use this account with email and password too.`
  String get passAndEmail {
    return Intl.message(
      'Use this account with email and password too.',
      name: 'passAndEmail',
      desc: '',
      args: [],
    );
  }

  /// `Request from {profileName} declined.`
  String friendRequestDeclined(Object profileName) {
    return Intl.message(
      'Request from $profileName declined.',
      name: 'friendRequestDeclined',
      desc: '',
      args: [profileName],
    );
  }

  /// `Friend request to {profileName} cancelled.`
  String friendRequestCancelled(Object profileName) {
    return Intl.message(
      'Friend request to $profileName cancelled.',
      name: 'friendRequestCancelled',
      desc: '',
      args: [profileName],
    );
  }

  /// `{profileName} removed from friends.`
  String friendRemoved(Object profileName) {
    return Intl.message(
      '$profileName removed from friends.',
      name: 'friendRemoved',
      desc: '',
      args: [profileName],
    );
  }

  /// `Decline`
  String get decline {
    return Intl.message('Decline', name: 'decline', desc: '', args: []);
  }

  /// `Accept`
  String get accept {
    return Intl.message('Accept', name: 'accept', desc: '', args: []);
  }

  /// `Add friend`
  String get addFriend {
    return Intl.message('Add friend', name: 'addFriend', desc: '', args: []);
  }

  /// `Social features are not enabled yet.`
  String get socialFeaturesDisabledTitle {
    return Intl.message(
      'Social features are not enabled yet.',
      name: 'socialFeaturesDisabledTitle',
      desc: '',
      args: [],
    );
  }

  /// `Enable them once to add friends, receive requests, and collaborate on shared tasks.`
  String get socialFeaturesFriendsDescription {
    return Intl.message(
      'Enable them once to add friends, receive requests, and collaborate on shared tasks.',
      name: 'socialFeaturesFriendsDescription',
      desc: '',
      args: [],
    );
  }

  /// `Enable social features`
  String get enableSocialFeatures {
    return Intl.message(
      'Enable social features',
      name: 'enableSocialFeatures',
      desc: '',
      args: [],
    );
  }

  /// `Incoming requests`
  String get incomingRequests {
    return Intl.message(
      'Incoming requests',
      name: 'incomingRequests',
      desc: '',
      args: [],
    );
  }

  /// `Outgoing requests`
  String get outgoingRequests {
    return Intl.message(
      'Outgoing requests',
      name: 'outgoingRequests',
      desc: '',
      args: [],
    );
  }

  /// `Friend request sent to {profileName}.`
  String friendRequestSent(Object profileName) {
    return Intl.message(
      'Friend request sent to $profileName.',
      name: 'friendRequestSent',
      desc: '',
      args: [profileName],
    );
  }

  /// `Add friends`
  String get addFriends {
    return Intl.message('Add friends', name: 'addFriends', desc: '', args: []);
  }

  /// `Refresh`
  String get refresh {
    return Intl.message('Refresh', name: 'refresh', desc: '', args: []);
  }

  /// `Full name or profile ID`
  String get searchProfileHint {
    return Intl.message(
      'Full name or profile ID',
      name: 'searchProfileHint',
      desc: '',
      args: [],
    );
  }

  /// `Profiles appear only after you enter a full name or exact profile ID.`
  String get searchProfileDescription {
    return Intl.message(
      'Profiles appear only after you enter a full name or exact profile ID.',
      name: 'searchProfileDescription',
      desc: '',
      args: [],
    );
  }

  /// `Enable social features first to search for friends.`
  String get enableSocialFeaturesToSearch {
    return Intl.message(
      'Enable social features first to search for friends.',
      name: 'enableSocialFeaturesToSearch',
      desc: '',
      args: [],
    );
  }

  /// `No available profiles to add right now.`
  String get noAvailableProfiles {
    return Intl.message(
      'No available profiles to add right now.',
      name: 'noAvailableProfiles',
      desc: '',
      args: [],
    );
  }

  /// `No profiles found for your query.`
  String get noProfilesFound {
    return Intl.message(
      'No profiles found for your query.',
      name: 'noProfilesFound',
      desc: '',
      args: [],
    );
  }

  /// `Request`
  String get request {
    return Intl.message('Request', name: 'request', desc: '', args: []);
  }

  /// `Set your local profile name first.`
  String get setLocalProfileNameFirst {
    return Intl.message(
      'Set your local profile name first.',
      name: 'setLocalProfileNameFirst',
      desc: '',
      args: [],
    );
  }

  /// `You`
  String get you {
    return Intl.message('You', name: 'you', desc: '', args: []);
  }

  /// `Task basics`
  String get taskBasics {
    return Intl.message('Task basics', name: 'taskBasics', desc: '', args: []);
  }

  /// `Set the title and a short description for everyone.`
  String get taskBasicsDescription {
    return Intl.message(
      'Set the title and a short description for everyone.',
      name: 'taskBasicsDescription',
      desc: '',
      args: [],
    );
  }

  /// `Enter the title`
  String get sharedTaskTitleHint {
    return Intl.message(
      'Enter the title',
      name: 'sharedTaskTitleHint',
      desc: '',
      args: [],
    );
  }

  /// `Add context, expected result, or notes for the team.`
  String get sharedTaskDescriptionHint {
    return Intl.message(
      'Add context, expected result, or notes for the team.',
      name: 'sharedTaskDescriptionHint',
      desc: '',
      args: [],
    );
  }

  /// `Deadline`
  String get deadlineTitle {
    return Intl.message('Deadline', name: 'deadlineTitle', desc: '', args: []);
  }

  /// `Pick when this shared task should happen.`
  String get sharedTaskDeadlineDescription {
    return Intl.message(
      'Pick when this shared task should happen.',
      name: 'sharedTaskDeadlineDescription',
      desc: '',
      args: [],
    );
  }

  /// `Scheduled for {date}`
  String scheduledForDate(Object date) {
    return Intl.message(
      'Scheduled for $date',
      name: 'scheduledForDate',
      desc: '',
      args: [date],
    );
  }

  /// `Participants`
  String get participants {
    return Intl.message(
      'Participants',
      name: 'participants',
      desc: '',
      args: [],
    );
  }

  /// `Invite teammates now. Edit access can be granted later by the owner.`
  String get sharedTaskParticipantsDescription {
    return Intl.message(
      'Invite teammates now. Edit access can be granted later by the owner.',
      name: 'sharedTaskParticipantsDescription',
      desc: '',
      args: [],
    );
  }

  /// `{profileName} (owner)`
  String nameOwner(Object profileName) {
    return Intl.message(
      '$profileName (owner)',
      name: 'nameOwner',
      desc: '',
      args: [profileName],
    );
  }

  /// `By default only the owner can edit the task. After creation, the owner can grant edit access to selected participants from the task details page.`
  String get ownerEditDefaultDescription {
    return Intl.message(
      'By default only the owner can edit the task. After creation, the owner can grant edit access to selected participants from the task details page.',
      name: 'ownerEditDefaultDescription',
      desc: '',
      args: [],
    );
  }

  /// `Initial todo flow`
  String get initialTodoFlow {
    return Intl.message(
      'Initial todo flow',
      name: 'initialTodoFlow',
      desc: '',
      args: [],
    );
  }

  /// `Seed the task with the first items your team should do.`
  String get initialTodoFlowDescription {
    return Intl.message(
      'Seed the task with the first items your team should do.',
      name: 'initialTodoFlowDescription',
      desc: '',
      args: [],
    );
  }

  /// `Todo title`
  String get todoTitle {
    return Intl.message('Todo title', name: 'todoTitle', desc: '', args: []);
  }

  /// `Prepare first mockup review`
  String get firstTodoHint {
    return Intl.message(
      'Prepare first mockup review',
      name: 'firstTodoHint',
      desc: '',
      args: [],
    );
  }

  /// `Assign this new todo to`
  String get assignNewTodoTo {
    return Intl.message(
      'Assign this new todo to',
      name: 'assignNewTodoTo',
      desc: '',
      args: [],
    );
  }

  /// `Write the first todo and pick who should own it.`
  String get firstTodoPrompt {
    return Intl.message(
      'Write the first todo and pick who should own it.',
      name: 'firstTodoPrompt',
      desc: '',
      args: [],
    );
  }

  /// `This todo will be assigned to {name}.`
  String todoAssignedTo(Object name) {
    return Intl.message(
      'This todo will be assigned to $name.',
      name: 'todoAssignedTo',
      desc: '',
      args: [name],
    );
  }

  /// `Add at least one todo before creating the shared task.`
  String get addAtLeastOneSharedTodo {
    return Intl.message(
      'Add at least one todo before creating the shared task.',
      name: 'addAtLeastOneSharedTodo',
      desc: '',
      args: [],
    );
  }

  /// `Assigned to {name}`
  String assignedTo(Object name) {
    return Intl.message(
      'Assigned to $name',
      name: 'assignedTo',
      desc: '',
      args: [name],
    );
  }

  /// `Remove todo`
  String get removeTodo {
    return Intl.message('Remove todo', name: 'removeTodo', desc: '', args: []);
  }

  /// `Create shared task`
  String get createSharedTask {
    return Intl.message(
      'Create shared task',
      name: 'createSharedTask',
      desc: '',
      args: [],
    );
  }

  /// `Only the owner can delete this shared task.`
  String get onlyOwnerCanDeleteSharedTask {
    return Intl.message(
      'Only the owner can delete this shared task.',
      name: 'onlyOwnerCanDeleteSharedTask',
      desc: '',
      args: [],
    );
  }

  /// `Delete shared task`
  String get deleteSharedTask {
    return Intl.message(
      'Delete shared task',
      name: 'deleteSharedTask',
      desc: '',
      args: [],
    );
  }

  /// `Delete "{title}" for all participants? This action cannot be undone.`
  String deleteSharedTaskConfirmation(Object title) {
    return Intl.message(
      'Delete "$title" for all participants? This action cannot be undone.',
      name: 'deleteSharedTaskConfirmation',
      desc: '',
      args: [title],
    );
  }

  /// `Shared task deleted.`
  String get sharedTaskDeleted {
    return Intl.message(
      'Shared task deleted.',
      name: 'sharedTaskDeleted',
      desc: '',
      args: [],
    );
  }

  /// `No shared tasks yet`
  String get noSharedTasksYet {
    return Intl.message(
      'No shared tasks yet',
      name: 'noSharedTasksYet',
      desc: '',
      args: [],
    );
  }

  /// `Create the first collaborative task and assign todos to your friends from the workspace buttons above.`
  String get noSharedTasksDescription {
    return Intl.message(
      'Create the first collaborative task and assign todos to your friends from the workspace buttons above.',
      name: 'noSharedTasksDescription',
      desc: '',
      args: [],
    );
  }

  /// `{completed}/{total} done`
  String todosDone(Object completed, Object total) {
    return Intl.message(
      '$completed/$total done',
      name: 'todosDone',
      desc: '',
      args: [completed, total],
    );
  }

  /// `This local profile is not connected to social features yet.`
  String get socialFeaturesProfileDisconnectedTitle {
    return Intl.message(
      'This local profile is not connected to social features yet.',
      name: 'socialFeaturesProfileDisconnectedTitle',
      desc: '',
      args: [],
    );
  }

  /// `Connect it once to create shared tasks, add friends, and sync collaboration between devices.`
  String get socialFeaturesSharedTasksDescription {
    return Intl.message(
      'Connect it once to create shared tasks, add friends, and sync collaboration between devices.',
      name: 'socialFeaturesSharedTasksDescription',
      desc: '',
      args: [],
    );
  }

  /// `New shared task`
  String get newSharedTask {
    return Intl.message(
      'New shared task',
      name: 'newSharedTask',
      desc: '',
      args: [],
    );
  }

  /// `Enable social features to open shared task details.`
  String get enableSocialFeaturesForSharedTaskDetails {
    return Intl.message(
      'Enable social features to open shared task details.',
      name: 'enableSocialFeaturesForSharedTaskDetails',
      desc: '',
      args: [],
    );
  }

  /// `This shared task is no longer available for your profile.`
  String get sharedTaskUnavailable {
    return Intl.message(
      'This shared task is no longer available for your profile.',
      name: 'sharedTaskUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Shared task notifications turned off.`
  String get sharedTaskNotificationsOff {
    return Intl.message(
      'Shared task notifications turned off.',
      name: 'sharedTaskNotificationsOff',
      desc: '',
      args: [],
    );
  }

  /// `Shared task notifications updated.`
  String get sharedTaskNotificationsUpdated {
    return Intl.message(
      'Shared task notifications updated.',
      name: 'sharedTaskNotificationsUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Only the owner, approved editors, or the assigned teammate can update this todo.`
  String get todoUpdatePermissionDenied {
    return Intl.message(
      'Only the owner, approved editors, or the assigned teammate can update this todo.',
      name: 'todoUpdatePermissionDenied',
      desc: '',
      args: [],
    );
  }

  /// `Only the owner or approved editors can change this task.`
  String get taskEditPermissionDenied {
    return Intl.message(
      'Only the owner or approved editors can change this task.',
      name: 'taskEditPermissionDenied',
      desc: '',
      args: [],
    );
  }

  /// `Reassign todo`
  String get reassignTodo {
    return Intl.message(
      'Reassign todo',
      name: 'reassignTodo',
      desc: '',
      args: [],
    );
  }

  /// `Only the task owner can manage editing access.`
  String get manageEditAccessOwnerOnly {
    return Intl.message(
      'Only the task owner can manage editing access.',
      name: 'manageEditAccessOwnerOnly',
      desc: '',
      args: [],
    );
  }

  /// `Editing access`
  String get editingAccess {
    return Intl.message(
      'Editing access',
      name: 'editingAccess',
      desc: '',
      args: [],
    );
  }

  /// `Only the owner and approved editors can change the task, add todos, or reassign work. Assigned teammates can still complete their own todos.`
  String get editingAccessDescription {
    return Intl.message(
      'Only the owner and approved editors can change the task, add todos, or reassign work. Assigned teammates can still complete their own todos.',
      name: 'editingAccessDescription',
      desc: '',
      args: [],
    );
  }

  /// `Can edit this task`
  String get canEditThisTask {
    return Intl.message(
      'Can edit this task',
      name: 'canEditThisTask',
      desc: '',
      args: [],
    );
  }

  /// `Save access`
  String get saveAccess {
    return Intl.message('Save access', name: 'saveAccess', desc: '', args: []);
  }

  /// `Editing access updated.`
  String get editingAccessUpdated {
    return Intl.message(
      'Editing access updated.',
      name: 'editingAccessUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Only the task owner can edit participants.`
  String get editParticipantsOwnerOnly {
    return Intl.message(
      'Only the task owner can edit participants.',
      name: 'editParticipantsOwnerOnly',
      desc: '',
      args: [],
    );
  }

  /// `Task participants`
  String get taskParticipants {
    return Intl.message(
      'Task participants',
      name: 'taskParticipants',
      desc: '',
      args: [],
    );
  }

  /// `Save participants`
  String get saveParticipants {
    return Intl.message(
      'Save participants',
      name: 'saveParticipants',
      desc: '',
      args: [],
    );
  }

  /// `Edit shared task`
  String get editSharedTask {
    return Intl.message(
      'Edit shared task',
      name: 'editSharedTask',
      desc: '',
      args: [],
    );
  }

  /// `Shared task updated.`
  String get sharedTaskUpdated {
    return Intl.message(
      'Shared task updated.',
      name: 'sharedTaskUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Save changes`
  String get saveChanges {
    return Intl.message(
      'Save changes',
      name: 'saveChanges',
      desc: '',
      args: [],
    );
  }

  /// `Add todo item`
  String get addTodoItem {
    return Intl.message(
      'Add todo item',
      name: 'addTodoItem',
      desc: '',
      args: [],
    );
  }

  /// `Create the next actionable step and assign it to a participant right away.`
  String get addTodoItemDescription {
    return Intl.message(
      'Create the next actionable step and assign it to a participant right away.',
      name: 'addTodoItemDescription',
      desc: '',
      args: [],
    );
  }

  /// `Todo content`
  String get todoContent {
    return Intl.message(
      'Todo content',
      name: 'todoContent',
      desc: '',
      args: [],
    );
  }

  /// `Write a short and clear task title.`
  String get todoContentDescription {
    return Intl.message(
      'Write a short and clear task title.',
      name: 'todoContentDescription',
      desc: '',
      args: [],
    );
  }

  /// `Prepare QA checklist for release`
  String get todoTitleHintQa {
    return Intl.message(
      'Prepare QA checklist for release',
      name: 'todoTitleHintQa',
      desc: '',
      args: [],
    );
  }

  /// `Assign to`
  String get assignTo {
    return Intl.message('Assign to', name: 'assignTo', desc: '', args: []);
  }

  /// `Pick who should own this todo inside the shared task.`
  String get assignTodoDescription {
    return Intl.message(
      'Pick who should own this todo inside the shared task.',
      name: 'assignTodoDescription',
      desc: '',
      args: [],
    );
  }

  /// `"{title}" will be assigned to {name}.`
  String titledTodoAssignedTo(Object title, Object name) {
    return Intl.message(
      '"$title" will be assigned to $name.',
      name: 'titledTodoAssignedTo',
      desc: '',
      args: [title, name],
    );
  }

  /// `New todo added.`
  String get newTodoAdded {
    return Intl.message(
      'New todo added.',
      name: 'newTodoAdded',
      desc: '',
      args: [],
    );
  }

  /// `Shared task`
  String get sharedTask {
    return Intl.message('Shared task', name: 'sharedTask', desc: '', args: []);
  }

  /// `Manage participants`
  String get manageParticipants {
    return Intl.message(
      'Manage participants',
      name: 'manageParticipants',
      desc: '',
      args: [],
    );
  }

  /// `This task does not have additional notes yet.`
  String get noAdditionalNotes {
    return Intl.message(
      'This task does not have additional notes yet.',
      name: 'noAdditionalNotes',
      desc: '',
      args: [],
    );
  }

  /// `You can keep this one lightweight, or use shared todos below to coordinate the work.`
  String get lightweightTaskHint {
    return Intl.message(
      'You can keep this one lightweight, or use shared todos below to coordinate the work.',
      name: 'lightweightTaskHint',
      desc: '',
      args: [],
    );
  }

  /// `Todo flow`
  String get todoFlow {
    return Intl.message('Todo flow', name: 'todoFlow', desc: '', args: []);
  }

  /// `New items can be assigned to any participant in the shared task, and assignees can mark their own todos as done.`
  String get todoFlowDescription {
    return Intl.message(
      'New items can be assigned to any participant in the shared task, and assignees can mark their own todos as done.',
      name: 'todoFlowDescription',
      desc: '',
      args: [],
    );
  }

  /// `Leave shared task`
  String get leaveSharedTask {
    return Intl.message(
      'Leave shared task',
      name: 'leaveSharedTask',
      desc: '',
      args: [],
    );
  }

  /// `Leave "{title}"? Any todos assigned to you will be reassigned to the task owner.`
  String leaveSharedTaskConfirmation(Object title) {
    return Intl.message(
      'Leave "$title"? Any todos assigned to you will be reassigned to the task owner.',
      name: 'leaveSharedTaskConfirmation',
      desc: '',
      args: [title],
    );
  }

  /// `Leave`
  String get leave {
    return Intl.message('Leave', name: 'leave', desc: '', args: []);
  }

  /// `You left the shared task.`
  String get sharedTaskLeft {
    return Intl.message(
      'You left the shared task.',
      name: 'sharedTaskLeft',
      desc: '',
      args: [],
    );
  }

  /// `Privacy`
  String get privacy {
    return Intl.message('Privacy', name: 'privacy', desc: '', args: []);
  }

  /// `Terms of use`
  String get terms {
    return Intl.message('Terms of use', name: 'terms', desc: '', args: []);
  }

  /// `Legal`
  String get legal {
    return Intl.message('Legal', name: 'legal', desc: '', args: []);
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
