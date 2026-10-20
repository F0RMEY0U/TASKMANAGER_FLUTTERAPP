import 'package:abtmanager/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Выбор даты в стиле страницы календаря: карточка выбранной даты,
/// заголовок месяца с кнопками ‹ ›, сетка дней и выбор года.
Future<DateTime?> showStyledDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (context) => _StyledDatePickerDialog(
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    ),
  );
}

class _StyledDatePickerDialog extends StatefulWidget {
  const _StyledDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_StyledDatePickerDialog> createState() =>
      _StyledDatePickerDialogState();
}

class _StyledDatePickerDialogState extends State<_StyledDatePickerDialog> {
  late final DateTime _first = DateUtils.dateOnly(widget.firstDate);
  late final DateTime _last = DateUtils.dateOnly(widget.lastDate);
  late DateTime _selected;
  late DateTime _month;
  bool _showYears = false;

  // Месяцы листаются страницами, как на странице календаря.
  late final PageController _pageController;
  final ScrollController _yearScrollController = ScrollController();

  static const Duration _pageDuration = Duration(milliseconds: 400);
  static const double _dayRowHeight = 44;
  static const double _yearRowExtent = 48.0 + 8.0;

  @override
  void initState() {
    super.initState();
    var initial = DateUtils.dateOnly(widget.initialDate);
    if (initial.isBefore(_first)) initial = _first;
    if (initial.isAfter(_last)) initial = _last;
    _selected = initial;
    _month = DateTime(initial.year, initial.month);
    _pageController = PageController(initialPage: _monthIndex(_month));
  }

  @override
  void dispose() {
    _pageController.dispose();
    _yearScrollController.dispose();
    super.dispose();
  }

  int _monthIndex(DateTime month) =>
      (month.year - _first.year) * 12 + month.month - _first.month;

  DateTime _monthAt(int index) => DateTime(_first.year, _first.month + index);

  int get _monthCount => _monthIndex(DateTime(_last.year, _last.month)) + 1;

