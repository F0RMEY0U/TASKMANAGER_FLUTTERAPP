import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'dart:convert';

class LocalNotifications {
  static bool _initialized = false;
  static final FlutterLocalNotificationsPlugin
  _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  static late SharedPreferences _prefs;
  static const _notificationIdsKey = 'notification_ids_map';

  static final Map<String, List<int>> _notificationIds = {};

  static const defaultNotificationSetting = 'За 1 час';
  static const Map<String, int> maxNotificationValues = {
    'минут': 360,
    'часов': 99,
    'дней': 360,
    'недель': 52,
  };

  static bool isEnabled = true;

  static Future<void> _saveIdsToPrefs() async {
    final Map<String, List<int>> ids = _notificationIds;
    final String encodedMap = jsonEncode(ids);
    await _prefs.setString(_notificationIdsKey, encodedMap);
  }

  static Future<void> _loadIdsFromPrefs() async {
    final String? encodedMap = _prefs.getString(_notificationIdsKey);
    if (encodedMap != null) {
      try {
        final Map<String, dynamic> decodedMap = jsonDecode(encodedMap);
        _notificationIds.clear();
        decodedMap.forEach((key, value) {
          if (value is List) {
            _notificationIds[key] = List<int>.from(value.map((item) => item as int));
          }
        });
      } catch (e) {
        print('Ошибка декодирования ID уведомлений: $e');
        _notificationIds.clear();
      }
    }
  }


  static Future<void> cancelNotification(String eventId) async {
    if (_notificationIds.containsKey(eventId)) {
      for (var id in _notificationIds[eventId]!) {
        await _flutterLocalNotificationsPlugin.cancel(id);
      }
      _notificationIds.remove(eventId);
      await _saveIdsToPrefs();
    }
  }

