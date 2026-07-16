import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import '../classes/notif_strings.dart';
import '../classes/todo.dart';
import '../classes/task.dart';
import '../classes/taskmanager.dart';
import '../classes/repeat_settings.dart';
import '../generated/l10n.dart';
import '../services/image_utils.dart';
import '../widgets/design_dialog.dart';
import '../widgets/date_picker.dart';
import '../widgets/repeat_dialog.dart';
import '../widgets/notif_dialog.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../notifications/notifications.dart';
import 'package:marquee/marquee.dart';
import '../widgets/reward_screen.dart';
import 'shared_tasks_page.dart';

void _showDeleteConfirmationDialog(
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
            title: Text(
              S.of(context).deleteTask,
              style: TextStyle(fontSize: 24),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Text(
                  S.of(context).confirmDeleteTask,
                  style: TextStyle(fontSize: 16),
                ),
                if (isRepeating) ...[
                  const SizedBox(height: 16),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      setDialogState(() {
                        deleteAllSeries = !deleteAllSeries;
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(
                          deleteAllSeries
                              ? CupertinoIcons.checkmark_square_fill
                              : CupertinoIcons.square,
                          size: 24,
                          color: CupertinoTheme.of(context).primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            S.of(context).deleteAllTasks,
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            actions: <CupertinoDialogAction>[
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(context),
                child: Text(S.of(context).cancel),
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () {
                  taskManager.deleteTask(
                    context,
                    task.id,
                    deleteAllSeries: deleteAllSeries,
                  );
                  Navigator.pop(context);
                  onDeleted?.call();
                },
                child: Text(S.of(context).delete),
              ),
            ],
          );
        },
      );
    },
  );
}

