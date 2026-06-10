import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../classes/event.dart';
import '../classes/eventmanager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../classes/notif_strings.dart';
import '../generated/l10n.dart';
import '../services/image_utils.dart';
import '../widgets/notif_dialog.dart';
import '../classes/repeat_settings.dart';
import '../widgets/event_repeat.dart';
import '../widgets/events_sidebar.dart';
import '../widgets/color_picker.dart';

class DateSelector extends StatefulWidget {
  final DateTime selectedDate;
  final List<Event> events;
  final Function(DateTime) onDateSelected;

  const DateSelector({
    super.key,
    required this.selectedDate,
    required this.events,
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

  @override
  void initState() {
    super.initState();
    _rangeStartDate = _calculateRangeStart(widget.selectedDate);
    _scheduleScrollToSelectedDate();
  }

  @override
  void didUpdateWidget(covariant DateSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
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
    final datesByKey = <int, DateTime>{};
    for (final event in widget.events) {
      final date = _dateOnly(event.date);
      datesByKey[date.millisecondsSinceEpoch] = date;
    }

    final dates = datesByKey.values.toList()..sort((a, b) => a.compareTo(b));
    return dates;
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
                        final hasEvents = widget.events.any(
                          (event) => _isSameDay(event.date, date),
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

  void _loadAllEvents() {
    _allEvents = _eventManager.getAllEvents();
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
      _rebuildFilteredList();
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
            Text(S.of(context).events,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final DateTime? picked = await showDatePicker(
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
            events: _allEvents,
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
              title: Text(
                S.of(context).deleteEvent,
                style: TextStyle(fontSize: 24),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    S.of(context).confirmDeleteEvent,
                    style: TextStyle(fontSize: 16),
                  ),
                  if (isRepeating) ...[
                    const SizedBox(height: 16),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        setDialogState(() {
                          deleteAllSeries = !deleteAllSeries;
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Icon(
                            deleteAllSeries
                                ? CupertinoIcons.checkmark_square_fill
                                : CupertinoIcons.square,
                            size: 24,
                            color: CupertinoTheme.of(context).primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              S.of(context).deleteAllEvents,
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              actions: <CupertinoDialogAction>[
                CupertinoDialogAction(
                  onPressed: () => Navigator.pop(context),
                  child: Text(S.of(context).cancel),
                ),
                CupertinoDialogAction(
                  isDestructiveAction: true,
                  onPressed: () {
                    eventManager.deleteEvent(
                      event.id,
                      deleteAllSeries: deleteAllSeries,
                      strings: notificationStrings,
                    );
                    Navigator.pop(context);
                    onDeleted?.call();
                  },
                  child: Text(S.of(context).delete),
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
                    if (!isCompleted && !hasImage)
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
                        // ИЗМЕНЕНИЕ ЗДЕСЬ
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

  late final DateFormat _dateFormatter = DateFormat.yMMMMEEEEd(locale);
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
    final DateTime? picked = await showDatePicker(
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

  @override
  Widget build(BuildContext context) {
    if (_colorOptions.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).addEvent),
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        actions: [
          IconButton(
            tooltip: S.of(context).repeatSettings,
            onPressed: _showRepeatSettingsDialog,
            icon: Icon(
              Icons.repeat,
              color: _repeatSettings.repeatType != RepeatType.none
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey,
            ),
          ),
          IconButton(
            tooltip: S.of(context).notificationSettings,
            onPressed: _showNotificationPicker,
            icon: Icon(
              _enableNotifications
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
            ),
            color: _enableNotifications
                ? Theme.of(context).colorScheme.primary
                : Colors.grey,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(S.of(context).event),
            const SizedBox(height: 8),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: S.of(context).eventName,
                    border: InputBorder.none,
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle(S.of(context).dateAndTime),
            const SizedBox(height: 8),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.calendar_today,
                      color: Colors.blue,
                    ),
                    title: Text(
                      _dateFormatter.format(_selectedDate),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    onTap: _pickDate,
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.access_time, color: Colors.blue),
                    title: Row(
                      children: [
                        InkWell(
                          onTap: () => _showTimePicker(isStartTime: true),
                          child: Text(
                            _timeFormatter.format(_startTime),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text("-"),
                        ),
                        InkWell(
                          onTap: () => _showTimePicker(isStartTime: false),
                          child: Text(
                            _endTime != null
                                ? _timeFormatter.format(_endTime!)
                                : S.of(context).endTime,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _endTime != null ? null : Colors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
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
                        icon: const Icon(Icons.clear, color: Colors.red),
                        onPressed: () =>
                            setState(() => _backgroundImagePath = null),
                      )
                    : null,
                onTap: _pickImage,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: _titleController.text.isEmpty ? null : _createEvent,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            S.of(context).createEventButton,
            style: TextStyle(fontSize: 16),
          ),
        ),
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.grey,
      ),
    );
  }
}
