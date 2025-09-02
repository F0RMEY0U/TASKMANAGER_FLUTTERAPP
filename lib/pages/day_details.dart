import 'package:flutter/material.dart';
import '../classes/task.dart';
import '../classes/event.dart';
import '../generated/l10n.dart';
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

  String _getFormattedDate(BuildContext context, DateTime date) {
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
    return '${date.day} ${monthNames[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getFormattedDate(context, date)),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (tasks.isNotEmpty) ...[
            Text(
              S.of(context).tasks,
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
            Text(
              S.of(context).events,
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
