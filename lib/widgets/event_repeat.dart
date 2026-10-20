import 'package:abtmanager/widgets/date_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../classes/events/event.dart';
import '../classes/repeat_settings.dart';
import '../generated/l10n.dart';

void showRepeatSettingsDialog(
  BuildContext context,
  Event event,
  Function(RepeatSettings) onSettingsChanged,
) {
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
        endTime: event.endTime,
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
    required this.eventStartDate,
    required DateTime startTime,
    DateTime? endTime,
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
    _selectedWeekDays = List.generate(
      7,
      (index) => _settings.weekDays.contains(index + 1),
    );
    if (_selectedWeekDays.every((d) => !d)) {
      _selectedWeekDays[widget.eventStartDate.weekday - 1] = true;
    }
  }

  void _updateAndNotify() {
    final selectedDays = <int>[];
    for (int i = 0; i < _selectedWeekDays.length; i++) {
      if (_selectedWeekDays[i]) {
        selectedDays.add(i + 1);
      }
    }
    _settings.weekDays = selectedDays;
    widget.onSettingsChanged(_settings);
  }

  String _getSummaryText() {
    switch (_settings.repeatType) {
      case RepeatType.none:
        return S.of(context).noRepeat;
      case RepeatType.daily:
        return S.of(context).repeatDailySummary(_settings.interval);
      case RepeatType.weekly:
        final days = _getWeekDaysSummary();
        return S.of(context).repeatWeeklySummary(_settings.interval, days);
      case RepeatType.monthly:
        return S.of(context).repeatMonthlySummary(_settings.interval);
      case RepeatType.yearly:
        return S.of(context).repeatYearlySummary(_settings.interval);
    }
  }

  String _getWeekDaysSummary() {
    final weekDays = [
      S.of(context).monday,
      S.of(context).tuesday,
      S.of(context).wednesday,
      S.of(context).thursday,
      S.of(context).friday,
      S.of(context).saturday,
      S.of(context).sunday,
    ];
    List<String> selected = [];
    for (int i = 0; i < _selectedWeekDays.length; i++) {
      if (_selectedWeekDays[i]) {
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
        padding: EdgeInsets.only(bottom: 16, left: 16, right: 16, top: 16),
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
            Text(_getSummaryText(), style: theme.textTheme.titleSmall),
            const SizedBox(height: 16),
            _buildOptions(theme),
            if (_settings.repeatType != RepeatType.none) ...[
              const SizedBox(height: 16),
              Text(
                S.of(context).durationRepeat,
                style: theme.textTheme.titleMedium,
              ),
              _buildDurationOptions(theme),
            ],
            const SizedBox(height: 16),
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
          _buildRadioTile(theme, S.of(context).noRepeatLabel, RepeatType.none),
          _buildRadioTile(theme, S.of(context).repeatDaily, RepeatType.daily),
          if (_settings.repeatType == RepeatType.daily)
            _buildIntervalEditor(theme, S.of(context).repeatDailyInterval),
          _buildRadioTile(theme, S.of(context).repeatWeekly, RepeatType.weekly),
          if (_settings.repeatType == RepeatType.weekly) ...[
            _buildIntervalEditor(theme, S.of(context).repeatWeeklyInterval),
            _buildWeekDaySelector(theme),
          ],
          _buildRadioTile(
            theme,
            S.of(context).repeatMonthly,
            RepeatType.monthly,
          ),
          if (_settings.repeatType == RepeatType.monthly)
            _buildIntervalEditor(theme, S.of(context).repeatMonthlyInterval),
          _buildRadioTile(theme, S.of(context).repeatYearly, RepeatType.yearly),
          if (_settings.repeatType == RepeatType.yearly)
            _buildIntervalEditor(theme, S.of(context).repeatYearlyInterval),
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
          _updateAndNotify();
        });
      },
      activeColor: theme.colorScheme.primary,
    );
  }

  Widget _buildIntervalEditor(
    ThemeData theme,
    String Function(int count) localizedInterval,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Text(S.of(context).every(_settings.interval)),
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
                  _updateAndNotify();
                });
              },
              decoration: InputDecoration(
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(localizedInterval(_settings.interval)),
        ],
      ),
    );
  }

  Widget _buildWeekDaySelector(ThemeData theme) {
    final weekDays = [
      S.of(context).mondayOneLetter,
      S.of(context).tuesdayOneLetter,
      S.of(context).wednesdayOneLetter,
      S.of(context).thursdayOneLetter,
      S.of(context).fridayOneLetter,
      S.of(context).saturdayOneLetter,
      S.of(context).sundayOneLetter,
    ];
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
            _updateAndNotify();
          });
        },
        borderRadius: BorderRadius.circular(8),
        selectedColor: theme.colorScheme.onPrimary,
        fillColor: theme.colorScheme.primary,
        constraints: const BoxConstraints(minHeight: 32.0, minWidth: 32.0),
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
            title: Text(S.of(context).infinity),
            value: EndCondition.forever,
            groupValue: _settings.endCondition,
            onChanged: (val) => setState(() {
              _settings.endCondition = val!;
              _updateAndNotify();
            }),
          ),
          RadioListTile<EndCondition>(
            title: Text(S.of(context).specifiedTimes),
            value: EndCondition.count,
            groupValue: _settings.endCondition,
            onChanged: (val) {
              setState(() {
                _settings.endCondition = val!;
                if (_settings.endCount == null || _settings.endCount! < 2) {
                  _settings.endCount = 2;
                }
                _updateAndNotify();
              });
            },
          ),
          if (_settings.endCondition == EndCondition.count)
            Padding(
              padding: const EdgeInsets.only(left: 70, right: 16, bottom: 16),
              child: TextFormField(
                initialValue: ((_settings.endCount ?? 2) - 1).toString(),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: S.of(context).repeatTimes,
                ),
                onChanged: (val) {
                  setState(() {
                    final repeatCount = int.tryParse(val);
                    if (repeatCount != null && repeatCount >= 1) {
                      _settings.endCount = repeatCount + 1;
                    } else {
                      _settings.endCount = 2;
                    }
                    _updateAndNotify();
                  });
                },
              ),
            ),
          RadioListTile<EndCondition>(
            title: Text(S.of(context).until),
            value: EndCondition.date,
            groupValue: _settings.endCondition,
            onChanged: (val) {
              setState(() {
                _settings.endCondition = val!;
                _settings.endDate ??= widget.eventStartDate.add(
                  const Duration(days: 1),
                );
                _updateAndNotify();
              });
            },
          ),
          if (_settings.endCondition == EndCondition.date)
            Padding(
              padding: const EdgeInsets.only(left: 70, right: 16, bottom: 16),
              child: InkWell(
                onTap: () async {
                  final pickedDate = await showStyledDatePicker(
                    context: context,
                    initialDate:
                        _settings.endDate ??
                        widget.eventStartDate.add(const Duration(days: 1)),
                    firstDate: widget.eventStartDate.add(
                      const Duration(days: 1),
                    ),
                    lastDate: DateTime(2101),
                  );
                  if (pickedDate != null) {
                    setState(() {
                      _settings.endDate = pickedDate;
                      _updateAndNotify();
                    });
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(labelText: S.of(context).endDate),
                  child: Text(
                    _settings.endDate != null
                        ? DateFormat.yMMMd('en').format(_settings.endDate!)
                        : S.of(context).chooseDate,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
