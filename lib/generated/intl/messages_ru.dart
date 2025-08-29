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

  static String m0(days, dayWord) => "Просрочено на ${days} ${dayWord}";

  static String m1(days, dayWord) => "${days} ${dayWord}";

  static String m2(hours, hourWord) => "${hours} ${hourWord}";

  static String m3(completed, total) => "${completed}/${total} задач выполнено";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addAtLeastOneTodo": MessageLookupByLibrary.simpleMessage(
      "Добавьте хотя бы один пункт todo",
    ),
    "addEvent": MessageLookupByLibrary.simpleMessage("Добавить событие"),
    "addNotesPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Добавьте заметки к задаче",
    ),
    "addTask": MessageLookupByLibrary.simpleMessage("Добавить задачу"),
    "addTodo": MessageLookupByLibrary.simpleMessage("Добавить"),
    "appLanguage": MessageLookupByLibrary.simpleMessage("Язык приложения"),
    "april": MessageLookupByLibrary.simpleMessage("апреля"),
    "august": MessageLookupByLibrary.simpleMessage("августа"),
    "autoThemeChange": MessageLookupByLibrary.simpleMessage("Авто-тема"),
    "calendar": MessageLookupByLibrary.simpleMessage("Календарь"),
    "cancel": MessageLookupByLibrary.simpleMessage("Отмена"),
    "cannotDeleteLastTodo": MessageLookupByLibrary.simpleMessage(
      "Нельзя удалить последний пункт todo",
    ),
    "completed": MessageLookupByLibrary.simpleMessage("Выполнено"),
    "completedTasks": MessageLookupByLibrary.simpleMessage("Выполненные:"),
    "confirmDeleteTask": MessageLookupByLibrary.simpleMessage(
      "Вы действительно хотите удалить эту задачу?",
    ),
    "createTask": MessageLookupByLibrary.simpleMessage("Создание задачи"),
    "createTaskButton": MessageLookupByLibrary.simpleMessage("Создать задачу"),
    "customColor": MessageLookupByLibrary.simpleMessage("Пользовательское"),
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
    "december": MessageLookupByLibrary.simpleMessage("декабря"),
    "delete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "deleteAllTasks": MessageLookupByLibrary.simpleMessage(
      "Удалить все задачи?",
    ),
    "deleteTask": MessageLookupByLibrary.simpleMessage("Удаление задачи"),
    "description": MessageLookupByLibrary.simpleMessage("Описание"),
    "design": MessageLookupByLibrary.simpleMessage("Дизайн"),
    "done": MessageLookupByLibrary.simpleMessage("Готово"),
    "edit": MessageLookupByLibrary.simpleMessage("Редактировать"),
    "editTask": MessageLookupByLibrary.simpleMessage("Редактировать задачу"),
    "editTaskPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Название задачи",
    ),
    "english": MessageLookupByLibrary.simpleMessage("Английский"),
    "enterTaskName": MessageLookupByLibrary.simpleMessage(
      "Введите название задачи",
    ),
    "errorCreatingTask": MessageLookupByLibrary.simpleMessage(
      "Ошибка создания задачи",
    ),
    "eventName": MessageLookupByLibrary.simpleMessage("Название события"),
    "events": MessageLookupByLibrary.simpleMessage("События"),
    "february": MessageLookupByLibrary.simpleMessage("февраля"),
    "hour": MessageLookupByLibrary.simpleMessage("час"),
    "hours": MessageLookupByLibrary.simpleMessage("часа"),
    "hours_plural": MessageLookupByLibrary.simpleMessage("часов"),
    "imageSelected": MessageLookupByLibrary.simpleMessage("Выбрано"),
    "inProgress": MessageLookupByLibrary.simpleMessage("В процессе"),
    "incomplete": MessageLookupByLibrary.simpleMessage("Не выполнено"),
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
    "monthly": MessageLookupByLibrary.simpleMessage("Ежемесячно"),
    "never": MessageLookupByLibrary.simpleMessage("Никогда"),
    "newTodo": MessageLookupByLibrary.simpleMessage("Новый пункт"),
    "newTodoPlaceholder": MessageLookupByLibrary.simpleMessage("Введите текст"),
    "noEvents": MessageLookupByLibrary.simpleMessage("Нет событий"),
    "noNotes": MessageLookupByLibrary.simpleMessage("Нет заметок"),
    "noTasks": MessageLookupByLibrary.simpleMessage("Нет задач"),
    "notes": MessageLookupByLibrary.simpleMessage("Заметки"),
    "notification": MessageLookupByLibrary.simpleMessage("Уведомление"),
    "notificationSettings": MessageLookupByLibrary.simpleMessage(
      "Настройки уведомлений",
    ),
    "november": MessageLookupByLibrary.simpleMessage("ноября"),
    "october": MessageLookupByLibrary.simpleMessage("октября"),
    "overdue": MessageLookupByLibrary.simpleMessage("Просрочено"),
    "overdueBy": m0,
    "remainingDays": m1,
    "remainingHours": m2,
    "repeat": MessageLookupByLibrary.simpleMessage("Повторять"),
    "repeatSettings": MessageLookupByLibrary.simpleMessage(
      "Настройки повторения",
    ),
    "reset": MessageLookupByLibrary.simpleMessage("Сбросить"),
    "russian": MessageLookupByLibrary.simpleMessage("Русский"),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "selectBackgroundImage": MessageLookupByLibrary.simpleMessage(
      "Выберите изображение",
    ),
    "september": MessageLookupByLibrary.simpleMessage("сентября"),
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "taskName": MessageLookupByLibrary.simpleMessage("Название задачи"),
    "taskNamePlaceholder": MessageLookupByLibrary.simpleMessage(
      "Название задачи",
    ),
    "taskProgress": MessageLookupByLibrary.simpleMessage("Прогресс задачи"),
    "tasks": MessageLookupByLibrary.simpleMessage("Задачи"),
    "tasksCompleted": m3,
    "time": MessageLookupByLibrary.simpleMessage("Время"),
    "today": MessageLookupByLibrary.simpleMessage("Сегодня"),
    "todoList": MessageLookupByLibrary.simpleMessage("Список дел"),
    "ukrainian": MessageLookupByLibrary.simpleMessage("Украинский"),
    "weekly": MessageLookupByLibrary.simpleMessage("Еженедельно"),
    "yearly": MessageLookupByLibrary.simpleMessage("Ежегодно"),
  };
}
