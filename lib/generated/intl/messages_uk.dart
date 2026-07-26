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

  static String m2(nameForUser) => "Власник: ${nameForUser}";

  static String m3(days, dayWord) => "${days} ${dayWord}";

  static String m4(hours, hourWord) => "${hours} ${hourWord}";

  static String m5(friendsLength, tasksLength) =>
      "Друзі: ${friendsLength} - Спільні задачі: ${tasksLength}";

  static String m6(profileName) =>
      "Видалити ${profileName} з вашого списку друзів?";

  static String m7(count) =>
      "${Intl.plural(count, one: 'щодня', few: 'дні', other: 'днів')}";

  static String m8(interval) =>
      "Буде повторюватися ${Intl.plural(interval, one: 'щодня', few: 'кожні ${interval} дні', other: 'кожні ${interval} днів')}.";

  static String m9(count) =>
      "${Intl.plural(count, one: 'щомісяця', few: 'місяці', other: 'місяців')}";

  static String m10(interval) =>
      "Буде повторюватися ${Intl.plural(interval, one: 'щомісяця', few: 'кожні ${interval} місяці', other: 'кожні ${interval} місяців')}.";

  static String m11(count) =>
      "${Intl.plural(count, one: 'щотижня', few: 'тижні', other: 'тижнів')}";

  static String m12(interval, days) =>
      "Буде повторюватися ${Intl.plural(interval, one: 'щотижня', few: 'кожні ${interval} тижні', other: 'кожні ${interval} тижнів')} у ${days}.";

  static String m13(count) =>
      "${Intl.plural(count, one: 'щороку', few: 'роки', other: 'років')}";

  static String m14(interval) =>
      "Буде повторюватися ${Intl.plural(interval, one: 'щороку', few: 'кожні ${interval} роки', other: 'кожні ${interval} років')}.";

  static String m15(completed, total) =>
      "Виконано ${completed} із ${total} задач";

  static String m16(ProfileName) => "${ProfileName} тепер ваш друг.";

  static String m17(completed, total) =>
      "${completed}/${total} завдань виконано";

  static String m18(value, translatedUnit) => "За ${value} ${translatedUnit}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "account": MessageLookupByLibrary.simpleMessage("Акаунт"),
    "activeLabel": MessageLookupByLibrary.simpleMessage("Активно"),
    "adLoad": MessageLookupByLibrary.simpleMessage(
      "Реклама ще завантажується, спробуйте через секунду",
    ),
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
    "addPass": MessageLookupByLibrary.simpleMessage(
      "Пароль додано до цього акаунта.",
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
    "alreadyInUse": MessageLookupByLibrary.simpleMessage(
      "Цей email уже прив’язано до іншого акаунта.",
    ),
    "analyticsTitle": MessageLookupByLibrary.simpleMessage("Аналітика"),
    "appLanguage": MessageLookupByLibrary.simpleMessage("Мова застосунку"),
    "appearance": MessageLookupByLibrary.simpleMessage("Вигляд"),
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
    "canEdit": MessageLookupByLibrary.simpleMessage("Редактор"),
    "cancel": MessageLookupByLibrary.simpleMessage("Скасувати"),
    "cannotDeleteLastTodo": MessageLookupByLibrary.simpleMessage(
      "Не можна видалити останній пункт",
    ),
    "carousel": MessageLookupByLibrary.simpleMessage("Слайдер"),
    "changeAvatar": MessageLookupByLibrary.simpleMessage("Змінити фото"),
    "changeBackground": MessageLookupByLibrary.simpleMessage("Змінити фон"),
    "changeColor": MessageLookupByLibrary.simpleMessage("Змінити колір"),
    "changeNotifications": MessageLookupByLibrary.simpleMessage(
      "Змінити сповіщення",
    ),
    "chooseColor": MessageLookupByLibrary.simpleMessage("Виберіть колір"),
    "chooseDate": MessageLookupByLibrary.simpleMessage("Виберіть дату"),
    "colorAndBackground": MessageLookupByLibrary.simpleMessage("Колір та фон"),
    "completed": MessageLookupByLibrary.simpleMessage("Виконано"),
    "completedChartHint": MessageLookupByLibrary.simpleMessage(
      "На діаграмі показано, в які дні тижня було виконано найбільше завдань.",
    ),
    "completedChartTitle": MessageLookupByLibrary.simpleMessage(
      "Діаграма виконаних задач",
    ),
    "completedTask": MessageLookupByLibrary.simpleMessage("Ви виконали задачу"),
    "completedTasks": MessageLookupByLibrary.simpleMessage("Виконані"),
    "confirmDeleteEvent": MessageLookupByLibrary.simpleMessage(
      "Ви дійсно хочете видалити цю подію?",
    ),
    "confirmDeleteTask": MessageLookupByLibrary.simpleMessage(
      "Ви дійсно хочете видалити цю задачу?",
    ),
    "confirmPassword": MessageLookupByLibrary.simpleMessage(
      "Підтвердіть пароль",
    ),
    "congrats": MessageLookupByLibrary.simpleMessage("Вітаємо!"),
    "continueButton": MessageLookupByLibrary.simpleMessage("Продовжити"),
    "continueGoogle": MessageLookupByLibrary.simpleMessage(
      "Продовжити з Google",
    ),
    "continueReward": MessageLookupByLibrary.simpleMessage("Продовжити"),
    "createAccount": MessageLookupByLibrary.simpleMessage("Створити акаунт"),
    "createAccountSubtitle": MessageLookupByLibrary.simpleMessage(
      "Ваш поточний профіль та задачі на цьому пристрої будуть використані як початкові дані для нового акаунту.(якщо вони є)",
    ),
    "createEventButton": MessageLookupByLibrary.simpleMessage("Створити подію"),
    "createProfile": MessageLookupByLibrary.simpleMessage("Створити"),
    "createTask": MessageLookupByLibrary.simpleMessage("Створення задачі"),
    "createTaskButton": MessageLookupByLibrary.simpleMessage("Створити задачу"),
    "custom": MessageLookupByLibrary.simpleMessage("Особистий"),
    "daily": MessageLookupByLibrary.simpleMessage("Щодня"),
    "darkTheme": MessageLookupByLibrary.simpleMessage("Темна тема"),
    "darkThemeOffTime": MessageLookupByLibrary.simpleMessage("Світла"),
    "darkThemeOnTime": MessageLookupByLibrary.simpleMessage("Темна"),
    "date": MessageLookupByLibrary.simpleMessage("Дата"),
    "dateAndTime": MessageLookupByLibrary.simpleMessage("Дата і час"),
    "day": MessageLookupByLibrary.simpleMessage("день"),
    "days": MessageLookupByLibrary.simpleMessage("дні"),
    "days_plural": MessageLookupByLibrary.simpleMessage("днів"),
    "deadline": MessageLookupByLibrary.simpleMessage("Дедлайн:"),
    "december": MessageLookupByLibrary.simpleMessage("грудня"),
    "defaultName": MessageLookupByLibrary.simpleMessage("Мій профіль"),
    "delete": MessageLookupByLibrary.simpleMessage("Видалити"),
    "deleteAllEvents": MessageLookupByLibrary.simpleMessage(
      "Видалити всі події?",
    ),
    "deleteAllTasks": MessageLookupByLibrary.simpleMessage(
      "Видалити всі задачі?",
    ),
    "deleteEvent": MessageLookupByLibrary.simpleMessage("Видалення події"),
    "deleteImage": MessageLookupByLibrary.simpleMessage("Видалити зображення"),
    "deleteProfile": MessageLookupByLibrary.simpleMessage("Видалити профіль"),
    "deleteSubtitle": MessageLookupByLibrary.simpleMessage(
      "Це призведе до видалення вашого поточного профілю, а також локальних завдань і подій на цьому пристрої. Якщо підключено соціальні функції, їх також буде видалено.\n\nВи повернетеся до початкового екрана і зможете знову створити новий профіль»",
    ),
    "deleteTask": MessageLookupByLibrary.simpleMessage("Видалення задачі"),
    "description": MessageLookupByLibrary.simpleMessage("Опис"),
    "design": MessageLookupByLibrary.simpleMessage("Дизайн"),
    "done": MessageLookupByLibrary.simpleMessage("Готово"),
    "durationRepeat": MessageLookupByLibrary.simpleMessage("Тривалість"),
    "edit": MessageLookupByLibrary.simpleMessage("Редагувати"),
    "editName": MessageLookupByLibrary.simpleMessage("Змінити ім\'я"),
    "editTask": MessageLookupByLibrary.simpleMessage("Редагувати задачу"),
    "editTaskPlaceholder": MessageLookupByLibrary.simpleMessage("Назва задачі"),
    "efficiency": MessageLookupByLibrary.simpleMessage("Ефект."),
    "email": MessageLookupByLibrary.simpleMessage("Електронна пошта"),
    "endDate": MessageLookupByLibrary.simpleMessage("Дата завершення"),
    "endTime": MessageLookupByLibrary.simpleMessage("Кінець"),
    "endTimeCondition": MessageLookupByLibrary.simpleMessage(
      "Час завершення не може бути раніше часу початку",
    ),
    "english": MessageLookupByLibrary.simpleMessage("Англійська"),
    "enterName": MessageLookupByLibrary.simpleMessage("Введіть ім’я"),
    "enterTaskName": MessageLookupByLibrary.simpleMessage(
      "Введіть назву задачі",
    ),
    "errorCreatingTask": MessageLookupByLibrary.simpleMessage(
      "Помилка створення задачі",
    ),
    "errorDelete": MessageLookupByLibrary.simpleMessage(
      "Під час видалення акаунта сталася помилка.",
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
    "firstLaunch": MessageLookupByLibrary.simpleMessage("ПЕРШИЙ ЗАПУСК"),
    "friday": MessageLookupByLibrary.simpleMessage("Пт"),
    "fridayOneLetter": MessageLookupByLibrary.simpleMessage("П"),
    "friends": MessageLookupByLibrary.simpleMessage("Друзі"),
    "good": MessageLookupByLibrary.simpleMessage("Добрий"),
    "grid": MessageLookupByLibrary.simpleMessage("Сітка"),
    "helper": MessageLookupByLibrary.simpleMessage(
      "Це ім’я буде показано в профілі та аналітиці.",
    ),
    "hide": MessageLookupByLibrary.simpleMessage("Сховати"),
    "hour": MessageLookupByLibrary.simpleMessage("година"),
    "hours": MessageLookupByLibrary.simpleMessage("години"),
    "hours_plural": MessageLookupByLibrary.simpleMessage("годин"),
    "idCopied": MessageLookupByLibrary.simpleMessage("ID профілю скопійований"),
    "imageSelected": MessageLookupByLibrary.simpleMessage("Вибрано"),
    "inProgress": MessageLookupByLibrary.simpleMessage("У процесі:"),
    "incomplete": MessageLookupByLibrary.simpleMessage("Не виконано"),
    "infinity": MessageLookupByLibrary.simpleMessage("Безкінечно"),
    "inputLabel": MessageLookupByLibrary.simpleMessage("Як вас називати?"),
    "january": MessageLookupByLibrary.simpleMessage("січня"),
    "july": MessageLookupByLibrary.simpleMessage("липня"),
    "june": MessageLookupByLibrary.simpleMessage("червня"),
    "language": MessageLookupByLibrary.simpleMessage("Мова"),
    "lessThanAnHour": MessageLookupByLibrary.simpleMessage("Менше години"),
    "list": MessageLookupByLibrary.simpleMessage("Список"),
    "localeName": MessageLookupByLibrary.simpleMessage("Українська"),
    "march": MessageLookupByLibrary.simpleMessage("березня"),
    "markAsCompleted": MessageLookupByLibrary.simpleMessage(
      "Позначити виконаним",
    ),
    "may": MessageLookupByLibrary.simpleMessage("травня"),
    "medium": MessageLookupByLibrary.simpleMessage("Середній"),
    "monday": MessageLookupByLibrary.simpleMessage("Пн"),
    "mondayOneLetter": MessageLookupByLibrary.simpleMessage("П"),
    "monthly": MessageLookupByLibrary.simpleMessage("Щомісяця"),
    "nameDialogSubtitle": MessageLookupByLibrary.simpleMessage(
      "Виберіть, як ваше ім\'я відображатиметься в профілі.",
    ),
    "never": MessageLookupByLibrary.simpleMessage("Ніколи"),
    "newImage": MessageLookupByLibrary.simpleMessage("Вибрати нове зображення"),
    "newTodo": MessageLookupByLibrary.simpleMessage("Новий пункт"),
    "newTodoPlaceholder": MessageLookupByLibrary.simpleMessage("Введіть текст"),
    "noColor": MessageLookupByLibrary.simpleMessage("Без кольору"),
    "noCompletedTasks": MessageLookupByLibrary.simpleMessage(
      "Виконаних задач ще немає",
    ),
    "noEvents": MessageLookupByLibrary.simpleMessage("Немає подій"),
    "noEventsForToday": MessageLookupByLibrary.simpleMessage(
      "Немає подій на сьогодні",
    ),
    "noFriends": MessageLookupByLibrary.simpleMessage(
      "Поки що немає друзів. Натисніть значок додавання у верхньому правому куті, щоб шукати за іменем або ID профілю.",
    ),
    "noFriendsRemote": MessageLookupByLibrary.simpleMessage("No friends yet."),
    "noNotes": MessageLookupByLibrary.simpleMessage("Немає нотаток"),
    "noRepeat": MessageLookupByLibrary.simpleMessage("Не повторюється"),
    "noRepeatLabel": MessageLookupByLibrary.simpleMessage("Не повторювати"),
    "noShared": MessageLookupByLibrary.simpleMessage("Немає спільних задач."),
    "noTasks": MessageLookupByLibrary.simpleMessage("Немає задач"),
    "notEnabled": MessageLookupByLibrary.simpleMessage(
      "Вхід за email і паролем поки не увімкнено.",
    ),
    "notMatchPass": MessageLookupByLibrary.simpleMessage(
      "Паролі не збігаються",
    ),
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
    "or": MessageLookupByLibrary.simpleMessage("або"),
    "overdue": MessageLookupByLibrary.simpleMessage("Прострочено"),
    "overdueBy": m1,
    "owner": MessageLookupByLibrary.simpleMessage("Власник"),
    "ownerLabel": m2,
    "passAndEmail": MessageLookupByLibrary.simpleMessage(
      "Входьте в цей акаунт також через email і пароль.",
    ),
    "passSet": MessageLookupByLibrary.simpleMessage(
      "Для цього акаунта вже встановлено пароль.",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Пароль (мін.8)"),
    "passwordSignIn": MessageLookupByLibrary.simpleMessage("Пароль"),
    "patreon": MessageLookupByLibrary.simpleMessage("Патреон"),
    "patreonSub": MessageLookupByLibrary.simpleMessage("Стати патроном"),
    "previewName": MessageLookupByLibrary.simpleMessage("Ваше ім’я"),
    "previewSubtitle": MessageLookupByLibrary.simpleMessage(
      "Після продовження відкриється головний екран застосунку з уже налаштованим профілем.",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Профіль"),
    "profileID": MessageLookupByLibrary.simpleMessage("Профіль ID"),
    "profileSetup": MessageLookupByLibrary.simpleMessage("Створення акаунта"),
    "profileStyle": MessageLookupByLibrary.simpleMessage("Стиль профілю"),
    "remainingDays": m3,
    "remainingHours": m4,
    "remoteFTNum": m5,
    "remoteTodo": MessageLookupByLibrary.simpleMessage("виконано"),
    "remove": MessageLookupByLibrary.simpleMessage("Видалити"),
    "removeFriend": MessageLookupByLibrary.simpleMessage("Видалити з друзів"),
    "removeFriendDesc": m6,
    "repeat": MessageLookupByLibrary.simpleMessage("Повторювати"),
    "repeatDaily": MessageLookupByLibrary.simpleMessage("Щодня"),
    "repeatDailyInterval": m7,
    "repeatDailySummary": m8,
    "repeatMonthly": MessageLookupByLibrary.simpleMessage("Щомісяця"),
    "repeatMonthlyInterval": m9,
    "repeatMonthlySummary": m10,
    "repeatSettings": MessageLookupByLibrary.simpleMessage(
      "Налаштування повторення",
    ),
    "repeatTimes": MessageLookupByLibrary.simpleMessage("Кількість повторів"),
    "repeatWeekly": MessageLookupByLibrary.simpleMessage("Щотижня"),
    "repeatWeeklyInterval": m11,
    "repeatWeeklySummary": m12,
    "repeatYearly": MessageLookupByLibrary.simpleMessage("Щороку"),
    "repeatYearlyInterval": m13,
    "repeatYearlySummary": m14,
    "reportHeadline": m15,
    "reset": MessageLookupByLibrary.simpleMessage("Скинути"),
    "russian": MessageLookupByLibrary.simpleMessage("Російська"),
    "saturday": MessageLookupByLibrary.simpleMessage("Сб"),
    "saturdayOneLetter": MessageLookupByLibrary.simpleMessage("С"),
    "save": MessageLookupByLibrary.simpleMessage("Зберегти"),
    "securityPurpose": MessageLookupByLibrary.simpleMessage(
      "З метою безпеки, будь ласка, вийдіть з облікового запису та увійдіть знову перед видаленням.",
    ),
    "selectBackgroundImage": MessageLookupByLibrary.simpleMessage(
      "Виберіть зображення",
    ),
    "selectTime": MessageLookupByLibrary.simpleMessage("Оберіть час"),
    "september": MessageLookupByLibrary.simpleMessage("вересня"),
    "setPassword": MessageLookupByLibrary.simpleMessage("Встановити пароль"),
    "settings": MessageLookupByLibrary.simpleMessage("Опції"),
    "sharedTaskAppear": MessageLookupByLibrary.simpleMessage(
      "Статистика спільних задач з’явиться тут після того, як ви підключите цей профіль до соціальних функцій.",
    ),
    "sharedTasks": MessageLookupByLibrary.simpleMessage("Спільні задачі"),
    "sharedWorkspace": MessageLookupByLibrary.simpleMessage("Спільний простір"),
    "sharedWorkspaceSub": MessageLookupByLibrary.simpleMessage(
      "Спільні задачі, спільні власники та живий статус виконання.",
    ),
    "show": MessageLookupByLibrary.simpleMessage("Показати"),
    "signIn": MessageLookupByLibrary.simpleMessage("Увійти"),
    "signInAccount": MessageLookupByLibrary.simpleMessage("Увійти в акаунт"),
    "signInSubtitle": MessageLookupByLibrary.simpleMessage(
      "Після входу програма відновить синхронізований стан облікового запису для цього користувача.",
    ),
    "signOut": MessageLookupByLibrary.simpleMessage("Вийти з профілю"),
    "snackFriend": m16,
    "specifiedTimes": MessageLookupByLibrary.simpleMessage(
      "Задана кількість разів",
    ),
    "strong": MessageLookupByLibrary.simpleMessage("Відмінний"),
    "strongPass": MessageLookupByLibrary.simpleMessage(
      "Придумайте надійний пароль для захисту акаунта",
    ),
    "subtitleProfile": MessageLookupByLibrary.simpleMessage(
      "Оберіть ім’я для профілю. Фото та стиль можна буде змінити пізніше вже в профілі.",
    ),
    "sunday": MessageLookupByLibrary.simpleMessage("Нд"),
    "sundayOneLetter": MessageLookupByLibrary.simpleMessage("Н"),
    "supportAd": MessageLookupByLibrary.simpleMessage("Підтримати безкоштовно"),
    "supportMe": MessageLookupByLibrary.simpleMessage("Підтримати мене"),
    "taskName": MessageLookupByLibrary.simpleMessage("Назва"),
    "taskNamePlaceholder": MessageLookupByLibrary.simpleMessage("Назва задачі"),
    "taskProgress": MessageLookupByLibrary.simpleMessage("Прогрес задачі"),
    "tasks": MessageLookupByLibrary.simpleMessage("Задачі"),
    "tasksCompleted": m17,
    "thirty_min": MessageLookupByLibrary.simpleMessage("За 30 хвилин"),
    "thursday": MessageLookupByLibrary.simpleMessage("Чт"),
    "thursdayOneLetter": MessageLookupByLibrary.simpleMessage("Ч"),
    "time": MessageLookupByLibrary.simpleMessage("Час"),
    "today": MessageLookupByLibrary.simpleMessage("Сьогодні"),
    "todoList": MessageLookupByLibrary.simpleMessage("Список справ"),
    "translatedUnit": m18,
    "tuesday": MessageLookupByLibrary.simpleMessage("Вт"),
    "tuesdayOneLetter": MessageLookupByLibrary.simpleMessage("В"),
    "turnOnNotifications": MessageLookupByLibrary.simpleMessage(
      "Увімкнути сповіщення",
    ),
    "ukrainian": MessageLookupByLibrary.simpleMessage("Українська"),
    "unDone": MessageLookupByLibrary.simpleMessage(
      "Цю дію неможливо скасувати.",
    ),
    "unknownUser": MessageLookupByLibrary.simpleMessage("Невідомий користувач"),
    "until": MessageLookupByLibrary.simpleMessage("До"),
    "viewOnly": MessageLookupByLibrary.simpleMessage("Перегляд"),
    "visibleShared": MessageLookupByLibrary.simpleMessage(
      "Ваші спільні задачи",
    ),
    "watchAd": MessageLookupByLibrary.simpleMessage("Реклама"),
    "weak": MessageLookupByLibrary.simpleMessage("Слабкий"),
    "weakPass": MessageLookupByLibrary.simpleMessage(
      "Оберіть надійніший пароль.",
    ),
    "wednesday": MessageLookupByLibrary.simpleMessage("Ср"),
    "wednesdayOneLetter": MessageLookupByLibrary.simpleMessage("С"),
    "weekly": MessageLookupByLibrary.simpleMessage("Щотижня"),
    "yearly": MessageLookupByLibrary.simpleMessage("Щороку"),
  };
}
