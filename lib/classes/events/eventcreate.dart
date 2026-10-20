import 'dart:async';

import 'package:abtmanager/classes/events/event.dart';
import 'package:abtmanager/classes/repeat_settings.dart';
import 'package:abtmanager/generated/l10n.dart';
import 'package:abtmanager/services/image_utils.dart';
import 'package:abtmanager/widgets/color_picker.dart';
import 'package:abtmanager/widgets/event_repeat.dart';
import 'package:abtmanager/widgets/notif_dialog.dart';
import 'package:abtmanager/widgets/date_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CreateEventPage extends StatefulWidget {
  final DateTime selectedDate;
  final Function(Event) onEventCreated;

  const CreateEventPage({
    super.key,
    required this.selectedDate,
    required this.onEventCreated,
  });

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  final _titleController = TextEditingController();
  late DateTime _selectedDate;
  late DateTime _startTime;
  DateTime? _endTime;
  String _selectedNotification = 'За 10 минут';
  int _customNotificationValue = 10;
  String _customNotificationType = 'минут';
  bool _enableNotifications = true;
  RepeatSettings _repeatSettings = RepeatSettings();
  late final locale = Localizations.localeOf(context).languageCode;

  late Color _selectedColor;
  List<Color> _colorOptions = [];
  int _nextReplacementIndex = 0;
  String? _backgroundImagePath;

  late final DateFormat _timeFormatter = DateFormat.Hm(locale);

  static const String _colorPaletteKey = 'event_slot_palette';
  static const String _colorIndexKey = 'event_slot_index';

  final List<Color> _defaultColors = [
    Colors.blue,
    Colors.pink,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.red,
  ];

  @override
  void initState() {
    super.initState();
    _loadState();

    _selectedDate = widget.selectedDate;
    final now = DateTime.now();
    _startTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      now.hour,
      now.minute,
    );
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();

    _nextReplacementIndex = prefs.getInt(_colorIndexKey) ?? 0;
    final colorStrings = prefs.getStringList(_colorPaletteKey);

    if (mounted) {
      setState(() {
        if (colorStrings != null && colorStrings.isNotEmpty) {
          _colorOptions = colorStrings.map((s) => Color(int.parse(s))).toList();
        } else {
          _colorOptions = List.from(_defaultColors);
        }
        _selectedColor = _colorOptions.first;
      });
    }
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    final colorStrings = _colorOptions
        .map((c) => c.toARGB32().toString())
        .toList();
    await prefs.setStringList(_colorPaletteKey, colorStrings);
    await prefs.setInt(_colorIndexKey, _nextReplacementIndex);
  }

  void _replaceColorInSlot(Color color) {
    if (_colorOptions.any((c) => c.toARGB32() == color.toARGB32())) {
      setState(() {
        _selectedColor = color;
      });
      return;
    }
    setState(() {
      for (int i = _colorOptions.length - 1; i > 0; i--) {
        _colorOptions[i] = _colorOptions[i - 1];
      }
      _colorOptions[0] = color;
      _selectedColor = color;
    });
    _saveState();
  }

  void _resetPalette() {
    setState(() {
      _colorOptions = List.from(_defaultColors);
      _nextReplacementIndex = 0;
      _selectedColor = _colorOptions.first;
    });
    _saveState();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final String? path = await ImageUtils.pickAndResizeImage(
      context: context,
      maxWidth: 900,
      quality: 85,
    );
    if (path != null) {
      setState(() {
        _backgroundImagePath = path;
      });
      if (mounted) {
        await ImageUtils.precacheFileImage(context, path, targetWidth: 900);
      }
    }
  }

  void _createEvent() async {
    if (_titleController.text.isNotEmpty) {
      if (_endTime != null && _endTime!.isBefore(_startTime)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(S.of(context).endTimeCondition)));
        return;
      }

      final event = Event(
        date: _selectedDate,
        title: _titleController.text,
        time: _startTime,
        endTime: _endTime,
        notificationSetting: _enableNotifications ? _selectedNotification : '',
        repeatSettings: _repeatSettings,
        color: _selectedColor.toARGB32(),
        backgroundImagePath: _backgroundImagePath,
      );

      widget.onEventCreated(event);
      Navigator.of(context).pop();
    }
  }

  void _pickDate() async {
    final DateTime? picked = await showStyledDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _startTime = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          _startTime.hour,
          _startTime.minute,
        );
      });
    }
  }

  void _showTimePicker({required bool isStartTime}) {
    final initialTime = isStartTime
        ? _startTime
        : (_endTime ?? _startTime.add(const Duration(hours: 1)));

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        DateTime tempTime = initialTime;
        final hourController = FixedExtentScrollController(
          initialItem: initialTime.hour,
        );
        final minuteController = FixedExtentScrollController(
          initialItem: initialTime.minute,
        );

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                width: 340,
                decoration: BoxDecoration(
                  color:
                      Theme.of(context).dialogTheme.backgroundColor ??
                      Theme.of(context).colorScheme.surface,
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
                              isStartTime
                                  ? Icons.schedule_outlined
                                  : Icons.schedule_outlined,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  S.of(context).selectTime,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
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
                                  boxShadow: [
                                    BoxShadow(
                                      color: Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 220,
                            child: Row(
                              children: [
                                Expanded(
                                  child: ListWheelScrollView.useDelegate(
                                    controller: hourController,
                                    itemExtent: 60,
                                    useMagnifier: true,
                                    magnification: 1.3,
                                    diameterRatio: 1.8,
                                    physics: const FixedExtentScrollPhysics(),
                                    onSelectedItemChanged: (index) {
                                      HapticFeedback.selectionClick();
                                      setDialogState(() {
                                        tempTime = DateTime(
                                          tempTime.year,
                                          tempTime.month,
                                          tempTime.day,
                                          index,
                                          tempTime.minute,
                                        );
                                      });
                                    },
                                    childDelegate: ListWheelChildLoopingListDelegate(
                                      children: List.generate(24, (index) {
                                        final hour = index.toString().padLeft(
                                          2,
                                          '0',
                                        );
                                        final isSelected =
                                            index == tempTime.hour;

                                        return AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          curve: Curves.easeOut,
                                          child: Center(
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: isSelected
                                                  ? BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    )
                                                  : null,
                                              child: Text(
                                                hour,
                                                style: TextStyle(
                                                  fontSize: isSelected
                                                      ? 26
                                                      : 22,
                                                  fontWeight: isSelected
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 50,
                                  child: Center(
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        ':',
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ListWheelScrollView.useDelegate(
                                    controller: minuteController,
                                    itemExtent: 60,
                                    useMagnifier: true,
                                    magnification: 1.3,
                                    diameterRatio: 1.8,
                                    physics: const FixedExtentScrollPhysics(),
                                    onSelectedItemChanged: (index) {
                                      HapticFeedback.selectionClick();
                                      setDialogState(() {
                                        tempTime = DateTime(
                                          tempTime.year,
                                          tempTime.month,
                                          tempTime.day,
                                          tempTime.hour,
                                          index,
                                        );
                                      });
                                    },
                                    childDelegate: ListWheelChildLoopingListDelegate(
                                      children: List.generate(60, (index) {
                                        final minute = index.toString().padLeft(
                                          2,
                                          '0',
                                        );
                                        final isSelected =
                                            index == tempTime.minute;

                                        return AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 200,
                                          ),
                                          curve: Curves.easeOut,
                                          child: Center(
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: isSelected
                                                  ? BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    )
                                                  : null,
                                              child: Text(
                                                minute,
                                                style: TextStyle(
                                                  fontSize: isSelected
                                                      ? 26
                                                      : 22,
                                                  fontWeight: isSelected
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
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
                                  if (isStartTime) {
                                    _startTime = tempTime;
                                    if (_endTime != null &&
                                        _endTime!.isBefore(_startTime)) {
                                      _endTime = _startTime.add(
                                        const Duration(hours: 1),
                                      );
                                    }
                                  } else {
                                    _endTime = tempTime;
                                  }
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

  void _showNotificationPicker() {
    showNotificationSettingsDialog(
      context,
      initialSettings: NotificationSettingsData(
        isEnabled: _enableNotifications,
        selection: _selectedNotification,
        customValue: _customNotificationValue,
        customType: _customNotificationType,
      ),
      onSettingsChanged: (newSettings) {
        setState(() {
          _enableNotifications = newSettings.isEnabled;
          _selectedNotification = newSettings.selection;
          _customNotificationValue = newSettings.customValue;
          _customNotificationType = newSettings.customType;
        });
      },
    );
  }

  void _showRepeatSettingsDialog() {
    final tempEvent = Event(
      title: '',
      date: _selectedDate,
      repeatSettings: _repeatSettings,
      time: _startTime,
      endTime: _endTime,
    );
    showRepeatSettingsDialog(context, tempEvent, (newSettings) {
      setState(() {
        _repeatSettings = newSettings;
      });
    });
  }

  void _pickCustomColor() async {
    final Color? pickedColor = await showColorSelectionDialog(
      context,
      initialColor: _selectedColor,
    );
    if (pickedColor != null) {
      _replaceColorInSlot(pickedColor);
    }
  }

  // ---------- Оформление ----------

  static const Color _heroInk = Color(0xFF221C17);

  /// Цвет шапки: глубокий оттенок выбранного цвета события, чтобы белый текст читался.
  Color _heroColor() {
    final hsl = HSLColor.fromColor(_selectedColor);
    return hsl
        .withSaturation(hsl.saturation.clamp(0.0, 0.7))
        .withLightness(hsl.lightness.clamp(0.0, 0.32))
        .toColor();
  }

  TextStyle _ui(
    double size,
    FontWeight weight,
    Color color, {
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  TextStyle _display(
    double size,
    FontWeight weight,
    Color color, {
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.unbounded(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  String _repeatLabel(BuildContext context) {
    switch (_repeatSettings.repeatType) {
      case RepeatType.none:
        return S.of(context).noRepeatLabel;
      case RepeatType.daily:
        return S.of(context).repeatDaily;
      case RepeatType.weekly:
        return S.of(context).repeatWeekly;
      case RepeatType.monthly:
        return S.of(context).repeatMonthly;
      case RepeatType.yearly:
        return S.of(context).repeatYearly;
    }
  }

  Widget _heroCaption(String text) {
    return Text(
      text.toUpperCase(),
      style: _ui(
        10,
        FontWeight.w800,
        Colors.white.withValues(alpha: 0.75),
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _timeButton({
    required String caption,
    required String time,
    required String tooltip,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _heroCaption(caption),
                        const SizedBox(height: 2),
                        Text(
                          time,
                          style: _display(18, FontWeight.w500, Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeRange(BuildContext context) {
    final Widget end = _endTime != null
        ? _timeButton(
            caption: S.of(context).endTime,
            time: _timeFormatter.format(_endTime!),
            tooltip: S.of(context).selectTime,
            onTap: () => _showTimePicker(isStartTime: false),
            trailing: IconButton(
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
              icon: const Icon(Icons.close_rounded, size: 18),
              color: Colors.white.withValues(alpha: 0.8),
              onPressed: () => setState(() => _endTime = null),
            ),
          )
        : Tooltip(
            message: S.of(context).selectTime,
            child: CustomPaint(
              painter: _DashedBorderPainter(
                color: Colors.white.withValues(alpha: 0.45),
                radius: 16,
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _showTimePicker(isStartTime: false),
                  child: SizedBox(
                    height: 56,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            S.of(context).endTime,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _ui(15, FontWeight.w800, Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );

    return Row(
      children: [
        Expanded(
          child: _timeButton(
            caption: S.of(context).time,
            time: _timeFormatter.format(_startTime),
            tooltip: S.of(context).selectTime,
            onTap: () => _showTimePicker(isStartTime: true),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(
            Icons.arrow_forward_rounded,
            size: 18,
            color: Colors.white.withValues(alpha: 0.75),
          ),
        ),
        Expanded(child: end),
      ],
    );
  }

  Widget _settingTile({
    required bool active,
    required IconData icon,
    required String label,
    String? sublabel,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    final background = active
        ? Colors.white
        : Colors.white.withValues(alpha: 0.14);
    final foreground = active ? _heroInk : Colors.white;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: foreground),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            label,
                            maxLines: 1,
                            style: _ui(13, FontWeight.w800, foreground),
                          ),
                        ),
                        if (sublabel != null)
                          Text(
                            sublabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _ui(
                              11,
                              FontWeight.w700,
                              foreground.withValues(alpha: 0.75),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context, Color hero) {
    final smallCaps = _ui(
      11,
      FontWeight.w800,
      Colors.white.withValues(alpha: 0.82),
      letterSpacing: 1.5,
    );

    return Container(
      decoration: BoxDecoration(
        color: hero,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      padding: EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top, 8, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 60,
            child: Row(
              children: [
                Tooltip(
                  message: MaterialLocalizations.of(context).backButtonTooltip,
                  child: Material(
                    type: MaterialType.transparency,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        S.of(context).addEvent.toUpperCase(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _ui(
                          13,
                          FontWeight.w800,
                          Colors.white.withValues(alpha: 0.85),
                          letterSpacing: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Линия под заголовком шапки, как под «Профиль».
                      Container(
                        width: 100,
                        height: 3,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColorLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 44),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Semantics(
                    button: true,
                    label: S.of(context).dateAndTime,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _pickDate,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _selectedDate.day.toString(),
                            style: _display(
                              64,
                              FontWeight.w700,
                              Colors.white,
                              height: 0.85,
                              letterSpacing: -3.2,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  DateFormat(
                                    'EEEE',
                                    locale,
                                  ).format(_selectedDate).toUpperCase(),
                                  style: smallCaps,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      DateFormat(
                                        'LLLL y',
                                        locale,
                                      ).format(_selectedDate).toUpperCase(),
                                      style: smallCaps,
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 14,
                                      color: Colors.white.withValues(
                                        alpha: 0.82,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _buildTimeRange(context),
                const SizedBox(height: 18),
                Text(
                  S.of(context).event.toUpperCase(),
                  style: _ui(
                    11,
                    FontWeight.w800,
                    Colors.white.withValues(alpha: 0.75),
                    letterSpacing: 1.3,
                  ),
                ),
                TextField(
                  controller: _titleController,
                  onChanged: (_) => setState(() {}),
                  cursorColor: Colors.white,
                  textCapitalization: TextCapitalization.sentences,
                  style: _ui(24, FontWeight.w800, Colors.white),
                  decoration: InputDecoration(
                    hintText: S.of(context).eventName,
                    hintStyle: _ui(
                      24,
                      FontWeight.w800,
                      Colors.white.withValues(alpha: 0.6),
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.only(top: 8, bottom: 8),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(
                        color: Colors.white.withValues(
                          alpha: _titleController.text.isEmpty ? 0.35 : 1,
                        ),
                        width: 2,
                      ),
                    ),
                    focusedBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.white, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _settingTile(
                          active: _repeatSettings.repeatType != RepeatType.none,
                          icon: Icons.repeat_rounded,
                          label: S.of(context).repeat,
                          sublabel: _repeatLabel(context),
                          tooltip: S.of(context).repeatSettings,
                          onTap: _showRepeatSettingsDialog,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _settingTile(
                          active: _enableNotifications,
                          icon: _enableNotifications
                              ? Icons.notifications_active_outlined
                              : Icons.notifications_off_outlined,
                          label: S.of(context).notification,
                          sublabel: _enableNotifications
                              ? _selectedNotification
                              : null,
                          tooltip: S.of(context).notificationSettings,
                          onTap: _showNotificationPicker,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, _EventPalette p) {
    final disabled = _titleController.text.isEmpty;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: ElevatedButton.icon(
          onPressed: disabled ? null : _createEvent,
          icon: const Icon(Icons.add_rounded, size: 22),
          label: Text(S.of(context).createEventButton),
          style: ElevatedButton.styleFrom(
            backgroundColor: p.actionBackground,
            foregroundColor: p.actionForeground,
            disabledBackgroundColor: p.track,
            disabledForegroundColor: p.muted,
            elevation: disabled ? 0 : 8,
            shadowColor: Colors.black.withValues(alpha: 0.35),
            minimumSize: const Size(double.infinity, 60),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            textStyle: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_colorOptions.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final p = _EventPalette.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: p.background,
        body: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHero(context, _heroColor()),
              // Блок выбора дизайна — без изменений.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildColorPicker(),
                    const SizedBox(height: 8),
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.image_outlined),
                        title: Text(
                          _backgroundImagePath == null
                              ? S.of(context).selectBackgroundImage
                              : S.of(context).imageSelected,
                        ),
                        subtitle: _backgroundImagePath != null
                            ? Text(
                                _backgroundImagePath!.split('/').last,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              )
                            : null,
                        trailing: _backgroundImagePath != null
                            ? IconButton(
                                icon: const Icon(
                                  Icons.clear,
                                  color: Colors.red,
                                ),
                                onPressed: () =>
                                    setState(() => _backgroundImagePath = null),
                              )
                            : null,
                        onTap: _pickImage,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomBar(context, p),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required bool isPrimary,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onPressed();
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isPrimary
                ? Theme.of(context).primaryColor.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isPrimary
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey.shade400,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isPrimary
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade600,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: isPrimary
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildColorPicker() {
    if (_colorOptions.isEmpty) {
      return const SizedBox.shrink();
    }
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.palette,
                        color: Theme.of(context).colorScheme.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      S.of(context).design,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey.shade800.withValues(alpha: 0.3)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _colorOptions.asMap().entries.map((entry) {
                  final index = entry.key;
                  final color = entry.value;
                  final isSelected =
                      _selectedColor.toARGB32() == color.toARGB32();
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedColor = color);
                      HapticFeedback.selectionClick();
                    },
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200 + (index * 50)),
                      curve: Curves.elasticOut,
                      width: isSelected ? 44 : 36,
                      height: isSelected ? 44 : 36,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(
                                color:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                                width: 2,
                              )
                            : null,
                      ),
                      child: AnimatedScale(
                        scale: isSelected ? 1.0 : 0.8,
                        duration: const Duration(milliseconds: 200),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildActionButton(
                  icon: Icons.add,
                  label: S.of(context).custom,
                  onPressed: _pickCustomColor,
                  isPrimary: true,
                ),
                const SizedBox(width: 16),
                _buildActionButton(
                  icon: Icons.refresh,
                  label: S.of(context).reset,
                  onPressed: _resetPalette,
                  isPrimary: false,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Цвета страницы создания события для светлой и тёмной темы.
class _EventPalette {
  const _EventPalette({
    required this.background,
    required this.track,
    required this.muted,
    required this.actionBackground,
    required this.actionForeground,
  });

  final Color background;
  final Color track;
  final Color muted;
  final Color actionBackground;
  final Color actionForeground;

  factory _EventPalette.of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (theme.brightness == Brightness.dark) {
      return _EventPalette(
        background: theme.scaffoldBackgroundColor,
        track: scheme.surfaceContainerHighest,
        muted: scheme.onSurfaceVariant,
        actionBackground: scheme.inverseSurface,
        actionForeground: scheme.onInverseSurface,
      );
    }
    return _EventPalette(
      background: theme.scaffoldBackgroundColor,
      track: const Color(0xFFE2D9CD),
      muted: const Color(0xFF6F6357),
      actionBackground: const Color(0xFF221C17),
      actionForeground: Colors.white,
    );
  }
}

/// Пунктирная рамка (кнопка «Конец», пока время окончания не выбрано).
class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, this.radius = 18});

  final Color color;
  final double radius;
  static const double _strokeWidth = 2;
  static const double _dash = 6;
  static const double _gap = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(_strokeWidth / 2);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + _dash), paint);
        distance += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
