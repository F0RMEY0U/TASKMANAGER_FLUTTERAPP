import 'dart:async';

import 'package:abtmanager/classes/repeat_settings.dart';
import 'package:abtmanager/classes/task.dart';
import 'package:abtmanager/classes/tasks/taskmanager.dart';
import 'package:abtmanager/classes/todo.dart';
import 'package:abtmanager/generated/l10n.dart';
import 'package:abtmanager/pages/tasks.dart';
import 'package:abtmanager/widgets/design_dialog.dart';
import 'package:abtmanager/widgets/notif_dialog.dart';
import 'package:abtmanager/widgets/repeat_dialog.dart';
import 'package:abtmanager/widgets/reward_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:marquee/marquee.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TaskDetailsPage extends StatefulWidget {
  final Task task;
  final bool editMode;

  const TaskDetailsPage({super.key, required this.task, this.editMode = false});

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {
  late final TextEditingController _todoController;
  late final TextEditingController _notesController;
  StreamSubscription? _taskSubscription;
  late RepeatSettings _repeatSettings;

  String? _backgroundImagePath;
  late Color _selectedColor;
  late bool _noColorSelected;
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
    _todoController = TextEditingController();
    _notesController = TextEditingController(text: widget.task.notes);
    _repeatSettings = widget.task.repeatSettings ?? RepeatSettings();

    _noColorSelected = widget.task.color == null;
    _selectedColor = Color(
      widget.task.color ?? _defaultColors.first.toARGB32(),
    );
    _backgroundImagePath = widget.task.backgroundImagePath;
    _loadColorPalette();

    _taskSubscription = TaskManager().onChange.listen((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _taskSubscription?.cancel();
    _todoController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadColorPalette() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final colorStrings = prefs.getStringList(_colorPaletteKey);
      if (mounted) {
        setState(() {
          if (colorStrings != null && colorStrings.isNotEmpty) {
            final List<Color> loaded = [];
            for (final s in colorStrings) {
              final v = int.tryParse(s);
              if (v != null) loaded.add(Color(v));
            }
            _colorOptions = loaded.isNotEmpty
                ? loaded
                : List.from(_defaultColors);
          } else {
            _colorOptions = List.from(_defaultColors);
          }
          if (!_colorOptions.any(
            (c) => c.toARGB32() == _selectedColor.toARGB32(),
          )) {
            _colorOptions.insert(0, _selectedColor);
            if (_colorOptions.length > _defaultColors.length) {
              _colorOptions.removeLast();
            }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _colorOptions = List.from(_defaultColors);
        });
      }
    }
  }

  Future<void> _saveColorPalette() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final colorStrings = _colorOptions
          .map((c) => c.toARGB32().toString())
          .toList();
      await prefs.setStringList(_colorPaletteKey, colorStrings);
    } catch (e) {}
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

  void _addTodo() async {
    if (_todoController.text.isNotEmpty) {
      setState(() {
        widget.task.todos.add(
          TodoItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: _todoController.text,
          ),
        );
        _todoController.clear();
      });
      if (widget.task.repeatSettings == null ||
          widget.task.repeatSettings!.repeatType == RepeatType.none) {
        await TaskManager().saveTasks();
      }
    }
  }

  void _toggleTodo(TodoItem todo) async {
    if (!widget.task.manuallyCompleted) {
      setState(() {
        todo.isCompleted = !todo.isCompleted;
      });
      await TaskManager().saveTasks();
    }
  }

  bool _isShowingSnackBar = false;

  void _removeTodo(TodoItem todo) async {
    if (widget.task.todos.length <= 1) {
      if (!_isShowingSnackBar) {
        _isShowingSnackBar = true;
        ScaffoldMessenger.of(context)
            .showSnackBar(
              SnackBar(
                content: Text(S.of(context).cannotDeleteLastTodo),
                duration: Duration(seconds: 2),
              ),
            )
            .closed
            .then((_) {
              if (mounted) {
                setState(() {
                  _isShowingSnackBar = false;
                });
              }
            });
      }
      return;
    }

    if (!widget.task.isCompleted) {
      setState(() {
        widget.task.todos.remove(todo);
      });
      if (widget.task.repeatSettings == null ||
          widget.task.repeatSettings!.repeatType == RepeatType.none) {
        await TaskManager().saveTasks();
      }
    }
  }

  void _deleteTask() {
    showDeleteConfirmationDialog(
      context,
      widget.task,
      onDeleted: () {
        if (mounted) {
          Navigator.of(context).pop();
        }
      },
    );
  }

  final List<Color> _monthColors = [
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

  Color _getColorForDay(int day) {
    return _monthColors[(day - 1) % _monthColors.length];
  }

  String _getFormattedMonth(BuildContext context, DateTime date) {
    final monthNames = [
      S.of(context).january,
      S.of(context).february,
      S.of(context).march,
      S.of(context).april,
      S.of(context).may,
      S.of(context).june,
      S.of(context).july,
      S.of(context).august,
      S.of(context).september,
      S.of(context).october,
      S.of(context).november,
      S.of(context).december,
    ];
    return monthNames[date.month - 1];
  }

  void _showRepeatSettings() {
    showRepeatSettingsDialog(context, widget.task, (newSettings) {
      setState(() {
        _repeatSettings = newSettings;
        widget.task.repeatSettings = newSettings;
      });
      TaskManager().saveTasks();
    });
  }

  void _showNotificationPicker() {
    final currentSetting = widget.task.getNotificationSettingForDate(
      widget.task.date,
    );

    int customValue = 1;
    String customType = S.of(context).hours;

    if (currentSetting != null) {
      final parts = currentSetting.replaceFirst('За ', '').split(' ');
      if (parts.length == 2 && int.tryParse(parts[0]) != null) {
        customValue = int.parse(parts[0]);
        customType = parts[1];
      }
    }

    showNotificationSettingsDialog(
      context,
      initialSettings: NotificationSettingsData(
        isEnabled: currentSetting != null,
        selection: currentSetting ?? 'За 1 час',
        customValue: customValue,
        customType: customType,
      ),
      onSettingsChanged: (newSettings) {
        final newNotificationSetting = newSettings.isEnabled
            ? newSettings.selection
            : null;
        TaskManager().updateTaskNotification(
          context,
          widget.task.id,
          newNotificationSetting,
        );
      },
    );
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
    final completedTodos = widget.task.todos
        .where((todo) => todo.isCompleted)
        .length;
    final totalTodos = widget.task.todos.length;

    return Scaffold(
      appBar: AppBar(
        title: SizedBox(
          height: 24,
          child: Marquee(
            text: widget.task.title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            scrollAxis: Axis.horizontal,
            crossAxisAlignment: CrossAxisAlignment.center,
            blankSpace: 20.0,
            velocity: 30.0,
            startPadding: 10.0,
            accelerationCurve: Curves.linear,
            decelerationCurve: Curves.easeOut,
          ),
        ),
        elevation: 0,
        actions: [
          if (widget.task.isCompleted)
            IconButton(
              icon: const Icon(Icons.delete),
              color: Colors.red,
              onPressed: _deleteTask,
            )
          else ...[
            if (widget.editMode) ...[
              IconButton(
                tooltip: S.of(context).design,
                onPressed: _showDesignPanel,
                icon: const Icon(Icons.palette_outlined),
                color: !_noColorSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey,
              ),
              IconButton(
                icon: Icon(
                  Icons.repeat,
                  size: 22,
                  color: _repeatSettings.repeatType != RepeatType.none
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                onPressed: _showRepeatSettings,
              ),
              IconButton(
                icon: Icon(
                  widget.task.getNotificationSettingForDate(widget.task.date) !=
                          null
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  size: 22,
                  color:
                      widget.task.getNotificationSettingForDate(
                            widget.task.date,
                          ) !=
                          null
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey,
                ),
                onPressed: _showNotificationPicker,
              ),
            ],
            if (!widget.editMode)
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  if (!mounted) return;
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) =>
                          TaskDetailsPage(task: widget.task, editMode: true),
                    ),
                  );
                },
              ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 120,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getColorForDay(widget.task.date.day).withAlpha(30),
                    border: Border.all(
                      color: _getColorForDay(widget.task.date.day),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat(
                          'EEEE',
                          Intl.getCurrentLocale(),
                        ).format(widget.task.date).toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.task.date.day.toString(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getFormattedMonth(
                          context,
                          widget.task.date,
                        ).toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.of(context).taskProgress,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeInOut,
                                height: 8,
                                width:
                                    constraints.maxWidth *
                                    (totalTodos > 0
                                        ? completedTodos / totalTodos
                                        : 0),
                                decoration: BoxDecoration(
                                  color: completedTodos == totalTodos
                                      ? Colors.green
                                      : Color(0xFF4ca150),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        S
                            .of(context)
                            .tasksCompleted(completedTodos, totalTodos),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 44),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('HH:mm').format(widget.task.date),
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              width: 120,
              padding: EdgeInsets.symmetric(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    getRemainingDays(
                      context,
                      widget.task.date,
                      DateTime.now(),
                      widget.task,
                    ),
                    style: TextStyle(
                      fontSize: 14,
                      color: getDeadlineColor(
                        widget.task.date,
                        DateTime.now(),
                        widget.task,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle(S.of(context).notes),
            const SizedBox(height: 8),
            widget.editMode
                ? Card(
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
                        controller: _notesController,
                        autofocus: false,
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.text,
                        onSubmitted: (_) {
                          FocusScope.of(context).unfocus();
                        },
                        decoration: InputDecoration(
                          hintText: S.of(context).addNotesPlaceholder,
                          border: InputBorder.none,
                        ),
                        maxLines: 4,
                      ),
                    ),
                  )
                : Card(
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
                        controller: _notesController,
                        readOnly: true,
                        decoration: InputDecoration(
                          hintText: S.of(context).noNotes,
                          border: InputBorder.none,
                        ),
                        maxLines: 4,
                      ),
                    ),
                  ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle(S.of(context).todoList),
                if (widget.editMode)
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      showCupertinoDialog(
                        context: context,
                        builder: (context) => CupertinoAlertDialog(
                          title: Text(S.of(context).newTodo),
                          content: SizedBox(
                            width: 360,
                            height: 60,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 16.0),
                              child: Center(
                                child: CupertinoTextField(
                                  controller: _todoController,
                                  placeholder: S.of(context).newTodoPlaceholder,
                                  autofocus: true,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: CupertinoDynamicColor.withBrightness(
                                      color: Colors.black,
                                      darkColor: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          actions: <CupertinoDialogAction>[
                            CupertinoDialogAction(
                              onPressed: () => Navigator.pop(context),
                              child: Text(S.of(context).cancel),
                            ),
                            CupertinoDialogAction(
                              onPressed: () {
                                _addTodo();
                                Navigator.pop(context);
                              },
                              child: Text(S.of(context).addTodo),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 320,
              child: ReorderableListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: widget.task.todos.length,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) {
                      newIndex -= 1;
                    }
                    final item = widget.task.todos.removeAt(oldIndex);
                    widget.task.todos.insert(newIndex, item);
                    TaskManager().saveTasks();
                  });
                },
                buildDefaultDragHandles: false,
                itemBuilder: (context, index) {
                  final todo = widget.task.todos[index];
                  return Card(
                    key: ValueKey(todo.id),
                    child: ListTile(
                      leading: Checkbox(
                        value: todo.isCompleted,
                        onChanged: widget.editMode
                            ? null
                            : (_) => _toggleTodo(todo),
                      ),
                      title: Text(
                        todo.title,
                        style: TextStyle(
                          decoration: todo.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: widget.task.isCompleted
                              ? Theme.of(
                                  context,
                                ).textTheme.bodySmall?.color?.withAlpha(180)
                              : null,
                        ),
                      ),
                      onLongPress: widget.editMode
                          ? () {
                              final TextEditingController editController =
                                  TextEditingController(text: todo.title);
                              showCupertinoDialog(
                                context: context,
                                builder: (context) => CupertinoAlertDialog(
                                  title: Text(S.of(context).editTask),
                                  content: SizedBox(
                                    width: 360,
                                    height: 60,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 16.0),
                                      child: CupertinoTextField(
                                        controller: editController,
                                        placeholder: S
                                            .of(context)
                                            .editTaskPlaceholder,
                                        autofocus: true,
                                        maxLines: 1,
                                        style: TextStyle(
                                          color:
                                              CupertinoDynamicColor.withBrightness(
                                                color: Colors.black,
                                                darkColor: Colors.white,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  actions: <CupertinoDialogAction>[
                                    CupertinoDialogAction(
                                      onPressed: () => Navigator.pop(context),
                                      child: Text(S.of(context).cancel),
                                    ),
                                    CupertinoDialogAction(
                                      onPressed: () {
                                        if (editController.text.isNotEmpty) {
                                          setState(() {
                                            todo.title = editController.text;
                                          });
                                          TaskManager().saveTasks();
                                          Navigator.pop(context);
                                        }
                                      },
                                      child: Text(S.of(context).save),
                                    ),
                                  ],
                                ),
                              );
                            }
                          : null,
                      trailing: widget.editMode
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => _removeTodo(todo),
                                ),
                                ReorderableDragStartListener(
                                  index: index,
                                  child: const Padding(
                                    padding: EdgeInsets.only(left: 4),
                                    child: Icon(Icons.drag_handle),
                                  ),
                                ),
                              ],
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.editMode
          ? _buildModernButton(
              context: context,
              label: S.of(context).save,
              icon: Icons.check_circle_outline,
              onPressed: () async {
                final updates = <String, dynamic>{
                  'notes': _notesController.text,
                  'repeatSettings': _repeatSettings,
                  'color': _noColorSelected ? null : _selectedColor.toARGB32(),
                  'backgroundImagePath': _backgroundImagePath,
                };

                await TaskManager().updateTaskDetails(widget.task.id, updates);

                if (!mounted) return;
                Navigator.of(context).pop();
              },
            )
          : widget.task.allTodosCompleted && !widget.task.isCompleted
          ? _buildModernButton(
              context: context,
              label: S.of(context).markAsCompleted,
              icon: Icons.star_border_rounded,
              color: Colors.green.shade600, // A celebratory color
              onPressed: () {
                TaskManager().markTaskCompleted(context, widget.task.id, true);
                if (!mounted) return;
                Navigator.pop(context, true);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        RewardScreen(taskTitle: widget.task.title),
                  ),
                );
              },
            )
          : null,
    );
  }

  Widget _buildModernButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    Color? color,
  }) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ElevatedButton.icon(
          icon: Icon(icon, size: 24),
          label: Text(label),
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
