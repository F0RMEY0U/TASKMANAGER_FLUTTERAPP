part of 'theme_bloc.dart';

class ThemeState {
  final bool isDarkMode;

  ThemeState({this.isDarkMode = false});
}

class ThemeInitial extends ThemeState {
  ThemeInitial() : super(isDarkMode: false);
}
