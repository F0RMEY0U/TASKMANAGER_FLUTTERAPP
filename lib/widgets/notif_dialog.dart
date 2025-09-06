import 'package:flutter/material.dart';
import '../classes/notif_time_picker.dart';
import '../generated/l10n.dart';
import '../notifications/notifications.dart';

class NotificationSettingsData {
  final bool isEnabled;
  final String selection;
  final int customValue;
  final String customType;

  NotificationSettingsData({
    required this.isEnabled,
    required this.selection,
    required this.customValue,
    required this.customType,
  });
}

void showNotificationSettingsDialog(
    BuildContext context, {
      required NotificationSettingsData initialSettings,
      required Function(NotificationSettingsData) onSettingsChanged,
    }) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return NotificationSettingsDialog(
        initialSettings: initialSettings,
        onSettingsChanged: onSettingsChanged,
      );
    },
  );
}

class NotificationSettingsDialog extends StatefulWidget {
  final NotificationSettingsData initialSettings;
  final Function(NotificationSettingsData) onSettingsChanged;

  const NotificationSettingsDialog({
    super.key,
    required this.initialSettings,
    required this.onSettingsChanged,
  });

  @override
  State<NotificationSettingsDialog> createState() => _NotificationSettingsDialogState();
}

class _NotificationSettingsDialogState extends State<NotificationSettingsDialog> {
  late bool _enableNotifications;
  late String _selectedNotification;
  late int _customNotificationValue;
  late String _customNotificationType;

  @override
  void initState() {
    super.initState();
    _enableNotifications = widget.initialSettings.isEnabled;
    _selectedNotification = widget.initialSettings.selection;
    _customNotificationValue = widget.initialSettings.customValue;
    _customNotificationType = widget.initialSettings.customType;
  }

  void _updateAndNotify() {
    final newSettings = NotificationSettingsData(
      isEnabled: _enableNotifications,
      selection: _selectedNotification,
      customValue: _customNotificationValue,
      customType: _customNotificationType,
    );
    widget.onSettingsChanged(newSettings);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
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
            // TRANSLATED
            Text(S.of(context).notificationSettings, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 16),
            Card(
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(S.of(context).turnOnNotifications),
                    value: _enableNotifications,
                    onChanged: (value) {
                      setState(() {
                        _enableNotifications = value;
                        _updateAndNotify();
                      });
                    },
                  ),
                  if (_enableNotifications) ...[
                    const Divider(height: 1),
                    _buildRadioTile(theme, S.of(context).fifteen_min, 'За 15 минут'),
                    _buildRadioTile(theme, S.of(context).thirty_min, 'За 30 минут'),
                    _buildRadioTile(theme, S.of(context).one_hour, 'За 1 час'),
                    _buildRadioTile(theme, S.of(context).one_day, 'За 1 день'),
                    ListTile(
                      title: Text(S.of(context).custom),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _showCustomNotificationPicker,
                    ),
                  ]
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(S.of(context).done),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioTile(ThemeData theme, String title, String value) {
    return RadioListTile<String>(
      title: Text(title),
      value: value,
      groupValue: _selectedNotification,
      onChanged: (newValue) {
        if (newValue != null) {
          setState(() {
            _selectedNotification = newValue;
            _updateAndNotify();
          });
        }
      },
      activeColor: theme.colorScheme.primary,
    );
  }

  void _showCustomNotificationPicker() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        int tempValue = _customNotificationValue;
        String tempType = _customNotificationType;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            final valueController = FixedExtentScrollController(initialItem: tempValue - 1);
            final typeController = FixedExtentScrollController(
              initialItem: ['минут', 'часов', 'дней', 'недель'].indexOf(tempType),
            );

            return AlertDialog(
              contentPadding: EdgeInsets.only(),
              content: SizedBox(
                width: 300,
                height: 300,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 2,
                      child: ListWheelScrollView.useDelegate(
                        controller: valueController,
                        itemExtent: 50,
                        useMagnifier: true,
                        magnification: 1.5,
                        onSelectedItemChanged: (index) {
                          setDialogState(() {
                            tempValue = (index % (LocalNotifications.maxNotificationValues[tempType] ?? 60)) + 1;
                          });
                        },
                        childDelegate: ListWheelChildLoopingListDelegate(
                          children: List.generate(
                            LocalNotifications.maxNotificationValues[tempType] ?? 60,
                                (index) => Center(child: Text('${index + 1}', style: const TextStyle(fontSize: 20))),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: NotificationTypePicker(
                        controller: typeController,
                        initialType: tempType,
                        onTypeChanged: (newType) {
                          setDialogState(() {
                            final maxValueForNewType = LocalNotifications.maxNotificationValues[newType] ?? 60;
                            if (tempValue > maxValueForNewType) {
                              tempValue = maxValueForNewType;
                              valueController.jumpToItem(tempValue - 1);
                            }
                            tempType = newType;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                // TRANSLATED
                TextButton(onPressed: () => Navigator.pop(context), child: Text(S.of(context).cancel)),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _customNotificationValue = tempValue;
                      _customNotificationType = tempType;
                      _selectedNotification = 'За $tempValue $tempType';
                      _updateAndNotify();
                    });
                    Navigator.pop(context);
                  },
                  child: Text(S.of(context).done),
                ),
              ],
            );
          },
        );
      },
    );
  }
}