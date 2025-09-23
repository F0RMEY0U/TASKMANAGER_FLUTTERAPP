import 'package:intl/intl.dart';

enum RepeatType { none, daily, weekly, monthly, yearly }
enum EndCondition { forever , count, date }

class RepeatSettings {
  RepeatType repeatType;
  int interval;
  List<int> weekDays;
  DateTime? endDate;
  int? endCount;
  EndCondition endCondition;

  RepeatSettings({
    this.repeatType = RepeatType.none,
    this.interval = 1,
    this.weekDays = const [],
    this.endDate,
    int? endCount,
    this.endCondition = EndCondition.forever,
  }) {
    if (endCondition == EndCondition.count) {
      this.endCount = (endCount == null || endCount < 1) ? 1 : endCount;
    } else {
      this.endCount = endCount;
    }
  }


  String get summary {
    if (repeatType == RepeatType.none) {
      return 'Не повторяется';
    }

    String result = '';
    switch (repeatType) {
      case RepeatType.none:
        break;
      case RepeatType.daily:
        result = interval == 1 ? 'Ежедневно' : 'Кажд. $interval день';
        break;
      case RepeatType.weekly:
        final days = _getWeekDaysSummary();
        result = interval == 1 ? 'Еженедельно ($days)' : 'Кажд. $interval нед. ($days)';
        break;
      case RepeatType.monthly:
        result = interval == 1 ? 'Ежемесячно' : 'Кажд. $interval месяц';
        break;
      case RepeatType.yearly:
        result = interval == 1 ? 'Ежегодно' : 'Кажд. $interval год';
        break;
    }

    switch (endCondition) {
      case EndCondition.count:
        result += ', ${endCount ?? 1} раз';
        break;
      case EndCondition.date:
        if (endDate != null) {
          result += ', до ${DateFormat.yMMMd('en').format(endDate!)}';
        }
        break;
      case EndCondition.forever:
        break;
    }
    return result;
  }

  String _getWeekDaysSummary() {
    if (weekDays.isEmpty) return '';
    final weekDayMap = {1: 'Пн', 2: 'Вт', 3: 'Ср', 4: 'Чт', 5: 'Пт', 6: 'Сб', 7: 'Вс'};
    return weekDays.map((d) => weekDayMap[d]!).join(', ');
  }

  Map<String, dynamic> toJson() => {
    'repeatType': repeatType.index,
    'interval': interval,
    'weekDays': weekDays,
    'endDate': endDate?.toIso8601String(),
    'endCount': endCount,
    'endCondition': endCondition.index,
  };

  factory RepeatSettings.fromJson(Map<String, dynamic> json) {
    final endCondition = EndCondition.values[json['endCondition']];
    var localEndCount = json['endCount'];

    if (endCondition == EndCondition.count) {
      if (localEndCount == null || localEndCount < 1) {
        localEndCount = 1;
      }
    }

    return RepeatSettings(
      repeatType: RepeatType.values[json['repeatType']],
      interval: json['interval'],
      weekDays: List<int>.from(json['weekDays']),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      endCount: localEndCount,
      endCondition: endCondition,
    );
  }
}