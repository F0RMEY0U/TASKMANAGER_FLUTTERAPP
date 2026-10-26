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

  static String m0(name) => "Назначено: ${name}";

  static String m1(title) =>
      "Удалить «${title}» у всех участников? Это действие нельзя отменить.";

  static String m2(count) =>
      "${Intl.plural(count, one: 'Каждый', other: 'Каждые')}";

  static String m3(profileName) =>
      "Пользователь ${profileName} удалён из друзей.";

  static String m4(profileName) =>
      "Запрос в друзья пользователю ${profileName} отменён.";

  static String m5(profileName) => "Запрос от ${profileName} отклонён.";

  static String m6(profileName) =>
      "Запрос в друзья отправлен пользователю ${profileName}.";

  static String m7(title) =>
      "Выйти из «${title}»? Все назначенные вам пункты будут переназначены владельцу задачи.";

  static String m8(profileName) => "${profileName} (владелец)";

  static String m9(days, dayWord) => "Просрочено на ${days} ${dayWord}";

  static String m10(nameForUser) => "Владелец: ${nameForUser}";

  static String m11(days, dayWord) => "${days} ${dayWord}";

  static String m12(hours, hourWord) => "${hours} ${hourWord}";

  static String m13(friendsLength, tasksLength) =>
      "Друзья: ${friendsLength} - Общие задачи: ${tasksLength}";

  static String m14(profileName) =>
      "Удалить ${profileName} из вашего списка друзей?";

  static String m15(count) =>
      "${Intl.plural(count, one: 'день', few: 'дня', other: 'дней')}";

  static String m16(interval) =>
      "Будет повторяться ${Intl.plural(interval, one: 'каждый день', few: 'каждые ${interval} дня', other: 'каждые ${interval} дней')}.";

  static String m17(count) =>
      "${Intl.plural(count, one: 'месяц', few: 'месяца', other: 'месяцев')}";

  static String m18(interval) =>
      "Будет повторяться ${Intl.plural(interval, one: 'каждый месяц', few: 'каждые ${interval} месяца', other: 'каждые ${interval} месяцев')}.";

  static String m19(count) =>
      "${Intl.plural(count, one: 'неделю', few: 'недели', other: 'недель')}";

  static String m20(interval, days) =>
      "Будет повторяться ${Intl.plural(interval, one: 'каждую неделю', few: 'каждые ${interval} недели', other: 'каждые ${interval} недель')} в ${days}.";

  static String m21(count) =>
      "${Intl.plural(count, one: 'год', few: 'года', other: 'лет')}";

  static String m22(interval) =>
      "Будет повторяться ${Intl.plural(interval, one: 'каждый год', few: 'каждые ${interval} года', other: 'каждые ${interval} лет')}.";

  static String m23(completed, total) =>
      "Выполнено ${completed} из ${total} задач";

  static String m24(date) => "Запланировано на ${date}";

  static String m25(ProfileName) => "${ProfileName} теперь ваш друг.";

  static String m26(completed, total) =>
      "${completed}/${total} задач выполнено";

  static String m27(title, name) =>
      "Пункт «${title}» будет назначен пользователю ${name}.";

  static String m28(name) => "Этот пункт будет назначен пользователю ${name}.";

  static String m29(completed, total) => "${completed}/${total} выполнено";

  static String m30(value, translatedUnit) => "За ${value} ${translatedUnit}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "accept": MessageLookupByLibrary.simpleMessage("Принять"),
    "account": MessageLookupByLibrary.simpleMessage("Аккаунт"),
    "activeLabel": MessageLookupByLibrary.simpleMessage("Активно"),
    "adLoad": MessageLookupByLibrary.simpleMessage(
      "Реклама еще загружается, попробуйте через секунду",
    ),
    "addAtLeastOneSharedTodo": MessageLookupByLibrary.simpleMessage(
      "Добавьте хотя бы один пункт перед созданием общей задачи.",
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
    "addFriend": MessageLookupByLibrary.simpleMessage("Добавить друга"),
    "addFriends": MessageLookupByLibrary.simpleMessage("Добавить друзей"),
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
    "addTodoItem": MessageLookupByLibrary.simpleMessage("Добавить пункт"),
    "addTodoItemDescription": MessageLookupByLibrary.simpleMessage(
      "Создайте следующий шаг и сразу назначьте его участнику.",
    ),
    "allEvents": MessageLookupByLibrary.simpleMessage("Все события"),
    "alreadyInUse": MessageLookupByLibrary.simpleMessage(
      "Этот email уже привязан к другому аккаунту.",
    ),
    "analyticsTitle": MessageLookupByLibrary.simpleMessage("Аналитика"),
    "appLanguage": MessageLookupByLibrary.simpleMessage("Язык приложения"),
    "appearance": MessageLookupByLibrary.simpleMessage("Вид"),
    "april": MessageLookupByLibrary.simpleMessage("апреля"),
    "assignNewTodoTo": MessageLookupByLibrary.simpleMessage(
      "Назначить новый пункт",
    ),
    "assignTo": MessageLookupByLibrary.simpleMessage("Назначить"),
    "assignTodoDescription": MessageLookupByLibrary.simpleMessage(
      "Выберите ответственного за этот пункт общей задачи.",
    ),
    "assignedTo": m0,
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
    "canEditThisTask": MessageLookupByLibrary.simpleMessage(
      "Может редактировать задачу",
    ),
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
    "createFirst": MessageLookupByLibrary.simpleMessage(
      "Сначала создайте профиль.",
    ),
    "createProfile": MessageLookupByLibrary.simpleMessage("Создать"),
    "createSharedTask": MessageLookupByLibrary.simpleMessage(
      "Создать общую задачу",
    ),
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
    "deadlineTitle": MessageLookupByLibrary.simpleMessage("Срок"),
    "december": MessageLookupByLibrary.simpleMessage("декабря"),
    "decline": MessageLookupByLibrary.simpleMessage("Отклонить"),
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
    "deleteSharedTask": MessageLookupByLibrary.simpleMessage(
      "Удалить общую задачу",
    ),
    "deleteSharedTaskConfirmation": m1,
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
    "editParticipantsOwnerOnly": MessageLookupByLibrary.simpleMessage(
      "Изменять участников может только владелец задачи.",
    ),
    "editSharedTask": MessageLookupByLibrary.simpleMessage(
      "Изменить общую задачу",
    ),
    "editTask": MessageLookupByLibrary.simpleMessage("Редактировать задачу"),
    "editTaskPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Название задачи",
    ),
    "editingAccess": MessageLookupByLibrary.simpleMessage(
      "Доступ к редактированию",
    ),
    "editingAccessDescription": MessageLookupByLibrary.simpleMessage(
      "Только владелец и редакторы могут изменять задачу, добавлять пункты и назначать ответственных. Назначенные участники могут отмечать свои пункты выполненными.",
    ),
    "editingAccessUpdated": MessageLookupByLibrary.simpleMessage(
      "Доступ к редактированию обновлён.",
    ),
    "efficiency": MessageLookupByLibrary.simpleMessage("Эфф."),
    "email": MessageLookupByLibrary.simpleMessage("Електронная почта"),
    "enableSocialFeatures": MessageLookupByLibrary.simpleMessage(
      "Включить социальные функции",
    ),
    "enableSocialFeaturesForSharedTaskDetails":
        MessageLookupByLibrary.simpleMessage(
          "Включите социальные функции, чтобы открыть общую задачу.",
        ),
    "enableSocialFeaturesToSearch": MessageLookupByLibrary.simpleMessage(
      "Сначала включите социальные функции, чтобы искать друзей.",
    ),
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
    "every": m2,
    "february": MessageLookupByLibrary.simpleMessage("февраля"),
    "fifteen_min": MessageLookupByLibrary.simpleMessage("За 15 минут"),
    "firstLaunch": MessageLookupByLibrary.simpleMessage("ПЕРВЫЙ ЗАПУСК"),
    "firstTodoHint": MessageLookupByLibrary.simpleMessage(
      "Подготовить первый просмотр макета",
    ),
    "firstTodoPrompt": MessageLookupByLibrary.simpleMessage(
      "Введите первый пункт и выберите ответственного.",
    ),
    "friday": MessageLookupByLibrary.simpleMessage("Пт"),
    "fridayOneLetter": MessageLookupByLibrary.simpleMessage("П"),
    "friendRemoved": m3,
    "friendRequestCancelled": m4,
    "friendRequestDeclined": m5,
    "friendRequestSent": m6,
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
    "incomingRequests": MessageLookupByLibrary.simpleMessage(
      "Входящие запросы",
    ),
    "incomplete": MessageLookupByLibrary.simpleMessage("Не выполнено"),
    "infinity": MessageLookupByLibrary.simpleMessage("Бесконечно"),
    "initialTodoFlow": MessageLookupByLibrary.simpleMessage(
      "Начальный список дел",
    ),
    "initialTodoFlowDescription": MessageLookupByLibrary.simpleMessage(
      "Добавьте первые пункты, которые должна выполнить команда.",
    ),
    "inputLabel": MessageLookupByLibrary.simpleMessage("Как вас называть?"),
    "january": MessageLookupByLibrary.simpleMessage("января"),
    "july": MessageLookupByLibrary.simpleMessage("июля"),
    "june": MessageLookupByLibrary.simpleMessage("июня"),
    "language": MessageLookupByLibrary.simpleMessage("Язык"),
    "leave": MessageLookupByLibrary.simpleMessage("Выйти"),
    "leaveSharedTask": MessageLookupByLibrary.simpleMessage(
      "Выйти из общей задачи",
    ),
    "leaveSharedTaskConfirmation": m7,
    "legal": MessageLookupByLibrary.simpleMessage("Юридическая информация"),
    "lessThanAnHour": MessageLookupByLibrary.simpleMessage("Меньше часа"),
    "lightweightTaskHint": MessageLookupByLibrary.simpleMessage(
      "Можно оставить задачу без заметок или использовать общие пункты ниже для координации работы.",
    ),
    "list": MessageLookupByLibrary.simpleMessage("Список"),
    "localeName": MessageLookupByLibrary.simpleMessage("Русский"),
    "manageEditAccessOwnerOnly": MessageLookupByLibrary.simpleMessage(
      "Управлять доступом к редактированию может только владелец задачи.",
    ),
    "manageParticipants": MessageLookupByLibrary.simpleMessage(
      "Управление участниками",
    ),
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
    "nameOwner": m8,
    "never": MessageLookupByLibrary.simpleMessage("Никогда"),
    "newImage": MessageLookupByLibrary.simpleMessage(
      "Выбрать новое изображение",
    ),
    "newSharedTask": MessageLookupByLibrary.simpleMessage("Новая общая задача"),
    "newTodo": MessageLookupByLibrary.simpleMessage("Новый пункт"),
    "newTodoAdded": MessageLookupByLibrary.simpleMessage(
      "Новый пункт добавлен.",
    ),
    "newTodoPlaceholder": MessageLookupByLibrary.simpleMessage("Введите текст"),
    "noAdditionalNotes": MessageLookupByLibrary.simpleMessage(
      "У этой задачи пока нет дополнительных заметок.",
    ),
    "noAvailableProfiles": MessageLookupByLibrary.simpleMessage(
      "Сейчас нет доступных профилей для добавления.",
    ),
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
    "noProfilesFound": MessageLookupByLibrary.simpleMessage(
      "По вашему запросу профили не найдены.",
    ),
    "noRepeat": MessageLookupByLibrary.simpleMessage("Не повторяется"),
    "noRepeatLabel": MessageLookupByLibrary.simpleMessage("Не повторять"),
    "noShared": MessageLookupByLibrary.simpleMessage("Нет общих задач."),
    "noSharedTasksDescription": MessageLookupByLibrary.simpleMessage(
      "Создайте первую общую задачу и назначьте её пункты друзьям с помощью кнопок выше.",
    ),
    "noSharedTasksYet": MessageLookupByLibrary.simpleMessage(
      "Общих задач пока нет",
    ),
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
    "onlyOwnerCanDeleteSharedTask": MessageLookupByLibrary.simpleMessage(
      "Удалить эту общую задачу может только владелец.",
    ),
    "or": MessageLookupByLibrary.simpleMessage("или"),
    "outgoingRequests": MessageLookupByLibrary.simpleMessage(
      "Исходящие запросы",
    ),
    "overdue": MessageLookupByLibrary.simpleMessage("Просрочено"),
    "overdueBy": m9,
    "owner": MessageLookupByLibrary.simpleMessage("Владелец"),
    "ownerEditDefaultDescription": MessageLookupByLibrary.simpleMessage(
      "По умолчанию задачу может редактировать только владелец. После создания он сможет предоставить доступ выбранным участникам на странице задачи.",
    ),
    "ownerLabel": m10,
    "participants": MessageLookupByLibrary.simpleMessage("Участники"),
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
    "privacy": MessageLookupByLibrary.simpleMessage("Конфиденциальность"),
    "profile": MessageLookupByLibrary.simpleMessage("Профиль"),
    "profileID": MessageLookupByLibrary.simpleMessage("Профиль ID"),
    "profileSetup": MessageLookupByLibrary.simpleMessage("Создание аккаунта"),
    "profileStyle": MessageLookupByLibrary.simpleMessage("Стиль профиля"),
    "reassignTodo": MessageLookupByLibrary.simpleMessage(
      "Сменить ответственного",
    ),
    "refresh": MessageLookupByLibrary.simpleMessage("Обновить"),
    "remainingDays": m11,
    "remainingHours": m12,
    "remoteFTNum": m13,
    "remoteTodo": MessageLookupByLibrary.simpleMessage("выполнено"),
    "remove": MessageLookupByLibrary.simpleMessage("Удалить"),
    "removeFriend": MessageLookupByLibrary.simpleMessage("Удалить из друзей"),
    "removeFriendDesc": m14,
    "removeTodo": MessageLookupByLibrary.simpleMessage("Удалить пункт"),
    "repeat": MessageLookupByLibrary.simpleMessage("Повторять"),
    "repeatDaily": MessageLookupByLibrary.simpleMessage("Ежедневно"),
    "repeatDailyInterval": m15,
    "repeatDailySummary": m16,
    "repeatMonthly": MessageLookupByLibrary.simpleMessage("Ежемесячно"),
    "repeatMonthlyInterval": m17,
    "repeatMonthlySummary": m18,
    "repeatSettings": MessageLookupByLibrary.simpleMessage(
      "Настройки повторения",
    ),
    "repeatTimes": MessageLookupByLibrary.simpleMessage(
      "Количество повторений",
    ),
    "repeatWeekly": MessageLookupByLibrary.simpleMessage("Еженедельно"),
    "repeatWeeklyInterval": m19,
    "repeatWeeklySummary": m20,
    "repeatYearly": MessageLookupByLibrary.simpleMessage("Ежегодно"),
    "repeatYearlyInterval": m21,
    "repeatYearlySummary": m22,
    "reportHeadline": m23,
    "request": MessageLookupByLibrary.simpleMessage("Отправить запрос"),
    "reset": MessageLookupByLibrary.simpleMessage("Сбросить"),
    "russian": MessageLookupByLibrary.simpleMessage("Русский"),
    "saturday": MessageLookupByLibrary.simpleMessage("Сб"),
    "saturdayOneLetter": MessageLookupByLibrary.simpleMessage("С"),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "saveAccess": MessageLookupByLibrary.simpleMessage("Сохранить доступ"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Сохранить изменения"),
    "saveParticipants": MessageLookupByLibrary.simpleMessage(
      "Сохранить участников",
    ),
    "scheduledForDate": m24,
    "searchProfileDescription": MessageLookupByLibrary.simpleMessage(
      "Профили появятся только после ввода полного имени или точного ID профиля.",
    ),
    "searchProfileHint": MessageLookupByLibrary.simpleMessage(
      "Полное имя или ID профиля",
    ),
    "securityPurpose": MessageLookupByLibrary.simpleMessage(
      "В целях безопасности, пожалуйста, выйдите из аккаунта и войдите снова перед удалением.",
    ),
    "selectBackgroundImage": MessageLookupByLibrary.simpleMessage(
      "Выберите изображение",
    ),
    "selectTime": MessageLookupByLibrary.simpleMessage("Выберите время"),
    "september": MessageLookupByLibrary.simpleMessage("сентября"),
    "setLocalProfileNameFirst": MessageLookupByLibrary.simpleMessage(
      "Сначала укажите имя локального профиля.",
    ),
    "setPassword": MessageLookupByLibrary.simpleMessage("Установить пароль"),
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "sharedTask": MessageLookupByLibrary.simpleMessage("Общая задача"),
    "sharedTaskAppear": MessageLookupByLibrary.simpleMessage(
      "Статистика совместных задач отобразится здесь после того, как вы подключите этот профиль к социальным сетям.",
    ),
    "sharedTaskDeadlineDescription": MessageLookupByLibrary.simpleMessage(
      "Выберите дату и время выполнения общей задачи.",
    ),
    "sharedTaskDeleted": MessageLookupByLibrary.simpleMessage(
      "Общая задача удалена.",
    ),
    "sharedTaskDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "Добавьте контекст, ожидаемый результат или заметки для команды.",
    ),
    "sharedTaskLeft": MessageLookupByLibrary.simpleMessage(
      "Вы вышли из общей задачи.",
    ),
    "sharedTaskNotificationsOff": MessageLookupByLibrary.simpleMessage(
      "Уведомления общей задачи выключены.",
    ),
    "sharedTaskNotificationsUpdated": MessageLookupByLibrary.simpleMessage(
      "Уведомления общей задачи обновлены.",
    ),
    "sharedTaskParticipantsDescription": MessageLookupByLibrary.simpleMessage(
      "Пригласите участников сейчас. Владелец сможет предоставить доступ к редактированию позже.",
    ),
    "sharedTaskTitleHint": MessageLookupByLibrary.simpleMessage(
      "Введите название",
    ),
    "sharedTaskUnavailable": MessageLookupByLibrary.simpleMessage(
      "Эта общая задача больше недоступна вашему профилю.",
    ),
    "sharedTaskUpdated": MessageLookupByLibrary.simpleMessage(
      "Общая задача обновлена.",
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
    "snackFriend": m25,
    "socialFeaturesDisabledTitle": MessageLookupByLibrary.simpleMessage(
      "Социальные функции пока не включены.",
    ),
    "socialFeaturesFriendsDescription": MessageLookupByLibrary.simpleMessage(
      "Включите их, чтобы добавлять друзей, получать запросы и совместно работать над общими задачами.",
    ),
    "socialFeaturesProfileDisconnectedTitle":
        MessageLookupByLibrary.simpleMessage(
          "Этот локальный профиль пока не подключён к социальным функциям.",
        ),
    "socialFeaturesSharedTasksDescription": MessageLookupByLibrary.simpleMessage(
      "Подключите его, чтобы создавать общие задачи, добавлять друзей и синхронизировать совместную работу между устройствами.",
    ),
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
    "taskBasics": MessageLookupByLibrary.simpleMessage("Основные сведения"),
    "taskBasicsDescription": MessageLookupByLibrary.simpleMessage(
      "Укажите название и краткое описание для всех участников.",
    ),
    "taskEditPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Изменять эту задачу могут только владелец или редакторы.",
    ),
    "taskName": MessageLookupByLibrary.simpleMessage("Название"),
    "taskNamePlaceholder": MessageLookupByLibrary.simpleMessage(
      "Название задачи",
    ),
    "taskParticipants": MessageLookupByLibrary.simpleMessage(
      "Участники задачи",
    ),
    "taskProgress": MessageLookupByLibrary.simpleMessage("Прогресс задачи"),
    "tasks": MessageLookupByLibrary.simpleMessage("Задачи"),
    "tasksCompleted": m26,
    "terms": MessageLookupByLibrary.simpleMessage("Условия использования"),
    "thirty_min": MessageLookupByLibrary.simpleMessage("За 30 минут"),
    "thursday": MessageLookupByLibrary.simpleMessage("Чт"),
    "thursdayOneLetter": MessageLookupByLibrary.simpleMessage("Ч"),
    "time": MessageLookupByLibrary.simpleMessage("Время"),
    "titledTodoAssignedTo": m27,
    "today": MessageLookupByLibrary.simpleMessage("Сегодня"),
    "todoAssignedTo": m28,
    "todoContent": MessageLookupByLibrary.simpleMessage("Содержание пункта"),
    "todoContentDescription": MessageLookupByLibrary.simpleMessage(
      "Введите короткое и понятное название.",
    ),
    "todoFlow": MessageLookupByLibrary.simpleMessage("Ход выполнения"),
    "todoFlowDescription": MessageLookupByLibrary.simpleMessage(
      "Новые пункты можно назначать любому участнику общей задачи, а ответственные могут отмечать свои пункты выполненными.",
    ),
    "todoList": MessageLookupByLibrary.simpleMessage("Список дел"),
    "todoTitle": MessageLookupByLibrary.simpleMessage("Название пункта"),
    "todoTitleHintQa": MessageLookupByLibrary.simpleMessage(
      "Подготовить QA-чеклист для выпуска",
    ),
    "todoUpdatePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Изменять этот пункт могут только владелец, редакторы или назначенный участник.",
    ),
    "todosDone": m29,
    "translatedUnit": m30,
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
    "viewModeTitle": MessageLookupByLibrary.simpleMessage("Вид отображения"),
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
    "you": MessageLookupByLibrary.simpleMessage("Вы"),
  };
}
