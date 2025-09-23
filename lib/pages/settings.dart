import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '../theme/bloc/theme_bloc.dart';
import '../generated/l10n.dart';
import '../widgets/lang_picker.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _darkMode = false;
  bool _autoTheme = false;
  TimeOfDay _startTime = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 7, minute: 0);
  String _selectedHour = '22';
  String _selectedMinute = '00';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = prefs.getBool('darkMode') ?? false;
      _autoTheme = prefs.getBool('autoTheme') ?? false;
      _startTime = TimeOfDay(
        hour: prefs.getInt('startTimeHour') ?? 22,
        minute: prefs.getInt('startTimeMinute') ?? 0,
      );
      _endTime = TimeOfDay(
        hour: prefs.getInt('endTimeHour') ?? 7,
        minute: prefs.getInt('endTimeMinute') ?? 0,
      );
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', _darkMode);
    await prefs.setBool('autoTheme', _autoTheme);
    await prefs.setInt('startTimeHour', _startTime.hour);
    await prefs.setInt('startTimeMinute', _startTime.minute);
    await prefs.setInt('endTimeHour', _endTime.hour);
    await prefs.setInt('endTimeMinute', _endTime.minute);
  }

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    TimeOfDay currentTime = isStartTime ? _startTime : _endTime;
    _selectedHour = currentTime.hour.toString().padLeft(2, '0');
    _selectedMinute = currentTime.minute.toString().padLeft(2, '0');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final FixedExtentScrollController hourController =
        FixedExtentScrollController(initialItem: int.parse(_selectedHour));
        final FixedExtentScrollController minuteController =
        FixedExtentScrollController(
          initialItem: int.parse(_selectedMinute),
        );

        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          content: Container(
            width: 300,
            height: 300,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: ListWheelScrollView.useDelegate(
                    controller: hourController,
                    itemExtent: 50,
                    useMagnifier: true,
                    magnification: 1.5,
                    onSelectedItemChanged: (index) {
                      setState(() {
                        _selectedHour = (index % 24).toString().padLeft(2, '0');
                      });
                    },
                    childDelegate: ListWheelChildLoopingListDelegate(
                      children: List.generate(24, (index) {
                        return Center(
                          child: Text(
                            index.toString().padLeft(2, '0'),
                            style: const TextStyle(fontSize: 20),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                const Text(':', style: TextStyle(fontSize: 30)),
                Expanded(
                  child: ListWheelScrollView.useDelegate(
                    controller: minuteController,
                    itemExtent: 50,
                    useMagnifier: true,
                    magnification: 1.5,
                    onSelectedItemChanged: (index) {
                      setState(() {
                        _selectedMinute = (index % 60).toString().padLeft(
                          2,
                          '0',
                        );
                      });
                    },
                    childDelegate: ListWheelChildLoopingListDelegate(
                      children: List.generate(60, (index) {
                        return Center(
                          child: Text(
                            index.toString().padLeft(2, '0'),
                            style: const TextStyle(fontSize: 20),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(S.of(context).cancel),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  final newTime = TimeOfDay(
                    hour: int.parse(_selectedHour),
                    minute: int.parse(_selectedMinute),
                  );
                  if (isStartTime) {
                    _startTime = newTime;
                  } else {
                    _endTime = newTime;
                  }
                  _saveSettings().then((_) {
                    if (_autoTheme && context.mounted) {
                      context.read<ThemeBloc>().add(LoadTheme());
                    }
                  });
                });
                Navigator.pop(context);
              },
              child: Text(S.of(context).done),
            ),
          ],
        );
      },
    );
  }

  // 2. THIS OLD METHOD IS NO LONGER NEEDED AND CAN BE REMOVED
  /*
  void _showLanguagePicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(S.of(context).language),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  title: Text(S.of(context).english),
                  onTap: () {
                    _changeLanguage(const Locale('en'));
                    Navigator.of(context).pop();
                  },
                ),
                ListTile(
                  title: Text(S.of(context).russian),
                  onTap: () {
                    _changeLanguage(const Locale('ru'));
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  */

  Future<void> _changeLanguage(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', locale.languageCode);
    if (mounted) {
      MyApp.setLocale(context, locale);
    }
  }

  String _getCurrentLanguageName(BuildContext context) {
    final locale = Localizations.localeOf(context);
    switch (locale.languageCode) {
      case 'en':
        return S.of(context).english.toUpperCase();
      case 'ru':
        return S.of(context).russian.toUpperCase();
      case 'uk':
        return S.of(context).ukrainian.toUpperCase();
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(S.of(context).settings),
            const SizedBox(height: 4),
            Container(
              width: 100,
              height: 3,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColorLight,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildSettingsSection(
                context,
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.brightness_4_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(S.of(context).darkTheme),
                      trailing: Switch(
                        value: state.isDarkMode,
                        onChanged: !_autoTheme
                            ? (bool value) {
                          context.read<ThemeBloc>().add(
                            ToggleTheme(isDarkMode: value),
                          );
                          setState(() {
                            _darkMode = value;
                            _saveSettings();
                          });
                        }
                            : null,
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: Icon(
                        Icons.watch_later_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(S.of(context).autoThemeChange),
                      trailing: Switch(
                        value: _autoTheme,
                        onChanged: (bool value) {
                          setState(() {
                            _autoTheme = value;
                            _saveSettings().then((_) {
                              if (context.mounted) {
                                context.read<ThemeBloc>().add(LoadTheme());
                              }
                            });
                          });
                        },
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: _autoTheme
                          ? Column(
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.only(
                              left: 64,
                              right: 16,
                            ),
                            title: Text(S.of(context).darkThemeOnTime),
                            trailing: TextButton(
                              onPressed: () => _selectTime(context, true),
                              child: Text(_startTime.format(context)),
                            ),
                          ),
                          ListTile(
                            contentPadding: const EdgeInsets.only(
                              left: 64,
                              right: 16,
                            ),
                            title: Text(S.of(context).darkThemeOffTime),
                            trailing: TextButton(
                              onPressed: () =>
                                  _selectTime(context, false),
                              child: Text(_endTime.format(context)),
                            ),
                          ),
                        ],
                      )
                          : const SizedBox.shrink(),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: Icon(
                        Icons.language_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(S.of(context).language),
                      trailing: Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: Text(
                          _getCurrentLanguageName(context),
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      // 3. UPDATE the onTap handler to call the new dialog
                      onTap: () => showLanguageSelectionDialog(
                        context,
                        onLanguageSelected: (locale) {
                          _changeLanguage(locale);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, {required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(left: 16.0, bottom: 8.0)),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ],
    );
  }
}