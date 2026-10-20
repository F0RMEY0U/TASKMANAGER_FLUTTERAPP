import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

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
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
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

  // 0 — список дел, 1 — заметки (вкладки в режиме просмотра)
  int _selectedTab = 0;

  static const Color _completedHeroColor = Color(0xFF455A64);
  static const Color _completedTodoColor = Color(0xFF8FA3AD);
  static const Color _heroInk = Color(0xFF221C17);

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
                behavior: SnackBarBehavior.floating,
                backgroundColor: _heroInk,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                content: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xFFFFD27A),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        S.of(context).cannotDeleteLastTodo,
                        style: _ui(14, FontWeight.w700, Colors.white),
                      ),
                    ),
                  ],
                ),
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

  void _showAddTodoDialog() {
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
  }

  void _showEditTodoDialog(TodoItem todo) {
    final TextEditingController editController = TextEditingController(
      text: todo.title,
    );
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
              placeholder: S.of(context).editTaskPlaceholder,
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

  // ---------- Оформление ----------

  TextStyle _ui(
    double size,
    FontWeight weight,
    Color color, {
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
  }) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      decoration: decoration,
      decorationColor: color,
      decorationThickness: decoration != null ? 2 : null,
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

  /// Цвет шапки: глубокий оттенок цвета дня, чтобы белый текст читался.
  Color _heroColor() {
    if (widget.task.isCompleted) return _completedHeroColor;
    final hsl = HSLColor.fromColor(_getColorForDay(widget.task.date.day));
    return hsl
        .withSaturation(hsl.saturation.clamp(0.0, 0.7))
        .withLightness(hsl.lightness.clamp(0.0, 0.32))
        .toColor();
  }

  /// Цвет шапки, пригодный для текста и заливок на карточках.
  Color _accentOnSurface(Color hero, _DetailsPalette p) {
    if (!p.isDark) return hero;
    return HSLColor.fromColor(hero).withLightness(0.72).toColor();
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

  Widget _circleButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    Color background = Colors.transparent,
    Color foreground = Colors.white,
    double iconSize = 20,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, color: foreground, size: iconSize),
          ),
        ),
      ),
    );
  }

  Widget _heroHeader(BuildContext context, {Widget? trailing, String? title}) {
    return SizedBox(
      height: 60,
      child: Row(
        children: [
          _circleButton(
            icon: Icons.arrow_back_ios_new_rounded,
            iconSize: 18,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: title == null
                ? const SizedBox.shrink()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title.toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _ui(
                          13,
                          FontWeight.w800,
                          Colors.white.withValues(alpha: 0.85),
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Линия под заголовком шапки, как под «Профиль».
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
          ),
          trailing ?? const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _deadlineChip(BuildContext context, {bool compact = false}) {
    final now = DateTime.now();
    final task = widget.task;
    final text = getRemainingDays(context, task.date, now, task);

    final Color background;
    final Color foreground;
    final IconData icon;
    if (task.isCompleted) {
      background = Colors.white;
      foreground = const Color(0xFF2F4048);
      icon = Icons.check_rounded;
    } else {
      final deadline = getDeadlineColor(task.date, now, task);
      background = Color.lerp(deadline, Colors.white, 0.62)!;
      foreground = Color.lerp(deadline, Colors.black, 0.62)!;
      icon = Icons.hourglass_bottom_rounded;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 11,
        vertical: compact ? 5 : 6,
      ),
      decoration: ShapeDecoration(
        color: background,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!compact) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: _ui(compact ? 12 : 13, FontWeight.w800, foreground),
          ),
        ],
      ),
    );
  }

  Widget _weekdayAndMonth(BuildContext context, {required double fontSize}) {
    final style = _ui(
      fontSize,
      FontWeight.w800,
      Colors.white.withValues(alpha: 0.82),
      letterSpacing: fontSize * 0.14,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          DateFormat(
            'EEEE',
            Intl.getCurrentLocale(),
          ).format(widget.task.date).toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
        const SizedBox(height: 4),
        Text(
          _getFormattedMonth(context, widget.task.date).toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      ],
    );
  }

  /// Большая шапка режима просмотра (обычная и выполненная задача).
  Widget _buildViewHero(BuildContext context, Color hero) {
    final task = widget.task;
    final completed = task.isCompleted;

    final Widget trailing = completed
        ? _circleButton(
            icon: Icons.delete_outline_rounded,
            tooltip: S.of(context).delete,
            // Светло-красный, чтобы читался на тёмной шапке без подложки.
            foreground: const Color(0xFFFFB4AB),
            onPressed: _deleteTask,
          )
        : _circleButton(
            icon: Icons.edit_outlined,
            tooltip: S.of(context).edit,
            iconSize: 19,
            onPressed: () {
              if (!mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) =>
                      TaskDetailsPage(task: widget.task, editMode: true),
                ),
              );
            },
          );

    // Нижние 40 px шапки уходят под карточку прогресса (см. _buildViewBody).
    return Container(
      decoration: _heroDecoration(hero),
      padding: EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top, 8, 64),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heroHeader(context, trailing: trailing),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      task.date.day.toString(),
                      style: _display(
                        92,
                        FontWeight.w700,
                        Colors.white.withValues(alpha: completed ? 0.55 : 1),
                        height: 0.85,
                        letterSpacing: -4.6,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: _weekdayAndMonth(context, fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          DateFormat('HH:mm').format(task.date),
                          style: _display(
                            22,
                            FontWeight.w500,
                            Colors.white.withValues(
                              alpha: completed ? 0.75 : 1,
                            ),
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _deadlineChip(context),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  task.title,
                  style: _ui(
                    25,
                    FontWeight.w800,
                    Colors.white.withValues(alpha: completed ? 0.85 : 1),
                    height: 1.2,
                    letterSpacing: -0.4,
                    decoration: completed ? TextDecoration.lineThrough : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Фоновое изображение задачи, если оно выбрано и файл на месте.
  ImageProvider? _heroImage() {
    final path = _backgroundImagePath;
    if (kIsWeb || path == null || path.isEmpty) return null;
    final file = File(path);
    if (!file.existsSync()) return null;
    return ResizeImage(FileImage(file), width: 1080);
  }

  /// Фон шапки: изображение задачи (затемнённое, чтобы белый текст читался),
  /// а без изображения — цвет.
  BoxDecoration _heroDecoration(Color hero) {
    final image = _heroImage();
    return BoxDecoration(
      color: hero,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      image: image == null
          ? null
          : DecorationImage(
              image: image,
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black.withValues(alpha: 0.42),
                BlendMode.darken,
              ),
            ),
    );
  }

  /// Шкала прогресса. [value] — доля 0..1 (уже анимированная), [glow] —
  /// 0..1, подсвечивает передний край заливки, пока шкала движется.
  Widget _progressSegments({
    required double value,
    required int total,
    required Color fill,
    required Color track,
    double glow = 0,
    double height = 8,
    double gap = 5,
  }) {
    final radius = BorderRadius.circular(height / 2);
    final edge = Color.lerp(fill, Colors.white, 0.45 * glow)!;

    Widget bar(double fraction) {
      return ClipRRect(
        borderRadius: radius,
        child: Container(
          height: height,
          color: track,
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: fraction.clamp(0.0, 1.0),
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(colors: [fill, edge]),
              ),
            ),
          ),
        ),
      );
    }

    // Для длинных списков сегменты становятся слишком узкими — показываем сплошную полосу.
    if (total == 0 || total > 12) return bar(value);

    // Заливка «перетекает» из сегмента в сегмент.
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(child: bar(value * total - i)),
        ],
      ],
    );
  }

  /// Цвет заливки: цвет задачи, который на последнем сегменте плавно
  /// переходит в зелёный.
  Color _progressColor(double value, int total, Color hero, _DetailsPalette p) {
    if (widget.task.isCompleted) return p.success;
    final base = _accentOnSurface(hero, p);
    if (total == 0) return base;
    final toSuccess = total <= 12
        ? value * total - (total - 1)
        : (value - 0.92) / 0.08;
    return Color.lerp(base, p.success, toSuccess.clamp(0.0, 1.0))!;
  }

  /// Текст, который «прокручивается» снизу вверх при смене значения.
  Widget _rollingText(String text, TextStyle style, {required Object rollKey}) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.centerLeft,
        children: [...previous, if (current != null) current],
      ),
      transitionBuilder: (child, animation) {
        final incoming = child.key == ValueKey(rollKey);
        final offset = Tween<Offset>(
          begin: Offset(0, incoming ? 0.6 : -0.6),
          end: Offset.zero,
        ).animate(animation);
        return ClipRect(
          child: SlideTransition(
            position: offset,
            child: FadeTransition(opacity: animation, child: child),
          ),
        );
      },
      child: Text(text, key: ValueKey(rollKey), style: style),
    );
  }

  Widget _buildProgressCard(
    BuildContext context,
    _DetailsPalette p,
    Color hero,
    int done,
    int total,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.3 : 0.12),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: _ProgressAnimator(
        value: total > 0 ? done / total : 0,
        builder: (context, value, pulse) {
          final accent = _progressColor(value, total, hero, p);
          final shownDone = (value * total).round();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.of(context).taskProgress,
                          style: _ui(13, FontWeight.w700, p.muted),
                        ),
                        const SizedBox(height: 3),
                        _rollingText(
                          S.of(context).tasksCompleted(shownDone, total),
                          _ui(15, FontWeight.w800, p.ink),
                          rollKey: shownDone,
                        ),
                      ],
                    ),
                  ),
                  Transform.scale(
                    scale: 1 + 0.14 * pulse,
                    alignment: Alignment.bottomRight,
                    child: Text(
                      '${(value * 100).round()}%',
                      style:
                          _display(
                            30,
                            FontWeight.w700,
                            accent,
                            letterSpacing: -0.9,
                          ).copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _progressSegments(
                value: value,
                total: total,
                fill: accent,
                track: p.track,
                glow: pulse,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionLabel(String text, _DetailsPalette p) {
    return Text(
      text.toUpperCase(),
      style: _ui(12, FontWeight.w800, p.muted, letterSpacing: 1.2),
    );
  }

  Widget _checkCircle({
    required bool checked,
    required double size,
    required Color fill,
    required Color checkColor,
    required Color border,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: checked ? fill : Colors.transparent,
        border: checked ? null : Border.all(color: border, width: 2),
      ),
      child: checked
          ? Icon(Icons.check_rounded, size: size * 0.6, color: checkColor)
          : null,
    );
  }

  Widget _buildTabs(
    BuildContext context,
    _DetailsPalette p,
    int done,
    int total,
  ) {
    Widget tab(String label, int index) {
      final selected = _selectedTab == index;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _selectedTab = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 44,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: selected ? p.surface : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.10),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _ui(14, FontWeight.w800, p.ink),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.track,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          tab('${S.of(context).todoList} · $done/$total', 0),
          const SizedBox(width: 4),
          tab(S.of(context).notes, 1),
        ],
      ),
    );
  }

  Widget _buildViewTodoTile(TodoItem todo, _DetailsPalette p, Color hero) {
    final completedTask = widget.task.isCompleted;
    final done = todo.isCompleted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        checked: done,
        child: Material(
          color: done || completedTask ? p.mutedSurface : p.surface,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: completedTask ? null : () => _toggleTodo(todo),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 58),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    _checkCircle(
                      checked: done,
                      size: 26,
                      fill: completedTask
                          ? _completedTodoColor
                          : _accentOnSurface(hero, p),
                      checkColor: p.isDark && !completedTask
                          ? _heroInk
                          : Colors.white,
                      border: p.circleBorder,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        todo.title,
                        style: _ui(
                          15,
                          done ? FontWeight.w600 : FontWeight.w700,
                          done ? p.doneText : p.ink,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotesCard(_DetailsPalette p, {bool muted = false}) {
    final hasNotes = _notesController.text.trim().isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        hasNotes ? _notesController.text : S.of(context).noNotes,
        style: _ui(
          muted ? 15 : 16,
          FontWeight.w500,
          hasNotes && !muted ? p.ink : p.muted,
          height: 1.6,
        ),
      ),
    );
  }

  List<Widget> _buildViewBody(
    BuildContext context,
    _DetailsPalette p,
    Color hero,
    int done,
    int total,
  ) {
    final todos = widget.task.todos;
    final completed = widget.task.isCompleted;

    final rest = <Widget>[
      if (completed) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel(S.of(context).notes, p),
              const SizedBox(height: 8),
              _buildNotesCard(p, muted: true),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel(S.of(context).todoList, p),
              const SizedBox(height: 8),
              for (final todo in todos) _buildViewTodoTile(todo, p, hero),
            ],
          ),
        ),
      ] else ...[
        _buildTabs(context, p, done, total),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _selectedTab == 0
                ? Column(
                    key: const ValueKey('todos'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final todo in todos)
                        _buildViewTodoTile(todo, p, hero),
                    ],
                  )
                : KeyedSubtree(
                    key: const ValueKey('notes'),
                    child: _buildNotesCard(p),
                  ),
          ),
        ),
      ],
    ];

    return [
      _buildViewHero(context, hero),
      // Карточка прогресса и всё ниже сдвинуты вверх, чтобы карточка
      // наполовину заходила на шапку (с цветом или изображением).
      Transform.translate(
        offset: const Offset(0, -40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildProgressCard(context, p, hero, done, total),
            ),
            ...rest,
          ],
        ),
      ),
    ];
  }

  Widget _settingTile({
    required bool active,
    required Widget leading,
    required String label,
    String? sublabel,
    required VoidCallback onTap,
  }) {
    final background = active
        ? Colors.white
        : Colors.white.withValues(alpha: 0.14);
    final foreground = active ? _heroInk : Colors.white;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 84),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconTheme(
                  data: IconThemeData(color: foreground, size: 22),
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
    );
  }

  /// Компактная шапка режима редактирования с плитками настроек.
  Widget _buildEditHero(BuildContext context, Color hero) {
    final task = widget.task;
    final notificationSetting = task.getNotificationSettingForDate(task.date);
    final hasRepeat = _repeatSettings.repeatType != RepeatType.none;

    String? designSublabel;
    if (_noColorSelected) {
      designSublabel = S.of(context).noColor;
    } else if (_backgroundImagePath != null) {
      designSublabel = S.of(context).imageSelected;
    }

    return Container(
      decoration: _heroDecoration(hero),
      padding: EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top, 8, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heroHeader(context, title: S.of(context).editTask),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      task.date.day.toString(),
                      style: _display(
                        40,
                        FontWeight.w700,
                        Colors.white,
                        height: 0.95,
                        letterSpacing: -1.6,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _weekdayAndMonth(context, fontSize: 11)),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('HH:mm').format(task.date),
                      style: _display(17, FontWeight.w500, Colors.white),
                    ),
                    const SizedBox(width: 8),
                    _deadlineChip(context, compact: true),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  task.title,
                  style: _ui(21, FontWeight.w800, Colors.white, height: 1.22),
                ),
                const SizedBox(height: 16),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _settingTile(
                          active: !_noColorSelected,
                          leading: _noColorSelected
                              ? const Icon(Icons.palette_outlined)
                              : Container(
                                  width: 22,
                                  height: 22,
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
                                ),
                          label: S.of(context).design,
                          sublabel: designSublabel,
                          onTap: _showDesignPanel,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _settingTile(
                          active: hasRepeat,
                          leading: const Icon(Icons.repeat_rounded),
                          label: S.of(context).repeat,
                          sublabel: _repeatLabel(context),
                          onTap: _showRepeatSettings,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _settingTile(
                          active: notificationSetting != null,
                          leading: Icon(
                            notificationSetting != null
                                ? Icons.notifications_active_outlined
                                : Icons.notifications_off_outlined,
                          ),
                          label: S.of(context).notification,
                          sublabel: notificationSetting,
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

  Widget _buildEditTodoTile(
    TodoItem todo,
    int index,
    _DetailsPalette p,
    Color hero,
  ) {
    final accent = _accentOnSurface(hero, p);
    return Padding(
      key: ValueKey(todo.id),
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onLongPress: () => _showEditTodoDialog(todo),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 4, 0),
              child: Row(
                children: [
                  _checkCircle(
                    checked: todo.isCompleted,
                    size: 22,
                    fill: Color.lerp(accent, p.surface, 0.8)!,
                    checkColor: accent,
                    border: p.dashed,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        todo.title,
                        style: _ui(15, FontWeight.w700, p.ink),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: S.of(context).delete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    color: p.danger,
                    onPressed: () => _removeTodo(todo),
                  ),
                  ReorderableDragStartListener(
                    index: index,
                    child: SizedBox(
                      width: 36,
                      height: 44,
                      child: Icon(Icons.drag_indicator_rounded, color: p.muted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddTodoTile(_DetailsPalette p) {
    return CustomPaint(
      painter: _DashedBorderPainter(color: p.dashed),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _showAddTodoDialog,
          child: SizedBox(
            height: 56,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, size: 20, color: p.ink),
                const SizedBox(width: 8),
                Text(
                  S.of(context).newTodo,
                  style: _ui(15, FontWeight.w800, p.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildEditBody(
    BuildContext context,
    _DetailsPalette p,
    Color hero,
    int done,
    int total,
  ) {
    final todos = widget.task.todos;

    return [
      _buildEditHero(context, hero),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        child: _ProgressAnimator(
          value: total > 0 ? done / total : 0,
          builder: (context, value, pulse) {
            final shownDone = (value * total).round();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        S.of(context).taskProgress,
                        style: _ui(12, FontWeight.w800, p.muted),
                      ),
                    ),
                    _rollingText(
                      S.of(context).tasksCompleted(shownDone, total),
                      _ui(12, FontWeight.w800, p.muted),
                      rollKey: shownDone,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _progressSegments(
                  value: value,
                  total: total,
                  fill: _progressColor(value, total, hero, p),
                  track: p.track,
                  glow: pulse,
                  height: 6,
                  gap: 4,
                ),
              ],
            );
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _sectionLabel(S.of(context).notes, p),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: TextField(
                controller: _notesController,
                autofocus: false,
                textInputAction: TextInputAction.done,
                keyboardType: TextInputType.text,
                onSubmitted: (_) {
                  FocusScope.of(context).unfocus();
                },
                style: _ui(15, FontWeight.w500, p.ink, height: 1.5),
                decoration: InputDecoration(
                  hintText: S.of(context).addNotesPlaceholder,
                  hintStyle: _ui(15, FontWeight.w500, p.muted, height: 1.5),
                  border: InputBorder.none,
                ),
                minLines: 3,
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
            _sectionLabel(S.of(context).todoList, p),
            const SizedBox(height: 8),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: todos.length,
              buildDefaultDragHandles: false,
              proxyDecorator: (child, index, animation) => Material(
                color: Colors.transparent,
                elevation: 6,
                shadowColor: Colors.black.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(18),
                child: child,
              ),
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
              itemBuilder: (context, index) =>
                  _buildEditTodoTile(todos[index], index, p, hero),
            ),
            _buildAddTodoTile(p),
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final p = _DetailsPalette.of(context);
    final hero = _heroColor();
    final completedTodos = widget.task.todos
        .where((todo) => todo.isCompleted)
        .length;
    final totalTodos = widget.task.todos.length;

    final Widget? bottomBar = widget.editMode
        ? _buildModernButton(
            context: context,
            palette: p,
            label: S.of(context).save,
            icon: Icons.check_rounded,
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
            palette: p,
            label: S.of(context).markAsCompleted,
            icon: Icons.star_rounded,
            iconColor: const Color(0xFFFFD27A),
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
        : null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: p.background,
        // Без оттягивания за край: иначе над шапкой открывается пустой фон.
        body: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsets.only(
              bottom:
                  24 +
                  (bottomBar == null
                      ? MediaQuery.paddingOf(context).bottom
                      : 0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: widget.editMode
                  ? _buildEditBody(context, p, hero, completedTodos, totalTodos)
                  : _buildViewBody(
                      context,
                      p,
                      hero,
                      completedTodos,
                      totalTodos,
                    ),
            ),
          ),
        ),
        bottomNavigationBar: bottomBar,
      ),
    );
  }

  Widget _buildModernButton({
    required BuildContext context,
    required _DetailsPalette palette,
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    Color? iconColor,
  }) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: ElevatedButton.icon(
          icon: Icon(icon, size: 22, color: iconColor),
          label: Text(label),
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: palette.actionBackground,
            foregroundColor: palette.actionForeground,
            elevation: 8,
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
      ),
    );
  }
}

/// Плавно ведёт значение прогресса к [value]: шкала и цифры строятся в
/// [builder] из одного и того же анимированного значения, поэтому движутся
/// синхронно. `pulse` (0 → 1 → 0) — «вдох» на время анимации для подскока
/// цифр и подсветки края шкалы.
class _ProgressAnimator extends StatefulWidget {
  const _ProgressAnimator({required this.value, required this.builder});

  final double value;
  final Widget Function(BuildContext context, double value, double pulse)
  builder;

  @override
  State<_ProgressAnimator> createState() => _ProgressAnimatorState();
}

class _ProgressAnimatorState extends State<_ProgressAnimator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  double _from = 0;
  late double _to = widget.value;

  double get _current => _from + (_to - _from) * _curve.value;

  @override
  void initState() {
    super.initState();
    // При открытии страницы шкала заполняется с нуля.
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant _ProgressAnimator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _to) {
      _from = _current;
      _to = widget.value;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.builder(context, widget.value, 0);
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => widget.builder(
        context,
        _current,
        math.sin(math.pi * _controller.value),
      ),
    );
  }
}

/// Цвета страницы деталей задачи для светлой и тёмной темы.
class _DetailsPalette {
  const _DetailsPalette({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.mutedSurface,
    required this.track,
    required this.ink,
    required this.muted,
    required this.doneText,
    required this.circleBorder,
    required this.dashed,
    required this.success,
    required this.danger,
    required this.actionBackground,
    required this.actionForeground,
  });

  final bool isDark;
  final Color background;
  final Color surface;
  final Color mutedSurface;
  final Color track;
  final Color ink;
  final Color muted;
  final Color doneText;
  final Color circleBorder;
  final Color dashed;
  final Color success;
  final Color danger;
  final Color actionBackground;
  final Color actionForeground;

  factory _DetailsPalette.of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (theme.brightness == Brightness.dark) {
      return _DetailsPalette(
        isDark: true,
        background: theme.scaffoldBackgroundColor,
        surface: scheme.surfaceContainerHigh,
        mutedSurface: scheme.surfaceContainer,
        track: scheme.surfaceContainerHighest,
        ink: scheme.onSurface,
        muted: scheme.onSurfaceVariant,
        doneText: scheme.onSurfaceVariant.withValues(alpha: 0.75),
        circleBorder: scheme.outline,
        dashed: scheme.outlineVariant,
        success: const Color(0xFF7BC88A),
        danger: const Color(0xFFFF8A80),
        actionBackground: scheme.inverseSurface,
        actionForeground: scheme.onInverseSurface,
      );
    }
    return _DetailsPalette(
      isDark: false,
      background: theme.scaffoldBackgroundColor,
      surface: Colors.white,
      mutedSurface: const Color(0xFFEFE8DF),
      track: const Color(0xFFE9E1D6),
      ink: const Color(0xFF221C17),
      muted: const Color(0xFF6F6357),
      doneText: const Color(0xFF7A6E62),
      circleBorder: const Color(0xFFC2B5A6),
      dashed: const Color(0xFFCFC3B5),
      success: const Color(0xFF2F7A45),
      danger: const Color(0xFFA33A2F),
      actionBackground: const Color(0xFF221C17),
      actionForeground: Colors.white,
    );
  }
}

/// Пунктирная рамка для плитки «Новый пункт».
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
