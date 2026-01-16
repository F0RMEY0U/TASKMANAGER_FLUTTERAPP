import '../generated/l10n.dart';

class NotificationStrings {
  final String reminderTitle;
  final String reminderBody;
  final String urgentReminderTitle;
  final String urgentReminderBody;
  final String timeToStartBody;
  final String startedBody;
  final String overdueTitle;
  final String overdueBody;
  final String eventWillStartBody;
  final String eventStartedBody;
  final String eventEndedTitle;
  final String eventEndedBody;

  NotificationStrings({
    required this.reminderTitle,
    required this.reminderBody,
    required this.urgentReminderTitle,
    required this.urgentReminderBody,
    required this.timeToStartBody,
    required this.startedBody,
    required this.overdueTitle,
    required this.overdueBody,
    required this.eventWillStartBody,
    required this.eventStartedBody,
    required this.eventEndedTitle,
    required this.eventEndedBody,
  });

  factory NotificationStrings.from(context) {
    final s = S.of(context);
    return NotificationStrings(
      reminderTitle: '{taskTitle} ${s.notificationReminderTitle}',
      reminderBody: '{taskDescription}\n ${s.notificationScheduledFor}: {formattedDate}',
      urgentReminderTitle: '{taskTitle} ${s.notificationUrgentReminderTitle}',
      urgentReminderBody: '{taskDescription}\n ${s.notificationTime}: {formattedDate}',
      timeToStartBody: '${s.notificationTimeToStart}: {formattedDate}\n{taskDescription}',
      startedBody: '${s.notificationStarted}: {formattedDate}\n{taskDescription}',
      overdueTitle: '${s.notificationTaskOverdue}',
      overdueBody: '{taskTitle}\n{formattedDate}',
      eventWillStartBody: '${s.notificationEventWillStart}: {formattedDate}',
      eventStartedBody: '${s.notificationEventStarted}: {formattedDate}',
      eventEndedTitle: '${s.notificationEventEnded}: {eventTitle}',
      eventEndedBody: '${s.notificationEndTime}: {formattedEndDate}',
    );
  }
}