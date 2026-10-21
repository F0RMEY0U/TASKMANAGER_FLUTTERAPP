import 'dart:async';
import 'dart:ui';

import 'package:abtmanager/notifications/notifications.dart';
import 'package:abtmanager/services/theme_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugPrint, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'classes/events/eventmanager.dart';
import 'classes/notif_strings.dart';
import 'classes/tasks/taskmanager.dart';
import 'firebase_options.dart';
import 'generated/l10n.dart';
import 'pages/calendar.dart';
import 'pages/events.dart';
import 'pages/profile.dart';
import 'pages/profile_setup.dart';
import 'pages/tasks.dart';
import 'services/account_sync_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/local_image_cleanup_service.dart';
import 'services/profile_service.dart';
import 'services/realtime_service.dart';
import 'services/remote_backend_service.dart';
import 'services/shared_task_notification_service.dart';
import 'theme/app_themes.dart';
import 'theme/bloc/theme_bloc.dart';

bool get _supportsMobileAds =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? firebaseInitializationError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    firebaseInitializationError = '$error';
  }
  await LocalNotifications.init();
  await initializeDateFormatting();
  if (_supportsMobileAds) {
    try {
      await MobileAds.instance.initialize();
    } catch (error) {
      debugPrint('Mobile ads initialization failed: $error');
    }
  }
  await TaskManager().init();
  await EventManager().init();
  try {
    await ProfileService.clearRedundantAvatarBase64();
  } catch (error) {
    debugPrint('Redundant avatar cleanup failed: $error');
  }
  try {
    await RemoteBackendService.instance.clearObsoleteAccountStateCache();
  } catch (error) {
    debugPrint('Obsolete account cache cleanup failed: $error');
  }
  try {
    await ThemeService.initialize();
  } catch (error) {
    debugPrint('Background theme scheduling failed: $error');
  }

  final prefs = await SharedPreferences.getInstance();
  final languageCode = prefs.getString('languageCode') ?? 'en';

  runApp(
    MyApp(
      locale: Locale(languageCode),
      firebaseInitializationError: firebaseInitializationError,
    ),
  );
}

class MyApp extends StatefulWidget {
  final Locale locale;
  final String? firebaseInitializationError;

  const MyApp({
    super.key,
    required this.locale,
    this.firebaseInitializationError,
  });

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
            home: AppEntryPage(
              firebaseInitializationError: widget.firebaseInitializationError,
            ),
          );
        },
      ),
    );
  }
}

class AppEntryPage extends StatefulWidget {
  const AppEntryPage({super.key, this.firebaseInitializationError});

  final String? firebaseInitializationError;

  @override
  State<AppEntryPage> createState() => _AppEntryPageState();
}

class _AppEntryPageState extends State<AppEntryPage> {
  bool? _hasProfileName;

  @override
  void initState() {
    super.initState();
    _loadProfileState();
  }

  Future<void> _loadProfileState() async {
    if (mounted) {
      setState(() {
        _hasProfileName = null;
      });
    }

    try {
      if (widget.firebaseInitializationError != null) {
        if (!mounted) {
          return;
        }
        setState(() {
          _hasProfileName = false;
        });
        return;
      }

      final restored = await AccountSyncService.instance
          .bootstrapFromFirebaseSession(context);

      if (!mounted) {
        return;
      }

      setState(() {
        _hasProfileName = restored;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      final hasLocalProfile = await ProfileService.hasName();

      setState(() {
        _hasProfileName =
            FirebaseAuthService.instance.isSignedIn && hasLocalProfile;
      });
    } finally {
      unawaited(LocalImageCleanupService.cleanupOrphanedImages());
    }
  }

  void _handleProfileCreated() {
    setState(() {
      _hasProfileName = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_hasProfileName == null) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    }

    if (_hasProfileName == false) {
      return ProfileSetupPage(
        onCompleted: _handleProfileCreated,
        firebaseInitializationError: widget.firebaseInitializationError,
      );
    }

    return const HomePage();
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final RemoteBackendService _remoteService = RemoteBackendService.instance;
  int _selectedIndex = 0;
  StreamSubscription<bool>? _taskSyncSubscription;
  StreamSubscription<bool>? _eventSyncSubscription;
  StreamSubscription<int?>? _realtimeAccountSubscription;
  StreamSubscription<void>? _mergedStateSubscription;
  Timer? _accountSyncRetryTimer;

  final List<Widget> _pages = [
    const TaskListPage(),
    const CalendarPage(),
    const EventPage(),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _remoteService.revision.addListener(_handleRemoteRevision);
    _taskSyncSubscription = TaskManager().onChange.listen((_) {
      if (!mounted) {
        return;
      }
      unawaited(_syncAccountState(markLocalDirty: true));
    });
    _eventSyncSubscription = EventManager().onChange.listen((_) {
      if (!mounted) {
        return;
      }
      unawaited(_syncAccountState(markLocalDirty: true));
    });
    ProfileService.revision.addListener(_handleProfileRevision);
    // Другое устройство сохранило личные данные: подтягиваем их сразу.
    _realtimeAccountSubscription = RealtimeService.instance.accountChanges
        .listen((version) {
          if (!mounted) {
            return;
          }
          unawaited(
            AccountSyncService.instance
                .pullRemoteChanges(context, version: version)
                .catchError((_) {}),
          );
        });
    // После слияния с чужими изменениями результат применяется здесь.
    _mergedStateSubscription = AccountSyncService.instance.remoteStateChanges
        .listen((_) {
          if (!mounted) {
            return;
          }
          unawaited(
            AccountSyncService.instance
                .restoreFromServer(context)
                .catchError((_) {}),
          );
        });
    _accountSyncRetryTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) {
        return;
      }
      unawaited(_syncAccountState());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      unawaited(_syncSharedTaskNotifications());
      unawaited(_syncAccountState());
      unawaited(RealtimeService.instance.start());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _remoteService.revision.removeListener(_handleRemoteRevision);
    _taskSyncSubscription?.cancel();
    _eventSyncSubscription?.cancel();
    _realtimeAccountSubscription?.cancel();
    _mergedStateSubscription?.cancel();
    _accountSyncRetryTimer?.cancel();
    ProfileService.revision.removeListener(_handleProfileRevision);
    unawaited(RealtimeService.instance.stop());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) {
      return;
    }
    switch (state) {
      case AppLifecycleState.resumed:
        unawaited(_syncAccountState());
        unawaited(RealtimeService.instance.start());
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        // В фоне соединение всё равно оборвёт система; освобождаем его сами.
        unawaited(RealtimeService.instance.stop());
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        break;
    }
  }

  void _handleRemoteRevision() {
    if (!mounted) {
      return;
    }
    unawaited(_syncSharedTaskNotifications());
    // Профиль мог смениться: поток событий переподключится к новому.
    unawaited(RealtimeService.instance.start());
  }

  void _handleProfileRevision() {
    if (!mounted) {
      return;
    }
    unawaited(_syncAccountState(markLocalDirty: true));
  }

  Future<void> _syncSharedTaskNotifications() async {
    try {
      await SharedTaskNotificationService.instance.syncForCurrentProfile(
        strings: NotificationStrings.from(context),
      );
    } catch (_) {}
  }

  Future<void> _syncAccountState({bool markLocalDirty = false}) async {
    try {
      await AccountSyncService.instance.syncLocalState(
        markLocalDirty: markLocalDirty,
      );
    } catch (_) {}
  }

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
                  Icons.person_outline_rounded,
                  S.of(context).profile,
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
