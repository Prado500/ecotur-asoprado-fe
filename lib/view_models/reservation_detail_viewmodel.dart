import 'package:flutter/foundation.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';
import '../services/session_service.dart';
import '../services/url_opener_service.dart';
import 'payment_viewmodel.dart';

/// State of the page of one reservation of the tourist: the reservation, its
/// payments and, while it waits for its payment or the tourist has just come
/// back from paying it, the state of that payment.
///
/// A reservation that does not exist and one of another account are the same
/// to the API, so [isNotFound] speaks of both.
///
/// The page can be opened without a session, because whoever comes back from
/// paying may have none (ADR-0010). This listens to the session: without one
/// nothing is asked for and [needsSignIn] says so, signing in brings the
/// reservation, and when the session closes the reservation is forgotten.
class ReservationDetailViewModel extends ChangeNotifier {
  /// Creates the ViewModel of the reservation [reservationId], with nothing
  /// asked for yet. [_urlOpener] is what a payment opens its page with.
  /// [returnedTransactionId] is the transaction the tourist came back from
  /// the payment page with, if they did. [newReservation] is the reservation
  /// when the API has just created it: it is here from the start, ready to be
  /// paid, and [load] does not ask for it (ADR-0012).
  ReservationDetailViewModel(
    this._reservationService,
    this._urlOpener,
    this._session, {
    required this.reservationId,
    String? returnedTransactionId,
    Reservation? newReservation,
  }) : hasReturnedFromPaying = returnedTransactionId != null,
       _returnedTransactionId = returnedTransactionId {
    _session.addListener(_followSession);
    if (newReservation != null) _take(newReservation);
  }

  /// The state of a reservation that still waits for its payment.
  static const String _pendingStatus = 'pending';

  final ReservationService _reservationService;
  final UrlOpenerService _urlOpener;
  final SessionService _session;

  /// The id the address of the page carries.
  final int reservationId;

  /// Whether the page was opened by coming back from the payment page. It
  /// does not change when the reservation is paid again.
  final bool hasReturnedFromPaying;

  /// The transaction the tourist came back with, until they pay again.
  String? _returnedTransactionId;
  Reservation? _reservation;
  PaymentViewModel? _payment;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isNotFound = false;
  bool _isDisposed = false;

  /// Counts the sessions that closed. An answer that arrives for an earlier
  /// count was asked for by whoever is no longer signed in.
  int _generation = 0;

  /// Whether the page has to ask for a session before anything else.
  bool get needsSignIn => !_session.isAuthenticated;

  /// The reservation, as the API last described it, or `null` while it is
  /// not known. Once its payment is asked about, the payment holds its
  /// newest state.
  Reservation? get reservation => _payment?.reservation ?? _reservation;

  /// The approved payments the API has for the reservation. None says
  /// nothing about whether it was paid.
  List<ReservationPayment> get payments => reservation?.payments ?? const [];

  /// The state of the payment of the reservation, or `null` when it was not
  /// waiting for one and nobody came back from paying it.
  PaymentViewModel? get payment => _payment;

  /// Whether the reservation is being asked for.
  bool get isLoading => _isLoading;

  /// What went wrong when asking for the reservation, or `null`.
  String? get errorMessage => _errorMessage;

  /// Whether the API answered that the tourist has no such reservation.
  bool get isNotFound => _isNotFound;

  /// Asks for the reservation. It is also how a failed load is tried again;
  /// it does nothing without a session, while a request runs or once the
  /// reservation is here.
  Future<void> load() async {
    if (needsSignIn || _isLoading || _reservation != null) return;
    final generation = _generation;
    _isLoading = true;
    _errorMessage = null;
    _isNotFound = false;
    _notify();

    try {
      final found = await _reservationService.fetchOneOfMine(reservationId);
      if (_isDisposed || generation != _generation) return;
      _isNotFound = found == null;
      if (found != null) _take(found);
    } catch (e) {
      if (generation != _generation) return;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }
    _isLoading = false;
    _notify();
  }

  /// Takes [reservation] as the one of the page, with the state of its
  /// payment when there is something to say of it.
  void _take(Reservation reservation) {
    _reservation = reservation;
    final isAboutPaying =
        reservation.status == _pendingStatus || _returnedTransactionId != null;
    if (!isAboutPaying) return;
    _payment = PaymentViewModel(
      _reservationService,
      _urlOpener,
      reservation: reservation,
      returnedTransactionId: _returnedTransactionId,
    )..addListener(_notify);
  }

  /// Takes the tourist to pay the reservation. The transaction they came
  /// back with stops counting, also if the page is loaded again.
  Future<void> pay() async {
    _returnedTransactionId = null;
    await _payment?.pay();
  }

  /// Brings the reservation when someone signs in, and forgets it when the
  /// session closes: it belongs to whoever was signed in.
  void _followSession() {
    if (!needsSignIn) {
      load();
      return;
    }
    _generation++;
    _payment?.dispose();
    _payment = null;
    _reservation = null;
    _isLoading = false;
    _errorMessage = null;
    _isNotFound = false;
    _notify();
  }

  /// Tells the listeners, unless the screen is already closed: an answer may
  /// arrive after it.
  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _session.removeListener(_followSession);
    _payment?.dispose();
    super.dispose();
  }
}
