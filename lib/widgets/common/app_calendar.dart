import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/date_formatter.dart';

/// Days in a week, and weeks a month can touch: the grid always has room
/// for six, so the calendar keeps its height from one month to the next.
const int _daysPerWeek = 7;
const int _weeksShown = 6;

/// The names the calendar writes. It does not use the date picker of
/// Material, which would come out in English without a language package.
const List<String> _monthNames = [
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

/// The days of the week, from Sunday, which is where a week starts on a
/// Colombian calendar.
const List<String> _weekdayNames = [
  'dom',
  'lun',
  'mar',
  'mié',
  'jue',
  'vie',
  'sáb',
];

/// The cells of the grid of the month of [month], week by week from Sunday:
/// `null` where the grid has no day of that month, before the first and
/// after the last. There are always six weeks of cells.
List<DateTime?> monthCells(DateTime month) {
  final first = DateTime(month.year, month.month);
  // Day 0 of the next month is the last day of this one.
  final dayCount = DateTime(month.year, month.month + 1, 0).day;
  // DateTime counts from Monday (1) to Sunday (7); the grid, from Sunday.
  final leading = first.weekday % _daysPerWeek;

  return [
    for (var cell = 0; cell < _daysPerWeek * _weeksShown; cell++)
      cell >= leading && cell < leading + dayCount
          ? DateTime(month.year, month.month, cell - leading + 1)
          : null,
  ];
}

/// A calendar that shows one month at a time, in Spanish, where only the
/// days [isDayEnabled] accepts can be chosen.
///
/// The arrows move between the month of [firstDay] and the month of
/// [lastDay]. A day that can be chosen is outlined and written in bold, so
/// the colour is not what tells it from the others; the chosen one is
/// filled.
class AppCalendar extends StatefulWidget {
  /// Creates a calendar that opens on the month of [initialMonth], or on the
  /// month of [selectedDay], or on the month of [firstDay].
  const AppCalendar({
    super.key,
    required this.firstDay,
    required this.lastDay,
    required this.isDayEnabled,
    required this.onDaySelected,
    this.selectedDay,
    this.initialMonth,
  });

  /// The earliest day the calendar reaches: its month is the first one.
  final DateTime firstDay;

  /// The latest day the calendar reaches: its month is the last one.
  final DateTime lastDay;

  /// Whether a day can be chosen.
  final bool Function(DateTime day) isDayEnabled;

  /// Called with the day the person chooses.
  final ValueChanged<DateTime> onDaySelected;

  /// The chosen day, or `null`.
  final DateTime? selectedDay;

  /// A day of the month to open on.
  final DateTime? initialMonth;

  @override
  State<AppCalendar> createState() => _AppCalendarState();
}

class _AppCalendarState extends State<AppCalendar> {
  /// Widest the calendar gets, so its days stay close to each other in a
  /// wide column.
  static const double _maxWidth = 420;

  /// Height of the line of the names of the days.
  static const double _weekdaysHeight = 32;

  /// The first day of the month on screen.
  late DateTime _month;

  DateTime get _firstMonth =>
      DateTime(widget.firstDay.year, widget.firstDay.month);

  DateTime get _lastMonth =>
      DateTime(widget.lastDay.year, widget.lastDay.month);

  @override
  void initState() {
    super.initState();
    final opening =
        widget.initialMonth ?? widget.selectedDay ?? widget.firstDay;
    _month = DateTime(opening.year, opening.month);
    if (_month.isBefore(_firstMonth)) _month = _firstMonth;
    if (_month.isAfter(_lastMonth)) _month = _lastMonth;
  }

  /// Moves [months] months from the one on screen.
  void _move(int months) {
    setState(() => _month = DateTime(_month.year, _month.month + months));
  }

  @override
  Widget build(BuildContext context) {
    final cells = monthCells(_month);
    final selectedDay = widget.selectedDay;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('calendar_previous_month'),
                tooltip: 'Mes anterior',
                icon: const Icon(Icons.chevron_left_outlined),
                onPressed: _month.isAfter(_firstMonth) ? () => _move(-1) : null,
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    '${_monthNames[_month.month - 1]} de ${_month.year}',
                    key: const Key('calendar_month'),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyStrong,
                  ),
                ),
              ),
              IconButton(
                key: const Key('calendar_next_month'),
                tooltip: 'Mes siguiente',
                icon: const Icon(Icons.chevron_right_outlined),
                onPressed: _month.isBefore(_lastMonth) ? () => _move(1) : null,
              ),
            ],
          ),
          // Each day says its whole date to a screen reader, so the names
          // of the days are only for the eye.
          ExcludeSemantics(
            child: SizedBox(
              height: _weekdaysHeight,
              child: Row(
                children: [
                  for (final name in _weekdayNames)
                    Expanded(
                      child: Center(
                        child: Text(
                          name,
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          for (var week = 0; week < _weeksShown; week++)
            SizedBox(
              height: AppSizes.touchTarget,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final day
                      in cells.skip(week * _daysPerWeek).take(_daysPerWeek))
                    Expanded(
                      child: day == null
                          ? const SizedBox.shrink()
                          : _DayCell(
                              key: ValueKey<DateTime>(day),
                              day: day,
                              isEnabled:
                                  !day.isBefore(widget.firstDay) &&
                                  !day.isAfter(widget.lastDay) &&
                                  widget.isDayEnabled(day),
                              isSelected: day == selectedDay,
                              onSelected: widget.onDaySelected,
                            ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One day of the month. The whole cell takes the tap; the mark inside it
/// is smaller, so two days that can be chosen do not touch.
class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.day,
    required this.isEnabled,
    required this.isSelected,
    required this.onSelected,
  });

  final DateTime day;
  final bool isEnabled;
  final bool isSelected;
  final ValueChanged<DateTime> onSelected;

  /// Side of the mark around the number.
  static const double _markSize = 40;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? onTap = isEnabled ? () => onSelected(day) : null;
    final TextStyle style;
    final Color fill;
    final BorderSide outline;

    if (isSelected) {
      style = AppTextStyles.bodyStrong.copyWith(color: AppColors.onForest);
      fill = AppColors.info;
      outline = BorderSide.none;
    } else if (isEnabled) {
      style = AppTextStyles.bodyStrong;
      fill = AppColors.surface;
      outline = const BorderSide(color: AppColors.line);
    } else {
      style = AppTextStyles.body.copyWith(color: AppColors.disabledText);
      fill = Colors.transparent;
      outline = BorderSide.none;
    }

    return Semantics(
      label: formatLongDate(day),
      button: true,
      enabled: isEnabled,
      selected: isSelected,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Center(
          child: SizedBox.square(
            dimension: _markSize,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: fill,
                shape: CircleBorder(side: outline),
              ),
              child: Center(child: Text('${day.day}', style: style)),
            ),
          ),
        ),
      ),
    );
  }
}
