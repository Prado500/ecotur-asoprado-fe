import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import '../app_router.dart';
import '../models/tourist_service_model.dart';
import '../services/catalog_service.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/currency_formatter.dart';
import '../utils/labels.dart';
import '../utils/responsive_helper.dart';
import '../view_models/details_viewmodel.dart';
import '../widgets/catalog/booking_card.dart';
import '../widgets/catalog/image_carousel.dart';
import '../widgets/catalog/package_unavailable.dart';
import '../widgets/catalog/photo_mosaic.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_error_state.dart';
import '../widgets/common/app_footer.dart';
import '../widgets/common/app_link.dart';
import '../widgets/common/app_notice.dart';
import '../widgets/common/app_shell.dart';
import '../widgets/common/app_skeleton.dart';

/// Width over height of the photos on a phone, where they go from edge to
/// edge of the window.
const double _phonePhotoAspectRatio = 4 / 3;

/// Width over height of the block of photos from 600 px: the one of the
/// mosaic, so the placeholder holds its exact place.
const double _widePhotoAspectRatio = 7 / 3;

/// The page of one package, with an address of its own: its photos, what
/// the API says about it, what it includes, the days on which it can be
/// booked and the button that books it.
///
/// It has four states. With the package: the page. While the catalog is
/// asked for it: placeholders. When asking failed: the message and a way to
/// try again. And when the catalog answered without it: that the package is
/// not available, and the way to the cover. In all four an arrow at the top
/// left goes back to the cover, the parent of this page.
///
/// From 900 px the card that books stands beside the text and stays in view
/// while the text scrolls by; below, the days go at the end of the page and
/// a bar at the bottom of the window keeps the price and the button within
/// reach until the foot of the page arrives, and stops on top of it. The
/// photos are a mosaic from 600 px and a carousel on a phone.
///
/// "Reservar" opens the page that confirms the reservation of the chosen
/// day for a tourist who is signed in. For a visitor it opens the sign-in
/// over this page and, once they sign in as a tourist, goes on to that same
/// confirmation; if they close it, they stay here with their day. An
/// administrator gets no button: the page says that booking takes a
/// tourist's account.
class DetailsScreen extends StatefulWidget {
  /// Creates the page of the package [serviceId]. A card hands over the
  /// [service] it already has; without it the page asks for the catalog.
  const DetailsScreen({
    super.key,
    required this.serviceId,
    this.service,
    this.catalogService,
    this.sessionService,
  });

  /// The id the address carries.
  final int serviceId;

  /// The package, when whoever navigated here already had it.
  final TouristService? service;

  /// Brings the package and its days; a test may pass its own.
  final CatalogService? catalogService;

  /// The session the frame shows in the bar, and the one that says who
  /// may book; a test may pass its own.
  final SessionService? sessionService;

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  /// Width the calendar needs for each of its seven days to be as wide as
  /// a touch target.
  static const double _calendarTouchWidth = AppSizes.touchTarget * 7;

  /// Width of the column of the card that books: seven days of 48 px and
  /// the padding of the card.
  static const double _bookingColumnWidth =
      _calendarTouchWidth + AppSpacing.xl * 2;

  /// What an administrator reads where the button that books would go.
  static const String _touristOnlyMessage =
      'Para reservar necesitas una cuenta de turista.';

  /// How long the page takes to scroll down to the days.
  static const Duration _scrollDuration = Duration(milliseconds: 300);

  /// Marks where the days are on a phone, to scroll down to them.
  final GlobalKey _datesKey = GlobalKey();

  late final DetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = DetailsViewModel(
      widget.catalogService ?? CatalogService(),
      serviceId: widget.serviceId,
      service: widget.service,
      session: widget.sessionService ?? SessionService.shared,
      // Who may book is the rule that guards the address of the
      // confirmation, so the page never offers a button that address would
      // turn away.
      allowsBooking: AppRoutes.allowsBooking,
    );
    _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Goes back to the cover, the parent of this page, whatever page the
  /// person came from.
  void _openCover() => context.go(AppRoutes.home);

  /// Opens the page with all the photos, handing the package over so that
  /// page does not ask for it again.
  void _openGallery() {
    context.go(
      AppRoutes.packagePhotos(widget.serviceId),
      extra: _viewModel.service,
    );
  }

