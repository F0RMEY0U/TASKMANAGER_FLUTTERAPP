// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(count) => "Every";

  static String m1(days, dayWord) => "Overdue by ${days} ${dayWord}";

  static String m2(days, dayWord) => "${days} ${dayWord}";

  static String m3(hours, hourWord) => "${hours} ${hourWord}";

  static String m4(count) => "${Intl.plural(count, one: 'day', other: 'days')}";

  static String m5(interval) =>
      "Repeats every ${Intl.plural(interval, one: 'day', other: '${interval} days')}.";

  static String m6(count) =>
      "${Intl.plural(count, one: 'month', other: 'months')}";

  static String m7(interval) =>
      "Repeats every ${Intl.plural(interval, one: 'month', other: '${interval} months')}.";

  static String m8(count) =>
      "${Intl.plural(count, one: 'week', other: 'weeks')}";

  static String m9(interval, days) =>
      "Repeats every ${Intl.plural(interval, one: 'week', other: '${interval} weeks')} on ${days}.";

  static String m10(count) =>
      "${Intl.plural(count, one: 'year', other: 'years')}";

  static String m11(interval) =>
      "Repeats every ${Intl.plural(interval, one: 'year', other: '${interval} years')}.";

  static String m12(completed, total) =>
      "${completed}/${total} tasks completed";

  static String m13(value, translatedUnit) =>
      "${value} ${translatedUnit} before";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addAtLeastOneTodo": MessageLookupByLibrary.simpleMessage(
      "Add at least one to-do item",
    ),
    "addEvent": MessageLookupByLibrary.simpleMessage("Add Event"),
    "addEventErr": MessageLookupByLibrary.simpleMessage(
      "Unable to create event",
    ),
    "addEventPastDate": MessageLookupByLibrary.simpleMessage(
      "You cannot create events for past dates",
    ),
    "addNotesPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Add notes to the task",
    ),
    "addTask": MessageLookupByLibrary.simpleMessage("Add Task"),
    "addTaskErr": MessageLookupByLibrary.simpleMessage("Unable to create task"),
    "addTaskPastDate": MessageLookupByLibrary.simpleMessage(
      "You cannot create tasks for past dates",
    ),
    "addTodo": MessageLookupByLibrary.simpleMessage("Add"),
    "allEvents": MessageLookupByLibrary.simpleMessage("All Events"),
    "appLanguage": MessageLookupByLibrary.simpleMessage("Language"),
    "april": MessageLookupByLibrary.simpleMessage("April"),
    "august": MessageLookupByLibrary.simpleMessage("August"),
    "autoThemeChange": MessageLookupByLibrary.simpleMessage("Auto-night mode"),
    "backgroundImage": MessageLookupByLibrary.simpleMessage("Background Image"),
    "calendar": MessageLookupByLibrary.simpleMessage("Calendar"),
    "calendarApril": MessageLookupByLibrary.simpleMessage("April"),
    "calendarAugust": MessageLookupByLibrary.simpleMessage("August"),
    "calendarDecember": MessageLookupByLibrary.simpleMessage("December"),
    "calendarFebruary": MessageLookupByLibrary.simpleMessage("February"),
    "calendarJanuary": MessageLookupByLibrary.simpleMessage("January"),
    "calendarJuly": MessageLookupByLibrary.simpleMessage("July"),
    "calendarJune": MessageLookupByLibrary.simpleMessage("June"),
    "calendarMarch": MessageLookupByLibrary.simpleMessage("March"),
    "calendarMay": MessageLookupByLibrary.simpleMessage("May"),
    "calendarNovember": MessageLookupByLibrary.simpleMessage("November"),
    "calendarOctober": MessageLookupByLibrary.simpleMessage("October"),
    "calendarSeptember": MessageLookupByLibrary.simpleMessage("September"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cannotDeleteLastTodo": MessageLookupByLibrary.simpleMessage(
      "Cannot delete the last to-do item",
    ),
    "changeBackground": MessageLookupByLibrary.simpleMessage(
      "Change background",
    ),
    "changeColor": MessageLookupByLibrary.simpleMessage("Change color"),
    "changeNotifications": MessageLookupByLibrary.simpleMessage(
      "Change notifications",
    ),
    "chooseColor": MessageLookupByLibrary.simpleMessage("Choose color"),
    "chooseDate": MessageLookupByLibrary.simpleMessage("Choose a date"),
    "colorAndBackground": MessageLookupByLibrary.simpleMessage(
      "Color and background",
    ),
    "completed": MessageLookupByLibrary.simpleMessage("Completed"),
    "completedTask": MessageLookupByLibrary.simpleMessage(
      "You\'ve completed the task",
    ),
    "completedTasks": MessageLookupByLibrary.simpleMessage("Completed:"),
    "confirmDeleteEvent": MessageLookupByLibrary.simpleMessage(
      "Do you want to delete this event?",
    ),
    "confirmDeleteTask": MessageLookupByLibrary.simpleMessage(
      "Do you want to delete this task?",
    ),
    "congrats": MessageLookupByLibrary.simpleMessage("Congratulations!"),
    "continueReward": MessageLookupByLibrary.simpleMessage("Continue"),
    "createEventButton": MessageLookupByLibrary.simpleMessage("Create Event"),
    "createTask": MessageLookupByLibrary.simpleMessage("Create Task"),
    "createTaskButton": MessageLookupByLibrary.simpleMessage("Create Task"),
    "custom": MessageLookupByLibrary.simpleMessage("Custom"),
    "daily": MessageLookupByLibrary.simpleMessage("Daily"),
    "darkTheme": MessageLookupByLibrary.simpleMessage("Dark Theme"),
    "darkThemeOffTime": MessageLookupByLibrary.simpleMessage("To"),
    "darkThemeOnTime": MessageLookupByLibrary.simpleMessage("From"),
    "date": MessageLookupByLibrary.simpleMessage("Date"),
    "dateAndTime": MessageLookupByLibrary.simpleMessage("Date and Time"),
    "day": MessageLookupByLibrary.simpleMessage("day"),
    "days": MessageLookupByLibrary.simpleMessage("days"),
    "days_plural": MessageLookupByLibrary.simpleMessage("days"),
    "deadline": MessageLookupByLibrary.simpleMessage("Deadline:"),
    "december": MessageLookupByLibrary.simpleMessage("December"),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteAllEvents": MessageLookupByLibrary.simpleMessage(
      "Remove all events?",
    ),
    "deleteAllTasks": MessageLookupByLibrary.simpleMessage("Remove all tasks?"),
    "deleteEvent": MessageLookupByLibrary.simpleMessage("Delete Event"),
    "deleteImage": MessageLookupByLibrary.simpleMessage("Delete image"),
    "deleteTask": MessageLookupByLibrary.simpleMessage("Delete Task"),
    "description": MessageLookupByLibrary.simpleMessage("Description"),
    "design": MessageLookupByLibrary.simpleMessage("Design"),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "durationRepeat": MessageLookupByLibrary.simpleMessage("Duration"),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "editTask": MessageLookupByLibrary.simpleMessage("Edit Task"),
    "editTaskPlaceholder": MessageLookupByLibrary.simpleMessage("Task name"),
    "endDate": MessageLookupByLibrary.simpleMessage("End date"),
    "endTime": MessageLookupByLibrary.simpleMessage("End"),
    "endTimeCondition": MessageLookupByLibrary.simpleMessage(
      "The end time cannot be earlier than the start time",
    ),
    "english": MessageLookupByLibrary.simpleMessage("English"),
    "enterTaskName": MessageLookupByLibrary.simpleMessage("Enter task name"),
    "errorCreatingTask": MessageLookupByLibrary.simpleMessage(
      "Error creating task",
    ),
    "event": MessageLookupByLibrary.simpleMessage("Event"),
    "eventAdded": MessageLookupByLibrary.simpleMessage("Event added!"),
    "eventDate": MessageLookupByLibrary.simpleMessage("at"),
    "eventEnded": MessageLookupByLibrary.simpleMessage("Ended"),
    "eventName": MessageLookupByLibrary.simpleMessage("Title"),
    "eventStarted": MessageLookupByLibrary.simpleMessage("Started"),
    "events": MessageLookupByLibrary.simpleMessage("Events"),
    "every": m0,
    "february": MessageLookupByLibrary.simpleMessage("February"),
    "fifteen_min": MessageLookupByLibrary.simpleMessage("15 minutes before"),
    "friday": MessageLookupByLibrary.simpleMessage("Fri"),
    "fridayOneLetter": MessageLookupByLibrary.simpleMessage("F"),
    "hour": MessageLookupByLibrary.simpleMessage("hour"),
    "hours": MessageLookupByLibrary.simpleMessage("hours"),
    "hours_plural": MessageLookupByLibrary.simpleMessage("hours"),
    "imageSelected": MessageLookupByLibrary.simpleMessage("Image Selected"),
    "inProgress": MessageLookupByLibrary.simpleMessage("In Progress"),
    "incomplete": MessageLookupByLibrary.simpleMessage("Incomplete"),
    "infinity": MessageLookupByLibrary.simpleMessage("Infinity"),
    "january": MessageLookupByLibrary.simpleMessage("January"),
    "july": MessageLookupByLibrary.simpleMessage("July"),
    "june": MessageLookupByLibrary.simpleMessage("June"),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "lessThanAnHour": MessageLookupByLibrary.simpleMessage("<1 hour"),
    "localeName": MessageLookupByLibrary.simpleMessage("English"),
    "march": MessageLookupByLibrary.simpleMessage("March"),
    "markAsCompleted": MessageLookupByLibrary.simpleMessage(
      "Mark as Completed",
    ),
    "may": MessageLookupByLibrary.simpleMessage("May"),
    "monday": MessageLookupByLibrary.simpleMessage("Mon"),
    "mondayOneLetter": MessageLookupByLibrary.simpleMessage("M"),
    "monthly": MessageLookupByLibrary.simpleMessage("Monthly"),
    "never": MessageLookupByLibrary.simpleMessage("Never"),
    "newImage": MessageLookupByLibrary.simpleMessage("Choose new image"),
    "newTodo": MessageLookupByLibrary.simpleMessage("New Item"),
    "newTodoPlaceholder": MessageLookupByLibrary.simpleMessage("Enter text"),
    "noColor": MessageLookupByLibrary.simpleMessage("No Color"),
    "noEvents": MessageLookupByLibrary.simpleMessage("No events yet"),
    "noEventsForToday": MessageLookupByLibrary.simpleMessage(
      "No events for today",
    ),
    "noNotes": MessageLookupByLibrary.simpleMessage("No notes"),
    "noRepeat": MessageLookupByLibrary.simpleMessage("Doesn\'t repeat"),
    "noRepeatLabel": MessageLookupByLibrary.simpleMessage("No repeat"),
    "noTasks": MessageLookupByLibrary.simpleMessage("No tasks yet"),
    "notes": MessageLookupByLibrary.simpleMessage("Notes"),
    "notif_days": MessageLookupByLibrary.simpleMessage("days"),
    "notif_hours": MessageLookupByLibrary.simpleMessage("hours"),
    "notif_minutes": MessageLookupByLibrary.simpleMessage("minutes"),
    "notif_weeks": MessageLookupByLibrary.simpleMessage("weeks"),
    "notification": MessageLookupByLibrary.simpleMessage("Notification"),
    "notificationEndTime": MessageLookupByLibrary.simpleMessage("End time"),
    "notificationEventEnded": MessageLookupByLibrary.simpleMessage(
      "Event ended",
    ),
    "notificationEventStarted": MessageLookupByLibrary.simpleMessage(
      "Event started",
    ),
    "notificationEventWillStart": MessageLookupByLibrary.simpleMessage(
      "Event will start",
    ),
    "notificationReminderTitle": MessageLookupByLibrary.simpleMessage(
      "Reminder",
    ),
    "notificationScheduledFor": MessageLookupByLibrary.simpleMessage(
      "Scheduled for",
    ),
    "notificationSettings": MessageLookupByLibrary.simpleMessage(
      "Notification Settings",
    ),
    "notificationStarted": MessageLookupByLibrary.simpleMessage("Started"),
    "notificationTaskOverdue": MessageLookupByLibrary.simpleMessage(
      "Task overdue",
    ),
    "notificationTime": MessageLookupByLibrary.simpleMessage("Time"),
    "notificationTimeToStart": MessageLookupByLibrary.simpleMessage(
      "Time to start",
    ),
    "notificationUrgentReminderTitle": MessageLookupByLibrary.simpleMessage(
      "Urgent Reminder",
    ),
    "november": MessageLookupByLibrary.simpleMessage("November"),
    "october": MessageLookupByLibrary.simpleMessage("October"),
    "offNotifications": MessageLookupByLibrary.simpleMessage(
      "Notifications are off",
    ),
    "ok": MessageLookupByLibrary.simpleMessage("ok"),
    "one_day": MessageLookupByLibrary.simpleMessage("1 day before"),
    "one_hour": MessageLookupByLibrary.simpleMessage("1 hour before"),
    "overdue": MessageLookupByLibrary.simpleMessage("Overdue"),
    "overdueBy": m1,
    "remainingDays": m2,
    "remainingHours": m3,
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "repeatDaily": MessageLookupByLibrary.simpleMessage("Daily"),
    "repeatDailyInterval": m4,
    "repeatDailySummary": m5,
    "repeatMonthly": MessageLookupByLibrary.simpleMessage("Monthly"),
    "repeatMonthlyInterval": m6,
    "repeatMonthlySummary": m7,
    "repeatSettings": MessageLookupByLibrary.simpleMessage("Repeat Settings"),
    "repeatTimes": MessageLookupByLibrary.simpleMessage(
      "Number of repetitions",
    ),
    "repeatWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "repeatWeeklyInterval": m8,
    "repeatWeeklySummary": m9,
    "repeatYearly": MessageLookupByLibrary.simpleMessage("Yearly"),
    "repeatYearlyInterval": m10,
    "repeatYearlySummary": m11,
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "russian": MessageLookupByLibrary.simpleMessage("Russian"),
    "saturday": MessageLookupByLibrary.simpleMessage("Sat"),
    "saturdayOneLetter": MessageLookupByLibrary.simpleMessage("S"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "selectBackgroundImage": MessageLookupByLibrary.simpleMessage(
      "Select Image",
    ),
    "selectTime": MessageLookupByLibrary.simpleMessage("Select time"),
    "september": MessageLookupByLibrary.simpleMessage("September"),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "specifiedTimes": MessageLookupByLibrary.simpleMessage(
      "Specified number of times",
    ),
    "sunday": MessageLookupByLibrary.simpleMessage("Sun"),
    "sundayOneLetter": MessageLookupByLibrary.simpleMessage("S"),
    "taskName": MessageLookupByLibrary.simpleMessage("Title"),
    "taskNamePlaceholder": MessageLookupByLibrary.simpleMessage("Task name"),
    "taskProgress": MessageLookupByLibrary.simpleMessage("Task Progress"),
    "tasks": MessageLookupByLibrary.simpleMessage("Tasks"),
    "tasksCompleted": m12,
    "thirty_min": MessageLookupByLibrary.simpleMessage("30 minutes before"),
    "thursday": MessageLookupByLibrary.simpleMessage("Thu"),
    "thursdayOneLetter": MessageLookupByLibrary.simpleMessage("T"),
    "time": MessageLookupByLibrary.simpleMessage("Time"),
    "today": MessageLookupByLibrary.simpleMessage("Today"),
    "todoList": MessageLookupByLibrary.simpleMessage("To-Do List"),
    "translatedUnit": m13,
    "tuesday": MessageLookupByLibrary.simpleMessage("Tue"),
    "tuesdayOneLetter": MessageLookupByLibrary.simpleMessage("T"),
    "turnOnNotifications": MessageLookupByLibrary.simpleMessage(
      "Enable notifications",
    ),
    "ukrainian": MessageLookupByLibrary.simpleMessage("Ukrainian"),
    "until": MessageLookupByLibrary.simpleMessage("Until"),
    "wednesday": MessageLookupByLibrary.simpleMessage("Wed"),
    "wednesdayOneLetter": MessageLookupByLibrary.simpleMessage("W"),
    "weekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "yearly": MessageLookupByLibrary.simpleMessage("Annually"),
  };
}
