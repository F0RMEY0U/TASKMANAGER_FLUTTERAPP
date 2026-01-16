import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'dart:convert';
import 'package:permission_handler/permission_handler.dart';
import '../classes/notif_strings.dart';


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

  static Future<bool> requestPermission() async {
    final status = await Permission.notification.request();

    if (status.isGranted) {
      return true;
    } else if (status.isPermanentlyDenied) {
      return false;
    } else {
      return false;
    }
  }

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
            _notificationIds[key] = List<int>.from(
              value.map((item) => item as int),
            );
          }
        });
      } catch (e) {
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
        _prefs = await SharedPreferences.getInstance();
        await _loadIdsFromPrefs();

        tz.initializeTimeZones();
        try {
          tz.setLocalLocation(tz.getLocation('Europe/Kyiv'));
        } catch (e) {
          tz.setLocalLocation(tz.getLocation('UTC'));
        }

        const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/launcher_icon');
        final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );
        final LinuxInitializationSettings initializationSettingsLinux =
        LinuxInitializationSettings(defaultActionName: 'Open notification');
        final WindowsInitializationSettings initializationSettingsWindows =
        WindowsInitializationSettings(
          appName: 'Flutter Local Notifications Example',
          appUserModelId: 'Com.Dexterous.FlutterLocalNotificationsExample',
          guid: 'd49b0314-ee7a-4626-bf79-97cdb8a991bb',
        );

        final InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
          macOS: initializationSettingsDarwin,
          linux: initializationSettingsLinux,
          windows: initializationSettingsWindows,
        );

        await _flutterLocalNotificationsPlugin.initialize(
          initializationSettings,
          onDidReceiveNotificationResponse:
              (NotificationResponse details) async {
            if (details.payload != null) {
            }
          },
        );

        // Request permissions after initialization for iOS
        final iosImplementation = _flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        if (iosImplementation != null) {
          await iosImplementation.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
        }

        await _createNotificationChannels();

        _initialized = true;
        print('Notifications initialized successfully');
      } catch (e) {
        print('Error initializing notifications: $e');
        _initialized = false;
      }
    }
  }

  static Future<void> _createNotificationChannels() async {
    try {
      const AndroidNotificationChannel taskChannel = AndroidNotificationChannel(
        'task_channel',
        'Task Notifications',
        description: 'Notifications for tasks and deadlines',
        importance: Importance.max,
      );

      const AndroidNotificationChannel eventChannel =
      AndroidNotificationChannel(
        'event_channel',
        'Event Notifications',
        description: 'Notifications for upcoming events',
        importance: Importance.max,
      );

      final androidImplementation = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
      >();

      if (androidImplementation != null) {
        await androidImplementation.createNotificationChannel(taskChannel);
        await androidImplementation.createNotificationChannel(eventChannel);
      }
    } catch (e) {
    // exception
    }
  }

  static Future<bool> _canShowNotification() async {
    if (!isEnabled) return false;

    final permissionStatus = await Permission.notification.status;
    if (!permissionStatus.isGranted) {
      return false;
    }

    if (!_initialized) {
      try {
        await init();
      } catch (e) {
        return false;
      }
    }

    try {
      final androidImplementation = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
      >();

      if (androidImplementation != null) {
        final areNotificationsEnabled = await androidImplementation
            .areNotificationsEnabled();
        if (areNotificationsEnabled != true) {
          return false;
        }
      }

      final iosImplementation = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
      >();

      if (iosImplementation != null) {
        // Request permissions if not already granted
        final settings = await iosImplementation.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        if (settings != true) {
          print('iOS notification permissions not granted');
          return false;
        }
      }

      final macOSImplementation = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
      >();

      if (macOSImplementation != null) {
        final areNotificationsEnabled = await macOSImplementation
            .requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        if (areNotificationsEnabled != true) {
          return false;
        }
      }

      return true;
    } catch (e) {
      return false;
    }
  }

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
        'general_channel',
        'General Notifications',
        channelDescription: 'General app notifications',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'ticker',
      );
      const DarwinNotificationDetails iosPlatformChannelSpecifics =
      DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iosPlatformChannelSpecifics,
        macOS: iosPlatformChannelSpecifics,
      );
      await _flutterLocalNotificationsPlugin.show(
        0,
        title,
        body,
        platformChannelSpecifics,
        payload: payload,
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<void> cancelNotifications(String id) async {
    try {
      if (!_initialized) {
        await init();
      }
      if (_notificationIds.containsKey(id)) {
        for (final notificationId in _notificationIds[id]!) {
          await _flutterLocalNotificationsPlugin.cancel(notificationId);
        }
        _notificationIds.remove(id);
        await _saveIdsToPrefs();
      }

      final pendingNotifications = await _flutterLocalNotificationsPlugin
          .pendingNotificationRequests();
      for (final notification in pendingNotifications) {
        if (notification.payload?.contains(id) ?? false) {
          await _flutterLocalNotificationsPlugin.cancel(notification.id);
        }
      }
    } catch (e) {
      // exception
    }
  }

  static Duration _parseNotificationSetting(String? setting) {
    if (setting == null || setting.isEmpty) {
      return const Duration(hours: 1);
    }

    final normalized = setting
        .replaceAll('.', '')
        .replaceAll(RegExp(' +'), ' ')
        .trim();

    if (normalized == 'В момент дедлайна' ||
        normalized == 'В момент события' ||
        normalized == 'В момент времени') {
      return const Duration(minutes: 0);
    }
    if (normalized == 'За 10 минут') return const Duration(minutes: 10);
    if (normalized == 'За 15 минут') return const Duration(minutes: 15);
    if (normalized == 'За 30 минут') return const Duration(minutes: 30);
    if (normalized == 'За 1 час') return const Duration(hours: 1);
    if (normalized == 'За 1 день') return const Duration(days: 1);

    final parts = normalized.split(' ');
    if (parts.length < 3) {
      return const Duration(hours: 1);
    }

    final value = int.tryParse(parts[1]);
    final type = parts[2];
    if (value == null || value <= 0) {
      return const Duration(hours: 1);
    }
    if (!maxNotificationValues.keys.contains(type)) {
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
        return const Duration(hours: 1);
    }
  }

  static String createNotificationString(int value, String type) {
    if (!maxNotificationValues.keys.contains(type)) {
      type = 'минут';
    }
    return 'За $value $type';
  }

  static bool isValidNotificationValue(int value, String type) {
    final valid =
        value > 0 &&
            maxNotificationValues.keys.contains(type) &&
            value <= (maxNotificationValues[type] ?? 99);
    if (!valid) {
      // incorrect value
    }
    return valid;
  }

  static List<String> getDefaultNotificationOptions() {
    return ['За 15 минут', 'За 30 минут', 'За 1 час', 'За 1 день'];
  }

  static Future<bool> updateNotificationSettings({
    required String id,
    required String title,
    required String description,
    required DateTime time,
    DateTime? endTime,
    required String? notificationSetting,
    bool isTask = true,
    required NotificationStrings strings,
  }) async {
    try {
      if (!await _canShowNotification()) {
        return false;
      }

      await cancelNotifications(id);

      if (notificationSetting != null && notificationSetting.isNotEmpty) {
        final duration = _parseNotificationSetting(notificationSetting);
        if (duration.inMinutes < 0) {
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
            strings: strings,
          );
        } else {
          success = await showEventNotification(
            eventId: id,
            eventTitle: title,
            startTime: time,
            endTime: endTime,
            notificationSetting: notificationSetting,
            strings: strings,
          );
        }
        return success;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  static int _generateDeterministicId(String baseId, String type) {
    final combined = '$baseId$type';
    final bytes = utf8.encode(combined);
    int hash = 0;

    for (int byte in bytes) {
      hash = hash * 31 + byte;
      hash = hash & 0x7FFFFFFF;
    }

    return hash;
  }

  static Future<bool> showTaskNotification({
    required String taskTitle,
    required String taskDescription,
    required DateTime taskTime,
    required String taskId,
    required NotificationStrings strings,
    String notificationSetting = 'За 1 час',
    bool isTimeBasedNotification = false,
  }) async {
    if (!await _canShowNotification()) {
      return false;
    }

    await cancelNotifications(taskId);

    try {
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
        'task_channel',
        'Task Notifications',
        channelDescription: 'Notifications for tasks and deadlines',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
      );
      const DarwinNotificationDetails iosPlatformChannelSpecifics =
      DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.active,
      );
      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iosPlatformChannelSpecifics,
        macOS: iosPlatformChannelSpecifics,
      );

      final String formattedDate =
          '${taskTime.day}/${taskTime.month}/${taskTime.year} ${taskTime.hour.toString().padLeft(2, '0')}:${taskTime.minute.toString().padLeft(2, '0')}';

      final notificationIds = <int>[];
      final now = tz.TZDateTime.now(tz.local);
      final taskDateTime = tz.TZDateTime.from(taskTime, tz.local);

      final notificationOffset = isTimeBasedNotification
          ? Duration.zero
          : _parseNotificationSetting(notificationSetting);

      final notifications = <Future>[];

      if (taskDateTime.isAfter(now)) {
        if (!isTimeBasedNotification &&
            notificationSetting != 'В момент времени') {
          final preNotificationDate = tz.TZDateTime.from(
            taskTime.subtract(notificationOffset),
            tz.local,
          );

          if (preNotificationDate.isAfter(now)) {
            final preNotificationId = _generateDeterministicId(taskId, 'pre');
            notificationIds.add(preNotificationId);
            notifications.add(
              _flutterLocalNotificationsPlugin.zonedSchedule(
                preNotificationId,
                strings.reminderTitle.replaceFirst('{taskTitle}', taskTitle),
                strings.reminderBody
                    .replaceFirst('{taskDescription}', taskDescription)
                    .replaceFirst('{formattedDate}', formattedDate),
                preNotificationDate,
                platformChannelSpecifics,
                androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
                uiLocalNotificationDateInterpretation:
                    UILocalNotificationDateInterpretation.absoluteTime,
                payload: 'task_pre_$taskId',
              ),
            );
          } else {
            final immediatePreId = _generateDeterministicId(
              taskId,
              'immediate_pre',
            );
            notificationIds.add(immediatePreId);
            notifications.add(
              _flutterLocalNotificationsPlugin.show(
                  immediatePreId,
                  strings.urgentReminderTitle.replaceFirst('{taskTitle}', taskTitle),
                  strings.urgentReminderBody
                      .replaceFirst('{taskDescription}', taskDescription)
                      .replaceFirst('{formattedDate}', formattedDate),
                  platformChannelSpecifics,
                  payload: 'task_pre_immediate_$taskId'
              ),
            );
          }
        }

        final timeNotificationId = _generateDeterministicId(taskId, 'time');
        notificationIds.add(timeNotificationId);
        notifications.add(
          _flutterLocalNotificationsPlugin.zonedSchedule(
            timeNotificationId,
            taskTitle,
            isTimeBasedNotification
                ? strings.timeToStartBody
                .replaceFirst('{formattedDate}', formattedDate)
                .replaceFirst('{taskDescription}', taskDescription)
                : strings.startedBody
                .replaceFirst('{formattedDate}', formattedDate)
                .replaceFirst('{taskDescription}', taskDescription),
            taskDateTime,
            platformChannelSpecifics,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            payload: isTimeBasedNotification
                ? 'task_time_$taskId'
                : 'task_due_$taskId',
          ),
        );
      } else {
        final immediateNotificationId = _generateDeterministicId(
          taskId,
          'overdue',
        );
        notificationIds.add(immediateNotificationId);
        notifications.add(
          _flutterLocalNotificationsPlugin.show(
            immediateNotificationId,
            strings.overdueTitle,
            strings.overdueBody
                .replaceFirst('{taskTitle}', taskTitle)
                .replaceFirst('{formattedDate}', formattedDate),
            platformChannelSpecifics,
            payload: 'task_overdue_$taskId',
          ),
        );
      }

      if (notifications.isNotEmpty) {
        try {
          await Future.wait(notifications);
          if (notificationIds.isNotEmpty) {
            _notificationIds[taskId] = notificationIds;
            await _saveIdsToPrefs();
          }
          print('Task notifications scheduled successfully for task: $taskId');
          await debugPendingNotifications();
          return true;
        } catch (e) {
          print('Error scheduling task notifications: $e');
          await cancelNotifications(taskId);
          return false;
        }
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> showEventNotification({
    required String eventTitle,
    required DateTime startTime,
    DateTime? endTime,
    required String eventId,
    required NotificationStrings strings,
    String notificationSetting = 'За 10 минут',
  }) async {
    if (!await _canShowNotification()) {
      return false;
    }

    await cancelNotifications(eventId);

    try {
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
        'event_channel',
        'Event Notifications',
        channelDescription: 'Notifications for upcoming events',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
      );
      const DarwinNotificationDetails iosPlatformChannelSpecifics =
      DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.active,
      );
      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iosPlatformChannelSpecifics,
        macOS: iosPlatformChannelSpecifics,
      );

      final now = tz.TZDateTime.now(tz.local);
      final startDateTime = tz.TZDateTime.from(startTime, tz.local);

      final notifications = <Future>[];
      final notificationIds = <int>[];

      if (startDateTime.isAfter(now)) {
        final String formattedStartDate =
            '${startTime.day}/${startTime.month}/${startTime.year} ${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';

        final notificationOffset = _parseNotificationSetting(
          notificationSetting,
        );

        if (notificationSetting != 'В момент события') {
          final preNotificationDate = tz.TZDateTime.from(
            startTime.subtract(notificationOffset),
            tz.local,
          );

          if (preNotificationDate.isAfter(now)) {
            final preNotificationId = _generateDeterministicId(eventId, 'pre');
            notificationIds.add(preNotificationId);
            notifications.add(
              _flutterLocalNotificationsPlugin.zonedSchedule(
                preNotificationId,
                eventTitle,
                strings.eventWillStartBody.replaceFirst('{formattedDate}', formattedStartDate),
                preNotificationDate,
                platformChannelSpecifics,
                androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
                uiLocalNotificationDateInterpretation:
                    UILocalNotificationDateInterpretation.absoluteTime,
                payload: 'event_pre_$eventId',
              ),
            );
          } else {
            final immediatePreId = _generateDeterministicId(
              eventId,
              'immediate_pre',
            );
            notificationIds.add(immediatePreId);
            notifications.add(
              _flutterLocalNotificationsPlugin.show(
                immediatePreId,
                eventTitle,
                strings.eventWillStartBody.replaceFirst('{formattedDate}', formattedStartDate),
                platformChannelSpecifics,
                payload: 'event_pre_immediate_$eventId',
              ),
            );
          }
        }

        final startNotificationId = _generateDeterministicId(eventId, 'start');
        notificationIds.add(startNotificationId);
        notifications.add(
          _flutterLocalNotificationsPlugin.zonedSchedule(
            startNotificationId,
            eventTitle,
            strings.eventStartedBody.replaceFirst('{formattedDate}', formattedStartDate),
            startDateTime,
            platformChannelSpecifics,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            payload: 'event_start_$eventId',
          ),
        );
      }

      if (endTime != null) {
        final endDateTime = tz.TZDateTime.from(endTime, tz.local);
        if (endDateTime.isAfter(now)) {
          final String formattedEndDate =
              '${endTime.day}/${endTime.month}/${endTime.year} ${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';

          final endNotificationId = _generateDeterministicId(eventId, 'end');
          notificationIds.add(endNotificationId);
          notifications.add(
            _flutterLocalNotificationsPlugin.zonedSchedule(
              endNotificationId,
              strings.eventEndedTitle.replaceFirst('{eventTitle}', eventTitle),
              strings.eventEndedBody.replaceFirst('{formattedEndDate}', formattedEndDate),
              endDateTime,
              platformChannelSpecifics,
              androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
              uiLocalNotificationDateInterpretation:
                  UILocalNotificationDateInterpretation.absoluteTime,
              payload: 'event_end_$eventId',
            ),
          );
        }
      }

      if (notifications.isNotEmpty) {
        try {
          await Future.wait(notifications);
          if (notificationIds.isNotEmpty) {
            _notificationIds[eventId] = notificationIds;
            await _saveIdsToPrefs();
          }
          print('Event notifications scheduled successfully for event: $eventId');
          await debugPendingNotifications();
          return true;
        } catch (e) {
          print('Error scheduling event notifications: $e');
          await cancelNotifications(eventId);
          return false;
        }
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<void> debugPendingNotifications() async {
    final pending = await _flutterLocalNotificationsPlugin
        .pendingNotificationRequests();
    for (final notification in pending) {
      print(
      'ID: ${notification.id}, Title: ${notification.title}, Payload: ${notification.payload}',
      );
    }
  }
}