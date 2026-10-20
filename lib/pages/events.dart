import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:abtmanager/widgets/date_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../classes/events/event.dart';
import '../classes/events/eventcreate.dart';
import '../classes/events/eventmanager.dart';
import '../classes/notif_strings.dart';
import '../classes/repeat_settings.dart';
import '../generated/l10n.dart';
import '../services/image_utils.dart';
import '../widgets/color_picker.dart';
import '../widgets/events_sidebar.dart';
import '../widgets/notif_dialog.dart';

class DateSelector extends StatefulWidget {
  final DateTime selectedDate;
  final Set<int> eventDateKeys;
  final Function(DateTime) onDateSelected;

  const DateSelector({
    super.key,
    required this.selectedDate,
    required this.eventDateKeys,
    required this.onDateSelected,
  });

  @override
  State<DateSelector> createState() => _DateSelectorState();
}

class _DateSelectorState extends State<DateSelector> {
  static const double _itemExtent = 72.0;
  static const int _visibleDays = 100;
  static const int _daysBeforeSelected = 50;
  final ScrollController _scrollController = ScrollController();
  late DateTime _rangeStartDate;
  late List<DateTime> _eventDates;

  @override
  void initState() {
    super.initState();
    _rangeStartDate = _calculateRangeStart(widget.selectedDate);
    _refreshEventDates();
    _scheduleScrollToSelectedDate();
  }

  @override
  void didUpdateWidget(covariant DateSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.eventDateKeys, widget.eventDateKeys)) {
      _refreshEventDates();
    }
    if (!_isSameDay(oldWidget.selectedDate, widget.selectedDate)) {
      final selectedDate = _dateOnly(widget.selectedDate);
      if (!_isDateInRange(selectedDate)) {
        _rangeStartDate = _calculateRangeStart(selectedDate);
      }
      _scheduleScrollToSelectedDate();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  DateTime _calculateRangeStart(DateTime date) {
    final selectedDate = _dateOnly(date);
    return DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day - _daysBeforeSelected,
    );
  }

  bool _isDateInRange(DateTime date) {
    final selectedDate = _dateOnly(date);
    final rangeEndDate = _rangeStartDate.add(
      const Duration(days: _visibleDays - 1),
    );

    return !selectedDate.isBefore(_rangeStartDate) &&
        !selectedDate.isAfter(rangeEndDate);
  }

  List<DateTime> _buildEventDates() {
    return _eventDates;
  }

  void _refreshEventDates() {
    _eventDates =
        widget.eventDateKeys.map(DateTime.fromMillisecondsSinceEpoch).toList()
          ..sort((a, b) => a.compareTo(b));
  }

  List<DateTime> _buildSelectorDates() {
    return List.generate(
      _visibleDays,
      (index) => DateTime(
        _rangeStartDate.year,
        _rangeStartDate.month,
        _rangeStartDate.day + index,
      ),
    );
  }

  DateTime? _findPreviousEventDate() {
    final selectedDate = _dateOnly(widget.selectedDate);
    for (final date in _buildEventDates().reversed) {
      if (date.isBefore(selectedDate)) {
        return date;
      }
    }
    return null;
  }

  DateTime? _findNextEventDate() {
    final selectedDate = _dateOnly(widget.selectedDate);
    for (final date in _buildEventDates()) {
      if (date.isAfter(selectedDate)) {
        return date;
      }
    }
    return null;
  }

  void _selectDate(DateTime date) {
    widget.onDateSelected(_dateOnly(date));
  }

  void _scheduleScrollToSelectedDate() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }

      final dates = _buildSelectorDates();
      final selectedIndex = dates.indexWhere(
        (date) => _isSameDay(date, widget.selectedDate),
      );
      if (selectedIndex == -1) {
        return;
      }

      final viewportWidth = _scrollController.position.viewportDimension;
      final targetOffset =
          selectedIndex * _itemExtent - (viewportWidth - _itemExtent) / 2;
      final clampedOffset = targetOffset
          .clamp(0.0, _scrollController.position.maxScrollExtent)
          .toDouble();

      _scrollController.animateTo(
        clampedOffset,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final monthFormatter = DateFormat('MMMM', locale);
    final dayNameFormatter = DateFormat.E(locale);
    final dates = _buildSelectorDates();
    final selectedDate = _dateOnly(widget.selectedDate);
    final previousDate = _findPreviousEventDate();
    final nextDate = _findNextEventDate();
    final monthName = monthFormatter.format(selectedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
          child: Text(
            monthName.toUpperCase(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodySmall?.color,
              letterSpacing: 1.1,
            ),
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: previousDate == null
                  ? null
                  : () => _selectDate(previousDate),
            ),
            Expanded(
              child: SizedBox(
                height: 80,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final totalItemsWidth = dates.length * _itemExtent;
                    final horizontalPadding =
                        totalItemsWidth < constraints.maxWidth
                        ? (constraints.maxWidth - totalItemsWidth) / 2
                        : 0.0;

                    return ListView.builder(
                      controller: _scrollController,
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      itemCount: dates.length,
                      itemBuilder: (context, index) {
                        final date = dates[index];
                        final isSelected = _isSameDay(date, selectedDate);
                        final hasEvents = widget.eventDateKeys.contains(
                          _dateOnly(date).millisecondsSinceEpoch,
                        );
                        final dayName = dayNameFormatter.format(date);
                        final dayNumber = date.day.toString();

                        return GestureDetector(
                          onTap: () => _selectDate(date),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                            width: 60,
                            margin: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : Theme.of(
                                      context,
                                    ).colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? Theme.of(context).primaryColorLight
                                    : hasEvents
                                    ? Theme.of(context).primaryColor
                                    : Theme.of(
                                        context,
                                      ).colorScheme.outlineVariant,
                                width: hasEvents || isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  dayName.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  dayNumber,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: nextDate == null ? null : () => _selectDate(nextDate),
            ),
          ],
        ),
      ],
    );
  }
}

