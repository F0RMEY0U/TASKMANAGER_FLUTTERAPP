import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  State<NotificationSettingsDialog> createState() =>
      _NotificationSettingsDialogState();
}

class _NotificationSettingsDialogState
    extends State<NotificationSettingsDialog> {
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
            Text(
              S.of(context).notificationSettings,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Card(
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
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
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                          return SizeTransition(
                            sizeFactor: CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeInOutCubic,
                            ),
                            axisAlignment: -1.0,
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                    child: _enableNotifications
                        ? Column(
                            key: const ValueKey(
                              'notification-settings-content',
                            ),
                            children: [
                              const Divider(height: 1),
                              _buildRadioTile(
                                theme,
                                S.of(context).fifteen_min,
                                'За 15 минут',
                              ),
                              _buildRadioTile(
                                theme,
                                S.of(context).thirty_min,
                                'За 30 минут',
                              ),
                              _buildRadioTile(
                                theme,
                                S.of(context).one_hour,
                                'За 1 час',
                              ),
                              _buildRadioTile(
                                theme,
                                S.of(context).one_day,
                                'За 1 день',
                              ),
                              ListTile(
                                title: Text(S.of(context).custom),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: _showCustomNotificationPicker,
                              ),
                            ],
                          )
                        : const SizedBox.shrink(key: ValueKey('empty')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
    int tempValue = _customNotificationValue;
    String tempType = _customNotificationType;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        final valueController = FixedExtentScrollController(
          initialItem: tempValue - 1,
        );
        final typeController = FixedExtentScrollController(
          initialItem: ['минут', 'часов', 'дней', 'недель'].indexOf(tempType),
        );

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                width: 340,
                decoration: BoxDecoration(
                  color: Theme.of(context).dialogBackgroundColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(
                              context,
                            ).primaryColor.withValues(alpha: 0.1),
                            Theme.of(
                              context,
                            ).primaryColor.withValues(alpha: 0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(24),
                          topRight: Radius.circular(24),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.notifications_active_outlined,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              S.of(context).notificationSettings,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 32,
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Center(
                              child: Container(
                                height: 60,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.08),
                                      Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.12),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Theme.of(
                                      context,
                                    ).primaryColor.withValues(alpha: 0.2),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 220,
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: ListWheelScrollView.useDelegate(
                                    controller: valueController,
                                    itemExtent: 60,
                                    useMagnifier: true,
                                    magnification: 1.3,
                                    diameterRatio: 1.8,
                                    physics: const FixedExtentScrollPhysics(),
                                    onSelectedItemChanged: (index) {
                                      HapticFeedback.selectionClick();
                                      setDialogState(() {
                                        tempValue =
                                            (index %
                                                (LocalNotifications
                                                        .maxNotificationValues[tempType] ??
                                                    60)) +
                                            1;
                                      });
                                    },
                                    childDelegate:
                                        ListWheelChildLoopingListDelegate(
                                          children: List.generate(
                                            LocalNotifications
                                                    .maxNotificationValues[tempType] ??
                                                60,
                                            (index) {
                                              final value = index + 1;
                                              final isSelected =
                                                  value == tempValue;
                                              return Center(
                                                child: Text(
                                                  '$value',
                                                  style: TextStyle(
                                                    fontSize: isSelected
                                                        ? 26
                                                        : 22,
                                                    fontWeight: isSelected
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                  ),
                                                ),
                                              );
                                            },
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
                                      HapticFeedback.selectionClick();
                                      setDialogState(() {
                                        final maxValueForNewType =
                                            LocalNotifications
                                                .maxNotificationValues[newType] ??
                                            60;
                                        if (tempValue > maxValueForNewType) {
                                          tempValue = maxValueForNewType;
                                          valueController.jumpToItem(
                                            tempValue - 1,
                                          );
                                        }
                                        tempType = newType;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              Navigator.pop(context);
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: Theme.of(
                                    context,
                                  ).dividerColor.withValues(alpha: 0.3),
                                ),
                              ),
                            ),
                            child: Text(
                              S.of(context).cancel,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color
                                    ?.withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(context).primaryColor,
                                  Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.8),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                setState(() {
                                  _customNotificationValue = tempValue;
                                  _customNotificationType = tempType;
                                  _selectedNotification =
                                      'За $tempValue $tempType';
                                  _updateAndNotify();
                                });
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_rounded,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    S.of(context).done,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