  void _toggleYears() {
    setState(() => _showYears = !_showYears);
    if (!_showYears) return;
    // Прокручиваем список так, чтобы текущий год был виден.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_yearScrollController.hasClients) return;
      final row = ((_month.year - _first.year) / 3).floor();
      final offset = ((row - 1) * _yearRowExtent).clamp(
        0.0,
        _yearScrollController.position.maxScrollExtent,
      );
      _yearScrollController.jumpTo(offset);
    });
  }

  bool get _canGoBack => DateTime(
    _month.year,
    _month.month,
  ).isAfter(DateTime(_first.year, _first.month));

  bool get _canGoForward => DateTime(
    _month.year,
    _month.month,
  ).isBefore(DateTime(_last.year, _last.month));

  void _changeMonth(int delta) {
    if (delta < 0 && !_canGoBack) return;
    if (delta > 0 && !_canGoForward) return;
    _pageController.animateToPage(
      _monthIndex(_month) + delta,
      duration: _pageDuration,
      curve: Curves.easeInOut,
    );
  }

  void _pickYear(int year) {
    var month = DateTime(year, _month.month);
    if (month.isBefore(DateTime(_first.year, _first.month))) {
      month = DateTime(_first.year, _first.month);
    }
    if (month.isAfter(DateTime(_last.year, _last.month))) {
      month = DateTime(_last.year, _last.month);
    }
    _pageController.jumpToPage(_monthIndex(month));
    setState(() {
      _month = month;
      _showYears = false;
    });
  }

  String _monthName(BuildContext context, int month) {
    final s = S.of(context);
    return [
      s.calendarJanuary,
      s.calendarFebruary,
      s.calendarMarch,
      s.calendarApril,
      s.calendarMay,
      s.calendarJune,
      s.calendarJuly,
      s.calendarAugust,
      s.calendarSeptember,
      s.calendarOctober,
      s.calendarNovember,
      s.calendarDecember,
    ][month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? theme.cardColor : theme.scaffoldBackgroundColor;

    return Dialog(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildDateCard(context),
              const SizedBox(height: 14),
              _buildMonthHeader(context),
              const SizedBox(height: 10),
              // Оба вида остаются в дереве, чтобы листалка месяцев не теряла
              // позицию, пока открыт выбор года.
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 180),
                sizeCurve: Curves.easeInOut,
                crossFadeState: _showYears
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                firstChild: _buildDays(context),
                secondChild: _buildYearGrid(context),
              ),
              const SizedBox(height: 14),
              _buildButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final locale = Intl.getCurrentLocale();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: colorScheme.primary,
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: .35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            DateFormat('EEEE', locale).format(_selected).toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.3,
              color: colorScheme.onPrimary.withValues(alpha: .72),
            ),
          ),
          Text(
            '${_selected.day}',
            style: TextStyle(
              fontSize: 62,
              height: 1.05,
              fontWeight: FontWeight.w900,
              color: colorScheme.onPrimary,
            ),
          ),
          Text(
            '${_monthName(context, _selected.month)} ${_selected.year}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: colorScheme.onPrimary.withValues(alpha: .62),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        _NavButton(
          icon: Icons.chevron_left,
          tooltip: MaterialLocalizations.of(context).previousMonthTooltip,
          onTap: _canGoBack && !_showYears ? () => _changeMonth(-1) : null,
        ),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _toggleYears,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          _monthName(context, _month.month).toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.0,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      AnimatedRotation(
                        turns: _showYears ? 0.5 : 0,
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_month.year}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _NavButton(
          icon: Icons.chevron_right,
          tooltip: MaterialLocalizations.of(context).nextMonthTooltip,
          onTap: _canGoForward && !_showYears ? () => _changeMonth(1) : null,
        ),
      ],
    );
  }

  Widget _buildDays(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final s = S.of(context);
    final weekdays = [
      s.mondayOneLetter,
      s.tuesdayOneLetter,
      s.wednesdayOneLetter,
      s.thursdayOneLetter,
      s.fridayOneLetter,
      s.saturdayOneLetter,
      s.sundayOneLetter,
    ];

    return Column(
      children: [
        Row(
          children: List.generate(
            7,
            (i) => Expanded(
              child: Center(
                child: Text(
                  weekdays[i].toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 0.5,
                    color: i >= 5
                        ? colorScheme.primary.withValues(alpha: .65)
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Divider(
          height: 1,
          thickness: 1,
          color: colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
        const SizedBox(height: 6),
        // Всегда 6 рядов — столько нужно самому «длинному» месяцу, поэтому
        // окно не меняет высоту при переключении месяцев.
        SizedBox(
          height: 6 * _dayRowHeight,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _monthCount,
            onPageChanged: (index) => setState(() => _month = _monthAt(index)),
            itemBuilder: (context, index) => _buildMonthGrid(_monthAt(index)),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthGrid(DateTime month) {
    final offset = DateTime(month.year, month.month, 1).weekday - 1;
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final today = DateUtils.dateOnly(DateTime.now());

    return Column(
      children: [
        for (var row = 0; row < 6; row++)
          Row(
            children: List.generate(7, (col) {
              final day = row * 7 + col - offset + 1;
              // День 0 и меньше — конец прошлого месяца, больше daysInMonth —
              // начало следующего: DateTime сам переносит их в нужный месяц.
              final date = DateTime(month.year, month.month, day);
              final isOutside = day < 1 || day > daysInMonth;
              return Expanded(
                child: _DayCell(
                  isOutside: isOutside,
                  date: date,
                  isSelected: DateUtils.isSameDay(date, _selected),
                  isToday: DateUtils.isSameDay(date, today),
                  isWeekend: col >= 5,
                  isEnabled: !date.isBefore(_first) && !date.isAfter(_last),
                  onTap: () {
                    setState(() => _selected = date);
                    if (isOutside) _changeMonth(day < 1 ? -1 : 1);
                  },
                ),
              );
            }),
          ),
      ],
    );
  }

  Widget _buildYearGrid(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final years = [for (var y = _first.year; y <= _last.year; y++) y];
    return SizedBox(
      height: 280,
      child: GridView.builder(
        controller: _yearScrollController,
        padding: const EdgeInsets.symmetric(vertical: 4),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisExtent: 48,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: years.length,
        itemBuilder: (context, index) {
          final year = years[index];
          final isSelected = year == _month.year;
          return Material(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _pickYear(year),
              child: Center(
                child: Text(
                  '$year',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final s = S.of(context);

    return Row(
      children: [
        Expanded(
          child: _PickerButton(
            label: s.cancel,
            background: colorScheme.secondaryContainer,
            foreground: colorScheme.onSecondaryContainer,
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PickerButton(
            label: s.done,
            icon: Icons.check_rounded,
            background: colorScheme.primary,
            foreground: colorScheme.onPrimary,
            withShadow: true,
            onTap: () => Navigator.of(context).pop(_selected),
          ),
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: onTap == null ? 0.35 : 1,
        child: Material(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.isSelected,
    required this.isToday,
    required this.isWeekend,
    required this.isEnabled,
    required this.isOutside,
    required this.onTap,
  });

  final DateTime date;
  final bool isSelected;
  final bool isToday;
  final bool isWeekend;
  final bool isEnabled;

  /// День соседнего месяца: показывается приглушённым.
  final bool isOutside;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final Color textColor;
    if (isSelected) {
      textColor = colorScheme.onPrimary;
    } else if (!isEnabled) {
      textColor = colorScheme.onSurface.withValues(alpha: isOutside ? .18 : .3);
    } else if (isOutside) {
      textColor = isWeekend
          ? colorScheme.primary.withValues(alpha: .45)
          : colorScheme.onSurfaceVariant.withValues(alpha: .55);
    } else if (isToday || isWeekend) {
      textColor = colorScheme.primary;
    } else {
      textColor = colorScheme.onSurface;
    }

    return SizedBox(
      height: 44,
      child: Center(
        child: Semantics(
          button: true,
          selected: isSelected,
          enabled: isEnabled,
          label: MaterialLocalizations.of(context).formatFullDate(date),
          excludeSemantics: true,
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: isEnabled ? onTap : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? colorScheme.primary : Colors.transparent,
                  border: isToday && !isSelected
                      ? Border.all(color: colorScheme.primary, width: 1.5)
                      : null,
                ),
                child: Text(
                  '${date.day}',
                  style: TextStyle(
                    fontSize: 14,
                    color: textColor,
                    fontWeight: isSelected || isToday
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerButton extends StatelessWidget {
  const _PickerButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.icon,
    this.withShadow = false,
  });

  final String label;
  final IconData? icon;
  final Color background;
  final Color foreground;
  final bool withShadow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: withShadow
            ? [
                BoxShadow(
                  color: background.withValues(alpha: .35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: foreground),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
