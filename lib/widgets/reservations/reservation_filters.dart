import 'package:flutter/material.dart';
import '../../theme/app_dimens.dart';
import '../../utils/labels.dart';
import '../../utils/responsive_helper.dart';
import '../../view_models/my_reservations_viewmodel.dart';
import '../common/app_button.dart';
import '../common/app_day_field.dart';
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
      AppDayField(
        key: const Key('reservations_date_from'),
        label: 'Desde',
        day: viewModel.dateFrom,
        otherEnd: viewModel.dateTo,
        firstDay: viewModel.firstFilterDay,
        lastDay: viewModel.lastFilterDay,
        isDayEnabled: viewModel.canStartOn,
        onDaySelected: viewModel.selectDateFrom,
      ),
      AppDayField(
        key: const Key('reservations_date_to'),
        label: 'Hasta',
        day: viewModel.dateTo,
        otherEnd: viewModel.dateFrom,
        firstDay: viewModel.firstFilterDay,
        lastDay: viewModel.lastFilterDay,
        isDayEnabled: viewModel.canEndOn,
        onDaySelected: viewModel.selectDateTo,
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
