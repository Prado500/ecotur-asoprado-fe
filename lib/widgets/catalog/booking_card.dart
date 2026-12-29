import 'package:flutter/material.dart';
import '../../models/tourist_service_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/date_formatter.dart';
import '../../utils/labels.dart';
import '../../view_models/details_viewmodel.dart';
import '../common/app_button.dart';
import '../common/app_calendar.dart';
import '../common/app_card.dart';
import '../common/app_content.dart';
import '../common/app_error_state.dart';
import '../common/app_notice.dart';
import '../common/app_skeleton.dart';

/// What the button that books says, in the card and in the bar.
const String _bookLabel = 'Reservar';

/// What the page says where the days go when the API lists none.
const String _comingSoonLabel = 'Próximamente';

/// The days on which a package can be booked, with their four states:
/// loading, error with a way to try again, "Próximamente" when the API
/// lists no day, and the calendar where only the listed days can be chosen.
///
/// It paints the state of the [DetailsViewModel] it is given; whoever builds
/// it listens to the ViewModel.
class BookingDates extends StatelessWidget {
  /// Creates the days of the package of [viewModel].
  const BookingDates({super.key, required this.viewModel, this.sideInset = 0});

  /// The state of the page of the package.
  final DetailsViewModel viewModel;

  /// Space kept at each side of everything but the calendar.
  ///
  /// On a narrow phone the page gives the days less side margin than the
  /// rest of the page has, so the calendar is wide enough for seven days of
  /// 48 px. With this, what is not the calendar keeps the margin of the
  /// page.
  final double sideInset;

  /// Height of the placeholder that stands for the calendar.
  static const double _loadingHeight = 240;

  @override
  Widget build(BuildContext context) {
    final daysError = viewModel.daysErrorMessage;
    final selectedDay = viewModel.selectedDay;
    final inset = EdgeInsets.symmetric(horizontal: sideInset);

    if (daysError != null) {
      return Padding(
        padding: inset,
        child: AppErrorState(
          message: daysError,
          onRetry: viewModel.loadAvailability,
        ),
      );
    }
    if (viewModel.isComingSoon) {
      return Padding(
        padding: inset,
        child: const AppNotice(
          key: Key('booking_coming_soon'),
          title: _comingSoonLabel,
          message: 'Por ahora este paquete no tiene fechas para reservar.',
        ),
      );
    }
    if (viewModel.isLoadingDays || viewModel.availableDays.isEmpty) {
      return Padding(
        padding: inset,
        child: const AppSkeleton(height: _loadingHeight),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCalendar(
          firstDay: viewModel.firstDay,
          lastDay: viewModel.lastDay,
          // Opens on the month of the first day that can be booked, so the
          // person does not start on a month with nothing to choose.
          initialMonth: viewModel.availableDays.first,
          selectedDay: selectedDay,
          isDayEnabled: viewModel.isBookable,
          onDaySelected: viewModel.selectDay,
        ),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: inset,
          child: selectedDay == null
              ? Text(
                  'Los días resaltados son los que puedes reservar.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.inkMuted,
                  ),
                )
              : Text(
                  'Fecha elegida: ${formatLongDate(selectedDay)}',
                  key: const Key('booking_selected_day'),
                  style: AppTextStyles.bodySmallStrong,
                ),
        ),
      ],
    );
  }
}

/// The card that books a package on a desktop: what it costs, how many
/// people it is for, the days to choose from and the only orange button of
/// the page, which a chosen day enables.
///
/// For someone who cannot book, the card says why where the button would
/// go: a button that could only fail is not painted.
class BookingCard extends StatelessWidget {
  /// Creates the card of the package of [viewModel], which is loaded.
  const BookingCard({
    super.key,
    required this.service,
    required this.viewModel,
    required this.onBook,
    this.blockedMessage,
  });

  /// The package the card books.
  final TouristService service;

  /// The state of the page of the package.
  final DetailsViewModel viewModel;

  /// What "Reservar" does with the chosen day.
  final VoidCallback onBook;

  /// Why whoever looks at the card cannot book, or `null` when they can.
  /// It takes the place of the button.
  final String? blockedMessage;

  @override
  Widget build(BuildContext context) {
    final people = partySizeLabel(service.partySize);
    final blockedMessage = this.blockedMessage;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(formatCop(service.basePrice), style: AppTextStyles.h2),
          if (people != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Para $people',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(),
          ),
          const Text('Elige una fecha', style: AppTextStyles.h3),
          const SizedBox(height: AppSpacing.xs),
          BookingDates(viewModel: viewModel),
          const SizedBox(height: AppSpacing.lg),
          if (blockedMessage != null)
            AppNotice(
              key: const Key('booking_blocked'),
              message: blockedMessage,
            )
          else
            AppButton.primary(
              key: const Key('booking_submit'),
              label: _bookLabel,
              expand: true,
              onPressed: viewModel.canBook ? onBook : null,
            ),
        ],
      ),
    );
  }
}

/// The bar that books a package on a phone, fixed at the bottom of the
/// window: the price, the chosen day and the only orange button of the page.
///
/// The price and the day lead to the calendar, which is further down the
/// page, so a button that waits for a day never leaves the person without a
/// way to give it one.
class BookingBar extends StatelessWidget {
  /// Creates the bar of the package of [viewModel], which is loaded.
  const BookingBar({
    super.key,
    required this.service,
    required this.viewModel,
    required this.onChooseDate,
    required this.onBook,
  });

  /// The package the bar books.
  final TouristService service;

  /// The state of the page of the package.
  final DetailsViewModel viewModel;

  /// Takes the person to the calendar.
  final VoidCallback onChooseDate;

  /// What "Reservar" does with the chosen day.
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final selectedDay = viewModel.selectedDay;
    final String dayLine = selectedDay != null
        ? formatLongDate(selectedDay)
        : viewModel.isComingSoon
        ? _comingSoonLabel
        : 'Elige una fecha';

    return Material(
      color: AppColors.surface,
      shape: const Border(top: BorderSide(color: AppColors.line)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          // The column keeps the bar as tall as its content: AppContent
          // alone would take all the height the window offers.
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppContent(
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        key: const Key('booking_bar_dates'),
                        borderRadius: AppRadii.card,
                        onTap: onChooseDate,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: AppSizes.touchTarget,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                formatCop(service.basePrice),
                                style: AppTextStyles.bodyStrong,
                              ),
                              Text(
                                dayLine,
                                style: AppTextStyles.bodySmallStrong.copyWith(
                                  color: AppColors.info,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppButton.primary(
                      key: const Key('booking_submit'),
                      label: _bookLabel,
                      onPressed: viewModel.canBook ? onBook : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