class EventPage extends StatefulWidget {
  final DateTime? selectedDate;
  final bool showBackButton;

  const EventPage({super.key, this.selectedDate, this.showBackButton = false});

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  late final notificationStrings = NotificationStrings.from(context);
  final EventManager _eventManager = EventManager();
  List<Event> _allEvents = [];
  List<Event> _filteredEvents = [];
  Set<int> _eventDateKeys = <int>{};
  DateTime _selectedDateForFilter = DateTime.now();

  StreamSubscription? _eventListenerSubscription;

  @override
  void initState() {
    super.initState();
    _selectedDateForFilter = _dateOnly(widget.selectedDate ?? DateTime.now());
    _loadAllEvents();
    _setupEventListener();
  }

  @override
  void didUpdateWidget(covariant EventPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final selectedDate = widget.selectedDate;
    if (selectedDate != null &&
        !_isSameDay(selectedDate, _selectedDateForFilter)) {
      _updateFilterDate(selectedDate);
    }
  }

  @override
  void dispose() {
    _eventListenerSubscription?.cancel();
    super.dispose();
  }

  void _loadAllEvents({bool rebuildEventIndex = true}) {
    final rangeStart = _dateOnly(
      _selectedDateForFilter.subtract(const Duration(days: 50)),
    );
    final rangeEnd = _dateOnly(
      _selectedDateForFilter.add(const Duration(days: 50)),
    ).subtract(const Duration(microseconds: 1));
    _allEvents = _eventManager.getEventsInRange(rangeStart, rangeEnd);
    if (rebuildEventIndex) {
      _eventDateKeys = _eventManager.getEventDateKeys();
    }
    _rebuildFilteredList();
  }

  void _setupEventListener() {
    _eventListenerSubscription = _eventManager.onChange.listen((_) {
      if (mounted) {
        setState(() {
          _loadAllEvents();
        });
      }
    });
  }

  void _rebuildFilteredList() {
    _filteredEvents = _allEvents
        .where((event) => _isSameDay(event.date, _selectedDateForFilter))
        .toList();
    _filteredEvents.sort((a, b) => a.time.compareTo(b.time));
  }