  static Future<void> init() async {
    if (!_initialized) {
      try {
        // ИСПРАВЛЕНО: Инициализируем SharedPreferences и загружаем ID
        _prefs = await SharedPreferences.getInstance();
        await _loadIdsFromPrefs();

        // Инициализация временных зон
        tz.initializeTimeZones();
        // Установка локальной временной зоны
        try {
          tz.setLocalLocation(tz.getLocation('Europe/Kyiv'));
        } catch (e) {
          print('Ошибка установки временной зоны: $e, используем UTC');
          tz.setLocalLocation(tz.getLocation('UTC'));
        }

        // Инициализация настроек
        const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/launcher_icon');
        final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );
        final LinuxInitializationSettings initializationSettingsLinux =
        LinuxInitializationSettings(
            defaultActionName: 'Open notification');
        final WindowsInitializationSettings initializationSettingsWindows =
        WindowsInitializationSettings(
            appName: 'Flutter Local Notifications Example',
            appUserModelId: 'Com.Dexterous.FlutterLocalNotificationsExample',
            guid: 'd49b0314-ee7a-4626-bf79-97cdb8a991bb');

        final InitializationSettings initializationSettings = InitializationSettings(
            android: initializationSettingsAndroid,
            iOS: initializationSettingsDarwin,
            macOS: initializationSettingsDarwin,
            linux: initializationSettingsLinux,
            windows: initializationSettingsWindows);

        // СНАЧАЛА инициализируем плагин
        await _flutterLocalNotificationsPlugin.initialize(
          initializationSettings,
          onDidReceiveNotificationResponse: (NotificationResponse details) async {
            if (details.payload != null) {
              print('Получено уведомление с payload: ${details.payload}');
            }
          },
        );

        // ЗАТЕМ создаем каналы уведомлений
        await _createNotificationChannels();

        _initialized = true;
      } catch (e) {
        print('Ошибка инициализации уведомлений: $e');
        _initialized = false;
      }
    }
  }

  // Создание каналов уведомлений
  static Future<void> _createNotificationChannels() async {
    try {
      const AndroidNotificationChannel taskChannel = AndroidNotificationChannel(
        'task_channel',
        'Task Notifications',
        description: 'Notifications for tasks and deadlines',
        importance: Importance.max,
      );

      const AndroidNotificationChannel eventChannel = AndroidNotificationChannel(
        'event_channel',
        'Event Notifications',
        description: 'Notifications for upcoming events',
        importance: Importance.max,
      );

      final androidImplementation = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation != null) {
        await androidImplementation.createNotificationChannel(taskChannel);
        await androidImplementation.createNotificationChannel(eventChannel);
      }
    } catch (e) {
      print('Ошибка создания каналов уведомлений: $e');
    }
  }


  // Проверка возможности показа уведомлений
  static Future<bool> _canShowNotification() async {
    if (!isEnabled) return false;
    if (!_initialized) {
      try {
        await init();
      } catch (e) {
        print('Ошибка инициализации уведомлений: $e');
        return false;
      }
    }

    try {
      final androidImplementation = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation != null) {
        final areNotificationsEnabled = await androidImplementation.areNotificationsEnabled();
        if (areNotificationsEnabled != true) {
          print('Уведомления отключены в системе');
          return false;
        }
      }
      return true;
    } catch (e) {
      print('Ошибка проверки разрешений уведомлений: $e');
      return false;
    }
  }

  // show simple notification
  static Future<bool> showSimpleNotification({
    required String title,
    required String body,
    required String payload,
  }) async {
    if (!await _canShowNotification()) {
      return false;
    }

    try {
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
          'general_channel', 'General Notifications',
          channelDescription: 'General app notifications',
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'ticker');
      const NotificationDetails platformChannelSpecifics =
      NotificationDetails(android: androidPlatformChannelSpecifics);
      await _flutterLocalNotificationsPlugin
          .show(0, title, body, platformChannelSpecifics, payload: payload);
      return true;
    } catch (e) {
      print('Ошибка отображения простого уведомления: $e');
      return false;
    }
  }

  static Future<void> cancelNotifications(String id) async {
    try {
      if (!_initialized) {
        await init();
      }
      // Отменяем по сохраненным ID
      if (_notificationIds.containsKey(id)) {
        for (final notificationId in _notificationIds[id]!) {
          await _flutterLocalNotificationsPlugin.cancel(notificationId);
        }
        _notificationIds.remove(id);
        await _saveIdsToPrefs();
      }

      final pendingNotifications = await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
      for (final notification in pendingNotifications) {
        if (notification.payload?.contains(id) ?? false) {
          await _flutterLocalNotificationsPlugin.cancel(notification.id);
        }
      }
    } catch (e) {
      print('Ошибка отмены уведомлений: $e');
    }
  }

  static Duration _parseNotificationSetting(String? setting) {
    if (setting == null || setting.isEmpty) {
      print('[Notification] Некорректная настройка (null/empty), fallback 1 час');
      return const Duration(hours: 1);
    }

    // Удаляем точки и лишние пробелы
    final normalized = setting.replaceAll('.', '').replaceAll(RegExp(' +'), ' ').trim();

    if (normalized == 'В момент дедлайна' || normalized == 'В момент события' || normalized == 'В момент времени') {
      return const Duration(minutes: 0);
    }
    if (normalized == 'За 10 минут') return const Duration(minutes: 10);
    if (normalized == 'За 15 минут') return const Duration(minutes: 15);
    if (normalized == 'За 30 минут') return const Duration(minutes: 30);
    if (normalized == 'За 1 час') return const Duration(hours: 1);
    if (normalized == 'За 1 день') return const Duration(days: 1);

    final parts = normalized.split(' ');
    if (parts.length < 3) {
      print('[Notification] Некорректный формат настройки: $setting, fallback 1 час');
      return const Duration(hours: 1);
    }

    final value = int.tryParse(parts[1]);
    final type = parts[2];
    if (value == null || value <= 0) {
      print('[Notification] Некорректное значение value: $value, fallback 1 час');
      return const Duration(hours: 1);
    }
    if (!maxNotificationValues.keys.contains(type)) {
      print('[Notification] Некорректный тип: $type, fallback 1 час');
      return const Duration(hours: 1);
    }

    switch (type) {
      case 'минут':
        return Duration(minutes: value);
      case 'часов':
        return Duration(hours: value);
      case 'дней':
        return Duration(days: value);
      case 'недель':
        return Duration(days: value * 7);
      default:
        print('[Notification] Неизвестный тип: $type, fallback 1 час');
        return const Duration(hours: 1);
    }
  }

  // Создание строки уведомления из значения и типа
  static String createNotificationString(int value, String type) {
    // Унификация типа
    if (!maxNotificationValues.keys.contains(type)) {
      print('[Notification] Некорректный тип при создании строки: $type, fallback минут');
      type = 'минут';
    }
    return 'За $value $type';
  }

  // Проверка валидности значения уведомления
  static bool isValidNotificationValue(int value, String type) {
    final valid = value > 0 && maxNotificationValues.keys.contains(type) && value <= (maxNotificationValues[type] ?? 99);
    if (!valid) print('[Notification] Некорректное значение value/type: $value/$type');
    return valid;
  }

  // Получение стандартных опций уведомлений
  static List<String> getDefaultNotificationOptions() {
    return [
      'За 15 минут',
      'За 30 минут',
      'За 1 час',
      'За 1 день',
    ];
  }

  // Обновление настроек уведомления для задачи/события
  static Future<bool> updateNotificationSettings({
    required String id,
    required String title,
    required String description,
    required DateTime time,
    DateTime? endTime,
    required String? notificationSetting,
    bool isTask = true,
  }) async {
    try {
      if (!await _canShowNotification()) {
        print('[Notification] Уведомления недоступны');
        return false;
      }

      await cancelNotifications(id);

      if (notificationSetting != null && notificationSetting.isNotEmpty) {
        // Доп. проверка
        final duration = _parseNotificationSetting(notificationSetting);
        if (duration.inMinutes < 0) {
          print('[Notification] duration < 0, уведомление не будет создано');
          return false;
        }

        bool success;
        if (isTask) {
          success = await showTaskNotification(
            taskId: id,
            taskTitle: title,
            taskDescription: description,
            taskTime: time,
            notificationSetting: notificationSetting,
            isTimeBasedNotification: true,
          );
        } else {
          success = await showEventNotification(
            eventId: id,
            eventTitle: title,
            startTime: time,
            endTime: endTime,
            notificationSetting: notificationSetting,
          );
        }
        return success;
      }
      return true; // Если уведомления не требуются, считаем это успешным результатом
    } catch (e, s) {
      print('[Notification] Ошибка в updateNotificationSettings: $e\n$s');
      return false;
    }
  }

  // ИСПРАВЛЕНО: Детерминированная генерация ID на основе содержимого
  static int _generateDeterministicId(String baseId, String type) {
    final combined = '$baseId$type';
    final bytes = utf8.encode(combined);
    int hash = 0;

    for (int byte in bytes) {
      hash = hash * 31 + byte;
      hash = hash & 0x7FFFFFFF; // Ensure positive 32-bit integer
    }

    return hash;
  }

  // Show task notification
  static Future<bool> showTaskNotification({
    required String taskTitle,
    required String taskDescription,
    required DateTime taskTime,
    required String taskId,
    String notificationSetting = 'За 1 час',
    bool isTimeBasedNotification = false,
  }) async {
    if (!await _canShowNotification()) {
      print('Невозможно показать уведомление: не инициализировано или отключено');
      return false;
    }

    await cancelNotifications(taskId);

    try {
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
          'task_channel', 'Task Notifications',
          channelDescription: 'Notifications for tasks and deadlines',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true);
      const NotificationDetails platformChannelSpecifics =
      NotificationDetails(android: androidPlatformChannelSpecifics);

      final String formattedDate =
          '${taskTime.day}/${taskTime.month}/${taskTime.year} ${taskTime.hour.toString().padLeft(2, '0')}:${taskTime.minute.toString().padLeft(2, '0')}';

      final notificationIds = <int>[];
      final now = tz.TZDateTime.now(tz.local);
      final taskDateTime = tz.TZDateTime.from(taskTime, tz.local);

      // ИСПРАВЛЕНО: Безопасный парсинг с fallback
      final notificationOffset = isTimeBasedNotification
          ? Duration.zero
          : _parseNotificationSetting(notificationSetting);

      final notifications = <Future>[];

      // ИСПРАВЛЕНО: Логика планирования уведомлений с fallback для прошедшего времени
      if (taskDateTime.isAfter(now)) {
        // Предварительное уведомление
        if (!isTimeBasedNotification && notificationSetting != 'В момент времени') {
          final preNotificationDate = tz.TZDateTime.from(
            taskTime.subtract(notificationOffset),
            tz.local,
          );

          if (preNotificationDate.isAfter(now)) {
            // Планируем предварительное уведомление
            final preNotificationId = _generateDeterministicId(taskId, 'pre');
            notificationIds.add(preNotificationId);
            notifications.add(_flutterLocalNotificationsPlugin.zonedSchedule(
              preNotificationId,
              'НАПОМИНАЛКА!\n$taskTitle',
              '$taskDescription\nВРЕМЯ: $formattedDate\n',
              preNotificationDate,
              platformChannelSpecifics,
              androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
              payload: 'task_pre_$taskId',
            ));
          } else {
            // ФИКС: Если предварительное время прошло, показываем немедленно
            print('Предварительное время уведомления прошло, показываем немедленно');
            final immediatePreId = _generateDeterministicId(taskId, 'immediate_pre');
            notificationIds.add(immediatePreId);
            notifications.add(_flutterLocalNotificationsPlugin.show(
              immediatePreId,
              'НАПОМИНАЛКА!\n$taskTitle',
              '$taskDescription\nВРЕМЯ: $formattedDate\n',
              platformChannelSpecifics,
              payload: 'task_pre_immediate_$taskId',
            ));
          }
        }

        // Уведомление в момент времени
        final timeNotificationId = _generateDeterministicId(taskId, 'time');
        notificationIds.add(timeNotificationId);
        notifications.add(_flutterLocalNotificationsPlugin.zonedSchedule(
          timeNotificationId,
          isTimeBasedNotification ? taskTitle :  taskTitle,
          isTimeBasedNotification
              ? 'Время к началу: $formattedDate\n$taskDescription'
              : 'Почалось😱: $formattedDate\n$taskDescription',
          taskDateTime,
          platformChannelSpecifics,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          payload: isTimeBasedNotification ? 'task_time_$taskId' : 'task_due_$taskId',
        ));
      } else {
        // ИСПРАВЛЕНО: Немедленное уведомление для прошедших задач
        print('Время задачи уже прошло, показываем немедленное уведомление');
        final immediateNotificationId = _generateDeterministicId(taskId, 'overdue');
        notificationIds.add(immediateNotificationId);
        notifications.add(_flutterLocalNotificationsPlugin.show(
          immediateNotificationId,
          'Задача просрочилась😔',
          '$taskTitle\n$formattedDate',
          platformChannelSpecifics,
          payload: 'task_overdue_$taskId',
        ));
      }

      // Выполняем все уведомления
      if (notifications.isNotEmpty) {
        try {
          await Future.wait(notifications);
          if (notificationIds.isNotEmpty) {
            _notificationIds[taskId] = notificationIds;
            await _saveIdsToPrefs(); // Сохраняем ID
          }
          return true;
        } catch (e) {
          print('Ошибка при планировании уведомлений: $e');
          // Отменяем все запланированные уведомления в случае ошибки
          await cancelNotifications(taskId);
          return false;
        }
      }
      return true;
    } catch (e) {
      print('Ошибка создания уведомления для задачи: $e');
      return false;
    }
  }

  // Show event notification
  static Future<bool> showEventNotification({
    required String eventTitle,
    required DateTime startTime,
    DateTime? endTime,
    required String eventId,
    String notificationSetting = 'За 10 минут',
  }) async {
    if (!await _canShowNotification()) {
      print('Невозможно показать уведомление события: не инициализировано или отключено');
      return false;
    }

    await cancelNotifications(eventId);

    try {
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
          'event_channel', 'Event Notifications',
          channelDescription: 'Notifications for upcoming events',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true);
      const NotificationDetails platformChannelSpecifics =
      NotificationDetails(android: androidPlatformChannelSpecifics);

      final now = tz.TZDateTime.now(tz.local);
      final startDateTime = tz.TZDateTime.from(startTime, tz.local);

      final notifications = <Future>[];
      final notificationIds = <int>[];

      // --- Уведомления о начале ---
      if (startDateTime.isAfter(now)) {
        final String formattedStartDate =
            '${startTime.day}/${startTime.month}/${startTime.year} ${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';

        final notificationOffset = _parseNotificationSetting(notificationSetting);

        // Предварительное уведомление
        if (notificationSetting != 'В момент события') {
          final preNotificationDate = tz.TZDateTime.from(
            startTime.subtract(notificationOffset),
            tz.local,
          );

          if (preNotificationDate.isAfter(now)) {
            final preNotificationId = _generateDeterministicId(eventId, 'pre');
            notificationIds.add(preNotificationId);
            notifications.add(_flutterLocalNotificationsPlugin.zonedSchedule(
              preNotificationId,
              eventTitle,
              'Событие начнется: $formattedStartDate',
              preNotificationDate,
              platformChannelSpecifics,
              androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
              payload: 'event_pre_$eventId',
            ));
          } else {
            print('Предварительное время события прошло, показываем немедленно');
            final immediatePreId = _generateDeterministicId(eventId, 'immediate_pre');
            notificationIds.add(immediatePreId);
            notifications.add(_flutterLocalNotificationsPlugin.show(
              immediatePreId,
              eventTitle,
              'Событие начнется: $formattedStartDate',
              platformChannelSpecifics,
              payload: 'event_pre_immediate_$eventId',
            ));
          }
        }

        final startNotificationId = _generateDeterministicId(eventId, 'start');
        notificationIds.add(startNotificationId);
        notifications.add(_flutterLocalNotificationsPlugin.zonedSchedule(
          startNotificationId,
          eventTitle,
          'Почалось😱: $formattedStartDate',
          startDateTime,
          platformChannelSpecifics,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          payload: 'event_start_$eventId',
        ));
      }

      if (endTime != null) {
        final endDateTime = tz.TZDateTime.from(endTime, tz.local);
        if (endDateTime.isAfter(now)) {
          final String formattedEndDate =
              '${endTime.day}/${endTime.month}/${endTime.year} ${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';

          final endNotificationId = _generateDeterministicId(eventId, 'end');
          notificationIds.add(endNotificationId);
          notifications.add(_flutterLocalNotificationsPlugin.zonedSchedule(
            endNotificationId,
            'Событие завершилось: $eventTitle',
            'Время окончания: $formattedEndDate',
            endDateTime,
            platformChannelSpecifics,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            payload: 'event_end_$eventId',
          ));
        }
      }

      // Выполняем все запланированные уведомления
      if (notifications.isNotEmpty) {
        try {
          await Future.wait(notifications);
          if (notificationIds.isNotEmpty) {
            _notificationIds[eventId] = notificationIds;
            await _saveIdsToPrefs(); // Сохраняем ID
          }
          return true;
        } catch (e) {
          print('Ошибка при планировании уведомлений события: $e');
          await cancelNotifications(eventId);
          return false;
        }
      }
      return true;

    } catch (e) {
      print('Ошибка создания уведомления для события: $e');
      return false;
    }
  }

  // Отладочная функция
  static Future<void> debugPendingNotifications() async {
    final pending = await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
    print('Количество ожидающих уведомлений: ${pending.length}');
    for (final notification in pending) {
      print('ID: ${notification.id}, Title: ${notification.title}, Payload: ${notification.payload}');
    }
  }
}