import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../classes/event.dart';
import '../classes/eventmanager.dart';
import '../generated/l10n.dart';

class AllEventsSidebar extends StatefulWidget {
  final Function(DateTime) onDateSelected;

  const AllEventsSidebar({super.key, required this.onDateSelected});

  @override
  State<AllEventsSidebar> createState() => _AllEventsSidebarState();
}

class _AllEventsSidebarState extends State<AllEventsSidebar> {
  final EventManager _eventManager = EventManager();

  List<Event> _allEvents = [];
  Map<String, List<Event>> _groupedEvents = {};
  String? _currentLocale;

  @override
  void initState() {
    super.initState();
    _eventManager.onChange.listen((_) {
      if (mounted) {
        _loadAndGroupEvents();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context).languageCode;
    if (_currentLocale != locale) {
      _currentLocale = locale;
      _loadAndGroupEvents();
    }
  }

  void _loadAndGroupEvents() {
    final locale = Localizations.localeOf(context).languageCode;
    final DateFormat monthYearFormatter = DateFormat('LLLL yyyy', locale);

    setState(() {
      _allEvents = _eventManager.getAllEvents();
      _groupedEvents = {};

      _allEvents.sort((a, b) => a.eventDateTime.compareTo(b.eventDateTime));

      for (var event in _allEvents) {
        final key = monthYearFormatter.format(event.date);
        if (!_groupedEvents.containsKey(key)) {
          _groupedEvents[key] = [];
        }
        _groupedEvents[key]!.add(event);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;

    final monthKeys = _groupedEvents.keys.toList();
    final DateFormat dayAndWeekdayFormatter = DateFormat('d MMMM', locale);

    return Drawer(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
            decoration: BoxDecoration(color: Theme.of(context).primaryColor),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.event_note, size: 45, color: Colors.white),
                const SizedBox(width: 12),
                Text(
                  S.of(context).allEvents,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 30,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _groupedEvents.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 70,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          S.of(context).noEvents,
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 12),
                    itemCount: monthKeys.length,
                    itemBuilder: (context, index) {
                      final monthKey = monthKeys[index];
                      final eventsForMonth = _groupedEvents[monthKey]!;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Text(
                              monthKey.toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                          ...eventsForMonth.map((event) {
                            final isCompleted = event.isCompleted;
                            final color = isCompleted
                                ? Colors.grey
                                : Theme.of(context).colorScheme.onSurface;

                            return ListTile(
                              leading: Icon(
                                Icons.calendar_today,
                                size: 20,
                                color: color.withValues(alpha: 0.7),
                              ),
                              title: Text(
                                event.title,
                                style: TextStyle(
                                  decoration: isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: color,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                "${dayAndWeekdayFormatter.format(event.date)} ${S.of(context).eventDate} ${event.timeString}",
                                style: TextStyle(
                                  color: color.withValues(alpha: 0.7),
                                  decoration: isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              onTap: () {
                                Navigator.pop(context);
                                widget.onDateSelected(event.date);
                              },
                            );
                          }),
                          const Divider(height: 20, indent: 16, endIndent: 16),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
