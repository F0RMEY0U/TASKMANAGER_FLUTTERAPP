import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

part 'theme_event.dart';
part 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(ThemeInitial()) {
    on<LoadTheme>(_onLoadTheme);
    on<ToggleTheme>(_onToggleTheme);
  }

  Future<void> _onLoadTheme(LoadTheme event, Emitter<ThemeState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('darkMode') ?? false;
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
        shouldBeDark = currentMinutes >= startMinutes || currentMinutes < endMinutes;
      } else {
        shouldBeDark = currentMinutes >= startMinutes && currentMinutes < endMinutes;
      }

      if (isDark != shouldBeDark) {
        await prefs.setBool('darkMode', shouldBeDark);
        emit(ThemeState(isDarkMode: shouldBeDark));
      } else {
        emit(ThemeState(isDarkMode: isDark));
      }
    } else {
      emit(ThemeState(isDarkMode: isDark));
    }
  }

  Future<void> _onToggleTheme(ToggleTheme event, Emitter<ThemeState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', event.isDarkMode);
    emit(ThemeState(isDarkMode: event.isDarkMode));
  }
}
