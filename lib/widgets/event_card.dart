import 'package:flutter/material.dart';
import '../classes/event.dart';
import 'package:intl/intl.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final Function(String)? onEventDeleted;
  final VoidCallback? onTap;

  const EventCard({
    super.key,
    required this.event,
    this.onEventDeleted,
    this.onTap,
  });

    @override
    Widget build(BuildContext context) {
      final Color iconColor = event.isCompleted
          ? Colors.grey
          : Color(event.color);

      return Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          onTap: onTap,
          title: Text(event.title, maxLines: 1),
          subtitle: Text(
            DateFormat('HH:mm').format(event.time),
            style: const TextStyle(fontSize: 12),
          ),
          leading: Icon(Icons.event, size: 20, color: iconColor),
          trailing: Icon(
            Icons.chevron_right,
            color: iconColor,
            size: 20,
          ),
        ),
      );
    }
  }