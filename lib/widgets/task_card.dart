import 'package:flutter/material.dart';
import '../classes/task.dart';
import '../classes/tasks/taskdetails.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final Function(String)? onTaskCompleted;
  final Function(String)? onTaskDeleted;

  const TaskCard({
    super.key,
    required this.task,
    this.onTaskCompleted,
    this.onTaskDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final customColor = task.color != null ? Color(task.color!) : colorScheme.primary;

    final leadingIconColor = task.isCompleted ? colorScheme.outline : customColor;
    final trailingIconColor = task.isCompleted ? Theme.of(context).colorScheme.outline : Theme.of(context).colorScheme.primary.withValues(alpha: 0.7);
    final textColor = task.isCompleted ? colorScheme.outline : colorScheme.onSurface;
    final subtitleColor = task.isCompleted ? colorScheme.outline : colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TaskDetailsPage(
                task: task,
                editMode: false,
              ),
            ),
          );
        },
       child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
    child: Row(
      children: [
        Icon(
          task.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
          color: leadingIconColor,
          size: 20,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title, maxLines: 1,
                style: TextStyle(
                  decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                  color: textColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (task.notes.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  task.notes,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: subtitleColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 16),
        Icon(
          Icons.chevron_right,
          color: trailingIconColor,
          size: 20,
        ),
      ],
    ),
  ),
)
    );
}     
}          