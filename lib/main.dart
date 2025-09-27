import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled1/services/theme_service.dart';
import 'dart:async';
import 'package:untitled1/notifications/notifications.dart';
import '../classes/taskmanager.dart';
import '../classes/eventmanager.dart';
import 'pages/events.dart';
import 'pages/tasks.dart';
import 'pages/calendar.dart';
import 'pages/settings.dart';
import 'theme/app_themes.dart';
import 'theme/bloc/theme_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'generated/l10n.dart';
import 'dart:ui';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalNotifications.init();
  await initializeDateFormatting('ru');
  await TaskManager().init();
  await EventManager().init();
  await ThemeService.initialize();

  final prefs = await SharedPreferences.getInstance();
  final languageCode = prefs.getString('languageCode') ?? 'en';

  runApp(MyApp(locale: Locale(languageCode)));
}

class MyApp extends StatefulWidget {
  final Locale locale;

  const MyApp({super.key, required this.locale});

  static void setLocale(BuildContext context, Locale newLocale) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state?.changeLocale(newLocale);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeBloc _themeBloc;
  Timer? _themeTimer;
  Locale _locale = const Locale("en");

  @override
  void initState() {
    super.initState();
    _locale = widget.locale;
    _themeBloc = ThemeBloc()..add(LoadTheme());
    _setupThemeUpdates();
  }

  void changeLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  void dispose() {
    _themeTimer?.cancel();
    _themeBloc.close();
    super.dispose();
  }

  void _setupThemeUpdates() async {
    _themeTimer?.cancel();
    final prefs = await SharedPreferences.getInstance();
    final autoTheme = prefs.getBool('autoTheme') ?? false;
    if (!autoTheme) return;

    final startHour = prefs.getInt('startTimeHour') ?? 22;
    final startMinute = prefs.getInt('startTimeMinute') ?? 0;
    final endHour = prefs.getInt('endTimeHour') ?? 7;
    final endMinute = prefs.getInt('endTimeMinute') ?? 0;

    void scheduleNextUpdate() {
      final now = DateTime.now();
      final currentTimeInMinutes = now.hour * 60 + now.minute;
      final startTimeInMinutes = startHour * 60 + startMinute;
      final endTimeInMinutes = endHour * 60 + endMinute;

      DateTime nextUpdate;

      if (startTimeInMinutes > endTimeInMinutes) {
        if (currentTimeInMinutes >= startTimeInMinutes ||
            currentTimeInMinutes < endTimeInMinutes) {
          nextUpdate = DateTime(
            now.year,
            now.month,
            now.day,
            endHour,
            endMinute,
          );
          if (nextUpdate.isBefore(now)) {
            nextUpdate = nextUpdate.add(const Duration(days: 1));
          }
        } else {
          nextUpdate = DateTime(
            now.year,
            now.month,
            now.day,
            startHour,
            startMinute,
          );
        }
      } else {
        if (currentTimeInMinutes >= startTimeInMinutes &&
            currentTimeInMinutes < endTimeInMinutes) {
          nextUpdate = DateTime(
            now.year,
            now.month,
            now.day,
            endHour,
            endMinute,
          );
        } else {
          nextUpdate = DateTime(
            now.year,
            now.month,
            now.day,
            startHour,
            startMinute,
          );
          if (nextUpdate.isBefore(now)) {
            nextUpdate = nextUpdate.add(const Duration(days: 1));
          }
        }
      }

      final delay = nextUpdate.difference(now);
      if (delay.isNegative) return;

      _themeTimer = Timer(delay, () {
        if (mounted) {
          _themeBloc.add(LoadTheme());
          scheduleNextUpdate();
        }
      });
    }

    scheduleNextUpdate();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _themeBloc,
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          return MaterialApp(
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            locale: _locale,
            supportedLocales: S.delegate.supportedLocales,
            title: 'TaskManager',
            theme: state.isDarkMode
                ? AppThemes.darkTheme
                : AppThemes.lightTheme,
            home: const HomePage(),
          );
        },
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const TaskListPage(),
    const CalendarPage(),
    const EventPage(),
    const SettingsPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _pages[_selectedIndex],
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildFloatingNavBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingNavBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            height: 70,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withAlpha(25),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Theme.of(context).primaryColorLight.withAlpha(50),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  Icons.check_circle_outline,
                  S.of(context).tasks,
                  0,
                ),
                _buildNavItem(
                  Icons.calendar_today_outlined,
                  S.of(context).calendar,
                  1,
                ),
                _buildNavItem(
                  Icons.celebration_outlined,
                  S.of(context).events,
                  2,
                ),
                _buildNavItem(
                  Icons.settings_outlined,
                  S.of(context).settings,
                  3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final bool isSelected = _selectedIndex == index;
    final color = isSelected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Expanded(
      child: GestureDetector(
        onTap: () => _onItemTapped(index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.primary.withAlpha(40)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24, weight: 500),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                child: isSelected
                    ? Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
