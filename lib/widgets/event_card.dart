import 'package:flutter/material.dart';
import '../classes/event.dart';
import 'package:intl/intl.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final Function(String)? onEventDeleted;
  

  const EventCard({
    super.key,
    required this.event,
    this.onEventDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final Color iconColor = event.isCompleted ? Colors.grey : Color(event.color);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(event.title),
        subtitle: Text(
          '${DateFormat('HH:mm').format(event.time)} - ${event.notificationSetting}',
          style: const TextStyle(fontSize: 12),
        ),
        leading: Icon(
          Icons.event,
          color: iconColor,
        ),
      ),
    );
  }
}
