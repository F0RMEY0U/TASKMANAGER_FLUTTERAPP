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
      reminderTitle: '🔔 ${s.notificationReminderTitle}', // "Напоминание:"
      reminderBody: '📝 {taskDescription}\n⏰ ${s.notificationScheduledFor}: {formattedDate}', // "Запланировано на:"
      urgentReminderTitle: '🔔 ${s.notificationUrgentReminderTitle}', // "Срочное напоминание:"
      urgentReminderBody: '📝 {taskDescription}\n⏰ ${s.notificationTime}: {formattedDate}', // "Время:"
      timeToStartBody: '${s.notificationTimeToStart}: {formattedDate}\n{taskDescription}', // "Время к началу:"
      startedBody: '😱 ${s.notificationStarted}: {formattedDate}\n{taskDescription}', // "Почалось:"
      overdueTitle: '😔 ${s.notificationTaskOverdue}', // "Задача просрочилась"
      overdueBody: '{taskTitle}\n{formattedDate}',
      eventWillStartBody: '${s.notificationEventWillStart}: {formattedDate}', // "Событие начнется:"
      eventStartedBody: '😱 ${s.notificationEventStarted}: {formattedDate}', // "Событие началось:"
      eventEndedTitle: '${s.notificationEventEnded}: {eventTitle}', // "Событие завершилось:"
      eventEndedBody: '${s.notificationEndTime}: {formattedEndDate}', // "Время окончания:"
    );
  }
}