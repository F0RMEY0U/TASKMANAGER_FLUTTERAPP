import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import '../classes/event.dart';
import '../classes/task.dart';
import '../classes/taskmanager.dart';
import '../classes/eventmanager.dart';
import '../generated/l10n.dart';
import '../services/remote_backend_service.dart';
import 'events.dart';
import 'shared_task_details_page.dart';
import 'tasks.dart';
import '../classes/notif_strings.dart';
import '../widgets/task_card.dart';
import '../widgets/event_card.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _selectedDate = DateTime.now();
  final TaskManager _taskManager = TaskManager();
  final EventManager _eventManager = EventManager();
  final RemoteBackendService _remoteService = RemoteBackendService.instance;
  StreamSubscription? _taskSubscription;
  StreamSubscription? _eventSubscription;

  Map<int, List<Task>> _tasksByDay = {};
  Map<int, List<Event>> _eventsByDay = {};
  List<RemoteTask> _remoteTasks = const <RemoteTask>[];
  Map<int, List<RemoteTask>> _sharedTasksByDay = {};

  late PageController _pageController;
  DateTime _focusedMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 1200);
    _loadAndGroupDataForMonth(_focusedMonth);
    _remoteService.revision.addListener(_handleRemoteRevision);
    _loadRemoteTasks();

    _taskSubscription = _taskManager.onChange.listen((_) {
      if (mounted) {
        _loadAndGroupDataForMonth(_focusedMonth);
      }
    });

    _eventSubscription = _eventManager.onChange.listen((_) {
      if (mounted) {
        _loadAndGroupDataForMonth(_focusedMonth);
      }
    });
  }

  void _handleRemoteRevision() {
    _loadRemoteTasks();
  }

  Future<void> _loadRemoteTasks() async {
    try {
      final currentProfile = await _remoteService.loadCurrentProfile();
      if (currentProfile == null) {
        if (!mounted) {
          return;
        }
        setState(() {
          _remoteTasks = const <RemoteTask>[];
        });
        _loadAndGroupDataForMonth(_focusedMonth);
        return;
      }

      final tasks = await _remoteService.fetchTasks(currentProfile.id);
      if (!mounted) {
        return;
      }

      setState(() {
        _remoteTasks = tasks;
      });
      _loadAndGroupDataForMonth(_focusedMonth);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _remoteTasks = const <RemoteTask>[];
      });
      _loadAndGroupDataForMonth(_focusedMonth);
    }
  }

  void _loadAndGroupDataForMonth(DateTime month) {
    final allCalendarTasks = _taskManager.getAllTasksForCalendar();
    final allCalendarEvents = _eventManager.getAllEvents();

    final newTasksByDay = <int, List<Task>>{};
    for (var task in allCalendarTasks) {
      if (task.date.year == month.year && task.date.month == month.month) {
        (newTasksByDay[task.date.day] ??= []).add(task);
      }
    }

    final newEventsByDay = <int, List<Event>>{};
    for (var event in allCalendarEvents) {
      if (event.date.year == month.year && event.date.month == month.month) {
        (newEventsByDay[event.date.day] ??= []).add(event);
      }
    }

    final newSharedTasksByDay = <int, List<RemoteTask>>{};
    for (final task in _remoteTasks) {
      if (task.date.year == month.year && task.date.month == month.month) {
        (newSharedTasksByDay[task.date.day] ??= []).add(task);
      }
    }

    if (mounted) {
      setState(() {
        _tasksByDay = newTasksByDay;
        _eventsByDay = newEventsByDay;
        _sharedTasksByDay = newSharedTasksByDay;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _taskSubscription?.cancel();
    _eventSubscription?.cancel();
    _remoteService.revision.removeListener(_handleRemoteRevision);
    super.dispose();
  }

  void _changeMonth(int monthIncrement) {
    _pageController.animateToPage(
      _pageController.page!.round() + monthIncrement,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _showDetailsOverlay(DateTime date) async {
    await showGeneralDialog<void>(
      context: context,
      barrierLabel: 'calendar_day_details',
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      transitionDuration: Duration.zero,
      pageBuilder: (dialogContext, _, __) {
        return Material(
          type: MaterialType.transparency,
            child: _DayDetailsOverlay(
              date: date,
              position: Offset.zero,
              cellSize: Size.zero,
              tasks: _tasksByDay[date.day] ?? [],
              events: _eventsByDay[date.day] ?? [],
              sharedTasks: _sharedTasksByDay[date.day] ?? [],
              onClose: () => Navigator.of(dialogContext).pop(),
              onTaskDeleted: (taskId) => _taskManager.deleteTask(context, taskId),
            onEventDeleted: (eventId) {
              final notificationStrings = NotificationStrings.from(context);
              _eventManager.deleteEvent(
                eventId,
                strings: notificationStrings,
              );
            },
            onDateSelected: (selectedDate) {
              setState(() {
                _selectedDate = selectedDate;
              });
            },
          ),
        );
      },
    );
  }

  void _showAddTaskDialog() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    if (_selectedDate.isBefore(todayStart)) {
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: Text(S.of(context).addTaskErr),
          content: Text(S.of(context).addTaskPastDate),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(context),
              child: Text(S.of(context).ok.toUpperCase()),
            ),
          ],
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateTaskPage(
          selectedDate: _selectedDate,
          onTaskCreated: (task) {
            _taskManager.addTask(context, task);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  void _showAddEventDialog() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final notificationStrings = NotificationStrings.from(context);

    if (_selectedDate.isBefore(todayStart)) {
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: Text(S.of(context).addEventErr),
          content: Text(S.of(context).addEventPastDate),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(context),
              child: Text(S.of(context).ok.toUpperCase()),
            ),
          ],
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateEventPage(
          selectedDate: _selectedDate,
          onEventCreated: (event) {
            _eventManager.addEvent(event, strings: notificationStrings);
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(S.of(context).eventAdded)));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(S.of(context).calendar),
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
      body: Column(
        children: [
          _buildMonthHeader(),
          _buildWeekdaysHeader(),
          const SizedBox(height: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildCalendarBody(),
            ),
          ),
          _buildBottomNavBar(),
        ],
      ),
    );
  }

  Widget _buildMonthHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _changeMonth(-1),
          ),
          Text(
            '${_getMonthName(_focusedMonth.month)} ${_focusedMonth.year}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _changeMonth(1),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdaysHeader() {
    final weekdays = [
      S.of(context).monday,
      S.of(context).tuesday,
      S.of(context).wednesday,
      S.of(context).thursday,
      S.of(context).friday,
      S.of(context).saturday,
      S.of(context).sunday,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: weekdays
            .map(
              (day) => Text(
                day,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildCalendarBody() {
    return PageView.builder(
      controller: _pageController,
      itemCount: 2400,
      onPageChanged: (page) {
        final newMonth = DateTime(
          DateTime.now().year,
          DateTime.now().month + page - 1200,
          1,
        );
        setState(() {
          _focusedMonth = newMonth;
        });
        _loadAndGroupDataForMonth(newMonth);
      },
      itemBuilder: (context, index) {
        final month = DateTime(
          DateTime.now().year,
          DateTime.now().month + index - 1200,
          1,
        );
        return _buildCalendarGrid(month);
      },
    );
  }

  Widget _buildCalendarGrid(DateTime month) {
    final year = month.year;
    final firstDayOfMonth = DateTime(year, month.month, 1);
    final daysInMonth = DateTime(year, month.month + 1, 0).day;
    final firstWeekday = firstDayOfMonth.weekday - 1;

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 0.65,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: 42,
      itemBuilder: (context, index) {
        final dayOffset = index - firstWeekday;
        if (dayOffset < 0 || dayOffset >= daysInMonth) {
          return const SizedBox.shrink();
        }

        final date = DateTime(year, month.month, dayOffset + 1);
        final tasks = _tasksByDay[date.day] ?? [];
        final events = _eventsByDay[date.day] ?? [];
        final sharedTasks = _sharedTasksByDay[date.day] ?? [];

        return _CalendarDayCell(
          date: date,
          isSelected: DateUtils.isSameDay(_selectedDate, date),
          isToday: DateUtils.isSameDay(DateTime.now(), date),
          tasks: tasks,
          events: events,
          sharedTasks: sharedTasks,
          onTap: () => setState(() => _selectedDate = date),
          onLongPress: () {
            if (tasks.isNotEmpty || events.isNotEmpty || sharedTasks.isNotEmpty) {
              _showDetailsOverlay(date);
            }
          },
        );
      },
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      margin: const EdgeInsets.only(bottom: 100),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: _buildActionButton(
              icon: Icons.check_box,
              label: S.of(context).addTask,
              onTap: _showAddTaskDialog,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildActionButton(
              icon: Icons.event,
              label: S.of(context).addEvent,
              onTap: _showAddEventDialog,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: colorScheme.primary, width: 1.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    final monthNames = [
      S.of(context).calendarJanuary,
      S.of(context).calendarFebruary,
      S.of(context).calendarMarch,
      S.of(context).calendarApril,
      S.of(context).calendarMay,
      S.of(context).calendarJune,
      S.of(context).calendarJuly,
      S.of(context).calendarAugust,
      S.of(context).calendarSeptember,
      S.of(context).calendarOctober,
      S.of(context).calendarNovember,
      S.of(context).calendarDecember,
    ];
    return monthNames[month - 1];
  }
}

class _CalendarDayCell extends StatelessWidget {
  final DateTime date;
  final bool isSelected;
  final bool isToday;
  final List<Task> tasks;
  final List<Event> events;
  final List<RemoteTask> sharedTasks;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _CalendarDayCell({
    required this.date,
    required this.isSelected,
    required this.isToday,
    required this.tasks,
    required this.events,
    required this.sharedTasks,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasItems =
        tasks.isNotEmpty || events.isNotEmpty || sharedTasks.isNotEmpty;

    return InkWell(
      onTap: onTap,
      onLongPress: hasItems ? onLongPress : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary
              : isToday
              ? colorScheme.primary.withAlpha(30)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: Text(
                '${date.day}',
                style: TextStyle(
                  color: isSelected
                      ? colorScheme.onPrimary
                      : isToday
                      ? colorScheme.primary
                      : colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (hasItems)
              Expanded(
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  children: [
                    ...tasks.map((task) => _TaskItem(task: task)),
                    ...sharedTasks.map((task) => _SharedTaskItem(task: task)),
                    ...events.map((event) => _EventItem(event: event)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TaskItem extends StatelessWidget {
  final Task task;

  const _TaskItem({required this.task});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final itemColor = task.color != null
        ? Color(task.color!)
        : colorScheme.primary;
    final onColor = itemColor.computeLuminance() > 0.5
        ? Colors.black87
        : Colors.white;

    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: itemColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Icon(Icons.check_box, size: 8, color: onColor),
          const SizedBox(width: 2),
          Expanded(
            child: Text(
              task.title,
              style: TextStyle(fontSize: 10, color: onColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _EventItem extends StatelessWidget {
  final Event event;

  const _EventItem({required this.event});

  @override
  Widget build(BuildContext context) {
    final itemColor = Color(event.color);
    final onColor = itemColor.computeLuminance() > 0.7
        ? Colors.black87
        : Colors.white;

    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: itemColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Icon(Icons.event, size: 8, color: onColor),
          const SizedBox(width: 2),
          Expanded(
            child: Text(
              event.title,
              style: TextStyle(fontSize: 10, color: onColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _SharedTaskItem extends StatelessWidget {
  final RemoteTask task;

  const _SharedTaskItem({required this.task});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final itemColor = colorScheme.secondaryContainer;
    final onColor = colorScheme.onSecondaryContainer;

    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: itemColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Icon(Icons.groups_2_outlined, size: 8, color: onColor),
          const SizedBox(width: 2),
          Expanded(
            child: Text(
              task.title,
              style: TextStyle(fontSize: 10, color: onColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayDetailsOverlay extends StatefulWidget {
  final DateTime date;
  final Offset position;
  final Size cellSize;
  final List<Task> tasks;
  final List<Event> events;
  final List<RemoteTask> sharedTasks;
  final VoidCallback onClose;
  final Function(String)? onTaskDeleted;
  final Function(String)? onEventDeleted;
  final Function(DateTime) onDateSelected;

  const _DayDetailsOverlay({
    required this.date,
    required this.position,
    required this.cellSize,
    required this.tasks,
    required this.events,
    required this.sharedTasks,
    required this.onClose,
    this.onTaskDeleted,
    this.onEventDeleted,
    required this.onDateSelected,
  });

  @override
  State<_DayDetailsOverlay> createState() => _DayDetailsOverlayState();
}

class _DayDetailsOverlayState extends State<_DayDetailsOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() {
    _controller.reverse().then((_) {
      if (mounted) {
        widget.onClose();
      }
    });
  }

  String _getWeekdayName(BuildContext context, int weekday) {
    return [
      S.of(context).monday,
      S.of(context).tuesday,
      S.of(context).wednesday,
      S.of(context).thursday,
      S.of(context).friday,
      S.of(context).saturday,
      S.of(context).sunday,
    ][weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: _close,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6.0, sigmaY: 6.0),
              child: Container(color: Colors.black.withAlpha(80)),
            ),
          ),
        ),
        Center(
          child: FadeTransition(
            opacity: _animation,
            child: ScaleTransition(
              alignment: Alignment.center,
              scale: _animation,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 100),
                    child: _buildDateCard(context),
                  ),
                  const SizedBox(width: 16),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 100),
                    child: _buildListCard(context, screenSize),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateCard(BuildContext context) {
    final theme = Theme.of(context);
    final cardSize = (MediaQuery.of(context).size.width * 0.25).clamp(
      120.0,
      160.0,
    );

    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: cardSize,
        height: cardSize,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _getWeekdayName(context, widget.date.weekday),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.date.day}',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.date.year}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListCard(BuildContext context, Size screenSize) {
    final theme = Theme.of(context);
    final cardWidth = (screenSize.width * 0.5).clamp(220.0, 450.0);
    final cardMaxHeight = (screenSize.height * 0.7).clamp(300.0, 600.0);

    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: cardWidth,
        constraints: BoxConstraints(maxHeight: cardMaxHeight),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          shrinkWrap: true,
          children: [
            if (widget.tasks.isNotEmpty) ...[
              Text(
                S.of(context).tasks,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...widget.tasks.map(
                (task) =>
                    TaskCard(task: task, onTaskDeleted: widget.onTaskDeleted),
              ),
              const SizedBox(height: 16),
            ],
            if (widget.sharedTasks.isNotEmpty) ...[
              Text(
                'Shared tasks',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...widget.sharedTasks.map(
                (task) => _RemoteTaskCard(task: task),
              ),
              const SizedBox(height: 16),
            ],
            if (widget.events.isNotEmpty) ...[
              Text(
                S.of(context).events,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...widget.events.map(
                (event) => EventCard(
                  event: event,
                  onEventDeleted: widget.onEventDeleted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RemoteTaskCard extends StatelessWidget {
  const _RemoteTaskCard({required this.task});

  final RemoteTask task;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => SharedTaskDetailsPage(taskId: task.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.groups_2_outlined,
                    color: theme.colorScheme.secondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      task.title,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                    size: 20,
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
