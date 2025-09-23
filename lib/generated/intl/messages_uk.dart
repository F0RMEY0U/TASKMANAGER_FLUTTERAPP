// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a uk locale. All the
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
  String get localeName => 'uk';

  static String m0(count) =>
      "${Intl.plural(count, one: 'Кожен', other: 'Кожні')}";

  static String m1(days, dayWord) => "Прострочено на ${days} ${dayWord}";

  static String m2(days, dayWord) => "${days} ${dayWord}";

  static String m3(hours, hourWord) => "${hours} ${hourWord}";

  static String m4(count) =>
      "${Intl.plural(count, one: 'щодня', few: 'дні', other: 'днів')}";

  static String m5(interval) =>
      "Буде повторюватися ${Intl.plural(interval, one: 'щодня', few: 'кожні ${interval} дні', other: 'кожні ${interval} днів')}.";

  static String m6(count) =>
      "${Intl.plural(count, one: 'щомісяця', few: 'місяці', other: 'місяців')}";

  static String m7(interval) =>
      "Буде повторюватися ${Intl.plural(interval, one: 'щомісяця', few: 'кожні ${interval} місяці', other: 'кожні ${interval} місяців')}.";

  static String m8(count) =>
      "${Intl.plural(count, one: 'щотижня', few: 'тижні', other: 'тижнів')}";

  static String m9(interval, days) =>
      "Буде повторюватися ${Intl.plural(interval, one: 'щотижня', few: 'кожні ${interval} тижні', other: 'кожні ${interval} тижнів')} у ${days}.";

  static String m10(count) =>
      "${Intl.plural(count, one: 'щороку', few: 'роки', other: 'років')}";

  static String m11(interval) =>
      "Буде повторюватися ${Intl.plural(interval, one: 'щороку', few: 'кожні ${interval} роки', other: 'кожні ${interval} років')}.";

  static String m12(completed, total) =>
      "${completed}/${total} завдань виконано";

  static String m13(value, translatedUnit) => "За ${value} ${translatedUnit}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addAtLeastOneTodo": MessageLookupByLibrary.simpleMessage(
      "Додайте хоча б один пункт",
    ),
    "addEvent": MessageLookupByLibrary.simpleMessage("Додати подію"),
    "addEventErr": MessageLookupByLibrary.simpleMessage(
      "Неможливо створити подію",
    ),
    "addEventPastDate": MessageLookupByLibrary.simpleMessage(
      "Не можна створювати події на минулі дати",
    ),
    "addNotesPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Додайте нотатки до задачі",
    ),
    "addTask": MessageLookupByLibrary.simpleMessage("Додати задачу"),
    "addTaskErr": MessageLookupByLibrary.simpleMessage(
      "Неможливо створити задачу",
    ),
    "addTaskPastDate": MessageLookupByLibrary.simpleMessage(
      "Не можна створювати задачі на минулі дати",
    ),
    "addTodo": MessageLookupByLibrary.simpleMessage("Додати"),
    "allEvents": MessageLookupByLibrary.simpleMessage("Усі події"),
    "appLanguage": MessageLookupByLibrary.simpleMessage("Мова застосунку"),
    "april": MessageLookupByLibrary.simpleMessage("квітня"),
    "august": MessageLookupByLibrary.simpleMessage("серпня"),
    "autoThemeChange": MessageLookupByLibrary.simpleMessage("Авто-тема"),
    "backgroundImage": MessageLookupByLibrary.simpleMessage(
      "Фонове зображення",
    ),
    "calendar": MessageLookupByLibrary.simpleMessage("Календар"),
    "calendarApril": MessageLookupByLibrary.simpleMessage("Квітень"),
    "calendarAugust": MessageLookupByLibrary.simpleMessage("Серпень"),
    "calendarDecember": MessageLookupByLibrary.simpleMessage("Грудень"),
    "calendarFebruary": MessageLookupByLibrary.simpleMessage("Лютий"),
    "calendarJanuary": MessageLookupByLibrary.simpleMessage("Січень"),
    "calendarJuly": MessageLookupByLibrary.simpleMessage("Липень"),
    "calendarJune": MessageLookupByLibrary.simpleMessage("Червень"),
    "calendarMarch": MessageLookupByLibrary.simpleMessage("Березень"),
    "calendarMay": MessageLookupByLibrary.simpleMessage("Травень"),
    "calendarNovember": MessageLookupByLibrary.simpleMessage("Листопад"),
    "calendarOctober": MessageLookupByLibrary.simpleMessage("Жовтень"),
    "calendarSeptember": MessageLookupByLibrary.simpleMessage("Вересень"),
    "cancel": MessageLookupByLibrary.simpleMessage("Скасувати"),
    "cannotDeleteLastTodo": MessageLookupByLibrary.simpleMessage(
      "Не можна видалити останній пункт",
    ),
    "changeBackground": MessageLookupByLibrary.simpleMessage("Змінити фон"),
    "changeColor": MessageLookupByLibrary.simpleMessage("Змінити колір"),
    "changeNotifications": MessageLookupByLibrary.simpleMessage(
      "Змінити сповіщення",
    ),
    "chooseColor": MessageLookupByLibrary.simpleMessage("Виберіть колір"),
    "chooseDate": MessageLookupByLibrary.simpleMessage("Виберіть дату"),
    "colorAndBackground": MessageLookupByLibrary.simpleMessage("Колір та фон"),
    "completed": MessageLookupByLibrary.simpleMessage("Виконано"),
    "completedTask": MessageLookupByLibrary.simpleMessage("Ви виконали задачу"),
    "completedTasks": MessageLookupByLibrary.simpleMessage("Виконані:"),
    "confirmDeleteEvent": MessageLookupByLibrary.simpleMessage(
      "Ви дійсно хочете видалити цю подію?",
    ),
    "confirmDeleteTask": MessageLookupByLibrary.simpleMessage(
      "Ви дійсно хочете видалити цю задачу?",
    ),
    "congrats": MessageLookupByLibrary.simpleMessage("Вітаємо!"),
    "continueReward": MessageLookupByLibrary.simpleMessage("Продовжити"),
    "createEventButton": MessageLookupByLibrary.simpleMessage("Створити подію"),
    "createTask": MessageLookupByLibrary.simpleMessage("Створення задачі"),
    "createTaskButton": MessageLookupByLibrary.simpleMessage("Створити задачу"),
    "custom": MessageLookupByLibrary.simpleMessage("Особистий"),
    "daily": MessageLookupByLibrary.simpleMessage("Щодня"),
    "darkTheme": MessageLookupByLibrary.simpleMessage("Темна тема"),
    "darkThemeOffTime": MessageLookupByLibrary.simpleMessage(
      "Час вимкнення темної теми",
    ),
    "darkThemeOnTime": MessageLookupByLibrary.simpleMessage(
      "Час увімкнення темної теми",
    ),
    "date": MessageLookupByLibrary.simpleMessage("Дата"),
    "dateAndTime": MessageLookupByLibrary.simpleMessage("Дата і час"),
    "day": MessageLookupByLibrary.simpleMessage("день"),
    "days": MessageLookupByLibrary.simpleMessage("дні"),
    "days_plural": MessageLookupByLibrary.simpleMessage("днів"),
    "deadline": MessageLookupByLibrary.simpleMessage("Дедлайн:"),
    "december": MessageLookupByLibrary.simpleMessage("грудня"),
    "delete": MessageLookupByLibrary.simpleMessage("Видалити"),
    "deleteAllEvents": MessageLookupByLibrary.simpleMessage(
      "Видалити всі події?",
    ),
    "deleteAllTasks": MessageLookupByLibrary.simpleMessage(
      "Видалити всі задачі?",
    ),
    "deleteEvent": MessageLookupByLibrary.simpleMessage("Видалення події"),
    "deleteImage": MessageLookupByLibrary.simpleMessage("Видалити зображення"),
    "deleteTask": MessageLookupByLibrary.simpleMessage("Видалення задачі"),
    "description": MessageLookupByLibrary.simpleMessage("Опис"),
    "design": MessageLookupByLibrary.simpleMessage("Дизайн"),
    "done": MessageLookupByLibrary.simpleMessage("Готово"),
    "durationRepeat": MessageLookupByLibrary.simpleMessage("Тривалість"),
    "edit": MessageLookupByLibrary.simpleMessage("Редагувати"),
    "editTask": MessageLookupByLibrary.simpleMessage("Редагувати задачу"),
    "editTaskPlaceholder": MessageLookupByLibrary.simpleMessage("Назва задачі"),
    "endDate": MessageLookupByLibrary.simpleMessage("Дата завершення"),
    "endTime": MessageLookupByLibrary.simpleMessage("Кінець"),
    "endTimeCondition": MessageLookupByLibrary.simpleMessage(
      "Час завершення не може бути раніше часу початку",
    ),
    "english": MessageLookupByLibrary.simpleMessage("Англійська"),
    "enterTaskName": MessageLookupByLibrary.simpleMessage(
      "Введіть назву задачі",
    ),
    "errorCreatingTask": MessageLookupByLibrary.simpleMessage(
      "Помилка створення задачі",
    ),
    "event": MessageLookupByLibrary.simpleMessage("Подія"),
    "eventAdded": MessageLookupByLibrary.simpleMessage("Подію додано!"),
    "eventDate": MessageLookupByLibrary.simpleMessage("в"),
    "eventEnded": MessageLookupByLibrary.simpleMessage("Завершилося"),
    "eventName": MessageLookupByLibrary.simpleMessage("Назва події"),
    "eventStarted": MessageLookupByLibrary.simpleMessage("Розпочалося"),
    "events": MessageLookupByLibrary.simpleMessage("Події"),
    "every": m0,
    "february": MessageLookupByLibrary.simpleMessage("лютого"),
    "fifteen_min": MessageLookupByLibrary.simpleMessage("За 15 хвилин"),
    "friday": MessageLookupByLibrary.simpleMessage("Пт"),
    "fridayOneLetter": MessageLookupByLibrary.simpleMessage("П"),
    "hour": MessageLookupByLibrary.simpleMessage("година"),
    "hours": MessageLookupByLibrary.simpleMessage("години"),
    "hours_plural": MessageLookupByLibrary.simpleMessage("годин"),
    "imageSelected": MessageLookupByLibrary.simpleMessage("Вибрано"),
    "inProgress": MessageLookupByLibrary.simpleMessage("У процесі:"),
    "incomplete": MessageLookupByLibrary.simpleMessage("Не виконано"),
    "infinity": MessageLookupByLibrary.simpleMessage("Безкінечно"),
    "january": MessageLookupByLibrary.simpleMessage("січня"),
    "july": MessageLookupByLibrary.simpleMessage("липня"),
    "june": MessageLookupByLibrary.simpleMessage("червня"),
    "language": MessageLookupByLibrary.simpleMessage("Мова"),
    "lessThanAnHour": MessageLookupByLibrary.simpleMessage("Менше години"),
    "localeName": MessageLookupByLibrary.simpleMessage("Українська"),
    "march": MessageLookupByLibrary.simpleMessage("березня"),
    "markAsCompleted": MessageLookupByLibrary.simpleMessage(
      "Позначити виконаним",
    ),
    "may": MessageLookupByLibrary.simpleMessage("травня"),
    "monday": MessageLookupByLibrary.simpleMessage("Пн"),
    "mondayOneLetter": MessageLookupByLibrary.simpleMessage("П"),
    "monthly": MessageLookupByLibrary.simpleMessage("Щомісяця"),
    "never": MessageLookupByLibrary.simpleMessage("Ніколи"),
    "newImage": MessageLookupByLibrary.simpleMessage("Вибрати нове зображення"),
    "newTodo": MessageLookupByLibrary.simpleMessage("Новий пункт"),
    "newTodoPlaceholder": MessageLookupByLibrary.simpleMessage("Введіть текст"),
    "noColor": MessageLookupByLibrary.simpleMessage("Без кольору"),
    "noEvents": MessageLookupByLibrary.simpleMessage("Немає подій"),
    "noEventsForToday": MessageLookupByLibrary.simpleMessage(
      "Немає подій на сьогодні",
    ),
    "noNotes": MessageLookupByLibrary.simpleMessage("Немає нотаток"),
    "noRepeat": MessageLookupByLibrary.simpleMessage("Не повторюється"),
    "noRepeatLabel": MessageLookupByLibrary.simpleMessage("Не повторювати"),
    "noTasks": MessageLookupByLibrary.simpleMessage("Немає задач"),
    "notes": MessageLookupByLibrary.simpleMessage("Нотатки"),
    "notif_days": MessageLookupByLibrary.simpleMessage("днів"),
    "notif_hours": MessageLookupByLibrary.simpleMessage("годин"),
    "notif_minutes": MessageLookupByLibrary.simpleMessage("хвилин"),
    "notif_weeks": MessageLookupByLibrary.simpleMessage("тижнів"),
    "notification": MessageLookupByLibrary.simpleMessage("Сповіщення"),
    "notificationEndTime": MessageLookupByLibrary.simpleMessage(
      "Час завершення",
    ),
    "notificationEventEnded": MessageLookupByLibrary.simpleMessage(
      "Подія завершилася",
    ),
    "notificationEventStarted": MessageLookupByLibrary.simpleMessage(
      "Подія розпочалася",
    ),
    "notificationEventWillStart": MessageLookupByLibrary.simpleMessage(
      "Подія розпочнеться",
    ),
    "notificationReminderTitle": MessageLookupByLibrary.simpleMessage(
      "Нагадування",
    ),
    "notificationScheduledFor": MessageLookupByLibrary.simpleMessage(
      "Заплановано на",
    ),
    "notificationSettings": MessageLookupByLibrary.simpleMessage(
      "Налаштування сповіщень",
    ),
    "notificationStarted": MessageLookupByLibrary.simpleMessage("Розпочалося"),
    "notificationTaskOverdue": MessageLookupByLibrary.simpleMessage(
      "Завдання прострочене",
    ),
    "notificationTime": MessageLookupByLibrary.simpleMessage("Час"),
    "notificationTimeToStart": MessageLookupByLibrary.simpleMessage(
      "Час до початку",
    ),
    "notificationUrgentReminderTitle": MessageLookupByLibrary.simpleMessage(
      "Термінове нагадування",
    ),
    "november": MessageLookupByLibrary.simpleMessage("листопада"),
    "october": MessageLookupByLibrary.simpleMessage("жовтня"),
    "offNotifications": MessageLookupByLibrary.simpleMessage(
      "Сповіщення вимкнено",
    ),
    "ok": MessageLookupByLibrary.simpleMessage("ок"),
    "one_day": MessageLookupByLibrary.simpleMessage("За 1 день"),
    "one_hour": MessageLookupByLibrary.simpleMessage("За 1 годину"),
    "overdue": MessageLookupByLibrary.simpleMessage("Прострочено"),
    "overdueBy": m1,
    "remainingDays": m2,
    "remainingHours": m3,
    "repeat": MessageLookupByLibrary.simpleMessage("Повторювати"),
    "repeatDaily": MessageLookupByLibrary.simpleMessage("Щодня"),
    "repeatDailyInterval": m4,
    "repeatDailySummary": m5,
    "repeatMonthly": MessageLookupByLibrary.simpleMessage("Щомісяця"),
    "repeatMonthlyInterval": m6,
    "repeatMonthlySummary": m7,
    "repeatSettings": MessageLookupByLibrary.simpleMessage(
      "Налаштування повторення",
    ),
    "repeatTimes": MessageLookupByLibrary.simpleMessage("Кількість повторів"),
    "repeatWeekly": MessageLookupByLibrary.simpleMessage("Щотижня"),
    "repeatWeeklyInterval": m8,
    "repeatWeeklySummary": m9,
    "repeatYearly": MessageLookupByLibrary.simpleMessage("Щороку"),
    "repeatYearlyInterval": m10,
    "repeatYearlySummary": m11,
    "reset": MessageLookupByLibrary.simpleMessage("Скинути"),
    "russian": MessageLookupByLibrary.simpleMessage("Російська"),
    "saturday": MessageLookupByLibrary.simpleMessage("Сб"),
    "saturdayOneLetter": MessageLookupByLibrary.simpleMessage("С"),
    "save": MessageLookupByLibrary.simpleMessage("Зберегти"),
    "selectBackgroundImage": MessageLookupByLibrary.simpleMessage(
      "Виберіть зображення",
    ),
    "selectTime": MessageLookupByLibrary.simpleMessage("Оберіть час"),
    "september": MessageLookupByLibrary.simpleMessage("вересня"),
    "settings": MessageLookupByLibrary.simpleMessage("Опції"),
    "specifiedTimes": MessageLookupByLibrary.simpleMessage(
      "Задана кількість разів",
    ),
    "sunday": MessageLookupByLibrary.simpleMessage("Нд"),
    "sundayOneLetter": MessageLookupByLibrary.simpleMessage("Н"),
    "taskName": MessageLookupByLibrary.simpleMessage("Назва"),
    "taskNamePlaceholder": MessageLookupByLibrary.simpleMessage("Назва задачі"),
    "taskProgress": MessageLookupByLibrary.simpleMessage("Прогрес задачі"),
    "tasks": MessageLookupByLibrary.simpleMessage("Задачі"),
    "tasksCompleted": m12,
    "thirty_min": MessageLookupByLibrary.simpleMessage("За 30 хвилин"),
    "thursday": MessageLookupByLibrary.simpleMessage("Чт"),
    "thursdayOneLetter": MessageLookupByLibrary.simpleMessage("Ч"),
    "time": MessageLookupByLibrary.simpleMessage("Час"),
    "today": MessageLookupByLibrary.simpleMessage("Сьогодні"),
    "todoList": MessageLookupByLibrary.simpleMessage("Список справ"),
    "translatedUnit": m13,
    "tuesday": MessageLookupByLibrary.simpleMessage("Вт"),
    "tuesdayOneLetter": MessageLookupByLibrary.simpleMessage("В"),
    "turnOnNotifications": MessageLookupByLibrary.simpleMessage(
      "Увімкнути сповіщення",
    ),
    "ukrainian": MessageLookupByLibrary.simpleMessage("Українська"),
    "until": MessageLookupByLibrary.simpleMessage("До"),
    "wednesday": MessageLookupByLibrary.simpleMessage("Ср"),
    "wednesdayOneLetter": MessageLookupByLibrary.simpleMessage("С"),
    "weekly": MessageLookupByLibrary.simpleMessage("Щотижня"),
    "yearly": MessageLookupByLibrary.simpleMessage("Щороку"),
  };
}
