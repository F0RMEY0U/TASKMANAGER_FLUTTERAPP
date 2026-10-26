import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../classes/repeat_settings.dart';
import '../classes/task.dart';
import '../classes/tasks/taskcreate.dart';
import '../classes/tasks/taskdetails.dart';
import '../classes/tasks/taskmanager.dart';
import '../generated/l10n.dart';
import '../services/image_utils.dart';
import '../widgets/date_picker.dart';
import '../widgets/reward_screen.dart';
import 'shared_tasks_page.dart';

void showDeleteConfirmationDialog(
  BuildContext context,
  Task task, {
  VoidCallback? onDeleted,
}) {
  final taskManager = TaskManager();
  bool isRepeating =
      task.repeatSettings != null &&
      task.repeatSettings!.repeatType != RepeatType.none &&
      task.id.contains('_');
  bool deleteAllSeries = isRepeating;

  showCupertinoDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return CupertinoAlertDialog(
            title: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CupertinoIcons.trash_circle_fill,
                  color: CupertinoColors.destructiveRed,
                  size: 36,
                ),
                const SizedBox(height: 8),
                Text(
                  S.of(context).deleteTask,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.label.resolveFrom(context),
                  ),
                ),
              ],
            ),
            content: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontSize: 15,
                        color: CupertinoColors.secondaryLabel.resolveFrom(
                          context,
                        ),
                      ),
                      children: [
                        TextSpan(text: S.of(context).confirmDeleteTask),
                        if (task.title.isNotEmpty) ...[
                          const TextSpan(text: ' '),
                          TextSpan(
                            text: '"${task.title}"',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: CupertinoColors.label.resolveFrom(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (isRepeating) ...[
                    const SizedBox(height: 14),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setDialogState(() {
                          deleteAllSeries = !deleteAllSeries;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: deleteAllSeries
                              ? CupertinoColors.destructiveRed.withValues(
                                  alpha: 0.15,
                                )
                              : CupertinoColors.systemGrey5.resolveFrom(
                                  context,
                                ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 150),
                              child: Icon(
                                deleteAllSeries
                                    ? CupertinoIcons.checkmark_square_fill
                                    : CupertinoIcons.square,
                                key: ValueKey(deleteAllSeries),
                                size: 20,
                                color: deleteAllSeries
                                    ? CupertinoColors.destructiveRed
                                    : CupertinoColors.secondaryLabel
                                          .resolveFrom(context),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                S.of(context).deleteAllTasks,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: deleteAllSeries
                                      ? CupertinoColors.destructiveRed
                                      : CupertinoColors.label.resolveFrom(
                                          context,
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: <CupertinoDialogAction>[
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(context),
                child: Text(S.of(context).cancel),
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  taskManager.deleteTask(
                    context,
                    task.id,
                    deleteAllSeries: deleteAllSeries,
                  );
                  Navigator.pop(context);
                  onDeleted?.call();
                },
                child: Text(
                  S.of(context).delete,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

String getRemainingDays(
  BuildContext context,
  DateTime taskDate,
  DateTime now,
  Task task,
) {
  if (task.isCompleted) {
    return S.of(context).completed;
  }

  final difference = taskDate.difference(now);
  final days = difference.inDays;
  final hours = difference.inHours % 24;

  if (difference.isNegative) {
    if (days == 0) {
      return S.of(context).overdue;
    }
    return S.of(context).overdue;
  } else if (days == 0) {
    if (hours == 0) {
      return S.of(context).lessThanAnHour;
    }
    return S.of(context).remainingHours(hours, _getHourWord(context, hours));
  } else {
    return S.of(context).remainingDays(days, _getDayWord(context, days));
  }
}

String _getDayWord(BuildContext context, int days) {
  final absDays = days.abs();
  final lastDigit = absDays % 10;
  final lastTwoDigits = absDays % 100;

  if (Intl.getCurrentLocale() == 'ru') {
    if (lastTwoDigits >= 11 && lastTwoDigits <= 19) {
      return S.of(context).days_plural;
    }
    if (lastDigit == 1) return S.of(context).day;
    if (lastDigit >= 2 && lastDigit <= 4) return S.of(context).days;
    return S.of(context).days_plural;
  } else {
    return absDays == 1 ? S.of(context).day : S.of(context).days;
  }
}

String _getHourWord(BuildContext context, int hours) {
  final absHours = hours.abs();
  final lastDigit = absHours % 10;
  final lastTwoDigits = absHours % 100;

  if (Intl.getCurrentLocale() == 'ru') {
    if (lastTwoDigits >= 11 && lastTwoDigits <= 19) {
      return S.of(context).hours_plural;
    }
    if (lastDigit == 1) return S.of(context).hour;
    if (lastDigit >= 2 && lastDigit <= 4) return S.of(context).hours;
    return S.of(context).hours_plural;
  } else {
    return absHours == 1 ? S.of(context).hour : S.of(context).hours;
  }
}

Color getDeadlineColor(DateTime taskDate, DateTime now, Task task) {
  if (task.isCompleted) {
    return Colors.blueGrey;
  }
  final difference = taskDate.difference(now);

  if (difference.isNegative) {
    return Colors.red;
  } else if (difference.inHours <= 24) {
    return Colors.red.shade700;
  } else if (difference.inHours <= 72) {
    return Colors.yellow.shade800;
  } else {
    return Colors.green;
  }
}

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

enum TaskViewMode { grid, list, carousel }

class _TaskListPageState extends State<TaskListPage> {
  static const String _taskViewModePrefsKey = 'taskViewMode';

  final TaskManager _taskManager = TaskManager();
  TaskViewMode _viewMode = TaskViewMode.grid;

  @override
  void initState() {
    super.initState();
    _loadViewMode();
  }

  Future<void> _loadViewMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedValue = prefs.getString(_taskViewModePrefsKey);
      if (savedValue == null || !mounted) {
        return;
      }
      final savedMode = TaskViewMode.values.firstWhere(
        (mode) => mode.name == savedValue,
        orElse: () => TaskViewMode.grid,
      );
      setState(() {
        _viewMode = savedMode;
      });
    } catch (_) {}
  }

  Future<void> _saveViewMode(TaskViewMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_taskViewModePrefsKey, mode.name);
    } catch (_) {}
  }

  void _onViewModeChanged(TaskViewMode mode) {
    setState(() => _viewMode = mode);
    unawaited(_saveViewMode(mode));
  }

  IconData _iconForViewMode(TaskViewMode mode) {
    switch (mode) {
      case TaskViewMode.grid:
        return Icons.grid_view_rounded;
      case TaskViewMode.list:
        return Icons.view_agenda_rounded;
      case TaskViewMode.carousel:
        return Icons.view_carousel_rounded;
    }
  }

  String _labelForViewMode(TaskViewMode mode) {
    switch (mode) {
      case TaskViewMode.grid:
        return S.of(context).grid;
      case TaskViewMode.list:
        return S.of(context).list;
      case TaskViewMode.carousel:
        return S.of(context).carousel;
    }
  }

  Future<void> _showViewModeSheet() async {
    final theme = Theme.of(context);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: theme.cardColor,
      barrierColor: Colors.black.withValues(alpha: 0.25),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  S.of(context).viewModeTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final mode in TaskViewMode.values) ...[
                      if (mode != TaskViewMode.values.first)
                        const SizedBox(width: 10),
                      Expanded(
                        child: _ViewModeOption(
                          mode: mode,
                          label: _labelForViewMode(mode),
                          selected: mode == _viewMode,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.of(sheetContext).pop();
                            _onViewModeChanged(mode);
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildViewModeButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Center(
        child: Tooltip(
          message: S.of(context).viewModeTitle,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _showViewModeSheet,
              child: SizedBox(
                width: 48,
                height: 44,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(_iconForViewMode(_viewMode), size: 20),
                    const SizedBox(width: 2),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddTaskDialog() async {
    final DateTime? picked = await showStyledDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );

    if (picked != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => CreateTaskPage(
            selectedDate: picked,
            onTaskCreated: (task) {
              _taskManager.addTask(context, task);
              Navigator.pop(context);
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              S.of(context).tasks,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 100,
              height: 3,
              decoration: BoxDecoration(
                color: theme.primaryColorLight,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        leadingWidth: 64,
        leading: _buildViewModeButton(context),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const SharedTasksPage(),
                ),
              );
            },
            icon: const Icon(Icons.folder_shared_rounded),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: FloatingActionButton(
          onPressed: _showAddTaskDialog,
          child: const Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      body: StreamBuilder(
        stream: _taskManager.onChange,
        builder: (context, snapshot) {
          final allTasks = _taskManager.getAllTasks();
          if (allTasks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    CupertinoIcons.square_list,
                    size: 100,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 100),
                    child: Text(
                      S.of(context).noTasks,
                      style: const TextStyle(
                        fontSize: 22,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final now = DateTime.now();
          final activeTasks = allTasks
              .where((task) => !task.isCompleted)
              .toList();
          final completedTasks = allTasks
              .where((task) => task.isCompleted)
              .toList();

          return CustomScrollView(
            slivers: [
              if (activeTasks.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: _SectionHeader(
                      title: S.of(context).inProgress,
                      count: activeTasks.length,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                _TaskGridView(
                  tasks: activeTasks,
                  taskManager: _taskManager,
                  now: now,
                  viewMode: _viewMode,
                ),
              ],
              if (completedTasks.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                    child: _SectionHeader(
                      title: S.of(context).completedTasks,
                      count: completedTasks.length,
                      color: Colors.green,
                      muted: true,
                    ),
                  ),
                ),
                _TaskGridView(
                  tasks: completedTasks,
                  taskManager: _taskManager,
                  now: now,
                  viewMode: _viewMode,
                ),
              ],
              // Запас под плавающую панель навигации и кнопку «+»,
              // чтобы последние карточки можно было прокрутить из-под них.
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 180 + MediaQuery.paddingOf(context).bottom,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
    this.muted = false,
  });

  final String title;
  final int count;
  final Color color;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 24, 16, 0),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 18,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: muted
                  ? theme.textTheme.titleMedium?.color?.withAlpha(180)
                  : null,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withAlpha(30),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewModeOption extends StatelessWidget {
  const _ViewModeOption({
    required this.mode,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final TaskViewMode mode;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark ? theme.colorScheme.primary : theme.primaryColorDark;
    final ink = (isDark ? theme.colorScheme.primary : theme.primaryColor)
        .withValues(alpha: selected ? 1.0 : 0.3);
    final background = selected
        ? accent.withValues(alpha: 0.1)
        : theme.colorScheme.onSurface.withValues(alpha: 0.04);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              height: 132,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? accent : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: _ViewModePreview(mode: mode, color: ink),
            ),
            const SizedBox(height: 10),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: theme.textTheme.bodyMedium!.copyWith(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewModePreview extends StatelessWidget {
  const _ViewModePreview({required this.mode, required this.color});

  final TaskViewMode mode;
  final Color color;

  Widget _block({double radius = 6, double opacity = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: color.a * opacity),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (mode) {
      case TaskViewMode.grid:
        return Column(
          children: [
            for (var row = 0; row < 2; row++) ...[
              if (row > 0) const SizedBox(height: 5),
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: _block()),
                    const SizedBox(width: 5),
                    Expanded(child: _block()),
                  ],
                ),
              ),
            ],
          ],
        );
      case TaskViewMode.list:
        return Column(
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(height: 5),
              Expanded(child: _block()),
            ],
          ],
        );
      case TaskViewMode.carousel:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: 8, child: _block(radius: 4, opacity: 0.5)),
            const SizedBox(width: 5),
            Expanded(child: _block(radius: 8)),
            const SizedBox(width: 5),
            SizedBox(width: 8, child: _block(radius: 4, opacity: 0.5)),
          ],
        );
    }
  }
}

class _TaskGridView extends StatelessWidget {
  const _TaskGridView({
    required this.tasks,
    required this.taskManager,
    required this.now,
    this.viewMode = TaskViewMode.grid,
  });

  final List<Task> tasks;
  final TaskManager taskManager;
  final DateTime now;
  final TaskViewMode viewMode;

  void _onTaskCompleted(BuildContext context, Task task) {
    taskManager.markTaskCompleted(context, task.id, true);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RewardScreen(taskTitle: task.title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    switch (viewMode) {
      case TaskViewMode.grid:
        return _buildGrid(context);
      case TaskViewMode.list:
        return _buildList(context);
      case TaskViewMode.carousel:
        return _buildCarousel(context);
    }
  }

  Widget _buildGrid(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return _DesignedTaskCard(
            key: ValueKey(task.id),
            task: task,
            now: now,
            onTaskCompleted: (_) => _onTaskCompleted(context, task),
          );
        },
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList.separated(
        itemCount: tasks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final task = tasks[index];
          return _ListTaskCard(
            key: ValueKey(task.id),
            task: task,
            now: now,
            onTaskCompleted: (_) => _onTaskCompleted(context, task),
          );
        },
      ),
    );
  }

  Widget _buildCarousel(BuildContext context) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 340,
        child: PageView.builder(
          controller: PageController(viewportFraction: 0.72),
          itemCount: tasks.length,
          padEnds: false,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              child: _CarouselTaskCard(
                key: ValueKey(task.id),
                task: task,
                now: now,
                onTaskCompleted: (_) => _onTaskCompleted(context, task),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ListTaskCard extends StatelessWidget {
  const _ListTaskCard({
    super.key,
    required this.task,
    required this.now,
    required this.onTaskCompleted,
  });

  final Task task;
  final DateTime now;
  final Function(String) onTaskCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompleted = task.isCompleted;

    final hasColor = task.color != null;
    final taskColor = hasColor ? Color(task.color!) : theme.colorScheme.primary;

    final completedTodos = task.todos.where((t) => t.isCompleted).length;
    final totalTodos = task.todos.length;
    final progress = totalTodos == 0 ? 0.0 : completedTodos / totalTodos;

    final bool isRepeating =
        task.repeatSettings != null &&
        task.repeatSettings!.repeatType != RepeatType.none;

    final hasImage =
        task.backgroundImagePath != null &&
        task.backgroundImagePath!.isNotEmpty;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => TaskDetailsPage(task: task)),
        );
      },
      onLongPress: () => showDeleteConfirmationDialog(context, task),
      child: Container(
        decoration: BoxDecoration(
          color: isCompleted ? theme.cardColor.withAlpha(150) : theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            _LeadingThumb(
              task: task,
              isCompleted: isCompleted,
              hasImage: hasImage,
              taskColor: taskColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color: isCompleted
                                ? theme.colorScheme.onSurface.withAlpha(140)
                                : theme.colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isRepeating)
                        Icon(
                          Icons.repeat,
                          size: 14,
                          color: theme.colorScheme.onSurface.withAlpha(120),
                        ),
                      const SizedBox(width: 6),
                      Text(
                        DateFormat(
                          'dd MMM',
                          Intl.getCurrentLocale(),
                        ).format(task.date),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: !isCompleted && task.date.isBefore(now)
                              ? Colors.red
                              : theme.colorScheme.onSurface.withAlpha(140),
                        ),
                      ),
                    ],
                  ),
                  if (task.notes.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      task.notes,
                      style: TextStyle(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: theme.colorScheme.onSurface.withAlpha(140),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: totalTodos == 0 ? null : progress,
                            minHeight: 5,
                            backgroundColor: theme.colorScheme.onSurface
                                .withAlpha(25),
                            valueColor: AlwaysStoppedAnimation(
                              isCompleted ? Colors.green : taskColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$completedTodos/$totalTodos',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface.withAlpha(140),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeadingThumb extends StatelessWidget {
  const _LeadingThumb({
    required this.task,
    required this.isCompleted,
    required this.hasImage,
    required this.taskColor,
  });

  final Task task;
  final bool isCompleted;
  final bool hasImage;
  final Color taskColor;

  @override
  Widget build(BuildContext context) {
    final Widget thumb = Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: hasImage ? null : taskColor.withAlpha(30),
        image: hasImage
            ? DecorationImage(
                image: ImageUtils.fileProvider(
                  task.backgroundImagePath,
                  targetWidth: 200,
                ),
                fit: BoxFit.cover,
                colorFilter: isCompleted
                    ? ColorFilter.mode(
                        Colors.black.withAlpha(100),
                        BlendMode.darken,
                      )
                    : null,
              )
            : null,
      ),
      child: !hasImage
          ? Center(
              child: Icon(Icons.task_alt_rounded, color: taskColor, size: 24),
            )
          : null,
    );

    return GestureDetector(
      child: Stack(
        alignment: Alignment.center,
        children: [
          thumb,
          if (isCompleted)
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(90),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 22),
            ),
        ],
      ),
    );
  }
}

class _CarouselTaskCard extends StatelessWidget {
  const _CarouselTaskCard({
    super.key,
    required this.task,
    required this.now,
    required this.onTaskCompleted,
  });

  final Task task;
  final DateTime now;
  final Function(String) onTaskCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompleted = task.isCompleted;

    final hasImage =
        task.backgroundImagePath != null &&
        task.backgroundImagePath!.isNotEmpty;
    final hasColor = task.color != null;
    final taskColor = hasColor ? Color(task.color!) : theme.colorScheme.primary;

    final completedTodos = task.todos.where((t) => t.isCompleted).length;
    final totalTodos = task.todos.length;
    final progress = totalTodos == 0 ? 0.0 : completedTodos / totalTodos;

    final bool isRepeating =
        task.repeatSettings != null &&
        task.repeatSettings!.repeatType != RepeatType.none;

    final Color bgColor = hasImage
        ? Colors.transparent
        : (hasColor ? taskColor.withAlpha(40) : theme.cardColor);

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => TaskDetailsPage(task: task)),
        );
      },
      onLongPress: () => showDeleteConfirmationDialog(context, task),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: bgColor,
          image: hasImage
              ? DecorationImage(
                  image: ImageUtils.fileProvider(
                    task.backgroundImagePath,
                    targetWidth: 900,
                  ),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withAlpha(isCompleted ? 160 : 110),
                    BlendMode.darken,
                  ),
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: (hasColor ? taskColor : Colors.black).withAlpha(40),
              blurRadius: 8,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: (hasImage ? Colors.white : taskColor).withAlpha(
                        isCompleted ? 60 : (hasImage ? 50 : 30),
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      DateFormat(
                        'dd MMM',
                        Intl.getCurrentLocale(),
                      ).format(task.date),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (isRepeating)
                    Icon(
                      Icons.repeat,
                      size: 18,
                      color: hasImage
                          ? Colors.white
                          : theme.colorScheme.onSurface.withAlpha(150),
                    ),
                  if (isCompleted) ...[
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 20,
                    ),
                  ],
                ],
              ),
              const Spacer(),
              Text(
                task.title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: hasImage ? Colors.white : theme.colorScheme.onSurface,
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (task.notes.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  task.notes,
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color:
                        (hasImage ? Colors.white : theme.colorScheme.onSurface)
                            .withAlpha(180),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: totalTodos == 0 ? null : progress,
                          strokeWidth: 3,
                          backgroundColor: (hasImage ? Colors.white : taskColor)
                              .withAlpha(40),
                          valueColor: AlwaysStoppedAnimation(
                            isCompleted
                                ? Colors.green
                                : (hasImage ? Colors.white : taskColor),
                          ),
                        ),
                        Icon(
                          Icons.check,
                          size: 12,
                          color: hasImage ? Colors.white : taskColor,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$completedTodos/$totalTodos ${S.of(context).completedTasks}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color:
                          (hasImage
                                  ? Colors.white
                                  : theme.colorScheme.onSurface)
                              .withAlpha(200),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesignedTaskCard extends StatefulWidget {
  final Task task;
  final DateTime now;
  final Function(String) onTaskCompleted;

  const _DesignedTaskCard({
    required this.task,
    required this.now,
    required this.onTaskCompleted,
    super.key,
  });

  @override
  State<_DesignedTaskCard> createState() => _DesignedTaskCardState();
}

class _DesignedTaskCardState extends State<_DesignedTaskCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildStatusBadge({
    required String text,
    required Color backgroundColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isCompleted = task.isCompleted;

    final hasImage =
        task.backgroundImagePath != null &&
        task.backgroundImagePath!.isNotEmpty;
    final hasColor = task.color != null;
    final isDefaultDesign = !hasImage && !hasColor;

    final taskColor = hasColor ? Color(task.color!) : Colors.transparent;

    final cardBackgroundColor = isCompleted
        ? Theme.of(context).cardColor.withAlpha(180)
        : (isDefaultDesign
              ? Theme.of(context).cardColor
              : Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest.withAlpha(180));

    final onSurfaceColor = isCompleted
        ? Theme.of(context).colorScheme.onSurface.withAlpha(150)
        : Theme.of(context).colorScheme.onSurface;

    final textColor = hasImage ? Colors.white : onSurfaceColor;
    final subTextColor = hasImage
        ? Colors.white
        : onSurfaceColor.withAlpha(200);

    final completedTodos = task.todos.where((t) => t.isCompleted).length;
    final totalTodos = task.todos.length;
    final bool isRepeating =
        task.repeatSettings != null &&
        task.repeatSettings!.repeatType != RepeatType.none;

    return FadeTransition(
      opacity: _animation,
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => TaskDetailsPage(task: task),
            ),
          );
        },
        onLongPress: () {
          showDeleteConfirmationDialog(context, task);
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                image: hasImage
                    ? DecorationImage(
                        image: ImageUtils.fileProvider(
                          task.backgroundImagePath,
                          targetWidth: 600,
                        ),
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(
                          Colors.black.withAlpha(128),
                          BlendMode.darken,
                        ),
                      )
                    : null,
                color: hasImage ? Colors.transparent : cardBackgroundColor,
                borderRadius: BorderRadius.circular(16.0),
                border: hasColor
                    ? Border.all(
                        color: taskColor.withAlpha(isCompleted ? 100 : 255),
                        width: 2,
                      )
                    : null,
                boxShadow: [
                  if (!isCompleted && hasColor)
                    BoxShadow(
                      color: taskColor.withAlpha(50),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  if (isDefaultDesign)
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    if (task.notes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          task.notes,
                          style: TextStyle(
                            color: subTextColor,
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    const SizedBox(height: 8),
                    ...task.todos
                        .take(3)
                        .map(
                          (todo) => Padding(
                            padding: const EdgeInsets.only(bottom: 2.0),
                            child: Row(
                              children: [
                                Icon(
                                  todo.isCompleted
                                      ? Icons.check_box
                                      : Icons.check_box_outline_blank,
                                  size: 14,
                                  fontWeight: FontWeight.bold,
                                  color: subTextColor,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    todo.title,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: subTextColor,
                                      decoration: todo.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    if (task.todos.length > 3)
                      const Padding(
                        padding: EdgeInsets.only(left: 20.0),
                        child: Text('...'),
                      ),
                    const Spacer(),
                    const Divider(height: 12, thickness: 0.5),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 14, color: subTextColor),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isCompleted)
                                Text(
                                  S.of(context).completed,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                )
                              else ...[
                                if (task.date.isBefore(widget.now))
                                  Text(
                                    S.of(context).overdue,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red,
                                    ),
                                  )
                                else ...[
                                  Text(
                                    S.of(context).deadline,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: subTextColor,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    getRemainingDays(
                                      context,
                                      task.date,
                                      widget.now,
                                      task,
                                    ),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: getDeadlineColor(
                                        task.date,
                                        widget.now,
                                        task,
                                      ),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 14,
                          color: subTextColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$completedTodos/$totalTodos',
                          style: TextStyle(
                            fontSize: 11,
                            color: subTextColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (isRepeating) ...[
                          const Spacer(),
                          Icon(
                            Icons.repeat,
                            size: 14,
                            color: subTextColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: -10,
              right: 8,
              child: _buildStatusBadge(
                text: DateFormat(
                  'dd MMM',
                  Intl.getCurrentLocale(),
                ).format(task.date),
                backgroundColor: Colors.pink.shade100,
                textColor: Colors.pink.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