String _getRemainingDays(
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

Color _getDeadlineColor(DateTime taskDate, DateTime now, Task task) {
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
    } catch (_) {
    }
  }

  Future<void> _saveViewMode(TaskViewMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_taskViewModePrefsKey, mode.name);
    } catch (_) {
    }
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

  PopupMenuItem<TaskViewMode> _buildViewModeMenuItem(
      BuildContext context,
      TaskViewMode mode, {
        int index = 0,
      }) {
    final theme = Theme.of(context);
    final isSelected = mode == _viewMode;
    final primaryColor = theme.colorScheme.primary;
    final defaultColor = theme.colorScheme.onSurface;

    return PopupMenuItem<TaskViewMode>(
        value: mode,
        padding: EdgeInsets.zero, // let the inner Container own the padding + background
        child: Container(
          color: theme.colorScheme.surface,
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 200 + (index * 50)),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(10 * (1 - value), 0),
                  child: child,
                ),
              );
            },
            child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6.0),
              decoration: BoxDecoration(
                color: isSelected
                    ? primaryColor.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _iconForViewMode(mode),
                size: 20,
                color: isSelected ? primaryColor : defaultColor.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: isSelected ? primaryColor : defaultColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  letterSpacing: isSelected ? 0.2 : 0.0,
                ),
                child: Text(_labelForViewMode(mode)),
              ),
            ),
          ],
        ),
      ),
    )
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
            Text(S.of(context).tasks,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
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
        leading: PopupMenuButton<TaskViewMode>(
          tooltip: 'View mode',
          icon: Icon(_iconForViewMode(_viewMode)),
          onSelected: _onViewModeChanged,
          itemBuilder: (context) => TaskViewMode.values
              .map((mode) => _buildViewModeMenuItem(context, mode))
              .toList(),
        ),
        actions: [
          IconButton(
            tooltip: 'Shared tasks',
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
        padding: const EdgeInsets.only(bottom: 100),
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
                  Icon(CupertinoIcons.square_list,
                      size: 100, color: Colors.grey.shade400),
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
          final activeTasks =
          allTasks.where((task) => !task.isCompleted).toList();
          final completedTasks =
          allTasks.where((task) => task.isCompleted).toList();

          return ListView(
            padding: const EdgeInsets.only(bottom: 80),
            children: [
              if (activeTasks.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: _SectionHeader(
                    title: S.of(context).inProgress,
                    count: activeTasks.length,
                    color: theme.colorScheme.primary,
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  child: _SectionHeader(
                    title: S.of(context).completedTasks,
                    count: completedTasks.length,
                    color: Colors.green,
                    muted: true,
                  ),
                ),
                _TaskGridView(
                  tasks: completedTasks,
                  taskManager: _taskManager,
                  now: now,
                  viewMode: _viewMode,
                ),
              ],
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
      return const SizedBox.shrink();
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
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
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
    );
  }

  Widget _buildList(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
    );
  }

  Widget _buildCarousel(BuildContext context) {
    return SizedBox(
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

    final bool isRepeating = task.repeatSettings != null &&
        task.repeatSettings!.repeatType != RepeatType.none;

    final hasImage = task.backgroundImagePath != null &&
        task.backgroundImagePath!.isNotEmpty;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => TaskDetailsPage(task: task)),
        );
      },
      onLongPress: () => _showDeleteConfirmationDialog(context, task),
      child: Container(
        decoration: BoxDecoration(
          color: isCompleted
              ? theme.cardColor.withAlpha(150)
              : theme.cardColor,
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
              onCheckTap: () {
                if (!isCompleted) onTaskCompleted(task.id);
              },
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
                            decoration:
                            isCompleted ? TextDecoration.lineThrough : null,
                            color: isCompleted
                                ? theme.colorScheme.onSurface.withAlpha(140)
                                : theme.colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isRepeating)
                        Icon(Icons.repeat,
                            size: 14,
                            color: theme.colorScheme.onSurface.withAlpha(120)),
                      const SizedBox(width: 6),
                      Text(
                        DateFormat('dd MMM', Intl.getCurrentLocale())
                            .format(task.date),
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
                            backgroundColor:
                            theme.colorScheme.onSurface.withAlpha(25),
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
    required this.onCheckTap,
  });

  final Task task;
  final bool isCompleted;
  final bool hasImage;
  final Color taskColor;
  final VoidCallback onCheckTap;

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
              Colors.black.withAlpha(100), BlendMode.darken)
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
      onTap: onCheckTap,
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

    final hasImage = task.backgroundImagePath != null &&
        task.backgroundImagePath!.isNotEmpty;
    final hasColor = task.color != null;
    final taskColor = hasColor ? Color(task.color!) : theme.colorScheme.primary;

    final completedTodos = task.todos.where((t) => t.isCompleted).length;
    final totalTodos = task.todos.length;
    final progress = totalTodos == 0 ? 0.0 : completedTodos / totalTodos;

    final bool isRepeating = task.repeatSettings != null &&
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
      onLongPress: () => _showDeleteConfirmationDialog(context, task),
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
              blurRadius: 16,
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
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: (hasImage ? Colors.white : taskColor).withAlpha(
                          isCompleted ? 60 : (hasImage ? 50 : 30)),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      DateFormat('dd MMM', Intl.getCurrentLocale())
                          .format(task.date),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: hasImage ? Colors.white : taskColor,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (isRepeating)
                    Icon(Icons.repeat,
                        size: 18,
                        color: hasImage
                            ? Colors.white
                            : theme.colorScheme.onSurface.withAlpha(150)),
                  if (isCompleted) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.check_circle, color: Colors.green, size: 20),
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
                    color: (hasImage
                        ? Colors.white
                        : theme.colorScheme.onSurface)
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
                          backgroundColor:
                          (hasImage ? Colors.white : taskColor)
                              .withAlpha(40),
                          valueColor: AlwaysStoppedAnimation(
                            isCompleted
                                ? Colors.green
                                : (hasImage ? Colors.white : taskColor),
                          ),
                        ),
                        Icon(Icons.check,
                            size: 12,
                            color: hasImage ? Colors.white : taskColor),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$completedTodos/$totalTodos ${S.of(context).completedTasks}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: (hasImage
                          ? Colors.white
                          : theme.colorScheme.onSurface)
                          .withAlpha(200),
                    ),
                  ),
                  const Spacer(),
                  if (!isCompleted)
                    GestureDetector(
                      onTap: () => onTaskCompleted(task.id),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: (hasImage ? Colors.white : taskColor)
                              .withAlpha(hasImage ? 220 : 200),
                        ),
                        child: Icon(Icons.check,
                            size: 16,
                            color: hasImage
                                ? theme.colorScheme.primary
                                : Colors.white),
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
          _showDeleteConfirmationDialog(context, task);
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
                    targetWidth: 900,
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
                                    _getRemainingDays(
                                      context,
                                      task.date,
                                      widget.now,
                                      task,
                                    ),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: _getDeadlineColor(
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
    } catch (e) {
      // Handle error
    }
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
    _showDeleteConfirmationDialog(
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
                    _getRemainingDays(
                      context,
                      widget.task.date,
                      DateTime.now(),
                      widget.task,
                    ),
                    style: TextStyle(
                      fontSize: 14,
                      color: _getDeadlineColor(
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
            'color': _noColorSelected
                ? null
                : _selectedColor.toARGB32(),
            'backgroundImagePath': _backgroundImagePath,
          };

          await TaskManager().updateTaskDetails(
            widget.task.id,
            updates,
          );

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
          TaskManager().markTaskCompleted(
            context,
            widget.task.id,
            true,
          );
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
                    constraints: const BoxConstraints(
                      maxHeight: 180,
                    ),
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