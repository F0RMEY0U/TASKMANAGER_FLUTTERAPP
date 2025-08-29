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

  static String m0(days, dayWord) => "Overdue by ${days} ${dayWord}";

  static String m1(days, dayWord) => "${days} ${dayWord}";

  static String m2(hours, hourWord) => "${hours} ${hourWord}";

  static String m3(completed, total) => "${completed}/${total} tasks completed";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addAtLeastOneTodo": MessageLookupByLibrary.simpleMessage(
      "Add at least one to-do item",
    ),
    "addEvent": MessageLookupByLibrary.simpleMessage("Add Event"),
    "addNotesPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Add notes to the task",
    ),
    "addTask": MessageLookupByLibrary.simpleMessage("Add Task"),
    "addTodo": MessageLookupByLibrary.simpleMessage("Add"),
    "appLanguage": MessageLookupByLibrary.simpleMessage("Language"),
    "april": MessageLookupByLibrary.simpleMessage("April"),
    "august": MessageLookupByLibrary.simpleMessage("August"),
    "autoThemeChange": MessageLookupByLibrary.simpleMessage("Auto-night mode"),
    "calendar": MessageLookupByLibrary.simpleMessage("Calendar"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cannotDeleteLastTodo": MessageLookupByLibrary.simpleMessage(
      "Cannot delete the last to-do item",
    ),
    "completed": MessageLookupByLibrary.simpleMessage("Completed"),
    "completedTasks": MessageLookupByLibrary.simpleMessage("Completed:"),
    "confirmDeleteTask": MessageLookupByLibrary.simpleMessage(
      "Do you want to delete this task?",
    ),
    "createTask": MessageLookupByLibrary.simpleMessage("Create Task"),
    "createTaskButton": MessageLookupByLibrary.simpleMessage("Create Task"),
    "customColor": MessageLookupByLibrary.simpleMessage("Custom"),
    "daily": MessageLookupByLibrary.simpleMessage("Daily"),
    "darkTheme": MessageLookupByLibrary.simpleMessage("Dark Theme"),
    "darkThemeOffTime": MessageLookupByLibrary.simpleMessage("To"),
    "darkThemeOnTime": MessageLookupByLibrary.simpleMessage("From"),
    "date": MessageLookupByLibrary.simpleMessage("Date"),
    "dateAndTime": MessageLookupByLibrary.simpleMessage("Date and Time"),
    "day": MessageLookupByLibrary.simpleMessage("day"),
    "days": MessageLookupByLibrary.simpleMessage("days"),
    "days_plural": MessageLookupByLibrary.simpleMessage("days"),
    "december": MessageLookupByLibrary.simpleMessage("December"),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteAllTasks": MessageLookupByLibrary.simpleMessage("Remove all tasks?"),
    "deleteTask": MessageLookupByLibrary.simpleMessage("Delete Task?"),
    "description": MessageLookupByLibrary.simpleMessage("Description"),
    "design": MessageLookupByLibrary.simpleMessage("Design"),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "editTask": MessageLookupByLibrary.simpleMessage("Edit Task"),
    "editTaskPlaceholder": MessageLookupByLibrary.simpleMessage("Task name"),
    "english": MessageLookupByLibrary.simpleMessage("English"),
    "enterTaskName": MessageLookupByLibrary.simpleMessage("Enter task name"),
    "errorCreatingTask": MessageLookupByLibrary.simpleMessage(
      "Error creating task",
    ),
    "eventName": MessageLookupByLibrary.simpleMessage("Title"),
    "events": MessageLookupByLibrary.simpleMessage("Events"),
    "february": MessageLookupByLibrary.simpleMessage("February"),
    "hour": MessageLookupByLibrary.simpleMessage("hour"),
    "hours": MessageLookupByLibrary.simpleMessage("hours"),
    "hours_plural": MessageLookupByLibrary.simpleMessage("hours"),
    "imageSelected": MessageLookupByLibrary.simpleMessage("Image Selected"),
    "inProgress": MessageLookupByLibrary.simpleMessage("In Progress"),
    "incomplete": MessageLookupByLibrary.simpleMessage("Incomplete"),
    "january": MessageLookupByLibrary.simpleMessage("January"),
    "july": MessageLookupByLibrary.simpleMessage("July"),
    "june": MessageLookupByLibrary.simpleMessage("June"),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "lessThanAnHour": MessageLookupByLibrary.simpleMessage("Less than an hour"),
    "localeName": MessageLookupByLibrary.simpleMessage("English"),
    "march": MessageLookupByLibrary.simpleMessage("March"),
    "markAsCompleted": MessageLookupByLibrary.simpleMessage(
      "Mark as Completed",
    ),
    "may": MessageLookupByLibrary.simpleMessage("May"),
    "monthly": MessageLookupByLibrary.simpleMessage("Monthly"),
    "never": MessageLookupByLibrary.simpleMessage("Never"),
    "newTodo": MessageLookupByLibrary.simpleMessage("New Item"),
    "newTodoPlaceholder": MessageLookupByLibrary.simpleMessage("Enter text"),
    "noEvents": MessageLookupByLibrary.simpleMessage("No events yet"),
    "noNotes": MessageLookupByLibrary.simpleMessage("No notes"),
    "noTasks": MessageLookupByLibrary.simpleMessage("No tasks yet"),
    "notes": MessageLookupByLibrary.simpleMessage("Notes"),
    "notification": MessageLookupByLibrary.simpleMessage("Notification"),
    "notificationSettings": MessageLookupByLibrary.simpleMessage(
      "Notification Settings",
    ),
    "november": MessageLookupByLibrary.simpleMessage("November"),
    "october": MessageLookupByLibrary.simpleMessage("October"),
    "overdue": MessageLookupByLibrary.simpleMessage("Overdue"),
    "overdueBy": m0,
    "remainingDays": m1,
    "remainingHours": m2,
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "repeatSettings": MessageLookupByLibrary.simpleMessage("Repeat Settings"),
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "russian": MessageLookupByLibrary.simpleMessage("Russian"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "selectBackgroundImage": MessageLookupByLibrary.simpleMessage(
      "Select Image",
    ),
    "september": MessageLookupByLibrary.simpleMessage("September"),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "taskName": MessageLookupByLibrary.simpleMessage("Title"),
    "taskNamePlaceholder": MessageLookupByLibrary.simpleMessage("Task name"),
    "taskProgress": MessageLookupByLibrary.simpleMessage("Task Progress"),
    "tasks": MessageLookupByLibrary.simpleMessage("Tasks"),
    "tasksCompleted": m3,
    "time": MessageLookupByLibrary.simpleMessage("Time"),
    "today": MessageLookupByLibrary.simpleMessage("Today"),
    "todoList": MessageLookupByLibrary.simpleMessage("To-Do List"),
    "ukrainian": MessageLookupByLibrary.simpleMessage("Ukrainian"),
    "weekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "yearly": MessageLookupByLibrary.simpleMessage("Annually"),
  };
}