  void _updateFilterDate(DateTime date) {
    setState(() {
      _selectedDateForFilter = _dateOnly(date);
      _loadAllEvents(rebuildEventIndex: false);
    });
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AllEventsSidebar(
        onDateSelected: (date) {
          _updateFilterDate(date);
        },
      ),
      appBar: AppBar(
        leading: widget.showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              )
            : Builder(
                builder: (drawerContext) {
                  return IconButton(
                    icon: const Icon(Icons.menu_rounded),
                    onPressed: () => Scaffold.of(drawerContext).openDrawer(),
                  );
                },
              ),
        title: Column(
          children: [
            Text(
              S.of(context).events,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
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
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final DateTime? picked = await showStyledDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime(2101),
              );
              if (picked != null && context.mounted) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => CreateEventPage(
                      selectedDate: picked,
                      onEventCreated: (event) async {
                        await _eventManager.addEvent(
                          event,
                          strings: notificationStrings,
                        );
                      },
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          DateSelector(
            selectedDate: _selectedDateForFilter,
            eventDateKeys: _eventDateKeys,
            onDateSelected: _updateFilterDate,
          ),
          const Divider(height: 22),
          Expanded(
            child: _filteredEvents.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 100),
                      child: Text(
                        S.of(context).noEventsForToday,
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredEvents.length,
                    itemBuilder: (context, index) {
                      final event = _filteredEvents[index];
                      return _AnimatedEventCard(
                        key: ValueKey(event.id),
                        event: event,
                        onEventCompleted: (eventId) async {
                          await _eventManager.markEventCompleted(
                            eventId,
                            true,
                            strings: notificationStrings,
                          );
                        },
                        onEventDeleted: (eventId, deleteAll) async {
                          await _eventManager.deleteEvent(
                            eventId,
                            deleteAllSeries: deleteAll,
                            strings: notificationStrings,
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedEventCard extends StatefulWidget {
  final Event event;
  final Function(String)? onEventCompleted;
  final Future<void> Function(String, bool)? onEventDeleted;

  const _AnimatedEventCard({
    super.key,
    required this.event,
    this.onEventCompleted,
    this.onEventDeleted,
  });

  @override
  State<_AnimatedEventCard> createState() => _AnimatedEventCardState();
}

class _AnimatedEventCardState extends State<_AnimatedEventCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late final locale = Localizations.localeOf(context).languageCode;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _getTranslatedNotificationString(
    BuildContext context,
    String setting,
  ) {
    final s = S.of(context);

    if (setting.isEmpty) {
      return s.offNotifications;
    }

    switch (setting) {
      case 'За 15 минут':
        return s.fifteen_min;
      case 'За 30 минут':
        return s.thirty_min;
      case 'За 1 час':
        return s.one_hour;
      case 'За 1 день':
        return s.one_day;
    }
    final parts = setting.replaceFirst('За ', '').split(' ');
    if (parts.length == 2) {
      final value = int.tryParse(parts[0]);
      final russianUnit = parts[1];

      if (value != null) {
        final logicTypes = ['минут', 'часов', 'дней', 'недель'];

        final displayTypes = [
          s.notif_minutes,
          s.notif_hours,
          s.notif_days,
          s.notif_weeks,
        ];

        final index = logicTypes.indexOf(russianUnit);

        if (index != -1) {
          final translatedUnit = displayTypes[index];

          return S.of(context).translatedUnit(value, translatedUnit);
        }
      }
    }
    return setting;
  }

  void _changeColor() async {
    final Color? pickedColor = await showColorSelectionDialog(
      context,
      initialColor: Color(widget.event.color),
    );
    if (pickedColor != null && mounted) {
      await EventManager().updateEventDetails(widget.event.id, {
        'color': pickedColor.toARGB32(),
      });
    }
  }

  void _changeBackgroundImage() async {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(S.of(context).backgroundImage),
        actions: <CupertinoActionSheetAction>[
          CupertinoActionSheetAction(
            child: Text(S.of(context).newImage),
            onPressed: () async {
              Navigator.pop(context);
              final path = await ImageUtils.pickAndResizeImage(
                context: context,
              );
              if (path != null && mounted) {
                await EventManager().updateEventDetails(widget.event.id, {
                  'backgroundImagePath': path,
                });
              }
            },
          ),
          if (widget.event.backgroundImagePath != null &&
              widget.event.backgroundImagePath!.isNotEmpty)
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              child: Text(S.of(context).deleteImage),
              onPressed: () async {
                Navigator.pop(context);
                await EventManager().updateEventDetails(widget.event.id, {
                  'backgroundImagePath': null,
                });
              },
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: Text(S.of(context).cancel),
          onPressed: () => Navigator.pop(context),
        ),
      ),
    );
  }

  void _showNotificationPicker(Event event) {
    final notificationStrings = NotificationStrings.from(context);
    final currentSetting = event.notificationSetting;
    int tempValue = 10;
    String tempType = 'минут';

    if (currentSetting.isNotEmpty) {
      final predefined = [
        'За 15 минут',
        'За 30 минут',
        'За 1 час',
        'За 1 день',
      ];
      if (!predefined.contains(currentSetting)) {
        final parts = currentSetting.replaceFirst('За ', '').split(' ');
        if (parts.length == 2 && int.tryParse(parts[0]) != null) {
          tempValue = int.parse(parts[0]);
          tempType = parts[1];
        }
      }
    }

    showNotificationSettingsDialog(
      context,
      initialSettings: NotificationSettingsData(
        isEnabled: currentSetting.isNotEmpty,
        selection: currentSetting,
        customValue: tempValue,
        customType: tempType,
      ),
      onSettingsChanged: (newSettings) {
        final newNotificationSetting = newSettings.isEnabled
            ? newSettings.selection
            : '';
        EventManager().updateEventNotification(
          event.id,
          newNotificationSetting,
          strings: notificationStrings,
        );
      },
    );
  }

  void _showDeleteConfirmationDialog(
    BuildContext context,
    Event event, {
    VoidCallback? onDeleted,
  }) {
    final notificationStrings = NotificationStrings.from(context);
    final eventManager = EventManager();
    bool isRepeating =
        event.repeatSettings != null &&
        event.repeatSettings!.repeatType != RepeatType.none &&
        event.id.contains('_');
    bool deleteAllSeries = isRepeating;

    showCupertinoDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return CupertinoAlertDialog(
              title: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.trash_circle_fill,
                    color: CupertinoColors.destructiveRed,
                    size: 36,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    S.of(context).deleteEvent,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.label.resolveFrom(context),
                    ),
                  ),
                ],
              ),
              content: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        style: TextStyle(
                          fontSize: 15,
                          color: CupertinoColors.secondaryLabel.resolveFrom(
                            context,
                          ),
                        ),
                        children: [
                          TextSpan(text: S.of(context).confirmDeleteEvent),
                          if (event.title.isNotEmpty) ...[
                            const TextSpan(text: ' '),
                            TextSpan(
                              text: '"${event.title}"',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: CupertinoColors.label.resolveFrom(
                                  context,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (isRepeating) ...[
                      const SizedBox(height: 14),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setDialogState(() {
                            deleteAllSeries = !deleteAllSeries;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: deleteAllSeries
                                ? CupertinoColors.destructiveRed.withValues(
                                    alpha: 0.15,
                                  )
                                : CupertinoColors.systemGrey5.resolveFrom(
                                    context,
                                  ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 150),
                                child: Icon(
                                  deleteAllSeries
                                      ? CupertinoIcons.checkmark_square_fill
                                      : CupertinoIcons.square,
                                  key: ValueKey(deleteAllSeries),
                                  size: 20,
                                  color: deleteAllSeries
                                      ? CupertinoColors.destructiveRed
                                      : CupertinoColors.secondaryLabel
                                            .resolveFrom(context),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  S.of(context).deleteAllEvents,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: deleteAllSeries
                                        ? CupertinoColors.destructiveRed
                                        : CupertinoColors.label.resolveFrom(
                                            context,
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: <CupertinoDialogAction>[
                CupertinoDialogAction(
                  onPressed: () => Navigator.pop(context),
                  child: Text(S.of(context).cancel),
                ),
                CupertinoDialogAction(
                  isDestructiveAction: true,
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    eventManager.deleteEvent(
                      event.id,
                      deleteAllSeries: deleteAllSeries,
                      strings: notificationStrings,
                    );
                    Navigator.pop(context);
                    onDeleted?.call();
                  },
                  child: Text(
                    S.of(context).delete,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildStatusBadge({
    required String text,
    required Color backgroundColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final isCompleted = event.isCompleted;
    final hasImage =
        event.backgroundImagePath != null &&
        event.backgroundImagePath!.isNotEmpty;

    final onSurfaceColor = isCompleted
        ? Theme.of(context).colorScheme.onSurface.withAlpha(150)
        : Theme.of(context).colorScheme.onSurface;

    final cardBackgroundColor = isCompleted
        ? Theme.of(context).cardColor.withAlpha(180)
        : Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(180);

    final textColor = hasImage ? Colors.white : onSurfaceColor;
    final subTextColor = hasImage
        ? Colors.white.withAlpha(220)
        : onSurfaceColor.withAlpha(200);
    final secondaryIconColor = hasImage
        ? Colors.white
        : Theme.of(context).colorScheme.secondary;

    final now = DateTime.now();
    final bool hasStarted = now.isAfter(event.eventDateTime);
    final bool hasEnded = event.endTime != null && now.isAfter(event.endTime!);

    final DateFormat dateFormatter = DateFormat('dd MMM', locale);
    final eventColor = Color(event.color);

    return FadeTransition(
      opacity: _animation,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Tooltip(
          message: event.title,
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(220),
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(color: Colors.white, fontSize: 14),
          preferBelow: true,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  image: hasImage
                      ? DecorationImage(
                          image: ImageUtils.fileProvider(
                            event.backgroundImagePath,
                            targetWidth: 900,
                          ),
                          fit: BoxFit.cover,
                          colorFilter: ColorFilter.mode(
                            Colors.black.withAlpha(128),
                            BlendMode.darken,
                          ),
                        )
                      : null,
                  color: hasImage ? Colors.transparent : cardBackgroundColor,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(
                    color: eventColor.withAlpha(isCompleted ? 100 : 255),
                    width: 2,
                  ),
                  boxShadow: [
                    if (!isCompleted)
                      BoxShadow(
                        color: eventColor.withAlpha(50),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              event.title,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: Icon(Icons.more_horiz, color: textColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          color: Theme.of(context).colorScheme.surface,
                          elevation: 2,
                          onSelected: (value) async {
                            switch (value) {
                              case 'complete':
                                widget.onEventCompleted?.call(event.id);
                                break;
                              case 'notification':
                                if (!event.isOverdue) {
                                  _showNotificationPicker(event);
                                }
                                break;
                              case 'change_color':
                                _changeColor();
                                break;
                              case 'change_image':
                                _changeBackgroundImage();
                                break;
                              case 'delete':
                                _showDeleteConfirmationDialog(context, event);
                                break;
                            }
                          },
                          itemBuilder: (context) => [
                            if (!event.isCompleted) ...[
                              PopupMenuItem(
                                value: 'complete',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle_outline,
                                      size: 20,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      S.of(context).markAsCompleted,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'notification',
                                enabled: !event.isOverdue,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.edit_notifications_outlined,
                                      size: 20,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.secondary,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      S.of(context).changeNotifications,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const PopupMenuDivider(),
                              PopupMenuItem(
                                value: 'change_color',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.color_lens_outlined,
                                      size: 20,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      S.of(context).changeColor,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'change_image',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.image_outlined,
                                      size: 20,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      S.of(context).changeBackground,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline,
                                    size: 20,
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    S.of(context).delete,
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_filled,
                          size: 16,
                          color: subTextColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          event.timeString,
                          style: TextStyle(
                            fontSize: 14,
                            color: subTextColor,
                            decoration: isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.notifications,
                          size: 16,
                          color: isCompleted
                              ? subTextColor
                              : secondaryIconColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getTranslatedNotificationString(
                            context,
                            event.notificationSetting,
                          ),
                          style: TextStyle(fontSize: 14, color: subTextColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -8,
                right: 12,
                child: Builder(
                  builder: (context) {
                    if (isCompleted) {
                      return _buildStatusBadge(
                        text: S.of(context).completed,
                        backgroundColor: Colors.grey.shade300,
                        textColor: Colors.grey.shade800,
                      );
                    } else if (hasEnded) {
                      return _buildStatusBadge(
                        text: S.of(context).eventEnded,
                        backgroundColor: Colors.red.shade100,
                        textColor: Colors.red.shade800,
                      );
                    } else if (hasStarted) {
                      return _buildStatusBadge(
                        text: S.of(context).eventStarted,
                        backgroundColor: Colors.green.shade100,
                        textColor: Colors.green.shade800,
                      );
                    } else {
                      return _buildStatusBadge(
                        text: dateFormatter.format(event.eventDateTime),
                        backgroundColor: Colors.pink.shade100,
                        textColor: Colors.pink.shade800,
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
