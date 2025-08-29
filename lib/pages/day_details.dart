import 'package:flutter/material.dart';
import '../classes/task.dart';
import '../classes/event.dart';
import '../widgets/task_card.dart';
import '../widgets/event_card.dart';

class DayDetailsPage extends StatelessWidget {
  final DateTime date;
  final List<Task> tasks;
  final List<Event> events;
  final Function(String) onTaskCompleted;
  final Function(String) onTaskDeleted;
  final Function(String) onEventDeleted;

  const DayDetailsPage({
    super.key,
    required this.date,
    required this.tasks,
    required this.events,
    required this.onTaskCompleted,
    required this.onTaskDeleted,
    required this.onEventDeleted,
  });

  String _getFormattedDate(DateTime date) {
    const monthNames = [
      'января', 'февраля', 'марта', 'апреля',
      'мая', 'июня', 'июля', 'августа',
      'сентября', 'октября', 'ноября', 'декабря'
    ];
    return '${date.day} ${monthNames[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getFormattedDate(date)),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (tasks.isNotEmpty) ...[
            const Text(
              'Задачи',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Column(
              children: tasks.map((task) => TaskCard(
                task: task,
                onTaskCompleted: onTaskCompleted,
                onTaskDeleted: onTaskDeleted,
              )).toList(),
            ),
            const SizedBox(height: 16),
          ],
          if (events.isNotEmpty) ...[
            const Text(
              'События',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Column(
              children: (() {
                final sortedEvents = List<Event>.from(events);
                sortedEvents.sort((a, b) => a.time.compareTo(b.time));
                return sortedEvents.map((event) => EventCard(
                  event: event,
                  onEventDeleted: onEventDeleted,
                )).toList();
              })(),
            ),
          ],
        ],
      ),
    );
  }
}
