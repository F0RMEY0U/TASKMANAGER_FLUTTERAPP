import 'dart:async';

import 'package:abtmanager/classes/notif_strings.dart';
import 'package:abtmanager/classes/repeat_settings.dart';
import 'package:abtmanager/classes/task.dart';
import 'package:abtmanager/classes/todo.dart';
import 'package:abtmanager/generated/l10n.dart';
import 'package:abtmanager/notifications/notifications.dart';
import 'package:abtmanager/widgets/date_picker.dart';
import 'package:abtmanager/widgets/design_dialog.dart';
import 'package:abtmanager/widgets/notif_dialog.dart';
import 'package:abtmanager/widgets/repeat_dialog.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CreateTaskPage extends StatefulWidget {
  final DateTime selectedDate;
  final Function(Task) onTaskCreated;

  const CreateTaskPage({
    super.key,
    required this.selectedDate,
    required this.onTaskCreated,
  });

  @override
  State<CreateTaskPage> createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late final TextEditingController _todoController;
  final List<TodoItem> _todos = [];
  late DateTime _selectedDate;

  String _selectedHour = DateTime.now().hour.toString().padLeft(2, '0');
  String _selectedMinute = DateTime.now().minute.toString().padLeft(2, '0');
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedNotification = 'За 1 час';
  int _customNotificationValue = 1;
  String _customNotificationType = 'часов';
  bool _enableNotifications = true;
  RepeatSettings _repeatSettings = RepeatSettings();
  String? _backgroundImagePath;
  late Color _selectedColor;
  bool _noColorSelected = false;
  List<Color> _colorOptions = [];

  static const String _colorPaletteKey = 'task_slot_palette';
  final List<Color> _defaultColors = [
    Colors.blue,
    Colors.pink,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.red,
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.selectedDate;
    _titleController = TextEditingController();
    _noteController = TextEditingController();
    _todoController = TextEditingController();
    _loadColorPalette();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _todoController.dispose();
    super.dispose();
  }

  Future<void> _loadColorPalette() async {
    final prefs = await SharedPreferences.getInstance();
    final colorStrings = prefs.getStringList(_colorPaletteKey);

    final List<Color> loaded = [];
    if (colorStrings != null && colorStrings.isNotEmpty) {
      for (final s in colorStrings) {
        final v = int.tryParse(s);
        if (v == null) continue;
        loaded.add(Color(v));
      }
    }

    if (mounted) {
      setState(() {
        _colorOptions = loaded.isNotEmpty ? loaded : List.from(_defaultColors);
        _selectedColor = _colorOptions.first;
      });
    }
  }

  Future<void> _saveColorPalette() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final colorStrings = _colorOptions
          .map((c) => c.toARGB32().toString())
          .toList();
      await prefs.setStringList(_colorPaletteKey, colorStrings);
    } catch (e) {
      // Handle error
    }
  }

  void _addTodo() {
    if (_todoController.text.isNotEmpty) {
      setState(() {
        _todos.add(
          TodoItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: _todoController.text,
          ),
        );
        _todoController.clear();
      });
    }
  }

  void _removeTodo(int index) {
    setState(() {
      _todos.removeAt(index);
    });
  }

  void _showRepeatSettingsDialog() {
    final tempTask = Task(
      title: '',
      date: _selectedDate,
      repeatSettings: _repeatSettings,
    );
    showRepeatSettingsDialog(context, tempTask, (newSettings) {
      setState(() {
        _repeatSettings = newSettings;
      });
    });
  }

  void _showNotificationPicker() {
    showNotificationSettingsDialog(
      context,
      initialSettings: NotificationSettingsData(
        isEnabled: _enableNotifications,
        selection: _selectedNotification,
        customValue: _customNotificationValue,
        customType: _customNotificationType,
      ),
      onSettingsChanged: (newSettings) {
        setState(() {
          _enableNotifications = newSettings.isEnabled;
          _selectedNotification = newSettings.selection;
          _customNotificationValue = newSettings.customValue;
          _customNotificationType = newSettings.customType;
        });
      },
    );
  }

  void _pickDate() async {
    final DateTime? picked = await showStyledDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _showTimePicker() {
    int initialHour = int.tryParse(_selectedHour) ?? DateTime.now().hour;
    int initialMinute = int.tryParse(_selectedMinute) ?? DateTime.now().minute;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        final FixedExtentScrollController hourController =
            FixedExtentScrollController(initialItem: initialHour);
        final FixedExtentScrollController minuteController =
            FixedExtentScrollController(initialItem: initialMinute);

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                width: 340,
                decoration: BoxDecoration(
                  color: Theme.of(context).dialogBackgroundColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(
                              context,
                            ).primaryColor.withValues(alpha: 0.1),
                            Theme.of(
                              context,
                            ).primaryColor.withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(24),
                          topRight: Radius.circular(24),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.schedule_outlined, size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  S.of(context).selectTime,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 32,
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Center(
                              child: Container(
                                height: 60,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.08),
                                      Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.12),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Theme.of(
                                      context,
                                    ).primaryColor.withValues(alpha: 0.2),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 240,
                            child: Row(
                              children: [
                                Expanded(
                                  child: ListWheelScrollView.useDelegate(
                                    controller: hourController,
                                    itemExtent: 60,
                                    useMagnifier: true,
                                    magnification: 1.3,
                                    diameterRatio: 1.8,
                                    physics: const FixedExtentScrollPhysics(),
                                    onSelectedItemChanged: (index) {
                                      HapticFeedback.selectionClick();
                                      setDialogState(() {
                                        _selectedHour = (index % 24)
                                            .toString()
                                            .padLeft(2, '0');
                                        _selectedTime = TimeOfDay(
                                          hour: int.parse(_selectedHour),
                                          minute: int.parse(_selectedMinute),
                                        );
                                      });
                                    },
                                    childDelegate: ListWheelChildLoopingListDelegate(
                                      children: List.generate(24, (index) {
                                        final hour = index.toString().padLeft(
                                          2,
                                          '0',
                                        );
                                        final isSelected =
                                            hour == _selectedHour;
                                        return AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          curve: Curves.easeOut,
                                          child: Center(
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: isSelected
                                                  ? BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    )
                                                  : null,
                                              child: Text(
                                                hour,
                                                style: TextStyle(
                                                  fontSize: isSelected
                                                      ? 26
                                                      : 22,
                                                  fontWeight: isSelected
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 50,
                                  child: Center(
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        ':',
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ListWheelScrollView.useDelegate(
                                    controller: minuteController,
                                    itemExtent: 50,
                                    useMagnifier: true,
                                    magnification: 1.3,
                                    diameterRatio: 1.8,
                                    physics: const FixedExtentScrollPhysics(),
                                    onSelectedItemChanged: (index) {
                                      HapticFeedback.selectionClick();
                                      setDialogState(() {
                                        _selectedMinute = (index % 60)
                                            .toString()
                                            .padLeft(2, '0');
                                        _selectedTime = TimeOfDay(
                                          hour: int.parse(_selectedHour),
                                          minute: int.parse(_selectedMinute),
                                        );
                                      });
                                    },
                                    childDelegate: ListWheelChildLoopingListDelegate(
                                      children: List.generate(60, (index) {
                                        final minute = index.toString().padLeft(
                                          2,
                                          '0',
                                        );
                                        final isSelected =
                                            minute == _selectedMinute;
                                        return AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          curve: Curves.easeOut,
                                          child: Center(
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: isSelected
                                                  ? BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    )
                                                  : null,
                                              child: Text(
                                                minute,
                                                style: TextStyle(
                                                  fontSize: isSelected
                                                      ? 26
                                                      : 22,
                                                  fontWeight: isSelected
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              Navigator.pop(context);
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: Theme.of(
                                    context,
                                  ).dividerColor.withValues(alpha: 0.3),
                                ),
                              ),
                            ),
                            child: Text(
                              S.of(context).cancel,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color
                                    ?.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(context).primaryColor,
                                  Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.8),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                setState(() {
                                  _selectedTime = TimeOfDay(
                                    hour: int.parse(_selectedHour),
                                    minute: int.parse(_selectedMinute),
                                  );
                                });
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_rounded,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    S.of(context).done,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _createTask() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).enterTaskName),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_todos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).addAtLeastOneTodo),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final taskDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final task = Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        notes: _noteController.text,
        date: taskDateTime,
        todos: _todos,
        notificationSetting: _enableNotifications
            ? _selectedNotification
            : null,
        repeatSettings: _repeatSettings,
        color: _noColorSelected ? null : _selectedColor.toARGB32(),
        backgroundImagePath: _backgroundImagePath,
      );

      if (!kIsWeb && _enableNotifications && _selectedNotification.isNotEmpty) {
        final strings = NotificationStrings.from(context);
        await LocalNotifications.showTaskNotification(
          taskId: task.id,
          taskTitle: task.title,
          taskDescription: task.notes,
          taskTime: task.date,
          notificationSetting: _selectedNotification,
          isTimeBasedNotification: true,
          strings: strings,
        );
      }

      widget.onTaskCreated(task);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${S.of(context).errorCreatingTask}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showDesignPanel() {
    return showDesignPanel(
      context,
      initialSettings: DesignSettings(
        backgroundImagePath: _backgroundImagePath,
        selectedColor: _selectedColor,
        noColorSelected: _noColorSelected,
      ),
      colorOptions: _colorOptions,
      onSettingsChanged: (newSettings) {
        setState(() {
          _backgroundImagePath = newSettings.backgroundImagePath;
          _selectedColor = newSettings.selectedColor;
          _noColorSelected = newSettings.noColorSelected;
        });
      },
      onPaletteChanged: (newPalette) {
        setState(() {
          _colorOptions = newPalette;
        });
        _saveColorPalette();
      },
    );
  }

  // ---------- Оформление ----------

  // Те же цвета дней, что и на странице деталей задачи.
  static const List<Color> _dayColors = [
    Colors.blue,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.amber,
    Colors.indigo,
    Colors.cyan,
    Colors.deepOrange,
    Colors.lightGreen,
    Colors.deepPurple,
    Colors.lightBlue,
    Colors.orange,
    Colors.green,
    Colors.red,
    Colors.brown,
    Colors.lime,
    Colors.indigoAccent,
    Colors.tealAccent,
    Colors.pinkAccent,
    Colors.amberAccent,
    Colors.cyanAccent,
    Colors.deepOrangeAccent,
    Colors.lightGreenAccent,
    Colors.purpleAccent,
    Colors.blueAccent,
    Colors.orangeAccent,
    Colors.greenAccent,
    Colors.redAccent,
    Colors.yellowAccent,
    Colors.limeAccent,
    Colors.indigoAccent,
  ];

  static const Color _heroInk = Color(0xFF221C17);

  /// Цвет шапки: глубокий оттенок цвета выбранного дня, чтобы белый текст читался.
  Color _heroColor() {
    final base = _dayColors[(_selectedDate.day - 1) % _dayColors.length];
    final hsl = HSLColor.fromColor(base);
    return hsl
        .withSaturation(hsl.saturation.clamp(0.0, 0.7))
        .withLightness(hsl.lightness.clamp(0.0, 0.32))
        .toColor();
  }

  TextStyle _ui(
    double size,
    FontWeight weight,
    Color color, {
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  TextStyle _display(
    double size,
    FontWeight weight,
    Color color, {
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.unbounded(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  String _repeatLabel(BuildContext context) {
    switch (_repeatSettings.repeatType) {
      case RepeatType.none:
        return S.of(context).noRepeatLabel;
      case RepeatType.daily:
        return S.of(context).repeatDaily;
      case RepeatType.weekly:
        return S.of(context).repeatWeekly;
      case RepeatType.monthly:
        return S.of(context).repeatMonthly;
      case RepeatType.yearly:
        return S.of(context).repeatYearly;
    }
  }

  String get _timeLabel =>
      '${_selectedTime.hour.toString().padLeft(2, '0')}:'
      '${_selectedTime.minute.toString().padLeft(2, '0')}';

  Widget _sectionLabel(String text, _CreatePalette p) {
    return Text(
      text.toUpperCase(),
      style: _ui(12, FontWeight.w800, p.muted, letterSpacing: 1.2),
    );
  }

  Widget _settingTile({
    required bool active,
    required Widget leading,
    required String label,
    String? sublabel,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    final background = active
        ? Colors.white
        : Colors.white.withValues(alpha: 0.14);
    final foreground = active ? _heroInk : Colors.white;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 76),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconTheme(
                    data: IconThemeData(color: foreground, size: 20),
                    child: leading,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: _ui(13, FontWeight.w800, foreground),
                        ),
                      ),
                      if (sublabel != null)
                        Text(
                          sublabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _ui(
                            11,
                            FontWeight.w700,
                            foreground.withValues(alpha: 0.75),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Линия под заголовком шапки, как под «Профиль».
  Widget _titleUnderline(BuildContext context) {
    return Container(
      width: 100,
      height: 3,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColorLight,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _buildHero(BuildContext context, Color hero) {
    final locale = Intl.getCurrentLocale();
    final smallCaps = _ui(
      11,
      FontWeight.w800,
      Colors.white.withValues(alpha: 0.82),
      letterSpacing: 1.5,
    );
    final hasColor = !_noColorSelected && _colorOptions.isNotEmpty;

    String? designSublabel;
    if (_noColorSelected) {
      designSublabel = S.of(context).noColor;
    } else if (_backgroundImagePath != null) {
      designSublabel = S.of(context).imageSelected;
    }

    return Container(
      decoration: BoxDecoration(
        color: hero,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      padding: EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top, 8, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 60,
            child: Row(
              children: [
                Tooltip(
                  message: MaterialLocalizations.of(context).backButtonTooltip,
                  child: Material(
                    type: MaterialType.transparency,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        S.of(context).createTask.toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _ui(
                          13,
                          FontWeight.w800,
                          Colors.white.withValues(alpha: 0.85),
                          letterSpacing: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      _titleUnderline(context),
                    ],
                  ),
                ),
                const SizedBox(width: 44),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Semantics(
                        button: true,
                        label: S.of(context).dateAndTime,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _pickDate,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                _selectedDate.day.toString(),
                                style: _display(
                                  64,
                                  FontWeight.w700,
                                  Colors.white,
                                  height: 0.85,
                                  letterSpacing: -3.2,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        DateFormat(
                                          'EEEE',
                                          locale,
                                        ).format(_selectedDate).toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: smallCaps,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              DateFormat('LLLL', locale)
                                                  .format(_selectedDate)
                                                  .toUpperCase(),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: smallCaps,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            size: 14,
                                            color: Colors.white.withValues(
                                              alpha: 0.82,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Tooltip(
                      message: S.of(context).selectTime,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: _showTimePicker,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.schedule_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _timeLabel,
                                  style: _display(
                                    18,
                                    FontWeight.w500,
                                    Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  S.of(context).taskName.toUpperCase(),
                  style: _ui(
                    11,
                    FontWeight.w800,
                    Colors.white.withValues(alpha: 0.75),
                    letterSpacing: 1.3,
                  ),
                ),
                TextField(
                  controller: _titleController,
                  onChanged: (_) => setState(() {}),
                  cursorColor: Colors.white,
                  textCapitalization: TextCapitalization.sentences,
                  style: _ui(24, FontWeight.w800, Colors.white),
                  decoration: InputDecoration(
                    hintText: S.of(context).taskNamePlaceholder,
                    hintStyle: _ui(
                      24,
                      FontWeight.w800,
                      Colors.white.withValues(alpha: 0.6),
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.only(top: 8, bottom: 8),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: Colors.white.withValues(
                          alpha: _titleController.text.isEmpty ? 0.35 : 1,
                        ),
                        width: 2,
                      ),
                    ),
                    focusedBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _settingTile(
                          active: hasColor,
                          leading: hasColor
                              ? Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: _selectedColor,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: _selectedColor.withValues(
                                          alpha: 0.25,
                                        ),
                                        spreadRadius: 3,
                                      ),
                                    ],
                                  ),
                                )
                              : const Icon(Icons.palette_outlined),
                          label: S.of(context).design,
                          sublabel: designSublabel,
                          tooltip: S.of(context).design,
                          onTap: _showDesignPanel,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _settingTile(
                          active: _repeatSettings.repeatType != RepeatType.none,
                          leading: const Icon(Icons.repeat_rounded),
                          label: S.of(context).repeat,
                          sublabel: _repeatLabel(context),
                          tooltip: S.of(context).repeatSettings,
                          onTap: _showRepeatSettingsDialog,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _settingTile(
                          active: _enableNotifications,
                          leading: Icon(
                            _enableNotifications
                                ? Icons.notifications_active_outlined
                                : Icons.notifications_off_outlined,
                          ),
                          label: S.of(context).notification,
                          sublabel: _enableNotifications
                              ? _selectedNotification
                              : null,
                          tooltip: S.of(context).notificationSettings,
                          onTap: _showNotificationPicker,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodoTile(int index, _CreatePalette p) {
    final todo = _todos[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.fromLTRB(14, 0, 4, 0),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: p.dashed, width: 2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(todo.title, style: _ui(15, FontWeight.w700, p.ink)),
              ),
            ),
            IconButton(
              tooltip: S.of(context).delete,
              icon: const Icon(Icons.remove_circle_outline_rounded),
              color: p.danger,
              onPressed: () => _removeTodo(index),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewTodoField(_CreatePalette p, Color hero) {
    return CustomPaint(
      painter: _DashedBorderPainter(color: p.dashed),
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.fromLTRB(16, 0, 6, 0),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _todoController,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _addTodo(),
                style: _ui(15, FontWeight.w700, p.ink),
                decoration: InputDecoration(
                  hintText: S.of(context).newTodo,
                  hintStyle: _ui(15, FontWeight.w700, p.muted),
                  border: InputBorder.none,
                ),
              ),
            ),
            Tooltip(
              message: S.of(context).addTodo,
              child: Material(
                color: hero,
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _addTodo,
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(Icons.add_rounded, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, _CreatePalette p) {
    final missingTitle = _titleController.text.isEmpty;
    final missingTodo = _todos.isEmpty;
    final disabled = missingTitle || missingTodo;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (disabled) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: p.hint),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      missingTitle
                          ? S.of(context).enterTaskName
                          : S.of(context).addAtLeastOneTodo,
                      textAlign: TextAlign.center,
                      style: _ui(13, FontWeight.w700, p.hint),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            ElevatedButton.icon(
              onPressed: disabled ? null : _createTask,
              icon: const Icon(Icons.add_rounded, size: 22),
              label: Text(S.of(context).createTaskButton),
              style: ElevatedButton.styleFrom(
                backgroundColor: p.actionBackground,
                foregroundColor: p.actionForeground,
                disabledBackgroundColor: p.track,
                disabledForegroundColor: p.muted,
                elevation: disabled ? 0 : 8,
                shadowColor: Colors.black.withValues(alpha: 0.35),
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                textStyle: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = _CreatePalette.of(context);
    final hero = _heroColor();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: p.background,
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHero(context, hero),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _sectionLabel(S.of(context).notes, p),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: TextField(
                        controller: _noteController,
                        autofocus: false,
                        onSubmitted: (_) {
                          FocusScope.of(context).unfocus();
                        },
                        textInputAction: TextInputAction.done,
                        style: _ui(15, FontWeight.w500, p.ink, height: 1.5),
                        decoration: InputDecoration(
                          hintText: S.of(context).addNotesPlaceholder,
                          hintStyle: _ui(
                            15,
                            FontWeight.w500,
                            p.muted,
                            height: 1.5,
                          ),
                          border: InputBorder.none,
                        ),
                        minLines: 2,
                        maxLines: 4,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _sectionLabel(S.of(context).todoList, p),
                        ),
                        if (_todos.isNotEmpty)
                          Text(
                            _todos.length.toString(),
                            style: _ui(12, FontWeight.w800, p.muted),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < _todos.length; i++)
                      _buildTodoTile(i, p),
                    _buildNewTodoField(p, hero),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomBar(context, p),
      ),
    );
  }
}

/// Цвета страницы создания задачи для светлой и тёмной темы.
class _CreatePalette {
  const _CreatePalette({
    required this.background,
    required this.surface,
    required this.track,
    required this.ink,
    required this.muted,
    required this.dashed,
    required this.danger,
    required this.hint,
    required this.actionBackground,
    required this.actionForeground,
  });

  final Color background;
  final Color surface;
  final Color track;
  final Color ink;
  final Color muted;
  final Color dashed;
  final Color danger;
  final Color hint;
  final Color actionBackground;
  final Color actionForeground;

  factory _CreatePalette.of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (theme.brightness == Brightness.dark) {
      return _CreatePalette(
        background: theme.scaffoldBackgroundColor,
        surface: scheme.surfaceContainerHigh,
        track: scheme.surfaceContainerHighest,
        ink: scheme.onSurface,
        muted: scheme.onSurfaceVariant,
        dashed: scheme.outlineVariant,
        danger: const Color(0xFFFF8A80),
        hint: const Color(0xFFFFC27A),
        actionBackground: scheme.inverseSurface,
        actionForeground: scheme.onInverseSurface,
      );
    }
    return _CreatePalette(
      background: theme.scaffoldBackgroundColor,
      surface: Colors.white,
      track: const Color(0xFFE2D9CD),
      ink: const Color(0xFF221C17),
      muted: const Color(0xFF6F6357),
      dashed: const Color(0xFFCFC3B5),
      danger: const Color(0xFFA33A2F),
      hint: const Color(0xFF8A4A12),
      actionBackground: const Color(0xFF221C17),
      actionForeground: Colors.white,
    );
  }
}

/// Пунктирная рамка для поля «Новый пункт».
class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color});

  final Color color;
  static const double _radius = 18;
  static const double _strokeWidth = 2;
  static const double _dash = 6;
  static const double _gap = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(_radius),
    ).deflate(_strokeWidth / 2);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + _dash), paint);
        distance += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
