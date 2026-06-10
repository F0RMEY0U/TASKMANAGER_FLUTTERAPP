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
      if (mounted) _loadAndGroupDataForMonth(_focusedMonth);
    });

    _eventSubscription = _eventManager.onChange.listen((_) {
      if (mounted) _loadAndGroupDataForMonth(_focusedMonth);
    });
  }

  void _handleRemoteRevision() {
    _loadRemoteTasks();
  }

  Future<void> _loadRemoteTasks() async {
    try {
      final currentProfile = await _remoteService.loadCurrentProfile();
      if (currentProfile == null) {
        if (!mounted) return;
        setState(() => _remoteTasks = const <RemoteTask>[]);
        _loadAndGroupDataForMonth(_focusedMonth);
        return;
      }

      final tasks = await _remoteService.fetchTasks(currentProfile.id);
      if (!mounted) return;

      setState(() => _remoteTasks = tasks);
      _loadAndGroupDataForMonth(_focusedMonth);
    } catch (_) {
      if (!mounted) return;
      setState(() => _remoteTasks = const <RemoteTask>[]);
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
              _eventManager.deleteEvent(eventId, strings: notificationStrings);
            },
            onDateSelected: (selectedDate) {
              setState(() => _selectedDate = selectedDate);
            },
            onEventSelected: (event) {
              Navigator.of(dialogContext).pop();
              if (!mounted) return;
              setState(() {
                _selectedDate = DateUtils.dateOnly(event.date);
              });
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => EventPage(
                      selectedDate: event.date,
                      showBackButton: true,
                    ),
                  ),
                );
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
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(S.of(context).eventAdded)),
            );
          },
        ),
      ),
    );
  }

  // ─── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(S.of(context).calendar,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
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
          const SizedBox(height: 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: _buildCalendarBody(),
            ),
          ),
          _buildBottomNavBar(),
        ],
      ),
    );
  }

  Widget _buildMonthHeader() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Row(
        children: [
          _NavButton(icon: Icons.chevron_left, onTap: () => _changeMonth(-1)),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _getMonthName(_focusedMonth.month).toUpperCase(),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.0,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_focusedMonth.year}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          _NavButton(icon: Icons.chevron_right, onTap: () => _changeMonth(1)),
        ],
      ),
    );
  }

  // ─── Weekday header ───────────────────────────────────────────────────────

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
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Column(
        children: [
          Row(
            children: List.generate(
              7,
                  (i) => Expanded(
                child: Center(
                  child: Text(
                    weekdays[i].substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      letterSpacing: 0.5,
                      // Weekends (Sat=5, Sun=6) in accent colour
                      color: i >= 5
                          ? colorScheme.primary.withOpacity(0.65)
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Divider(
            height: 1,
            thickness: 1,
            color: colorScheme.outlineVariant.withOpacity(0.4),
          ),
        ],
      ),
    );
  }

  // ─── Calendar body ────────────────────────────────────────────────────────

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
        setState(() => _focusedMonth = newMonth);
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

  // ─── Bottom action bar ────────────────────────────────────────────────────

  Widget _buildBottomNavBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              icon: Icons.check_circle_outline_rounded,
              label: S.of(context).addTask,
              onTap: _showAddTaskDialog,
              isPrimary: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionButton(
              icon: Icons.event_available_outlined,
              label: S.of(context).addEvent,
              onTap: _showAddEventDialog,
              isPrimary: false,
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
    bool isPrimary = true,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor =
    isPrimary ? colorScheme.primary : colorScheme.secondaryContainer;
    final fgColor =
    isPrimary ? colorScheme.onPrimary : colorScheme.onSecondaryContainer;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: bgColor,
          boxShadow: [
            BoxShadow(
              color: bgColor.withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: fgColor, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: fgColor,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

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

// ═══════════════════════════════════════════════════════════════════════════
// Navigation button (rounded-square chevron)
// ═══════════════════════════════════════════════════════════════════════════

class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _NavButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Calendar day cell
// ═══════════════════════════════════════════════════════════════════════════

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
      child: Column(
        children: [
          const SizedBox(height: 4),
          // ── Day number circle ──────────────────────────────────────────
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? colorScheme.primary : Colors.transparent,
              border: isToday && !isSelected
                  ? Border.all(color: colorScheme.primary, width: 1.5)
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 13,
                color: isSelected
                    ? colorScheme.onPrimary
                    : isToday
                    ? colorScheme.primary
                    : colorScheme.onSurface,
                fontWeight: isSelected || isToday
                    ? FontWeight.w700
                    : FontWeight.w400,
              ),
            ),
          ),
          // ── Item chips ────────────────────────────────────────────────
          if (hasItems) ...[
            const SizedBox(height: 3),
            Expanded(
              child: ListView(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 2),
                children: [
                  ...tasks.map((t) => _TaskItem(task: t)),
                  ...sharedTasks.map((t) => _SharedTaskItem(task: t)),
                  ...events.map((e) => _EventItem(event: e)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// In-cell event / task chips  (left-stripe accent design)
// ═══════════════════════════════════════════════════════════════════════════

class _TaskItem extends StatelessWidget {
  final Task task;
  const _TaskItem({required this.task});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = task.color != null ? Color(task.color!) : colorScheme.primary;

    return _StripedChip(accent: accent, title: task.title);
  }
}

class _EventItem extends StatelessWidget {
  final Event event;
  const _EventItem({required this.event});

  @override
  Widget build(BuildContext context) {
    return _StripedChip(accent: Color(event.color), title: event.title);
  }
}

class _SharedTaskItem extends StatelessWidget {
  final RemoteTask task;
  const _SharedTaskItem({required this.task});

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.secondary;
    return _StripedChip(accent: accent, title: task.title);
  }
}

/// Shared chip widget: soft tinted background + 3 px left accent stripe.
class _StripedChip extends StatelessWidget {
  final Color accent;
  final String title;

  const _StripedChip({required this.accent, required this.title});

  @override
  Widget build(BuildContext context) {
    final textColor =
    Theme.of(context).colorScheme.onSurface.withOpacity(0.82);

    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      height: 16,
      decoration: BoxDecoration(
        color: accent.withOpacity(0.11),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Row(
        children: [
          // Left accent stripe
          Container(
            width: 3,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(3),
                bottomLeft: Radius.circular(3),
              ),
            ),
          ),
          const SizedBox(width: 3),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Day details overlay
// ═══════════════════════════════════════════════════════════════════════════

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
  final Function(Event)? onEventSelected;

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
    this.onEventSelected,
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
      duration: const Duration(milliseconds: 260),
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
      if (mounted) widget.onClose();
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
        // ── Blurred backdrop ─────────────────────────────────────────────
        Positioned.fill(
          child: GestureDetector(
            onTap: _close,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
              child: Container(color: Colors.black.withAlpha(105)),
            ),
          ),
        ),
        // ── Cards ────────────────────────────────────────────────────────
        Center(
          child: FadeTransition(
            opacity: _animation,
            child: ScaleTransition(
              alignment: Alignment.center,
              scale: Tween<double>(begin: 0.92, end: 1.0).animate(_animation),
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

  // ── Date card (left panel) ─────────────────────────────────────────────

  Widget _buildDateCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final weekdayShort =
    _getWeekdayName(context, widget.date.weekday)
        .substring(0, 3)
        .toUpperCase();

    return Container(
      width: 110,
      height: 162,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: colorScheme.primary,
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(0.45),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            weekdayShort,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colorScheme.onPrimary.withOpacity(0.72),
              letterSpacing: 2.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${widget.date.day}',
            style: TextStyle(
              fontSize: 62,
              fontWeight: FontWeight.w900,
              color: colorScheme.onPrimary,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.date.year}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: colorScheme.onPrimary.withOpacity(0.62),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // ── List card (right panel) ────────────────────────────────────────────

  Widget _buildListCard(BuildContext context, Size screenSize) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cardWidth = (screenSize.width * 0.5).clamp(220.0, 450.0);
    final cardMaxHeight = (screenSize.height * 0.7).clamp(300.0, 600.0);

    return Container(
      width: cardWidth,
      constraints: BoxConstraints(maxHeight: cardMaxHeight),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.14),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
          shrinkWrap: true,
          children: [
            if (widget.tasks.isNotEmpty) ...[
              _SectionHeader(
                icon: Icons.check_circle_outline_rounded,
                label: S.of(context).tasks,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 10),
              ...widget.tasks.map(
                    (task) => TaskCard(
                  task: task,
                  onTaskDeleted: widget.onTaskDeleted,
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (widget.sharedTasks.isNotEmpty) ...[
              _SectionHeader(
                icon: Icons.group_outlined,
                label: S.of(context).sharedTasks,
                color: colorScheme.secondary,
              ),
              const SizedBox(height: 10),
              ...widget.sharedTasks.map((task) => _RemoteTaskCard(task: task)),
              const SizedBox(height: 16),
            ],
            if (widget.events.isNotEmpty) ...[
              _SectionHeader(
                icon: Icons.event_rounded,
                label: S.of(context).events,
                color: colorScheme.tertiary,
              ),
              const SizedBox(height: 10),
              ...widget.events.map(
                    (event) => EventCard(
                  event: event,
                  onEventDeleted: widget.onEventDeleted,
                  onTap: widget.onEventSelected == null
                      ? null
                      : () => widget.onEventSelected!(event),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Section header (overlay list)
// ═══════════════════════════════════════════════════════════════════════════

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _SectionHeader({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 10),
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: color,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Remote / shared task card
// ═══════════════════════════════════════════════════════════════════════════

class _RemoteTaskCard extends StatelessWidget {
  const _RemoteTaskCard({required this.task});

  final RemoteTask task;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => SharedTaskDetailsPage(taskId: task.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: colorScheme.secondary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.groups_2_outlined,
                  size: 16,
                  color: colorScheme.secondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  task.title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: colorScheme.onSurfaceVariant.withOpacity(0.55),
              ),
            ],
          ),
        ),
      ),
    );
  }
}