import 'package:flutter/material.dart';
import 'dart:async';
import '../classes/event.dart';
import '../classes/task.dart';
import '../classes/taskmanager.dart';
import '../classes/eventmanager.dart';
import '../generated/l10n.dart';
import 'events.dart';
import 'tasks.dart';
import '../classes/notif_strings.dart';
import 'day_details.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _selectedDate = DateTime.now();
  final TaskManager _taskManager = TaskManager();
  final EventManager _eventManager = EventManager();
  StreamSubscription? _taskSubscription;
  StreamSubscription? _eventSubscription;

  List<Task> _allCalendarTasks = [];
  List<Event> _allCalendarEvents = [];

  @override
  void initState() {
    super.initState();
    _loadAllTasks();

    _taskSubscription = _taskManager.onChange.listen((_) {
      if (mounted) {
        setState(() {
          _loadAllTasks();
        });
      }
    });

    _eventSubscription = _eventManager.onChange.listen((_) {
      if (mounted) setState(() {});
    });
  }

  void _loadAllTasks() {
    _allCalendarTasks = _taskManager.getAllTasksForCalendar();
    _allCalendarEvents = _eventManager.getAllEvents();
  }

  @override
  void dispose() {
    _taskSubscription?.cancel();
    _eventSubscription?.cancel();
    super.dispose();
  }

  void _showAddTaskDialog() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    if (_selectedDate.isBefore(todayStart)) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(S.of(context).addTaskErr),
          content: Text(S.of(context).addTaskPastDate),
          actions: [
            TextButton(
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
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(S.of(context).addEventErr),
          content: Text(S.of(context).addEventPastDate),
          actions: [
            TextButton(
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

  void _navigateToDayDetails(DateTime date) {
    final notificationStrings = NotificationStrings.from(context);
    final tasksForDay = _allCalendarTasks
        .where((task) => DateUtils.isSameDay(task.date, date))
        .toList();
    final eventsForDay = _allCalendarEvents
        .where((event) => DateUtils.isSameDay(event.date, date))
        .toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DayDetailsPage(
          date: date,
          tasks: tasksForDay,
          events: eventsForDay,
          onTaskCompleted: (taskId) =>
              _taskManager.markTaskCompleted(context, taskId, true),
          onTaskDeleted: (taskId) => _taskManager.deleteTask(context, taskId),
          onEventDeleted: (eventId) => _eventManager.deleteEvent(eventId, strings: notificationStrings),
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
      ),
      body: Column(
        children: [
          _buildMonthHeader(),
          _buildWeekdaysHeader(),
          const SizedBox(height: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildCalendarGrid(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavBar(),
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
            onPressed: () {
              setState(() {
                _selectedDate = DateTime(
                  _selectedDate.year,
                  _selectedDate.month - 1,
                  1,
                );
              });
            },
          ),
          Text(
            '${_getMonthName(_selectedDate.month)} ${_selectedDate.year}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              setState(() {
                _selectedDate = DateTime(
                  _selectedDate.year,
                  _selectedDate.month + 1,
                  1,
                );
              });
            },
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

  Widget _buildCalendarGrid() {
    final year = _selectedDate.year;
    final month = _selectedDate.month;
    final firstDayOfMonth = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final firstWeekday = firstDayOfMonth.weekday - 1;

    return GridView.builder(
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

        final date = DateTime(year, month, dayOffset + 1);
        final tasks = _allCalendarTasks
            .where((task) => DateUtils.isSameDay(task.date, date))
            .toList();
        final events = _allCalendarEvents
            .where((event) => DateUtils.isSameDay(event.date, date))
            .toList();

        return _CalendarDayCell(
          date: date,
          isSelected: DateUtils.isSameDay(_selectedDate, date),
          isToday: DateUtils.isSameDay(DateTime.now(), date),
          tasks: tasks,
          events: events,
          onTap: () => setState(() => _selectedDate = date),
          onLongPress: () => _navigateToDayDetails(date),
        );
      },
    );
  }

  Widget _buildBottomNavBar() {
    return Padding(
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
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _CalendarDayCell({
    required this.date,
    required this.isSelected,
    required this.isToday,
    required this.tasks,
    required this.events,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasItems = tasks.isNotEmpty || events.isNotEmpty;

    return InkWell(
      onTap: onTap,
      onLongPress: hasItems ? onLongPress : null,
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
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  children: [
                    ...tasks.map((task) => _TaskItem(task: task)),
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
