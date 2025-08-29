import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:untitled1/notifications/notifications.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:workmanager/workmanager.dart' if (dart.library.html) 'package:untitled1/services/workmanager_web_stub.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  if (!kIsWeb) {
    Workmanager().executeTask((task, inputData) async {
      WidgetsFlutterBinding.ensureInitialized();

      await LocalNotifications.init();

      switch (task) {
        case 'checkTheme':
          await _checkAndUpdateTheme();
          break;
      }
      return Future.value(true);
    });
  }
}

Future<void> _checkAndUpdateTheme() async {
  final prefs = await SharedPreferences.getInstance();
  final autoTheme = prefs.getBool('autoTheme') ?? false;

  if (autoTheme) {
    final now = TimeOfDay.now();
    final currentMinutes = now.hour * 60 + now.minute;

    final startHour = prefs.getInt('startTimeHour') ?? 22;
    final startMinute = prefs.getInt('startTimeMinute') ?? 0;
    final endHour = prefs.getInt('endTimeHour') ?? 7;
    final endMinute = prefs.getInt('endTimeMinute') ?? 0;

    final startMinutes = startHour * 60 + startMinute;
    final endMinutes = endHour * 60 + endMinute;

    bool shouldBeDark;
    if (startMinutes > endMinutes) {
      shouldBeDark = currentMinutes >= startMinutes || currentMinutes <= endMinutes;
    } else {
      shouldBeDark = currentMinutes >= startMinutes && currentMinutes <= endMinutes;
    }

    final isDarkMode = prefs.getBool('darkMode') ?? false;
    if (shouldBeDark != isDarkMode) {
      await prefs.setBool('darkMode', shouldBeDark);
    }
  }

  // Планируем следующую проверку
  await ThemeService.scheduleNextCheck();
}

class ThemeService {
  static Future<void> initialize() async {
    if (!kIsWeb) {
      await Workmanager().initialize(callbackDispatcher);
      await _registerPeriodicTask();
    }
  }

  static Future<void> scheduleNextCheck() async {
    await _registerPeriodicTask();
  }

  static Future<void> _registerPeriodicTask() async {
    if (!kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final autoTheme = prefs.getBool('autoTheme') ?? false;

      if (autoTheme) {
        final startHour = prefs.getInt('startTimeHour') ?? 22;
        final startMinute = prefs.getInt('startTimeMinute') ?? 0;
        final endHour = prefs.getInt('endTimeHour') ?? 7;
        final endMinute = prefs.getInt('endTimeMinute') ?? 0;

        final now = DateTime.now();
        final currentMinute = now.hour * 60 + now.minute;
        final startMinutes = startHour * 60 + startMinute;
        final endMinutes = endHour * 60 + endMinute;

        // Вычисляем время до следующей проверки
        int initialDelayMinutes;
        if (startMinutes > endMinutes) {
          // Период переходит через полночь
          if (currentMinute >= startMinutes || currentMinute <= endMinutes) {
            // Сейчас тёмная тема, следующая проверка на выключение
            initialDelayMinutes = endMinutes - currentMinute;
            if (initialDelayMinutes < 0) {
              initialDelayMinutes = (24 * 60) + endMinutes - currentMinute;
            }
          } else {
            // Сейчас светлая тема, следующая проверка на включение
            initialDelayMinutes = startMinutes - currentMinute;
          }
        } else {
          if (currentMinute >= startMinutes && currentMinute <= endMinutes) {
            // Сейчас тёмная тема, следующая проверка на выключение
            initialDelayMinutes = endMinutes - currentMinute;
          } else {
            // Сейчас светлая тема, следующая проверка на включение
            initialDelayMinutes = startMinutes - currentMinute;
            if (initialDelayMinutes < 0) {
              initialDelayMinutes = (24 * 60) + startMinutes - currentMinute;
            }
          }
        }

        // Устанавливаем задачу на следующее изменение темы
        await Workmanager().registerPeriodicTask(
          'themeChecker',
          'checkTheme',
          frequency: const Duration(minutes: 15),
          initialDelay: Duration(minutes: initialDelayMinutes.abs()),
          constraints: Constraints(
            networkType: NetworkType.notRequired,
            requiresBatteryNotLow: false,
            requiresCharging: false,
            requiresDeviceIdle: false,
            requiresStorageNotLow: false,
          ),
        );
      }
    }
  }
}
