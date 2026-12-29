import 'package:flutter/foundation.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';
import '../services/url_opener_service.dart';
import 'payment_viewmodel.dart';

/// State of the page with the tourist's own reservations: one of the four
/// groups of the API at a time, 20 reservations at a time.
///
/// The API does not say how many reservations a group has, so whether there
/// are more is read from the last page: a full one may be followed by
/// another, a short one is the last. A reservation that still waits for its
/// payment gets the state of that payment too, so the page can offer to pay
/// it; the others have nothing to pay.
class MyReservationsViewModel extends ChangeNotifier {
  /// Creates the ViewModel on the group of the upcoming reservations, with
  /// nothing asked for yet. [_urlOpener] is what a payment opens its page
  /// with.
  MyReservationsViewModel(this._reservationService, this._urlOpener);

  /// The groups in which the API lists a tourist's reservations, in the
  /// order the page offers them. The first one is where the page opens.
  static const List<String> groups = [
    'upcoming',
    'past',
    'cancelled',
    'expired',
  ];

  /// How many reservations are asked for at once.
  static const int pageSize = 20;

  /// The state of a reservation that still waits for its payment.
  static const String _pendingStatus = 'pending';

  final ReservationService _reservationService;
  final UrlOpenerService _urlOpener;

  String _group = groups.first;
  List<Reservation> _reservations = const [];
  final Map<int, PaymentViewModel> _payments = {};
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasMore = false;
  bool _isLoadingMore = false;
  String? _loadMoreErrorMessage;
  bool _isDisposed = false;

  /// Counts the times the list was started over. An answer that arrives for
  /// an earlier count belongs to a group the person already left.
  int _generation = 0;

  /// The group on show, as the API names it.
  String get group => _group;

  /// The reservations of the group brought so far, in the order of the API.
  List<Reservation> get reservations => _reservations;

  /// Whether the first page of the group is being asked for.
  bool get isLoading => _isLoading;

  /// What went wrong when asking for the first page, or `null`.
  String? get errorMessage => _errorMessage;

  /// Whether the group may have more reservations than the ones brought:
  /// the last page arrived full.
  bool get hasMore => _hasMore;

  /// Whether the next page is being asked for.
  bool get isLoadingMore => _isLoadingMore;

  /// What went wrong when asking for the next page, or `null`. What was
  /// already brought stays.
  String? get loadMoreErrorMessage => _loadMoreErrorMessage;

  /// The state of the payment of [reservation], or `null` when it is not
  /// waiting for one.
  PaymentViewModel? paymentOf(Reservation reservation) =>
      _payments[reservation.id];

  /// Asks for the first page of the group on show and replaces what was
  /// brought. It is also how a failed load is tried again.
  Future<void> load() async {
    final generation = ++_generation;
    _replaceReservations(const []);
    _hasMore = false;
    _isLoading = true;
    _errorMessage = null;
    _isLoadingMore = false;
    _loadMoreErrorMessage = null;
    _notify();

    try {
      final page = await _reservationService.fetchMine(
        group: _group,
        limit: pageSize,
        offset: 0,
      );
      if (generation != _generation) return;
      _replaceReservations(page);
      _hasMore = page.length == pageSize;
    } catch (e) {
      if (generation != _generation) return;
      _errorMessage = _messageOf(e);
    }
    _isLoading = false;
    _notify();
  }

  /// Shows another [group] and asks for its first page. The group already
  /// on show is left as it is.
  Future<void> selectGroup(String group) async {
    if (group == _group) return;
    _group = group;
    await load();
  }

  /// Asks for the page after the last one and adds it to what was brought.
  ///
  /// It does nothing when the last page was short or while a request runs.
  /// When it fails, what was brought stays and [loadMoreErrorMessage] says
  /// why; calling it again tries the same page.
  Future<void> loadMore() async {
    if (!_hasMore || _isLoading || _isLoadingMore) return;
    final generation = _generation;
    _isLoadingMore = true;
    _loadMoreErrorMessage = null;
    _notify();

    try {
      final page = await _reservationService.fetchMine(
        group: _group,
        limit: pageSize,
        offset: _reservations.length,
      );
      if (generation != _generation) return;
      _reservations = [..._reservations, ...page];
      _addPayments(page);
      _hasMore = page.length == pageSize;
    } catch (e) {
      if (generation != _generation) return;
      _loadMoreErrorMessage = _messageOf(e);
    }
    _isLoadingMore = false;
    _notify();
  }

  /// Puts [reservations] in place of the ones brought so far. The payments
  /// of the ones that leave are closed with them.
  void _replaceReservations(List<Reservation> reservations) {
    for (final payment in _payments.values) {
      payment.dispose();
    }
    _payments.clear();
    _reservations = reservations;
    _addPayments(reservations);
  }

  /// Gives each of [reservations] that waits for its payment the state of
  /// that payment, with nothing asked for yet.
  void _addPayments(List<Reservation> reservations) {
    for (final reservation in reservations) {
      if (reservation.status != _pendingStatus) continue;
      _payments[reservation.id] = PaymentViewModel(
        _reservationService,
        _urlOpener,
        reservation: reservation,
      );
    }
  }

  /// What the service said went wrong, without the name of the exception.
  String _messageOf(Object error) =>
      error.toString().replaceAll('Exception: ', '');

  /// Tells the listeners, unless the screen is already closed: an answer may
  /// arrive after it.
  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    // An answer still on its way finds another count and is dropped.
    _generation++;
    for (final payment in _payments.values) {
      payment.dispose();
    }
    _payments.clear();
    super.dispose();
  }
}
