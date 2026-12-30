import 'package:flutter/foundation.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';
import '../services/url_opener_service.dart';

/// Where paying a reservation stands, as the payment panel paints it.
enum PaymentStage {
  /// Nothing was asked for yet: the panel offers to pay.
  idle,

  /// The API is being asked for the checkout.
  requesting,

  /// The checkout arrived: the amount, the deadline and the address of the
  /// payment page are known, and a tap opens it.
  ready,

  /// Asking for the checkout failed, and it can be asked for again.
  failed,

  /// The API answered that the reservation cannot be paid any more (409).
  notPayable,

  /// The API answered that the reservation is not the tourist's (404).
  notTheirs,

  /// The payment page was opened: the reservation is still pending as far
  /// as the API has said.
  confirming,

  /// The API answered that the reservation is no longer pending: it says
  /// in which state it is.
  settled,
}

/// State of the payment of one reservation: asking the API for the checkout,
/// opening the payment page and reading from the API what became of the
/// reservation (ADR-0006).
///
/// Paying takes two steps, and only the second one opens something. Asking
/// for the checkout opens nothing, so it needs no tap. Opening the payment
/// page happens on a tap, with the address already known, or a browser
/// would block it.
///
/// Whether the reservation is paid is never decided here: it is read from
/// the tourist's own reservations.
class PaymentViewModel extends ChangeNotifier {
  /// Creates the ViewModel of the payment of [reservation]. It starts with
  /// nothing asked for.
  PaymentViewModel(
    this._reservationService,
    this._urlOpener, {
    required Reservation reservation,
  }) : _reservation = reservation;

  /// The state of a reservation that still waits for its payment.
  static const String _pendingStatus = 'pending';

  /// The state of a reservation the API takes as paid.
  static const String _confirmedStatus = 'confirmed';

  /// The groups in which the API lists a tourist's reservations, in the
  /// order they are searched: a reservation that waits for its payment is
  /// among the upcoming ones.
  static const List<String> _groups = [
    'upcoming',
    'expired',
    'cancelled',
    'past',
  ];

  /// How many reservations of a group are asked for: the most the API
  /// gives at once.
  static const int _pageSize = 100;

  /// What is said when the API gave no message of its own.
  static const String _unreadableAnswer =
      'No pudimos leer la respuesta del servidor.';

  final ReservationService _reservationService;
  final UrlOpenerService _urlOpener;

  Reservation _reservation;
  PaymentStage _stage = PaymentStage.idle;
  PaymentCheckout? _checkout;
  String? _errorMessage;
  bool _isOpening = false;
  bool _openFailed = false;
  bool _isRefreshing = false;
  String? _refreshErrorMessage;
  bool _isDisposed = false;

  /// The reservation, as the API last described it.
  Reservation get reservation => _reservation;

  /// Where paying stands.
  PaymentStage get stage => _stage;

  /// What the API answered when asking for the checkout did not work, or
  /// `null`.
  String? get errorMessage => _errorMessage;

  /// What has to be paid, in pesos, or `null` while there is no checkout.
  double? get amount => _checkout?.amount;

  /// Until when the checkout can be paid, in UTC, or `null`.
  DateTime? get expiresAt => _checkout?.expiresAt;

  /// The address of the payment page, exactly as the API sent it, or `null`
  /// while there is no checkout.
  String? get checkoutUrl => _checkout?.checkoutUrl;

  /// Whether the payment page is being opened.
  bool get isOpening => _isOpening;

  /// Whether the last attempt to open the payment page did not open it.
  bool get openFailed => _openFailed;

  /// Whether the API is being asked what became of the reservation.
  bool get isRefreshing => _isRefreshing;

  /// Whether the API said that the reservation is confirmed. It is never
  /// true for having opened the payment page or for coming back from it.
  bool get isConfirmed => _reservation.status == _confirmedStatus;

  /// What went wrong when asking what became of the reservation, or `null`.
  String? get refreshErrorMessage => _refreshErrorMessage;

  /// Asks the API for the checkout of the reservation. It opens nothing.
  ///
  /// A new attempt and one that already existed arrive the same way and are
  /// treated the same. After a failure it asks again for the checkout only:
  /// the reservation already exists. It does nothing while a request runs
  /// or once there is an answer that cannot change.
  Future<void> requestCheckout() async {
    if (_stage != PaymentStage.idle && _stage != PaymentStage.failed) return;
    _stage = PaymentStage.requesting;
    _errorMessage = null;
    _notify();

    final result = await _reservationService.createPayment(_reservation.id);

    if (result['success'] == true) {
      try {
        _checkout = PaymentCheckout.fromJson(
          result['data'] as Map<String, dynamic>,
        );
        _stage = PaymentStage.ready;
      } catch (e) {
        debugPrint('Error in PaymentViewModel reading the checkout: $e');
        _errorMessage = _unreadableAnswer;
        _stage = PaymentStage.failed;
      }
    } else {
      _errorMessage = result['message']?.toString() ?? _unreadableAnswer;
      _stage = switch (result['statusCode']) {
        409 => PaymentStage.notPayable,
        404 => PaymentStage.notTheirs,
        _ => PaymentStage.failed,
      };
    }
    _notify();
  }

  /// Opens the payment page, with the address the API sent, untouched.
  ///
  /// It must be called from a tap. Once the page is open the payment is
  /// being confirmed; when it does not open, [openFailed] says so and the
  /// tap can be repeated. While the reservation is still pending it can be
  /// opened again.
  Future<void> openCheckout() async {
    final url = checkoutUrl;
    final canOpen =
        _stage == PaymentStage.ready || _stage == PaymentStage.confirming;
    if (url == null || !canOpen || _isOpening) return;
    _isOpening = true;
    _openFailed = false;
    _notify();

    // Nothing is awaited before this call: a browser only opens a tab
    // while the tap that asked for it is still being handled.
    final opened = await _urlOpener.open(url);

    _isOpening = false;
    _openFailed = !opened;
    if (opened) _stage = PaymentStage.confirming;
    _notify();
  }

  /// Asks the API what became of the reservation, once the payment page
  /// was opened.
  ///
  /// A reservation that is still pending leaves everything as it is. Any
  /// other state the API gives ends the wait. When the API does not list
  /// the reservation nothing changes: the client does not guess a state.
  Future<void> refresh() async {
    if (_stage != PaymentStage.confirming || _isRefreshing) return;
    _isRefreshing = true;
    _refreshErrorMessage = null;
    _notify();

    try {
      final found = await _findReservation();
      if (found != null) {
        _reservation = found;
        if (found.status != _pendingStatus) _stage = PaymentStage.settled;
      }
    } catch (e) {
      _refreshErrorMessage = e.toString().replaceAll('Exception: ', '');
    }
    _isRefreshing = false;
    _notify();
  }

  /// The reservation as the API lists it now, or `null` when no group has
  /// it. The API has no route for one reservation, so its groups are asked
  /// for one after another until it shows up.
  Future<Reservation?> _findReservation() async {
    for (final group in _groups) {
      final rows = await _reservationService.fetchMine(
        group: group,
        limit: _pageSize,
      );
      final found = rows.where((row) => row.id == _reservation.id).firstOrNull;
      if (found != null) return found;
    }
    return null;
  }

  /// Tells the listeners, unless the screen is already closed: an answer may
  /// arrive after it.
  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
