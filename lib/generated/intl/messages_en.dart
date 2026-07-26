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

  static String m2(nameForUser) => "Owner: ${nameForUser}";

  static String m3(days, dayWord) => "${days} ${dayWord}";

  static String m4(hours, hourWord) => "${hours} ${hourWord}";

  static String m5(friendsLength, tasksLength) =>
      "Friends: ${friendsLength} - Shared tasks: ${tasksLength}";

  static String m6(profileName) =>
      "Remove ${profileName} from your friends list?";

  static String m7(count) => "${Intl.plural(count, one: 'day', other: 'days')}";

  static String m8(interval) =>
      "Repeats every ${Intl.plural(interval, one: 'day', other: '${interval} days')}.";

  static String m9(count) =>
      "${Intl.plural(count, one: 'month', other: 'months')}";

  static String m10(interval) =>
      "Repeats every ${Intl.plural(interval, one: 'month', other: '${interval} months')}.";

  static String m11(count) =>
      "${Intl.plural(count, one: 'week', other: 'weeks')}";

  static String m12(interval, days) =>
      "Repeats every ${Intl.plural(interval, one: 'week', other: '${interval} weeks')} on ${days}.";

  static String m13(count) =>
      "${Intl.plural(count, one: 'year', other: 'years')}";

  static String m14(interval) =>
      "Repeats every ${Intl.plural(interval, one: 'year', other: '${interval} years')}.";

  static String m15(completed, total) =>
      "Completed ${completed} of ${total} tasks";

  static String m16(ProfileName) => "${ProfileName} is now your friend.";

  static String m17(completed, total) =>
      "${completed}/${total} tasks completed";

  static String m18(value, translatedUnit) =>
      "${value} ${translatedUnit} before";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "account": MessageLookupByLibrary.simpleMessage("Account"),
    "activeLabel": MessageLookupByLibrary.simpleMessage("Active"),
    "adLoad": MessageLookupByLibrary.simpleMessage(
      "The ad is still loading, please try again in a second",
    ),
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
    "addPass": MessageLookupByLibrary.simpleMessage(
      "Password has been added to this account.",
    ),
    "addTask": MessageLookupByLibrary.simpleMessage("Add Task"),
    "addTaskErr": MessageLookupByLibrary.simpleMessage("Unable to create task"),
    "addTaskPastDate": MessageLookupByLibrary.simpleMessage(
      "You cannot create tasks for past dates",
    ),
    "addTodo": MessageLookupByLibrary.simpleMessage("Add"),
    "allEvents": MessageLookupByLibrary.simpleMessage("All Events"),
    "alreadyInUse": MessageLookupByLibrary.simpleMessage(
      "This email is already connected to another account.",
    ),
    "analyticsTitle": MessageLookupByLibrary.simpleMessage("Analytics"),
    "appLanguage": MessageLookupByLibrary.simpleMessage("Language"),
    "appearance": MessageLookupByLibrary.simpleMessage("Appearance"),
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
    "canEdit": MessageLookupByLibrary.simpleMessage("Editor"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cannotDeleteLastTodo": MessageLookupByLibrary.simpleMessage(
      "Cannot delete the last to-do item",
    ),
    "carousel": MessageLookupByLibrary.simpleMessage("Carousel"),
    "changeAvatar": MessageLookupByLibrary.simpleMessage("Change avatar"),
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
    "completedChartHint": MessageLookupByLibrary.simpleMessage(
      "The chart shows which weekdays had the most completed tasks.",
    ),
    "completedChartTitle": MessageLookupByLibrary.simpleMessage(
      "Completed tasks chart",
    ),
    "completedTask": MessageLookupByLibrary.simpleMessage(
      "You\'ve completed the task",
    ),
    "completedTasks": MessageLookupByLibrary.simpleMessage("Completed"),
    "confirmDeleteEvent": MessageLookupByLibrary.simpleMessage(
      "Do you want to delete this event?",
    ),
    "confirmDeleteTask": MessageLookupByLibrary.simpleMessage(
      "Do you want to delete this task?",
    ),
    "confirmPassword": MessageLookupByLibrary.simpleMessage("Confirm password"),
    "congrats": MessageLookupByLibrary.simpleMessage("Congratulations!"),
    "continueButton": MessageLookupByLibrary.simpleMessage("Continue"),
    "continueGoogle": MessageLookupByLibrary.simpleMessage(
      "Continue with Google",
    ),
    "continueReward": MessageLookupByLibrary.simpleMessage("Continue"),
    "createAccount": MessageLookupByLibrary.simpleMessage("Create account"),
    "createAccountSubtitle": MessageLookupByLibrary.simpleMessage(
      "Your current local profile and tasks on this device will be used as the initial state for the new account.(if they exist)",
    ),
    "createEventButton": MessageLookupByLibrary.simpleMessage("Create Event"),
    "createFirst": MessageLookupByLibrary.simpleMessage(
      "Create your profile first.",
    ),
    "createProfile": MessageLookupByLibrary.simpleMessage("Create"),
    "createTask": MessageLookupByLibrary.simpleMessage("Create Task"),
    "createTaskButton": MessageLookupByLibrary.simpleMessage("Create Task"),
    "custom": MessageLookupByLibrary.simpleMessage("Custom"),
    "daily": MessageLookupByLibrary.simpleMessage("Daily"),
    "darkTheme": MessageLookupByLibrary.simpleMessage("Dark Theme"),
    "darkThemeOffTime": MessageLookupByLibrary.simpleMessage("Light"),
    "darkThemeOnTime": MessageLookupByLibrary.simpleMessage("Dark"),
    "date": MessageLookupByLibrary.simpleMessage("Date"),
    "dateAndTime": MessageLookupByLibrary.simpleMessage("Date and Time"),
    "day": MessageLookupByLibrary.simpleMessage("day"),
    "days": MessageLookupByLibrary.simpleMessage("days"),
    "days_plural": MessageLookupByLibrary.simpleMessage("days"),
    "deadline": MessageLookupByLibrary.simpleMessage("Deadline:"),
    "december": MessageLookupByLibrary.simpleMessage("December"),
    "defaultName": MessageLookupByLibrary.simpleMessage("My profile"),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteAllEvents": MessageLookupByLibrary.simpleMessage(
      "Remove all events?",
    ),
    "deleteAllTasks": MessageLookupByLibrary.simpleMessage("Remove all tasks?"),
    "deleteEvent": MessageLookupByLibrary.simpleMessage("Delete Event"),
    "deleteImage": MessageLookupByLibrary.simpleMessage("Delete image"),
    "deleteProfile": MessageLookupByLibrary.simpleMessage("Delete profile"),
    "deleteSubtitle": MessageLookupByLibrary.simpleMessage(
      "This will delete your current profile, remove local tasks and events on this device, and if social features are connected it will also be deleted.\n\nYou will return to the start screen and can create a new profile again.",
    ),
    "deleteTask": MessageLookupByLibrary.simpleMessage("Delete Task"),
    "description": MessageLookupByLibrary.simpleMessage("Description"),
    "design": MessageLookupByLibrary.simpleMessage("Design"),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "durationRepeat": MessageLookupByLibrary.simpleMessage("Duration"),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "editName": MessageLookupByLibrary.simpleMessage("Edit name"),
    "editTask": MessageLookupByLibrary.simpleMessage("Edit Task"),
    "editTaskPlaceholder": MessageLookupByLibrary.simpleMessage("Task name"),
    "efficiency": MessageLookupByLibrary.simpleMessage("Efficiency"),
    "email": MessageLookupByLibrary.simpleMessage("Email"),
    "endDate": MessageLookupByLibrary.simpleMessage("End date"),
    "endTime": MessageLookupByLibrary.simpleMessage("End"),
    "endTimeCondition": MessageLookupByLibrary.simpleMessage(
      "The end time cannot be earlier than the start time",
    ),
    "english": MessageLookupByLibrary.simpleMessage("English"),
    "enterName": MessageLookupByLibrary.simpleMessage("Enter your name"),
    "enterTaskName": MessageLookupByLibrary.simpleMessage("Enter task name"),
    "errorCreatingTask": MessageLookupByLibrary.simpleMessage(
      "Error creating task",
    ),
    "errorDelete": MessageLookupByLibrary.simpleMessage(
      "An error occurred while deleting the account",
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
    "firstLaunch": MessageLookupByLibrary.simpleMessage("FIRST LAUNCH"),
    "friday": MessageLookupByLibrary.simpleMessage("Fri"),
    "fridayOneLetter": MessageLookupByLibrary.simpleMessage("F"),
    "friends": MessageLookupByLibrary.simpleMessage("Friends"),
    "good": MessageLookupByLibrary.simpleMessage("Good"),
    "grid": MessageLookupByLibrary.simpleMessage("Grid"),
    "helper": MessageLookupByLibrary.simpleMessage(
      "This name will be shown in your profile and analytics.",
    ),
    "hide": MessageLookupByLibrary.simpleMessage("Hide"),
    "hour": MessageLookupByLibrary.simpleMessage("hour"),
    "hours": MessageLookupByLibrary.simpleMessage("hours"),
    "hours_plural": MessageLookupByLibrary.simpleMessage("hours"),
    "idCopied": MessageLookupByLibrary.simpleMessage("Profile ID copied"),
    "imageSelected": MessageLookupByLibrary.simpleMessage("Image Selected"),
    "inProgress": MessageLookupByLibrary.simpleMessage("In Progress"),
    "incomplete": MessageLookupByLibrary.simpleMessage("Incomplete"),
    "infinity": MessageLookupByLibrary.simpleMessage("Infinity"),
    "inputLabel": MessageLookupByLibrary.simpleMessage(
      "What should we call you?",
    ),
    "january": MessageLookupByLibrary.simpleMessage("January"),
    "july": MessageLookupByLibrary.simpleMessage("July"),
    "june": MessageLookupByLibrary.simpleMessage("June"),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "lessThanAnHour": MessageLookupByLibrary.simpleMessage("<1 hour"),
    "list": MessageLookupByLibrary.simpleMessage("List"),
    "localeName": MessageLookupByLibrary.simpleMessage("English"),
    "march": MessageLookupByLibrary.simpleMessage("March"),
    "markAsCompleted": MessageLookupByLibrary.simpleMessage(
      "Mark as Completed",
    ),
    "may": MessageLookupByLibrary.simpleMessage("May"),
    "medium": MessageLookupByLibrary.simpleMessage("Medium"),
    "monday": MessageLookupByLibrary.simpleMessage("Mon"),
    "mondayOneLetter": MessageLookupByLibrary.simpleMessage("M"),
    "monthly": MessageLookupByLibrary.simpleMessage("Monthly"),
    "nameDialogSubtitle": MessageLookupByLibrary.simpleMessage(
      "Choose how your name appears on the profile.",
    ),
    "never": MessageLookupByLibrary.simpleMessage("Never"),
    "newImage": MessageLookupByLibrary.simpleMessage("Choose new image"),
    "newTodo": MessageLookupByLibrary.simpleMessage("New Item"),
    "newTodoPlaceholder": MessageLookupByLibrary.simpleMessage("Enter text"),
    "noColor": MessageLookupByLibrary.simpleMessage("No Color"),
    "noCompletedTasks": MessageLookupByLibrary.simpleMessage(
      "There are no completed tasks yet.",
    ),
    "noEvents": MessageLookupByLibrary.simpleMessage("No events yet"),
    "noEventsForToday": MessageLookupByLibrary.simpleMessage(
      "No events for today",
    ),
    "noFriends": MessageLookupByLibrary.simpleMessage(
      "No friends yet. Tap the add icon in the top right to search by name or profile ID.",
    ),
    "noFriendsRemote": MessageLookupByLibrary.simpleMessage("No friends yet."),
    "noNotes": MessageLookupByLibrary.simpleMessage("No notes"),
    "noRepeat": MessageLookupByLibrary.simpleMessage("Doesn\'t repeat"),
    "noRepeatLabel": MessageLookupByLibrary.simpleMessage("No repeat"),
    "noShared": MessageLookupByLibrary.simpleMessage(
      "No shared tasks for this user.",
    ),
    "noTasks": MessageLookupByLibrary.simpleMessage("No tasks yet"),
    "notEnabled": MessageLookupByLibrary.simpleMessage(
      "Email/password sign-in is not enabled yet.",
    ),
    "notMatchPass": MessageLookupByLibrary.simpleMessage(
      "Passwords do not match",
    ),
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
    "or": MessageLookupByLibrary.simpleMessage("or"),
    "overdue": MessageLookupByLibrary.simpleMessage("Overdue"),
    "overdueBy": m1,
    "owner": MessageLookupByLibrary.simpleMessage("Owner"),
    "ownerLabel": m2,
    "passAndEmail": MessageLookupByLibrary.simpleMessage(
      "Use this account with email and password too.",
    ),
    "passSet": MessageLookupByLibrary.simpleMessage(
      "A password is already set for this account.",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password (min.8)"),
    "passwordSignIn": MessageLookupByLibrary.simpleMessage("Password"),
    "patreon": MessageLookupByLibrary.simpleMessage("Patreon"),
    "patreonSub": MessageLookupByLibrary.simpleMessage("Become a patreon"),
    "previewName": MessageLookupByLibrary.simpleMessage("Your name"),
    "previewSubtitle": MessageLookupByLibrary.simpleMessage(
      "Once you continue, the main app will open with your profile ready.",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileID": MessageLookupByLibrary.simpleMessage("Profile ID"),
    "profileSetup": MessageLookupByLibrary.simpleMessage("Profile Setup"),
    "profileStyle": MessageLookupByLibrary.simpleMessage("Profile style"),
    "remainingDays": m3,
    "remainingHours": m4,
    "remoteFTNum": m5,
    "remoteTodo": MessageLookupByLibrary.simpleMessage("todo completed"),
    "remove": MessageLookupByLibrary.simpleMessage("Remove"),
    "removeFriend": MessageLookupByLibrary.simpleMessage("Remove friend"),
    "removeFriendDesc": m6,
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "repeatDaily": MessageLookupByLibrary.simpleMessage("Daily"),
    "repeatDailyInterval": m7,
    "repeatDailySummary": m8,
    "repeatMonthly": MessageLookupByLibrary.simpleMessage("Monthly"),
    "repeatMonthlyInterval": m9,
    "repeatMonthlySummary": m10,
    "repeatSettings": MessageLookupByLibrary.simpleMessage("Repeat Settings"),
    "repeatTimes": MessageLookupByLibrary.simpleMessage(
      "Number of repetitions",
    ),
    "repeatWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "repeatWeeklyInterval": m11,
    "repeatWeeklySummary": m12,
    "repeatYearly": MessageLookupByLibrary.simpleMessage("Yearly"),
    "repeatYearlyInterval": m13,
    "repeatYearlySummary": m14,
    "reportHeadline": m15,
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "russian": MessageLookupByLibrary.simpleMessage("Russian"),
    "saturday": MessageLookupByLibrary.simpleMessage("Sat"),
    "saturdayOneLetter": MessageLookupByLibrary.simpleMessage("S"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "securityPurpose": MessageLookupByLibrary.simpleMessage(
      "For security purposes, please log out and log back in before deleting.",
    ),
    "selectBackgroundImage": MessageLookupByLibrary.simpleMessage(
      "Select Image",
    ),
    "selectTime": MessageLookupByLibrary.simpleMessage("Select time"),
    "september": MessageLookupByLibrary.simpleMessage("September"),
    "setPassword": MessageLookupByLibrary.simpleMessage("Set password"),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "sharedTaskAppear": MessageLookupByLibrary.simpleMessage(
      "Shared task stats appear here after you connect this profile to social features.",
    ),
    "sharedTasks": MessageLookupByLibrary.simpleMessage("Shared tasks"),
    "sharedWorkspace": MessageLookupByLibrary.simpleMessage("Shared workspace"),
    "sharedWorkspaceSub": MessageLookupByLibrary.simpleMessage(
      "Collaborative tasks, shared owners, and live todo progress.",
    ),
    "show": MessageLookupByLibrary.simpleMessage("Show"),
    "signIn": MessageLookupByLibrary.simpleMessage("Sign in"),
    "signInAccount": MessageLookupByLibrary.simpleMessage("Sign in"),
    "signInSubtitle": MessageLookupByLibrary.simpleMessage(
      "After sign-in, the app will restore the synced account state for this user.",
    ),
    "signOut": MessageLookupByLibrary.simpleMessage("Sign out"),
    "snackFriend": m16,
    "specifiedTimes": MessageLookupByLibrary.simpleMessage(
      "Specified number of times",
    ),
    "strong": MessageLookupByLibrary.simpleMessage("Strong"),
    "strongPass": MessageLookupByLibrary.simpleMessage(
      "Choose a strong password to protect your account",
    ),
    "subtitleProfile": MessageLookupByLibrary.simpleMessage(
      "Choose a name for your profile. You can update the photo and style later inside the profile page.",
    ),
    "sunday": MessageLookupByLibrary.simpleMessage("Sun"),
    "sundayOneLetter": MessageLookupByLibrary.simpleMessage("S"),
    "supportAd": MessageLookupByLibrary.simpleMessage("Support for free"),
    "supportMe": MessageLookupByLibrary.simpleMessage("Support me"),
    "taskName": MessageLookupByLibrary.simpleMessage("Title"),
    "taskNamePlaceholder": MessageLookupByLibrary.simpleMessage("Task name"),
    "taskProgress": MessageLookupByLibrary.simpleMessage("Task Progress"),
    "tasks": MessageLookupByLibrary.simpleMessage("Tasks"),
    "tasksCompleted": m17,
    "thirty_min": MessageLookupByLibrary.simpleMessage("30 minutes before"),
    "thursday": MessageLookupByLibrary.simpleMessage("Thu"),
    "thursdayOneLetter": MessageLookupByLibrary.simpleMessage("T"),
    "time": MessageLookupByLibrary.simpleMessage("Time"),
    "today": MessageLookupByLibrary.simpleMessage("Today"),
    "todoList": MessageLookupByLibrary.simpleMessage("To-Do List"),
    "translatedUnit": m18,
    "tuesday": MessageLookupByLibrary.simpleMessage("Tue"),
    "tuesdayOneLetter": MessageLookupByLibrary.simpleMessage("T"),
    "turnOnNotifications": MessageLookupByLibrary.simpleMessage(
      "Enable notifications",
    ),
    "ukrainian": MessageLookupByLibrary.simpleMessage("Ukrainian"),
    "unDone": MessageLookupByLibrary.simpleMessage(
      "This action cannot be undone.",
    ),
    "unknownUser": MessageLookupByLibrary.simpleMessage("Unknown user"),
    "until": MessageLookupByLibrary.simpleMessage("Until"),
    "viewOnly": MessageLookupByLibrary.simpleMessage("View only"),
    "visibleShared": MessageLookupByLibrary.simpleMessage(
      "Visible Shared Tasks",
    ),
    "watchAd": MessageLookupByLibrary.simpleMessage("Watch Ad"),
    "weak": MessageLookupByLibrary.simpleMessage("Weak"),
    "weakPass": MessageLookupByLibrary.simpleMessage(
      "Choose a stronger password.",
    ),
    "wednesday": MessageLookupByLibrary.simpleMessage("Wed"),
    "wednesdayOneLetter": MessageLookupByLibrary.simpleMessage("W"),
    "weekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "yearly": MessageLookupByLibrary.simpleMessage("Annually"),
  };
}
