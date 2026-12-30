import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/date_formatter.dart';
import '../../utils/labels.dart';
import '../../utils/responsive_helper.dart';
import '../../view_models/my_reservations_viewmodel.dart';
import '../common/app_button.dart';
import '../common/app_calendar.dart';
import '../common/app_dropdown.dart';

/// What narrows the list of every reservation of the tourist: a state and a
/// range of days of the service, each one optional.
///
/// Each choice asks for the list again. The two ends of the range are chosen
/// on a calendar where only the days that keep them in order can be tapped,
/// so the range is never upside down. From 900 px the three go in a row;
/// below, one under another.
class MyReservationsFilters extends StatelessWidget {
  /// Creates the filters [viewModel] holds. Whoever builds this listens to
  /// it.
  const MyReservationsFilters({super.key, required this.viewModel});

  /// The state of the list the filters narrow.
  final MyReservationsViewModel viewModel;

  /// Lets the person choose the day the range starts on.
  Future<void> _chooseDateFrom(BuildContext context) async {
    final day = await _chooseDay(
      context,
      title: _fromLabel,
      selectedDay: viewModel.dateFrom,
      otherEnd: viewModel.dateTo,
      isDayEnabled: viewModel.canStartOn,
    );
    if (day != null && context.mounted) await viewModel.selectDateFrom(day);
  }

  /// Lets the person choose the day the range ends on.
  Future<void> _chooseDateTo(BuildContext context) async {
    final day = await _chooseDay(
      context,
      title: _toLabel,
      selectedDay: viewModel.dateTo,
      otherEnd: viewModel.dateFrom,
      isDayEnabled: viewModel.canEndOn,
    );
    if (day != null && context.mounted) await viewModel.selectDateTo(day);
  }

  /// Opens the calendar and gives back the day that was tapped, or `null`
  /// when it was closed without one. It opens on the month of the chosen
  /// day, or of the [otherEnd] of the range, or on the current one.
  Future<DateTime?> _chooseDay(
    BuildContext context, {
    required String title,
    required DateTime? selectedDay,
    required DateTime? otherEnd,
    required bool Function(DateTime day) isDayEnabled,
  }) {
    return showDialog<DateTime>(
      context: context,
      builder: (_) => _DayDialog(
        title: title,
        firstDay: viewModel.firstFilterDay,
        lastDay: viewModel.lastFilterDay,
        initialMonth: selectedDay ?? otherEnd ?? DateTime.now(),
        selectedDay: selectedDay,
        isDayEnabled: isDayEnabled,
      ),
    );
  }

  static const String _fromLabel = 'Desde';
  static const String _toLabel = 'Hasta';

  @override
  Widget build(BuildContext context) {
    final filters = [
      AppDropdown<String?>(
        key: const Key('reservations_status'),
        label: 'Estado',
        initialValue: viewModel.status,
        items: [
          const AppDropdownItem(value: null, label: 'Todos los estados'),
          for (final status in MyReservationsViewModel.statuses)
            AppDropdownItem(
              value: status,
              label: reservationStatusLabel(status),
            ),
        ],
        onChanged: viewModel.selectStatus,
      ),
      _DayField(
        key: const Key('reservations_date_from'),
        label: _fromLabel,
        day: viewModel.dateFrom,
        onTap: () => _chooseDateFrom(context),
      ),
      _DayField(
        key: const Key('reservations_date_to'),
        label: _toLabel,
        day: viewModel.dateTo,
        onTap: () => _chooseDateTo(context),
      ),
    ];

    return Column(
      key: const Key('reservations_filters'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (ResponsiveHelper.isDesktop(context))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [for (final filter in filters) Expanded(child: filter)],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.md,
            children: filters,
          ),
        if (viewModel.isFiltered) ...[
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton.text(
              key: const Key('reservations_clear_filters'),
              label: 'Quitar filtros',
              icon: Icons.close_outlined,
              onPressed: viewModel.clearFilters,
            ),
          ),
        ],
      ],
    );
  }
}

/// One end of the range: what it is above, and the chosen day below, with
/// the look of the selector beside it. A tap opens the calendar.
class _DayField extends StatelessWidget {
  const _DayField({
    super.key,
    required this.label,
    required this.day,
    required this.onTap,
  });

  final String label;

  /// The chosen day, or `null`.
  final DateTime? day;

  final VoidCallback onTap;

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
                onTap: onTap,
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
