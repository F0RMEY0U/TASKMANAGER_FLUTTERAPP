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

  late final locale = Localizations.localeOf(context).languageCode;

  late final DateFormat _dateFormatter = DateFormat.yMMMMd(locale);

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
                            height: 320,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).createTask),
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        actions: [
          IconButton(
            tooltip: S.of(context).design,
            onPressed: _showDesignPanel,
            icon: const Icon(Icons.palette_outlined),
            color: !_noColorSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey,
          ),
          IconButton(
            tooltip: S.of(context).repeatSettings,
            onPressed: _showRepeatSettingsDialog,
            icon: Icon(
              Icons.repeat,
              color: _repeatSettings.repeatType != RepeatType.none
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey,
            ),
          ),
          IconButton(
            tooltip: S.of(context).notificationSettings,
            onPressed: _showNotificationPicker,
            icon: Icon(
              _enableNotifications
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
            ),
            color: _enableNotifications
                ? Theme.of(context).colorScheme.primary
                : Colors.grey,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(S.of(context).taskName),
            const SizedBox(height: 8),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: S.of(context).taskNamePlaceholder,
                    border: InputBorder.none,
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildSectionTitle(S.of(context).dateAndTime),
            const SizedBox(height: 8),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.calendar_today,
                      color: Colors.blue,
                    ),
                    title: Text(
                      _dateFormatter.format(_selectedDate),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    trailing: TextButton(
                      onPressed: _showTimePicker,
                      child: Text(
                        _selectedTime.format(context),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                    onTap: _pickDate,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildSectionTitle(S.of(context).notes),
            const SizedBox(height: 8),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: TextField(
                  controller: _noteController,
                  autofocus: false,
                  onSubmitted: (_) {
                    FocusScope.of(context).unfocus();
                  },
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    hintText: S.of(context).addNotesPlaceholder,
                    border: InputBorder.none,
                  ),
                  maxLines: 4,
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildSectionTitle(S.of(context).todoList),
            const SizedBox(height: 8),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _todoController,
                            decoration: InputDecoration(
                              hintText: S.of(context).newTodo,
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.add_circle,
                            color: Colors.blue,
                          ),
                          onPressed: _addTodo,
                        ),
                      ],
                    ),
                  ),
                  if (_todos.isNotEmpty) const Divider(height: 1),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 180),
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: _todos.length,
                      itemBuilder: (context, index) {
                        final todo = _todos[index];
                        return ListTile(
                          leading: Checkbox(
                            value: todo.isCompleted,
                            onChanged: null,
                          ),
                          title: Text(todo.title),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: Colors.red,
                            ),
                            onPressed: () => _removeTodo(index),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: (_titleController.text.isEmpty || _todos.isEmpty)
              ? null
              : _createTask,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            S.of(context).createTaskButton,
            style: TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.grey,
      ),
    );
  }
}
