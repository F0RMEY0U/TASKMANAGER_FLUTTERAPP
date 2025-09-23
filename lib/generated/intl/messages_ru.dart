// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ru locale. All the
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
  String get localeName => 'ru';

  static String m0(count) =>
      "${Intl.plural(count, one: 'Каждый', other: 'Каждые')}";

  static String m1(days, dayWord) => "Просрочено на ${days} ${dayWord}";

  static String m2(days, dayWord) => "${days} ${dayWord}";

  static String m3(hours, hourWord) => "${hours} ${hourWord}";

  static String m4(count) =>
      "${Intl.plural(count, one: 'день', few: 'дня', other: 'дней')}";

  static String m5(interval) =>
      "Будет повторяться ${Intl.plural(interval, one: 'каждый день', few: 'каждые ${interval} дня', other: 'каждые ${interval} дней')}.";

  static String m6(count) =>
      "${Intl.plural(count, one: 'месяц', few: 'месяца', other: 'месяцев')}";

  static String m7(interval) =>
      "Будет повторяться ${Intl.plural(interval, one: 'каждый месяц', few: 'каждые ${interval} месяца', other: 'каждые ${interval} месяцев')}.";

  static String m8(count) =>
      "${Intl.plural(count, one: 'неделю', few: 'недели', other: 'недель')}";

  static String m9(interval, days) =>
      "Будет повторяться ${Intl.plural(interval, one: 'каждую неделю', few: 'каждые ${interval} недели', other: 'каждые ${interval} недель')} в ${days}.";

  static String m10(count) =>
      "${Intl.plural(count, one: 'год', few: 'года', other: 'лет')}";

  static String m11(interval) =>
      "Будет повторяться ${Intl.plural(interval, one: 'каждый год', few: 'каждые ${interval} года', other: 'каждые ${interval} лет')}.";

  static String m12(completed, total) =>
      "${completed}/${total} задач выполнено";

  static String m13(value, translatedUnit) => "За ${value} ${translatedUnit}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addAtLeastOneTodo": MessageLookupByLibrary.simpleMessage(
      "Добавьте хотя бы один пункт todo",
    ),
    "addEvent": MessageLookupByLibrary.simpleMessage("Добавить событие"),
    "addEventErr": MessageLookupByLibrary.simpleMessage(
      "Невозможно создать событие",
    ),
    "addEventPastDate": MessageLookupByLibrary.simpleMessage(
      "Нельзя создавать события на прошедшие даты",
    ),
    "addNotesPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Добавьте заметки к задаче",
    ),
    "addTask": MessageLookupByLibrary.simpleMessage("Добавить задачу"),
    "addTaskErr": MessageLookupByLibrary.simpleMessage(
      "Невозможно создать задачу",
    ),
    "addTaskPastDate": MessageLookupByLibrary.simpleMessage(
      "Нельзя создавать задачи на прошедшие даты",
    ),
    "addTodo": MessageLookupByLibrary.simpleMessage("Добавить"),
    "allEvents": MessageLookupByLibrary.simpleMessage("Все события"),
    "appLanguage": MessageLookupByLibrary.simpleMessage("Язык приложения"),
    "april": MessageLookupByLibrary.simpleMessage("апреля"),
    "august": MessageLookupByLibrary.simpleMessage("августа"),
    "autoThemeChange": MessageLookupByLibrary.simpleMessage("Авто-тема"),
    "backgroundImage": MessageLookupByLibrary.simpleMessage(
      "Фоновое изображение",
    ),
    "calendar": MessageLookupByLibrary.simpleMessage("Календарь"),
    "calendarApril": MessageLookupByLibrary.simpleMessage("Апрель"),
    "calendarAugust": MessageLookupByLibrary.simpleMessage("Август"),
    "calendarDecember": MessageLookupByLibrary.simpleMessage("Декабрь"),
    "calendarFebruary": MessageLookupByLibrary.simpleMessage("Февраль"),
    "calendarJanuary": MessageLookupByLibrary.simpleMessage("Январь"),
    "calendarJuly": MessageLookupByLibrary.simpleMessage("Июль"),
    "calendarJune": MessageLookupByLibrary.simpleMessage("Июнь"),
    "calendarMarch": MessageLookupByLibrary.simpleMessage("Март"),
    "calendarMay": MessageLookupByLibrary.simpleMessage("Май"),
    "calendarNovember": MessageLookupByLibrary.simpleMessage("Ноябрь"),
    "calendarOctober": MessageLookupByLibrary.simpleMessage("Октябрь"),
    "calendarSeptember": MessageLookupByLibrary.simpleMessage("Сентябрь"),
    "cancel": MessageLookupByLibrary.simpleMessage("Отмена"),
    "cannotDeleteLastTodo": MessageLookupByLibrary.simpleMessage(
      "Нельзя удалить последний пункт todo",
    ),
    "changeBackground": MessageLookupByLibrary.simpleMessage("Изменить фон"),
    "changeColor": MessageLookupByLibrary.simpleMessage("Изменить цвет"),
    "changeNotifications": MessageLookupByLibrary.simpleMessage(
      "Изменить уведомления",
    ),
    "chooseColor": MessageLookupByLibrary.simpleMessage("Выберите цвет"),
    "chooseDate": MessageLookupByLibrary.simpleMessage("Выберите дату"),
    "colorAndBackground": MessageLookupByLibrary.simpleMessage("Цвет и фон"),
    "completed": MessageLookupByLibrary.simpleMessage("Выполнено"),
    "completedTask": MessageLookupByLibrary.simpleMessage(
      "Вы выполнили задачу",
    ),
    "completedTasks": MessageLookupByLibrary.simpleMessage("Выполненные:"),
    "confirmDeleteEvent": MessageLookupByLibrary.simpleMessage(
      "Вы действительно хотите удалить это событие?",
    ),
    "confirmDeleteTask": MessageLookupByLibrary.simpleMessage(
      "Вы действительно хотите удалить эту задачу?",
    ),
    "congrats": MessageLookupByLibrary.simpleMessage("Поздравляем!"),
    "continueReward": MessageLookupByLibrary.simpleMessage("Продолжить"),
    "createEventButton": MessageLookupByLibrary.simpleMessage(
      "Создать событие",
    ),
    "createTask": MessageLookupByLibrary.simpleMessage("Создание задачи"),
    "createTaskButton": MessageLookupByLibrary.simpleMessage("Создать задачу"),
    "custom": MessageLookupByLibrary.simpleMessage("Пользовательское"),
    "daily": MessageLookupByLibrary.simpleMessage("Ежедневно"),
    "darkTheme": MessageLookupByLibrary.simpleMessage("Тёмная тема"),
    "darkThemeOffTime": MessageLookupByLibrary.simpleMessage(
      "Время выключения тёмной темы",
    ),
    "darkThemeOnTime": MessageLookupByLibrary.simpleMessage(
      "Время включения тёмной темы",
    ),
    "date": MessageLookupByLibrary.simpleMessage("Дата"),
    "dateAndTime": MessageLookupByLibrary.simpleMessage("Дата и время"),
    "day": MessageLookupByLibrary.simpleMessage("день"),
    "days": MessageLookupByLibrary.simpleMessage("дня"),
    "days_plural": MessageLookupByLibrary.simpleMessage("дней"),
    "deadline": MessageLookupByLibrary.simpleMessage("Дедлайн:"),
    "december": MessageLookupByLibrary.simpleMessage("декабря"),
    "delete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "deleteAllEvents": MessageLookupByLibrary.simpleMessage(
      "Удалить все события?",
    ),
    "deleteAllTasks": MessageLookupByLibrary.simpleMessage(
      "Удалить все задачи?",
    ),
    "deleteEvent": MessageLookupByLibrary.simpleMessage("Удаление события"),
    "deleteImage": MessageLookupByLibrary.simpleMessage("Удалить изображение"),
    "deleteTask": MessageLookupByLibrary.simpleMessage("Удаление задачи"),
    "description": MessageLookupByLibrary.simpleMessage("Описание"),
    "design": MessageLookupByLibrary.simpleMessage("Дизайн"),
    "done": MessageLookupByLibrary.simpleMessage("Готово"),
    "durationRepeat": MessageLookupByLibrary.simpleMessage("Длительность"),
    "edit": MessageLookupByLibrary.simpleMessage("Редактировать"),
    "editTask": MessageLookupByLibrary.simpleMessage("Редактировать задачу"),
    "editTaskPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Название задачи",
    ),
    "endDate": MessageLookupByLibrary.simpleMessage("Дата окончания"),
    "endTime": MessageLookupByLibrary.simpleMessage("Конец"),
    "endTimeCondition": MessageLookupByLibrary.simpleMessage(
      "Время окончания не может быть раньше времени начала",
    ),
    "english": MessageLookupByLibrary.simpleMessage("Английский"),
    "enterTaskName": MessageLookupByLibrary.simpleMessage(
      "Введите название задачи",
    ),
    "errorCreatingTask": MessageLookupByLibrary.simpleMessage(
      "Ошибка создания задачи",
    ),
    "event": MessageLookupByLibrary.simpleMessage("Событие"),
    "eventAdded": MessageLookupByLibrary.simpleMessage("Событие добавлено!"),
    "eventDate": MessageLookupByLibrary.simpleMessage("в"),
    "eventEnded": MessageLookupByLibrary.simpleMessage("Завершилось"),
    "eventName": MessageLookupByLibrary.simpleMessage("Название события"),
    "eventStarted": MessageLookupByLibrary.simpleMessage("Началось"),
    "events": MessageLookupByLibrary.simpleMessage("События"),
    "every": m0,
    "february": MessageLookupByLibrary.simpleMessage("февраля"),
    "fifteen_min": MessageLookupByLibrary.simpleMessage("За 15 минут"),
    "friday": MessageLookupByLibrary.simpleMessage("Пт"),
    "fridayOneLetter": MessageLookupByLibrary.simpleMessage("П"),
    "hour": MessageLookupByLibrary.simpleMessage("час"),
    "hours": MessageLookupByLibrary.simpleMessage("часа"),
    "hours_plural": MessageLookupByLibrary.simpleMessage("часов"),
    "imageSelected": MessageLookupByLibrary.simpleMessage("Выбрано"),
    "inProgress": MessageLookupByLibrary.simpleMessage("В процессе:"),
    "incomplete": MessageLookupByLibrary.simpleMessage("Не выполнено"),
    "infinity": MessageLookupByLibrary.simpleMessage("Бесконечно"),
    "january": MessageLookupByLibrary.simpleMessage("января"),
    "july": MessageLookupByLibrary.simpleMessage("июля"),
    "june": MessageLookupByLibrary.simpleMessage("июня"),
    "language": MessageLookupByLibrary.simpleMessage("Язык"),
    "lessThanAnHour": MessageLookupByLibrary.simpleMessage("Меньше часа"),
    "localeName": MessageLookupByLibrary.simpleMessage("Русский"),
    "march": MessageLookupByLibrary.simpleMessage("марта"),
    "markAsCompleted": MessageLookupByLibrary.simpleMessage(
      "Отметить выполненной",
    ),
    "may": MessageLookupByLibrary.simpleMessage("мая"),
    "monday": MessageLookupByLibrary.simpleMessage("Пн"),
    "mondayOneLetter": MessageLookupByLibrary.simpleMessage("П"),
    "monthly": MessageLookupByLibrary.simpleMessage("Ежемесячно"),
    "never": MessageLookupByLibrary.simpleMessage("Никогда"),
    "newImage": MessageLookupByLibrary.simpleMessage(
      "Выбрать новое изображение",
    ),
    "newTodo": MessageLookupByLibrary.simpleMessage("Новый пункт"),
    "newTodoPlaceholder": MessageLookupByLibrary.simpleMessage("Введите текст"),
    "noColor": MessageLookupByLibrary.simpleMessage("Без цвета"),
    "noEvents": MessageLookupByLibrary.simpleMessage("Нет событий"),
    "noEventsForToday": MessageLookupByLibrary.simpleMessage(
      "Нет событий на сегодня",
    ),
    "noNotes": MessageLookupByLibrary.simpleMessage("Нет заметок"),
    "noRepeat": MessageLookupByLibrary.simpleMessage("Не повторяется"),
    "noRepeatLabel": MessageLookupByLibrary.simpleMessage("Не повторять"),
    "noTasks": MessageLookupByLibrary.simpleMessage("Нет задач"),
    "notes": MessageLookupByLibrary.simpleMessage("Заметки"),
    "notif_days": MessageLookupByLibrary.simpleMessage("дней"),
    "notif_hours": MessageLookupByLibrary.simpleMessage("часов"),
    "notif_minutes": MessageLookupByLibrary.simpleMessage("минут"),
    "notif_weeks": MessageLookupByLibrary.simpleMessage("недель"),
    "notification": MessageLookupByLibrary.simpleMessage("Уведомление"),
    "notificationEndTime": MessageLookupByLibrary.simpleMessage(
      "Время окончания",
    ),
    "notificationEventEnded": MessageLookupByLibrary.simpleMessage(
      "Событие завершилось",
    ),
    "notificationEventStarted": MessageLookupByLibrary.simpleMessage(
      "Событие началось",
    ),
    "notificationEventWillStart": MessageLookupByLibrary.simpleMessage(
      "Событие начнется",
    ),
    "notificationReminderTitle": MessageLookupByLibrary.simpleMessage(
      "Напоминание",
    ),
    "notificationScheduledFor": MessageLookupByLibrary.simpleMessage(
      "Запланировано на",
    ),
    "notificationSettings": MessageLookupByLibrary.simpleMessage(
      "Настройки уведомлений",
    ),
    "notificationStarted": MessageLookupByLibrary.simpleMessage("Началось"),
    "notificationTaskOverdue": MessageLookupByLibrary.simpleMessage(
      "Задача просрочена",
    ),
    "notificationTime": MessageLookupByLibrary.simpleMessage("Время"),
    "notificationTimeToStart": MessageLookupByLibrary.simpleMessage(
      "Время к началу",
    ),
    "notificationUrgentReminderTitle": MessageLookupByLibrary.simpleMessage(
      "Срочное напоминание",
    ),
    "november": MessageLookupByLibrary.simpleMessage("ноября"),
    "october": MessageLookupByLibrary.simpleMessage("октября"),
    "offNotifications": MessageLookupByLibrary.simpleMessage(
      "Уведомления отключены",
    ),
    "ok": MessageLookupByLibrary.simpleMessage("ок"),
    "one_day": MessageLookupByLibrary.simpleMessage("За 1 день"),
    "one_hour": MessageLookupByLibrary.simpleMessage("За 1 час"),
    "overdue": MessageLookupByLibrary.simpleMessage("Просрочено"),
    "overdueBy": m1,
    "remainingDays": m2,
    "remainingHours": m3,
    "repeat": MessageLookupByLibrary.simpleMessage("Повторять"),
    "repeatDaily": MessageLookupByLibrary.simpleMessage("Ежедневно"),
    "repeatDailyInterval": m4,
    "repeatDailySummary": m5,
    "repeatMonthly": MessageLookupByLibrary.simpleMessage("Ежемесячно"),
    "repeatMonthlyInterval": m6,
    "repeatMonthlySummary": m7,
    "repeatSettings": MessageLookupByLibrary.simpleMessage(
      "Настройки повторения",
    ),
    "repeatTimes": MessageLookupByLibrary.simpleMessage(
      "Количество повторений",
    ),
    "repeatWeekly": MessageLookupByLibrary.simpleMessage("Еженедельно"),
    "repeatWeeklyInterval": m8,
    "repeatWeeklySummary": m9,
    "repeatYearly": MessageLookupByLibrary.simpleMessage("Ежегодно"),
    "repeatYearlyInterval": m10,
    "repeatYearlySummary": m11,
    "reset": MessageLookupByLibrary.simpleMessage("Сбросить"),
    "russian": MessageLookupByLibrary.simpleMessage("Русский"),
    "saturday": MessageLookupByLibrary.simpleMessage("Сб"),
    "saturdayOneLetter": MessageLookupByLibrary.simpleMessage("С"),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "selectBackgroundImage": MessageLookupByLibrary.simpleMessage(
      "Выберите изображение",
    ),
    "selectTime": MessageLookupByLibrary.simpleMessage("Выберите время"),
    "september": MessageLookupByLibrary.simpleMessage("сентября"),
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "specifiedTimes": MessageLookupByLibrary.simpleMessage(
      "Заданное количество раз",
    ),
    "sunday": MessageLookupByLibrary.simpleMessage("Вс"),
    "sundayOneLetter": MessageLookupByLibrary.simpleMessage("В"),
    "taskName": MessageLookupByLibrary.simpleMessage("Название"),
    "taskNamePlaceholder": MessageLookupByLibrary.simpleMessage(
      "Название задачи",
    ),
    "taskProgress": MessageLookupByLibrary.simpleMessage("Прогресс задачи"),
    "tasks": MessageLookupByLibrary.simpleMessage("Задачи"),
    "tasksCompleted": m12,
    "thirty_min": MessageLookupByLibrary.simpleMessage("За 30 минут"),
    "thursday": MessageLookupByLibrary.simpleMessage("Чт"),
    "thursdayOneLetter": MessageLookupByLibrary.simpleMessage("Ч"),
    "time": MessageLookupByLibrary.simpleMessage("Время"),
    "today": MessageLookupByLibrary.simpleMessage("Сегодня"),
    "todoList": MessageLookupByLibrary.simpleMessage("Список дел"),
    "translatedUnit": m13,
    "tuesday": MessageLookupByLibrary.simpleMessage("Вт"),
    "tuesdayOneLetter": MessageLookupByLibrary.simpleMessage("В"),
    "turnOnNotifications": MessageLookupByLibrary.simpleMessage(
      "Включить уведомления",
    ),
    "ukrainian": MessageLookupByLibrary.simpleMessage("Украинский"),
    "until": MessageLookupByLibrary.simpleMessage("До"),
    "wednesday": MessageLookupByLibrary.simpleMessage("Ср"),
    "wednesdayOneLetter": MessageLookupByLibrary.simpleMessage("С"),
    "weekly": MessageLookupByLibrary.simpleMessage("Еженедельно"),
    "yearly": MessageLookupByLibrary.simpleMessage("Ежегодно"),
  };
}
