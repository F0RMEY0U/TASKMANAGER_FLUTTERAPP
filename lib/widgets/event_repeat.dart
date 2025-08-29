import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../classes/event.dart';
import '../classes/repeat_settings.dart';

void showRepeatSettingsDialog(BuildContext context, Event event, Function(RepeatSettings) onSettingsChanged) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return RepeatSettingsDialog(
        initialSettings: event.repeatSettings ?? RepeatSettings(),
        onSettingsChanged: onSettingsChanged,
        eventStartDate: event.date,
        startTime: event.time,
        endTime: event.endTime
      );
    },
  );
}


class RepeatSettingsDialog extends StatefulWidget {
  final RepeatSettings initialSettings;
  final Function(RepeatSettings) onSettingsChanged;
  final DateTime eventStartDate;

  const RepeatSettingsDialog({
    super.key,
    required this.initialSettings,
    required this.onSettingsChanged,
    required this.eventStartDate, required DateTime startTime, DateTime? endTime,
  });

  @override
  State<RepeatSettingsDialog> createState() => _RepeatSettingsDialogState();
}

class _RepeatSettingsDialogState extends State<RepeatSettingsDialog> {
  late RepeatSettings _settings;
  late List<bool> _selectedWeekDays;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
    _selectedWeekDays = List.generate(7, (index) => _settings.weekDays.contains(index + 1));
    if (_selectedWeekDays.every((d) => !d)) {
      _selectedWeekDays[widget.eventStartDate.weekday -1] = true;
    }
  }

  String _getSummaryText() {
    switch (_settings.repeatType) {
      case RepeatType.none:
        return 'Это событие не повторяется.';
      case RepeatType.daily:
        return 'Событие будет повторяться каждый ${_settings.interval} ${_getDayWord(_settings.interval)}.';
      case RepeatType.weekly:
        final days = _getWeekDaysSummary();
        return 'Событие будет повторяться каждую ${_settings.interval} ${_getWeekWord(_settings.interval)} в определенный день ($days).';
      case RepeatType.monthly:
        return 'Событие будет повторяться каждый ${_settings.interval} ${_getMonthWord(_settings.interval)}.';
      case RepeatType.yearly:
        return 'Событие будет повторяться каждый ${_settings.interval} ${_getYearWord(_settings.interval)}.';
    }
  }

  String _getWeekDaysSummary() {
    final weekDays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    List<String> selected = [];
    for(int i = 0; i < _selectedWeekDays.length; i++) {
      if(_selectedWeekDays[i]) {
        selected.add(weekDays[i]);
      }
    }
    return selected.join(', ');
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: 16,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Повторять', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(_getSummaryText(), style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            _buildOptions(theme),
            if (_settings.repeatType != RepeatType.none) ...[
              const SizedBox(height: 16),
              Text('Длительность', style: theme.textTheme.titleMedium),
              _buildDurationOptions(theme),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final selectedDays = <int>[];
                  for (int i = 0; i < _selectedWeekDays.length; i++) {
                    if (_selectedWeekDays[i]) {
                      selectedDays.add(i + 1);
                    }
                  }
                  _settings.weekDays = selectedDays;

                  widget.onSettingsChanged(_settings);
                  Navigator.pop(context);
                },
                child: const Text('Готово'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptions(ThemeData theme) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          _buildRadioTile(theme, 'Не повторять', RepeatType.none),
          _buildRadioTile(theme, 'Ежедневно', RepeatType.daily),
          if (_settings.repeatType == RepeatType.daily) _buildIntervalEditor(theme, "день", "дня", "дней"),
          _buildRadioTile(theme, 'Еженедельно', RepeatType.weekly),
          if (_settings.repeatType == RepeatType.weekly) ...[
            _buildIntervalEditor(theme, "неделю", "недели", "недель"),
            _buildWeekDaySelector(theme),
          ],
          _buildRadioTile(theme, 'Ежемесячно', RepeatType.monthly),
          if (_settings.repeatType == RepeatType.monthly) _buildIntervalEditor(theme, "месяц", "месяца", "месяцев"),
          _buildRadioTile(theme, 'Ежегодно', RepeatType.yearly),
          if (_settings.repeatType == RepeatType.yearly) _buildIntervalEditor(theme, "год", "года", "лет"),
        ],
      ),
    );
  }

  Widget _buildRadioTile(ThemeData theme, String title, RepeatType value) {
    return RadioListTile<RepeatType>(
      title: Text(title),
      value: value,
      groupValue: _settings.repeatType,
      onChanged: (newValue) {
        setState(() {
          _settings.repeatType = newValue!;
          _settings.interval = 1;
        });
      },
      activeColor: theme.colorScheme.primary,
    );
  }

  Widget _buildIntervalEditor(ThemeData theme, String one, String two, String five) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          const Text("Каждый"),
          const SizedBox(width: 8),
          SizedBox(
            width: 50,
            child: TextFormField(
              initialValue: _settings.interval.toString(),
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              onChanged: (val) {
                setState(() {
                  _settings.interval = int.tryParse(val) ?? 1;
                });
              },
              decoration: InputDecoration(
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(_getCorrectWord(_settings.interval, one, two, five)),
        ],
      ),
    );
  }

  Widget _buildWeekDaySelector(ThemeData theme) {
    final weekDays = ['П', 'В', 'С', 'Ч', 'П', 'С', 'В'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: ToggleButtons(
        isSelected: _selectedWeekDays,
        onPressed: (index) {
          setState(() {
            _selectedWeekDays[index] = !_selectedWeekDays[index];
            if (_selectedWeekDays.every((d) => !d)) {
              _selectedWeekDays[index] = true;
            }
          });
        },
        borderRadius: BorderRadius.circular(8),
        selectedColor: theme.colorScheme.onPrimary,
        fillColor: theme.colorScheme.primary,
        constraints: const BoxConstraints(
          minHeight: 32.0,
          minWidth: 32.0,
        ),
        children: weekDays.map((day) => Text(day)).toList(),
      ),
    );
  }

  Widget _buildDurationOptions(ThemeData theme) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          RadioListTile<EndCondition>(
            title: const Text('Бесконечно'),
            value: EndCondition.forever,
            groupValue: _settings.endCondition,
            onChanged: (val) => setState(() => _settings.endCondition = val!),
          ),
          RadioListTile<EndCondition>(
            title: const Text('Заданное количество раз'),
            value: EndCondition.count,
            groupValue: _settings.endCondition,
            onChanged: (val) => setState(() => _settings.endCondition = val!),
          ),
          if(_settings.endCondition == EndCondition.count)
            Padding(
              padding: const EdgeInsets.only(left: 70, right: 16, bottom: 16),
              child: TextFormField(
                initialValue: (_settings.endCount ?? 1).toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Количество повторений'
                ),
                onChanged: (val) => _settings.endCount = int.tryParse(val),
              ),
            ),
          RadioListTile<EndCondition>(
            title: const Text('До'),
            value: EndCondition.date,
            groupValue: _settings.endCondition,
            onChanged: (val) {
              setState(() {
                _settings.endCondition = val!;
                _settings.endDate ??= widget.eventStartDate.add(const Duration(days: 1));
              });
            },
          ),
          if(_settings.endCondition == EndCondition.date)
            Padding(
              padding: const EdgeInsets.only(left: 70, right: 16, bottom: 16),
              child: InkWell(
                onTap: () async {
                  final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: _settings.endDate ?? widget.eventStartDate.add(const Duration(days: 1)),
                      firstDate: widget.eventStartDate.add(const Duration(days: 1)),
                      lastDate: DateTime(2101)
                  );
                  if (pickedDate != null) {
                    setState(() {
                      _settings.endDate = pickedDate;
                    });
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                      labelText: 'Дата окончания'
                  ),
                  child: Text(
                      _settings.endDate != null ? DateFormat.yMMMd('ru').format(_settings.endDate!) : 'Выберите дату'
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

String _getDayWord(int count) => _getCorrectWord(count, 'день', 'дня', 'дней');
String _getWeekWord(int count) => _getCorrectWord(count, 'неделю', 'недели', 'недель');
String _getMonthWord(int count) => _getCorrectWord(count, 'месяц', 'месяца', 'месяцев');
String _getYearWord(int count) => _getCorrectWord(count, 'год', 'года', 'лет');

String _getCorrectWord(int count, String one, String two, String five) {
  if (count % 100 >= 11 && count % 100 <= 19) {
    return five;
  }
  switch (count % 10) {
    case 1:
      return one;
    case 2:
    case 3:
    case 4:
      return two;
    default:
      return five;
  }
}