  /// Brings the days into view. The movement shows that the page went down
  /// and not somewhere else; whoever asked the system for less motion gets
  /// there at once.
  void _showDates() {
    final target = _datesKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : _scrollDuration,
      curve: Curves.easeInOut,
    );
  }

  /// Why the person cannot book, or `null` when they can or when signing in
  /// is all it takes. Only a signed-in administrator is told: a visitor
  /// keeps the button, which leads to the sign-in.
  String? get _blockedMessage =>
      _viewModel.bookingAccess == BookingAccess.denied
      ? _touristOnlyMessage
      : null;

  /// What "Reservar" does with the chosen day: it opens the page that
  /// confirms the reservation, handing the package over. When nobody is
  /// signed in it opens the sign-in first, over this page, and waits for
  /// it: only a tourist who signed in goes on.
  Future<void> _book() async {
    final day = _viewModel.selectedDay;
    if (day == null) return;
    if (_viewModel.bookingAccess == BookingAccess.signInNeeded) {
      // push() gives back what the sign-in closes with. Closing it is not
      // signing in, and whoever signed in with an account that may not
      // book has already been taken elsewhere by the sign-in.
      final signedIn = await context.push<bool>(AppRoutes.login);
      if (!mounted || signedIn != true) return;
      if (_viewModel.bookingAccess != BookingAccess.granted) return;
    }
    context.go(
      AppRoutes.packageCheckout(widget.serviceId, day),
      extra: _viewModel.service,
    );
  }

  /// Side margin of the days below 900 px: the margin of the page, less
  /// what a narrow phone lacks for seven days of 48 px.
  ///
  /// From 368 px of width it is the margin of the page; at 360 px each side
  /// gives up 4 px; from 336 px down there is none left, and the calendar
  /// goes from edge to edge.
  double _datesSideMargin(double pageMargin) {
    final width = MediaQuery.sizeOf(context).width;
    return ((width - _calendarTouchWidth) / 2).clamp(0.0, pageMargin);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);

    return ListenableBuilder(
      // The ViewModel also passes on the changes of the session: who may
      // book depends on who is signed in.
      listenable: _viewModel,
      builder: (context, _) {
        final service = _viewModel.service;

        return AppShell(
          sessionService: widget.sessionService,
          // Without a button to offer, the bar that holds it is not there.
          bottomBar: service == null || isDesktop || _blockedMessage != null
              ? null
              : BookingBar(
                  service: service,
                  viewModel: _viewModel,
                  onChooseDate: _showDates,
                  onBook: _book,
                ),
          slivers: [
            SliverToBoxAdapter(
              child: service == null
                  ? _buildWithoutPackage()
                  : isDesktop
                  ? _buildDesktop(service)
                  : _buildCompact(service),
            ),
          ],
        );
      },
    );
  }

  /// What the page paints while it has no package: the way back and, under
  /// it, the error, that the package is not available, or the placeholders.
  Widget _buildWithoutPackage() {
    final errorMessage = _viewModel.errorMessage;
    final Widget state;

    if (errorMessage != null) {
      state = AppContent(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.section),
          child: AppErrorState(message: errorMessage, onRetry: _viewModel.load),
        ),
      );
    } else if (_viewModel.isUnavailable) {
      state = const PackageUnavailable();
    } else {
      state = const _DetailsSkeleton();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppContent(
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: _BackRow(onBack: _openCover),
          ),
        ),
        state,
      ],
    );
  }

  /// From 900 px: the way back, the name, the photos and the strip of data
  /// across the page and, under them, what the package includes and its
  /// text, with the card that books beside them.
  Widget _buildDesktop(TouristService service) {
    final parts = descriptionParts(service.description);

    return AppContent(
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.xs,
          bottom: AppSpacing.section,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _BackRow(onBack: _openCover),
            const SizedBox(height: AppSpacing.xxs),
            _PackageName(name: service.name),
            const SizedBox(height: AppSpacing.lg),
            _buildPhotos(service, bleeds: false),
            const SizedBox(height: AppSpacing.xl),
            _DataStrip(service: service),
            const SizedBox(height: AppSpacing.xxl),
            // The row is as tall as its taller column, and the card may
            // move inside its own.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Includes(labels: parts.included),
                          _Description(paragraphs: parts.paragraphs),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.section),
                  SizedBox(
                    width: _bookingColumnWidth,
                    child: _PinnedInColumn(
                      child: BookingCard(
                        service: service,
                        viewModel: _viewModel,
                        onBook: _book,
                        blockedMessage: _blockedMessage,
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
  }

  /// Below 900 px: one column. On a phone the photos go first, from edge to
  /// edge, with the way back over them; from 600 px the way back and the
  /// name go over the photos, as on a desktop. The days close the page, and
  /// the bar at the bottom leads to them.
  ///
  /// The days have a side margin of their own, so on a narrow phone the
  /// calendar takes what the margin of the page would keep from it; their
  /// title and their texts stay on the margin of the page.
  Widget _buildCompact(TouristService service) {
    final isPhone = ResponsiveHelper.isMobile(context);
    final parts = descriptionParts(service.description);
    final blockedMessage = _blockedMessage;
    // The margin AppContent gives the rest of the page.
    final pageMargin = isPhone ? AppSpacing.md : AppSpacing.xl;
    final datesMargin = _datesSideMargin(pageMargin);
    // What the days gave up, which their title and their texts take back.
    final textInset = EdgeInsets.symmetric(
      horizontal: pageMargin - datesMargin,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isPhone)
          Stack(
            children: [
              _buildPhotos(service, bleeds: true),
              // On its plate the arrow reads over any photo.
              Positioned(
                top: AppSpacing.xs,
                left: AppSpacing.xs,
                child: AppBackButton(
                  key: const Key('details_back'),
                  overPhoto: true,
                  onPressed: _openCover,
                ),
              ),
            ],
          ),
        AppContent(
          child: Padding(
            padding: EdgeInsets.only(
              top: isPhone ? AppSpacing.xl : AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isPhone) ...[
                  _BackRow(onBack: _openCover),
                  const SizedBox(height: AppSpacing.xxs),
                ],
                _PackageName(name: service.name),
                const SizedBox(height: AppSpacing.lg),
                if (!isPhone) ...[
                  _buildPhotos(service, bleeds: false),
                  const SizedBox(height: AppSpacing.xl),
                ],
                _DataStrip(service: service),
                const SizedBox(height: AppSpacing.xl),
                _Includes(labels: parts.included),
                _Description(paragraphs: parts.paragraphs),
              ],
            ),
          ),
        ),
        Padding(
          key: _datesKey,
          padding: EdgeInsets.only(
            left: datesMargin,
            right: datesMargin,
            bottom: AppSpacing.section,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: textInset,
                child: Semantics(
                  header: true,
                  child: const Text('Elige una fecha', style: AppTextStyles.h2),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              BookingDates(
                viewModel: _viewModel,
                sideInset: pageMargin - datesMargin,
              ),
              if (blockedMessage != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Padding(
                  padding: textInset,
                  child: AppNotice(
                    key: const Key('booking_blocked'),
                    message: blockedMessage,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// The photos, in the layout their number asks for. With [bleeds] they go
  /// from edge to edge of a phone, one at a time.
  Widget _buildPhotos(TouristService service, {required bool bleeds}) {
    final layout = photoLayoutFor(service.imageUrls.length);

    if (layout == PhotoLayout.none) return _NoPhotos(bleeds: bleeds);
    if (bleeds) {
      return AspectRatio(
        aspectRatio: _phonePhotoAspectRatio,
        child: ImageCarousel(
          imageUrls: service.imageUrls,
          onOpenGallery: _openGallery,
        ),
      );
    }
    return PhotoMosaic(
      imageUrls: service.imageUrls,
      onOpenGallery: _openGallery,
      showAllPhotosButton: layout == PhotoLayout.mosaic,
    );
  }
}

/// The way back to the cover, at the top left of the page.
class _BackRow extends StatelessWidget {
  const _BackRow({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: AppBackButton(key: const Key('details_back'), onPressed: onBack),
    );
  }
}

/// The name of the package, whole: it is the title of the page.
class _PackageName extends StatelessWidget {
  const _PackageName({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        name,
        key: const Key('details_name'),
        style: AppTextStyles.h1,
      ),
    );
  }
}

/// What stands where the photos go when the package has none: a panel of
/// its own, which does not move and says so. It is not the placeholder of a
/// photo that is loading.
class _NoPhotos extends StatelessWidget {
  const _NoPhotos({required this.bleeds});

  /// Whether the panel goes from edge to edge of the window, as the photos
  /// of a phone do. Otherwise it has the corners of a photo.
  final bool bleeds;

  static const double _height = 200;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('details_no_photos'),
      height: _height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.photoMissing,
          borderRadius: bleeds ? null : AppRadii.card,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.landscape_outlined,
                size: AppSizes.iconLarge,
                color: AppColors.onForestMuted,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Este paquete no tiene fotos.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: AppColors.onForest),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The four things the API says about a package besides its name and its
/// text, in a strip between two lines: what it costs, how many people it is
/// for, its category and how far ahead it is booked.
///
/// One that did not arrive is left out. The price stands alone: the
/// contract does not say whether it is for each person or for all.
class _DataStrip extends StatelessWidget {
  const _DataStrip({required this.service});

  final TouristService service;

  /// How many go in a row below 900 px; from there they all share one.
  static const int _perRowWhenNarrow = 2;

  @override
  Widget build(BuildContext context) {
    final people = partySizeLabel(service.partySize);
    final category = categoryLabel(service.category);
    final lead = minLeadDaysLabel(service.minLeadDays);
    final facts = [
      _Fact(
        icon: Icons.payments_outlined,
        caption: 'Precio',
        value: formatCop(service.basePrice),
      ),
      if (people != null)
        _Fact(icon: Icons.group_outlined, caption: 'Grupo', value: people),
      if (category.isNotEmpty)
        _Fact(
          icon: Icons.category_outlined,
          caption: 'Categoría',
          value: category,
        ),
      if (lead != null)
        _Fact(icon: Icons.event_outlined, caption: 'Antelación', value: lead),
    ];
    final perRow = ResponsiveHelper.isDesktop(context)
        ? facts.length
        : _perRowWhenNarrow;

    return DecoratedBox(
      key: const Key('details_data_strip'),
      decoration: const BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var start = 0; start < facts.length; start += perRow) ...[
              if (start > 0) const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // A row that is not full keeps the width of its cells.
                  for (var index = start; index < start + perRow; index++) ...[
                    if (index > start) const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: index < facts.length
                          ? facts[index]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One thing the API says about the package: what it is, in a small
/// caption, and its value under it. A screen reader says both at once.
class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.caption, required this.value});

  final IconData icon;
  final String caption;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSizes.icon, color: AppColors.inkMuted),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  caption,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                Text(value, style: AppTextStyles.bodyStrong),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What the package includes, in view without a tap: a title and a label
/// for each thing, all of them whole. The labels that do not fit in a line
/// go on to the next one.
///
/// A label is not a button: it has the corners of a card, not the shape of
/// a pill, and neither ink nor focus. After the last one, a link opens a
/// dialog that says where to ask for more, with the address as a link that
/// opens the mail program. Without labels nothing is painted, not even the
/// title or the link.
class _Includes extends StatelessWidget {
  const _Includes({required this.labels});

  /// What the description lists as included, as it is written there.
  final List<String> labels;

  /// Says where to ask what the page does not answer. The dialog closes
  /// with its button, with Escape or with a tap outside, and opens nothing
  /// by itself: a tap on the address asks the frame around the page, as the
  /// foot does, and leaves the dialog open.
  void _showMoreInfo(BuildContext context) {
    // Taken here, inside the frame: the dialog is painted outside it.
    final openEmail = AppShell.emailOpenerOf(context);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        // With large system text on a small phone the sentence is taller
        // than the dialog: it scrolls, and the button stays in view.
        scrollable: true,
        title: const Text('Más información'),
        // A dialog is as wide as its text asks for: without a limit, a
        // desktop would paint the sentence in one line across the window.
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.formMaxWidth),
          // The sentence, with the address as a control of its own in the
          // middle: what does not fit in a line goes on to the next one.
          child: Wrap(
            spacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('¿Quieres saber más sobre este paquete? Escríbenos a'),
              AppLink(
                key: const Key('details_more_info_email'),
                label: AppFooter.contactEmail,
                onTap: () => openEmail(AppFooter.contactEmail),
              ),
              const Text('y te responderemos.'),
            ],
          ),
        ),
        actions: [
          AppButton.secondary(
            label: 'Cerrar',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: Column(
        key: const Key('details_includes'),
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: const Text('Qué incluye', style: AppTextStyles.h2),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            // The link is taller than a label, to be easy to tap: the
            // labels of its line are centred on it.
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final label in labels) _IncludedLabel(label: label),
              AppLink(
                key: const Key('details_more_info'),
                label: 'Más información',
                onTap: () => _showMoreInfo(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One thing the package includes: a check mark and its name, which goes
/// on to another line inside the label when it is longer than the page.
class _IncludedLabel extends StatelessWidget {
  const _IncludedLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.card,
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_outlined,
              size: AppSizes.iconSmall,
              color: AppColors.positive,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(child: Text(label, style: AppTextStyles.bodySmall)),
          ],
        ),
      ),
    );
  }
}

/// The text of the package, one paragraph for each line break the API
/// brings, without the one that lists what it includes. A package without
/// text paints nothing here.
class _Description extends StatelessWidget {
  const _Description({required this.paragraphs});

  /// The paragraphs to paint, in their order.
  final List<String> paragraphs;

  /// Widest the lines get, so they stay easy to read in a wide column.
  static const double _maxWidth = 720;

  @override
  Widget build(BuildContext context) {
    if (paragraphs.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Column(
          key: const Key('details_description'),
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: const Text(
                'Sobre esta experiencia',
                style: AppTextStyles.h2,
              ),
            ),
            for (final paragraph in paragraphs) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(paragraph, style: AppTextStyles.body),
            ],
          ],
        ),
      ),
    );
  }
}

/// Holds the place of the page while the catalog is asked for the package:
/// a line where the name goes, a block where the photos go and lines where
/// the data and the text go. A screen reader announces it once.
class _DetailsSkeleton extends StatelessWidget {
  const _DetailsSkeleton();

  static const double _nameHeight = 36;
  static const double _stripHeight = 64;
  static const double _lineHeight = 16;

  /// Part of the width the name and the last line of the text take.
  static const double _nameWidthFactor = 0.6;
  static const double _lastLineWidthFactor = 0.8;

  @override
  Widget build(BuildContext context) {
    final isPhone = ResponsiveHelper.isMobile(context);

    return Semantics(
      label: 'Cargando',
      child: ExcludeSemantics(
        child: AppContent(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const FractionallySizedBox(
                  widthFactor: _nameWidthFactor,
                  child: AppSkeleton(height: _nameHeight),
                ),
                const SizedBox(height: AppSpacing.lg),
                AspectRatio(
                  aspectRatio: isPhone
                      ? _phonePhotoAspectRatio
                      : _widePhotoAspectRatio,
                  child: const AppSkeleton(height: double.infinity),
                ),
                const SizedBox(height: AppSpacing.xl),
                const AppSkeleton(height: _stripHeight),
                const SizedBox(height: AppSpacing.xl),
                const AppSkeleton(height: _lineHeight),
                const SizedBox(height: AppSpacing.xs),
                const FractionallySizedBox(
                  widthFactor: _lastLineWidthFactor,
                  child: AppSkeleton(height: _lineHeight),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps its child in view while the column it stands in scrolls by.
///
/// The child starts at the top of the column. When the page scrolls and the
/// top of the column leaves the window, the child stays a little under the
/// top of the window, until the end of the column takes it along. A child
/// that does not fit in the window is never held: its end would be out of
/// reach.
///
/// It only moves its child when painting, so scrolling lays nothing out
/// again.
class _PinnedInColumn extends SingleChildRenderObjectWidget {
  const _PinnedInColumn({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPinnedInColumn(Scrollable.of(context).position);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPinnedInColumn renderObject,
  ) {
    renderObject.position = Scrollable.of(context).position;
  }
}

class _RenderPinnedInColumn extends RenderShiftedBox {
  _RenderPinnedInColumn(this._position) : super(null);

  /// Space kept between the top of the window and the held child.
  static const double _topInset = AppSpacing.xl;

  ScrollPosition _position;

  /// The position of the page: the child is moved again whenever it
  /// changes.
  set position(ScrollPosition value) {
    if (identical(value, _position)) return;
    if (attached) _position.removeListener(markNeedsPaint);
    _position = value;
    if (attached) _position.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _position.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _position.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(
      child.getDryLayout(constraints.widthConstraints()),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    // The child keeps its own height; this box takes the height of the
    // column, which is the room the child has to move in.
    child.layout(constraints.widthConstraints(), parentUsesSize: true);
    size = constraints.constrain(child.size);
  }

  /// How far down from the top of the column the child goes.
  double _shift(RenderBox child) {
    final viewport = RenderAbstractViewport.maybeOf(this);
    final room = size.height - child.size.height;
    if (viewport == null || room <= 0 || !_position.hasPixels) return 0;
    if (child.size.height + _topInset > _position.viewportDimension) return 0;

    // The scroll offset at which the top of the column reaches the top of
    // the window.
    final columnTop = viewport.getOffsetToReveal(this, 0).offset;
    return (_position.pixels + _topInset - columnTop).clamp(0, room);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    (child.parentData! as BoxParentData).offset = Offset(0, _shift(child));
    super.paint(context, offset);
  }
}
