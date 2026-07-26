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

  static String m2(nameForUser) => "Владелец: ${nameForUser}";

  static String m3(days, dayWord) => "${days} ${dayWord}";

  static String m4(hours, hourWord) => "${hours} ${hourWord}";

  static String m5(friendsLength, tasksLength) =>
      "Друзья: ${friendsLength} - Общие задачи: ${tasksLength}";

  static String m6(profileName) =>
      "Удалить ${profileName} из вашего списка друзей?";

  static String m7(count) =>
      "${Intl.plural(count, one: 'день', few: 'дня', other: 'дней')}";

  static String m8(interval) =>
      "Будет повторяться ${Intl.plural(interval, one: 'каждый день', few: 'каждые ${interval} дня', other: 'каждые ${interval} дней')}.";

  static String m9(count) =>
      "${Intl.plural(count, one: 'месяц', few: 'месяца', other: 'месяцев')}";

  static String m10(interval) =>
      "Будет повторяться ${Intl.plural(interval, one: 'каждый месяц', few: 'каждые ${interval} месяца', other: 'каждые ${interval} месяцев')}.";

  static String m11(count) =>
      "${Intl.plural(count, one: 'неделю', few: 'недели', other: 'недель')}";

  static String m12(interval, days) =>
      "Будет повторяться ${Intl.plural(interval, one: 'каждую неделю', few: 'каждые ${interval} недели', other: 'каждые ${interval} недель')} в ${days}.";

  static String m13(count) =>
      "${Intl.plural(count, one: 'год', few: 'года', other: 'лет')}";

  static String m14(interval) =>
      "Будет повторяться ${Intl.plural(interval, one: 'каждый год', few: 'каждые ${interval} года', other: 'каждые ${interval} лет')}.";

  static String m15(completed, total) =>
      "Выполнено ${completed} из ${total} задач";

  static String m16(ProfileName) => "${ProfileName} теперь ваш друг.";

  static String m17(completed, total) =>
      "${completed}/${total} задач выполнено";

  static String m18(value, translatedUnit) => "За ${value} ${translatedUnit}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "account": MessageLookupByLibrary.simpleMessage("Аккаунт"),
    "activeLabel": MessageLookupByLibrary.simpleMessage("Активно"),
    "adLoad": MessageLookupByLibrary.simpleMessage(
      "Реклама еще загружается, попробуйте через секунду",
    ),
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
    "addPass": MessageLookupByLibrary.simpleMessage(
      "Пароль добавлен к этому аккаунту.",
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
    "alreadyInUse": MessageLookupByLibrary.simpleMessage(
      "Этот email уже привязан к другому аккаунту.",
    ),
    "analyticsTitle": MessageLookupByLibrary.simpleMessage("Аналитика"),
    "appLanguage": MessageLookupByLibrary.simpleMessage("Язык приложения"),
    "appearance": MessageLookupByLibrary.simpleMessage("Вид"),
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
    "canEdit": MessageLookupByLibrary.simpleMessage("Редактор"),
    "cancel": MessageLookupByLibrary.simpleMessage("Отмена"),
    "cannotDeleteLastTodo": MessageLookupByLibrary.simpleMessage(
      "Нельзя удалить последний пункт todo",
    ),
    "carousel": MessageLookupByLibrary.simpleMessage("Слайдер"),
    "changeAvatar": MessageLookupByLibrary.simpleMessage("Сменить фото"),
    "changeBackground": MessageLookupByLibrary.simpleMessage("Изменить фон"),
    "changeColor": MessageLookupByLibrary.simpleMessage("Изменить цвет"),
    "changeNotifications": MessageLookupByLibrary.simpleMessage(
      "Изменить уведомления",
    ),
    "chooseColor": MessageLookupByLibrary.simpleMessage("Выберите цвет"),
    "chooseDate": MessageLookupByLibrary.simpleMessage("Выберите дату"),
    "colorAndBackground": MessageLookupByLibrary.simpleMessage("Цвет и фон"),
    "completed": MessageLookupByLibrary.simpleMessage("Выполнено"),
    "completedChartHint": MessageLookupByLibrary.simpleMessage(
      "На диаграмме показано, в какие дни недели было выполнено наибольшее количество задач.",
    ),
    "completedChartTitle": MessageLookupByLibrary.simpleMessage(
      "Диаграмма выполненные задач",
    ),
    "completedTask": MessageLookupByLibrary.simpleMessage(
      "Вы выполнили задачу",
    ),
    "completedTasks": MessageLookupByLibrary.simpleMessage("Выполненные"),
    "confirmDeleteEvent": MessageLookupByLibrary.simpleMessage(
      "Вы действительно хотите удалить это событие?",
    ),
    "confirmDeleteTask": MessageLookupByLibrary.simpleMessage(
      "Вы действительно хотите удалить эту задачу?",
    ),
    "confirmPassword": MessageLookupByLibrary.simpleMessage(
      "Подтвердите пароль",
    ),
    "congrats": MessageLookupByLibrary.simpleMessage("Поздравляем!"),
    "continueButton": MessageLookupByLibrary.simpleMessage("Продолжить"),
    "continueGoogle": MessageLookupByLibrary.simpleMessage(
      "Продолжить с Google",
    ),
    "continueReward": MessageLookupByLibrary.simpleMessage("Продолжить"),
    "createAccount": MessageLookupByLibrary.simpleMessage("Создать аккаунт"),
    "createAccountSubtitle": MessageLookupByLibrary.simpleMessage(
      "Ваш текущий профиль и задачи на этом устройстве будут использованы как начальные данные для нового аккаунта.(если они есть)",
    ),
    "createEventButton": MessageLookupByLibrary.simpleMessage(
      "Создать событие",
    ),
    "createProfile": MessageLookupByLibrary.simpleMessage("Создать"),
    "createTask": MessageLookupByLibrary.simpleMessage("Создание задачи"),
    "createTaskButton": MessageLookupByLibrary.simpleMessage("Создать задачу"),
    "custom": MessageLookupByLibrary.simpleMessage("Пользовательское"),
    "daily": MessageLookupByLibrary.simpleMessage("Ежедневно"),
    "darkTheme": MessageLookupByLibrary.simpleMessage("Тёмная тема"),
    "darkThemeOffTime": MessageLookupByLibrary.simpleMessage("Светлая"),
    "darkThemeOnTime": MessageLookupByLibrary.simpleMessage("Тёмная"),
    "date": MessageLookupByLibrary.simpleMessage("Дата"),
    "dateAndTime": MessageLookupByLibrary.simpleMessage("Дата и время"),
    "day": MessageLookupByLibrary.simpleMessage("день"),
    "days": MessageLookupByLibrary.simpleMessage("дня"),
    "days_plural": MessageLookupByLibrary.simpleMessage("дней"),
    "deadline": MessageLookupByLibrary.simpleMessage("Дедлайн:"),
    "december": MessageLookupByLibrary.simpleMessage("декабря"),
    "defaultName": MessageLookupByLibrary.simpleMessage("Мой профиль"),
    "delete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "deleteAllEvents": MessageLookupByLibrary.simpleMessage(
      "Удалить все события?",
    ),
    "deleteAllTasks": MessageLookupByLibrary.simpleMessage(
      "Удалить все задачи?",
    ),
    "deleteEvent": MessageLookupByLibrary.simpleMessage("Удаление события"),
    "deleteImage": MessageLookupByLibrary.simpleMessage("Удалить изображение"),
    "deleteProfile": MessageLookupByLibrary.simpleMessage("Удалить профиль"),
    "deleteSubtitle": MessageLookupByLibrary.simpleMessage(
      "Это действие удалит ваш текущий профиль, а также локальные задачи и события на этом устройстве. Если у вас были подключены социальные функции, они также будут удалены.\n\nВы вернетесь на начальный экран и сможете создать новый профиль",
    ),
    "deleteTask": MessageLookupByLibrary.simpleMessage("Удаление задачи"),
    "description": MessageLookupByLibrary.simpleMessage("Описание"),
    "design": MessageLookupByLibrary.simpleMessage("Дизайн"),
    "done": MessageLookupByLibrary.simpleMessage("Готово"),
    "durationRepeat": MessageLookupByLibrary.simpleMessage("Длительность"),
    "edit": MessageLookupByLibrary.simpleMessage("Редактировать"),
    "editName": MessageLookupByLibrary.simpleMessage("Изменить имя"),
    "editTask": MessageLookupByLibrary.simpleMessage("Редактировать задачу"),
    "editTaskPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Название задачи",
    ),
    "efficiency": MessageLookupByLibrary.simpleMessage("Эфф."),
    "email": MessageLookupByLibrary.simpleMessage("Електронная почта"),
    "endDate": MessageLookupByLibrary.simpleMessage("Дата окончания"),
    "endTime": MessageLookupByLibrary.simpleMessage("Конец"),
    "endTimeCondition": MessageLookupByLibrary.simpleMessage(
      "Время окончания не может быть раньше времени начала",
    ),
    "english": MessageLookupByLibrary.simpleMessage("Английский"),
    "enterName": MessageLookupByLibrary.simpleMessage("Введите имя"),
    "enterTaskName": MessageLookupByLibrary.simpleMessage(
      "Введите название задачи",
    ),
    "errorCreatingTask": MessageLookupByLibrary.simpleMessage(
      "Ошибка создания задачи",
    ),
    "errorDelete": MessageLookupByLibrary.simpleMessage(
      "Произошла ошибка при удалении аккаунта.",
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
    "firstLaunch": MessageLookupByLibrary.simpleMessage("ПЕРВЫЙ ЗАПУСК"),
    "friday": MessageLookupByLibrary.simpleMessage("Пт"),
    "fridayOneLetter": MessageLookupByLibrary.simpleMessage("П"),
    "friends": MessageLookupByLibrary.simpleMessage("Друзья"),
    "good": MessageLookupByLibrary.simpleMessage("Хороший"),
    "grid": MessageLookupByLibrary.simpleMessage("Сетка"),
    "helper": MessageLookupByLibrary.simpleMessage(
      "Это имя будет показано в профиле и аналитике.",
    ),
    "hide": MessageLookupByLibrary.simpleMessage("Спрятать"),
    "hour": MessageLookupByLibrary.simpleMessage("час"),
    "hours": MessageLookupByLibrary.simpleMessage("часа"),
    "hours_plural": MessageLookupByLibrary.simpleMessage("часов"),
    "idCopied": MessageLookupByLibrary.simpleMessage("ID профиля скопирован"),
    "imageSelected": MessageLookupByLibrary.simpleMessage("Выбрано"),
    "inProgress": MessageLookupByLibrary.simpleMessage("В процессе:"),
    "incomplete": MessageLookupByLibrary.simpleMessage("Не выполнено"),
    "infinity": MessageLookupByLibrary.simpleMessage("Бесконечно"),
    "inputLabel": MessageLookupByLibrary.simpleMessage("Как вас называть?"),
    "january": MessageLookupByLibrary.simpleMessage("января"),
    "july": MessageLookupByLibrary.simpleMessage("июля"),
    "june": MessageLookupByLibrary.simpleMessage("июня"),
    "language": MessageLookupByLibrary.simpleMessage("Язык"),
    "lessThanAnHour": MessageLookupByLibrary.simpleMessage("Меньше часа"),
    "list": MessageLookupByLibrary.simpleMessage("Список"),
    "localeName": MessageLookupByLibrary.simpleMessage("Русский"),
    "march": MessageLookupByLibrary.simpleMessage("марта"),
    "markAsCompleted": MessageLookupByLibrary.simpleMessage(
      "Отметить выполненной",
    ),
    "may": MessageLookupByLibrary.simpleMessage("мая"),
    "medium": MessageLookupByLibrary.simpleMessage("Средний"),
    "monday": MessageLookupByLibrary.simpleMessage("Пн"),
    "mondayOneLetter": MessageLookupByLibrary.simpleMessage("П"),
    "monthly": MessageLookupByLibrary.simpleMessage("Ежемесячно"),
    "nameDialogSubtitle": MessageLookupByLibrary.simpleMessage(
      "Выберите, как ваше имя будет отображаться в профиле.",
    ),
    "never": MessageLookupByLibrary.simpleMessage("Никогда"),
    "newImage": MessageLookupByLibrary.simpleMessage(
      "Выбрать новое изображение",
    ),
    "newTodo": MessageLookupByLibrary.simpleMessage("Новый пункт"),
    "newTodoPlaceholder": MessageLookupByLibrary.simpleMessage("Введите текст"),
    "noColor": MessageLookupByLibrary.simpleMessage("Без цвета"),
    "noCompletedTasks": MessageLookupByLibrary.simpleMessage(
      "Выполненых задач пока нет.",
    ),
    "noEvents": MessageLookupByLibrary.simpleMessage("Нет событий"),
    "noEventsForToday": MessageLookupByLibrary.simpleMessage(
      "Нет событий на сегодня",
    ),
    "noFriends": MessageLookupByLibrary.simpleMessage(
      "Друзей пока нет. Нажмите на значок добавления в правом верхнем углу, чтобы выполнить поиск по имени или ID профиля.",
    ),
    "noFriendsRemote": MessageLookupByLibrary.simpleMessage(
      "Список друзей пуст.",
    ),
    "noNotes": MessageLookupByLibrary.simpleMessage("Нет заметок"),
    "noRepeat": MessageLookupByLibrary.simpleMessage("Не повторяется"),
    "noRepeatLabel": MessageLookupByLibrary.simpleMessage("Не повторять"),
    "noShared": MessageLookupByLibrary.simpleMessage("Нет общих задач."),
    "noTasks": MessageLookupByLibrary.simpleMessage("Нет задач"),
    "notEnabled": MessageLookupByLibrary.simpleMessage(
      "Вход по email и паролю пока не включен.",
    ),
    "notMatchPass": MessageLookupByLibrary.simpleMessage("Пароли не совпадают"),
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
    "or": MessageLookupByLibrary.simpleMessage("или"),
    "overdue": MessageLookupByLibrary.simpleMessage("Просрочено"),
    "overdueBy": m1,
    "owner": MessageLookupByLibrary.simpleMessage("Владелец"),
    "ownerLabel": m2,
    "passAndEmail": MessageLookupByLibrary.simpleMessage(
      "Входите в этот аккаунт также через email и пароль.",
    ),
    "passSet": MessageLookupByLibrary.simpleMessage(
      "Для этого аккаунта уже установлен пароль.",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Пароль (мин.8)"),
    "passwordSignIn": MessageLookupByLibrary.simpleMessage("Пароль"),
    "patreon": MessageLookupByLibrary.simpleMessage("Патреон"),
    "patreonSub": MessageLookupByLibrary.simpleMessage("Стать патроном"),
    "previewName": MessageLookupByLibrary.simpleMessage("Ваше имя"),
    "previewSubtitle": MessageLookupByLibrary.simpleMessage(
      "После продолжения откроется основной экран приложения с уже настроенным профилем.",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Профиль"),
    "profileID": MessageLookupByLibrary.simpleMessage("Профиль ID"),
    "profileSetup": MessageLookupByLibrary.simpleMessage("Создание аккаунта"),
    "profileStyle": MessageLookupByLibrary.simpleMessage("Стиль профиля"),
    "remainingDays": m3,
    "remainingHours": m4,
    "remoteFTNum": m5,
    "remoteTodo": MessageLookupByLibrary.simpleMessage("выполнено"),
    "remove": MessageLookupByLibrary.simpleMessage("Удалить"),
    "removeFriend": MessageLookupByLibrary.simpleMessage("Удалить из друзей"),
    "removeFriendDesc": m6,
    "repeat": MessageLookupByLibrary.simpleMessage("Повторять"),
    "repeatDaily": MessageLookupByLibrary.simpleMessage("Ежедневно"),
    "repeatDailyInterval": m7,
    "repeatDailySummary": m8,
    "repeatMonthly": MessageLookupByLibrary.simpleMessage("Ежемесячно"),
    "repeatMonthlyInterval": m9,
    "repeatMonthlySummary": m10,
    "repeatSettings": MessageLookupByLibrary.simpleMessage(
      "Настройки повторения",
    ),
    "repeatTimes": MessageLookupByLibrary.simpleMessage(
      "Количество повторений",
    ),
    "repeatWeekly": MessageLookupByLibrary.simpleMessage("Еженедельно"),
    "repeatWeeklyInterval": m11,
    "repeatWeeklySummary": m12,
    "repeatYearly": MessageLookupByLibrary.simpleMessage("Ежегодно"),
    "repeatYearlyInterval": m13,
    "repeatYearlySummary": m14,
    "reportHeadline": m15,
    "reset": MessageLookupByLibrary.simpleMessage("Сбросить"),
    "russian": MessageLookupByLibrary.simpleMessage("Русский"),
    "saturday": MessageLookupByLibrary.simpleMessage("Сб"),
    "saturdayOneLetter": MessageLookupByLibrary.simpleMessage("С"),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "securityPurpose": MessageLookupByLibrary.simpleMessage(
      "В целях безопасности, пожалуйста, выйдите из аккаунта и войдите снова перед удалением.",
    ),
    "selectBackgroundImage": MessageLookupByLibrary.simpleMessage(
      "Выберите изображение",
    ),
    "selectTime": MessageLookupByLibrary.simpleMessage("Выберите время"),
    "september": MessageLookupByLibrary.simpleMessage("сентября"),
    "setPassword": MessageLookupByLibrary.simpleMessage("Установить пароль"),
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "sharedTaskAppear": MessageLookupByLibrary.simpleMessage(
      "Статистика совместных задач отобразится здесь после того, как вы подключите этот профиль к социальным сетям.",
    ),
    "sharedTasks": MessageLookupByLibrary.simpleMessage("Общие задачи"),
    "sharedWorkspace": MessageLookupByLibrary.simpleMessage(
      "Общее пространство",
    ),
    "sharedWorkspaceSub": MessageLookupByLibrary.simpleMessage(
      "Совместные задачи, общие ответственные и живой статус выполнения.",
    ),
    "show": MessageLookupByLibrary.simpleMessage("Показать"),
    "signIn": MessageLookupByLibrary.simpleMessage("Войти"),
    "signInAccount": MessageLookupByLibrary.simpleMessage("Войти в аккаунт"),
    "signInSubtitle": MessageLookupByLibrary.simpleMessage(
      "После входа в систему приложение восстановит синхронизированное состояние учетной записи для этого пользователя.",
    ),
    "signOut": MessageLookupByLibrary.simpleMessage("Выйти с профиля"),
    "snackFriend": m16,
    "specifiedTimes": MessageLookupByLibrary.simpleMessage(
      "Заданное количество раз",
    ),
    "strong": MessageLookupByLibrary.simpleMessage("Отличный"),
    "strongPass": MessageLookupByLibrary.simpleMessage(
      "Придумайте надёжный пароль для защиты аккаунта",
    ),
    "subtitleProfile": MessageLookupByLibrary.simpleMessage(
      "Выберите имя для профиля. Фото и стиль можно будет поменять позже в самом профиле.",
    ),
    "sunday": MessageLookupByLibrary.simpleMessage("Вс"),
    "sundayOneLetter": MessageLookupByLibrary.simpleMessage("В"),
    "supportAd": MessageLookupByLibrary.simpleMessage("Поддержать бесплатно"),
    "supportMe": MessageLookupByLibrary.simpleMessage("Поддержать меня"),
    "taskName": MessageLookupByLibrary.simpleMessage("Название"),
    "taskNamePlaceholder": MessageLookupByLibrary.simpleMessage(
      "Название задачи",
    ),
    "taskProgress": MessageLookupByLibrary.simpleMessage("Прогресс задачи"),
    "tasks": MessageLookupByLibrary.simpleMessage("Задачи"),
    "tasksCompleted": m17,
    "thirty_min": MessageLookupByLibrary.simpleMessage("За 30 минут"),
    "thursday": MessageLookupByLibrary.simpleMessage("Чт"),
    "thursdayOneLetter": MessageLookupByLibrary.simpleMessage("Ч"),
    "time": MessageLookupByLibrary.simpleMessage("Время"),
    "today": MessageLookupByLibrary.simpleMessage("Сегодня"),
    "todoList": MessageLookupByLibrary.simpleMessage("Список дел"),
    "translatedUnit": m18,
    "tuesday": MessageLookupByLibrary.simpleMessage("Вт"),
    "tuesdayOneLetter": MessageLookupByLibrary.simpleMessage("В"),
    "turnOnNotifications": MessageLookupByLibrary.simpleMessage(
      "Включить уведомления",
    ),
    "ukrainian": MessageLookupByLibrary.simpleMessage("Украинский"),
    "unDone": MessageLookupByLibrary.simpleMessage(
      "Это действие нельзя отменить.",
    ),
    "unknownUser": MessageLookupByLibrary.simpleMessage(
      "Неизвестный пользователь",
    ),
    "until": MessageLookupByLibrary.simpleMessage("До"),
    "viewOnly": MessageLookupByLibrary.simpleMessage("Просмотр"),
    "visibleShared": MessageLookupByLibrary.simpleMessage("Ваши общие задачи"),
    "watchAd": MessageLookupByLibrary.simpleMessage("Реклама"),
    "weak": MessageLookupByLibrary.simpleMessage("Слабый"),
    "weakPass": MessageLookupByLibrary.simpleMessage(
      "Выберите более надежный пароль.",
    ),
    "wednesday": MessageLookupByLibrary.simpleMessage("Ср"),
    "wednesdayOneLetter": MessageLookupByLibrary.simpleMessage("С"),
    "weekly": MessageLookupByLibrary.simpleMessage("Еженедельно"),
    "yearly": MessageLookupByLibrary.simpleMessage("Ежегодно"),
  };
}
