import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/date_formatter.dart';
import 'app_button.dart';
import 'app_calendar.dart';

/// A day that narrows a list: what it is above, and the chosen day below,
/// with the look of the selector beside it. A tap opens a calendar.
///
/// It keeps nothing: the chosen [day] comes from whoever builds it, and the
/// one that is tapped goes out through [onDaySelected]. Closing the calendar
/// without a day changes nothing.
class AppDayField extends StatelessWidget {
  /// Creates a field that reads [label] above the chosen [day].
  const AppDayField({
    super.key,
    required this.label,
    required this.day,
    required this.firstDay,
    required this.lastDay,
    required this.isDayEnabled,
    required this.onDaySelected,
    this.otherEnd,
  });

  /// What the day is. It is also the title of the calendar.
  final String label;

  /// The chosen day, or `null`.
  final DateTime? day;

  /// The other end of the range the day belongs to, if it has one. Without a
  /// chosen [day] the calendar opens on its month.
  final DateTime? otherEnd;

  /// The earliest day the calendar reaches.
  final DateTime firstDay;

  /// The latest day the calendar reaches.
  final DateTime lastDay;

  /// Whether a day can be chosen.
  final bool Function(DateTime day) isDayEnabled;

  /// Called with the day that was tapped.
  final ValueChanged<DateTime> onDaySelected;

  /// Opens the calendar on the month of the chosen day, or of the
  /// [otherEnd], or on the current one, and hands over the day that was
  /// tapped.
  Future<void> _chooseDay(BuildContext context) async {
    final chosen = await showDialog<DateTime>(
      context: context,
      builder: (_) => _DayDialog(
        title: label,
        firstDay: firstDay,
        lastDay: lastDay,
        initialMonth: day ?? otherEnd ?? DateTime.now(),
        selectedDay: day,
        isDayEnabled: isDayEnabled,
      ),
    );
    if (chosen != null && context.mounted) onDaySelected(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final day = this.day;

    // A screen reader says the two at once: "Desde, cualquier fecha".
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: AppTextStyles.label),
            const SizedBox(height: AppSpacing.xs),
            Material(
              color: AppColors.surface,
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadii.field,
                side: BorderSide(color: AppColors.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _chooseDay(context),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.touchTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            day == null
                                ? 'Cualquier fecha'
                                : formatLongDate(day),
                            style: day == null
                                ? AppTextStyles.body.copyWith(
                                    color: AppColors.inkMuted,
                                  )
                                : AppTextStyles.body,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: AppSizes.icon,
                          color: AppColors.inkMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A calendar over the page. A tap on a day closes it with that day; its
/// button, Escape and a tap outside close it without one.
class _DayDialog extends StatelessWidget {
  const _DayDialog({
    required this.title,
    required this.firstDay,
    required this.lastDay,
    required this.initialMonth,
    required this.selectedDay,
    required this.isDayEnabled,
  });

  final String title;
  final DateTime firstDay;
  final DateTime lastDay;
  final DateTime initialMonth;
  final DateTime? selectedDay;
  final bool Function(DateTime day) isDayEnabled;

  /// Widest the dialog gets: the calendar at its widest and its margin.
  static const double _maxWidth = 420;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      // Narrow margins, outside and around the calendar: from 360 px of
      // window each of its seven days is 48 px wide.
      insetPadding: const EdgeInsets.all(AppSpacing.xs),
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        // On a short window the calendar scrolls instead of overflowing.
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxs,
            vertical: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Semantics(
                  header: true,
                  child: Text(title, style: AppTextStyles.h3),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppCalendar(
                firstDay: firstDay,
                lastDay: lastDay,
                initialMonth: initialMonth,
                selectedDay: selectedDay,
                isDayEnabled: isDayEnabled,
                onDaySelected: (day) => Navigator.of(context).pop(day),
              ),
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: Alignment.centerRight,
                child: AppButton.text(
                  key: const Key('reservations_day_cancel'),
                  label: 'Cancelar',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
