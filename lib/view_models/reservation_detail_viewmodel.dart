import 'package:flutter/foundation.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';
import '../services/url_opener_service.dart';
import 'payment_viewmodel.dart';

/// State of the page of one reservation of the tourist: the reservation, its
/// payments and, while it waits for its payment, the state of paying it.
///
/// A reservation that does not exist and one of another account are the same
/// to the API, so [isNotFound] speaks of both.
class ReservationDetailViewModel extends ChangeNotifier {
  /// Creates the ViewModel of the reservation [reservationId], with nothing
  /// asked for yet. [_urlOpener] is what a payment opens its page with.
  ReservationDetailViewModel(
    this._reservationService,
    this._urlOpener, {
    required this.reservationId,
  });

  /// The state of a reservation that still waits for its payment.
  static const String _pendingStatus = 'pending';

  final ReservationService _reservationService;
  final UrlOpenerService _urlOpener;

  /// The id the address of the page carries.
  final int reservationId;

  Reservation? _reservation;
  PaymentViewModel? _payment;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isNotFound = false;
  bool _hasAskedForPayments = false;
  bool _isDisposed = false;

  /// The reservation, as the API last described it, or `null` while it is
  /// not known. Once its payment is asked about, the payment holds its
  /// newest state.
  Reservation? get reservation => _payment?.reservation ?? _reservation;

  /// The approved payments the API has for the reservation. None says
  /// nothing about whether it was paid.
  List<ReservationPayment> get payments => _reservation?.payments ?? const [];

  /// The state of the payment of the reservation, or `null` when it was not
  /// waiting for one.
  PaymentViewModel? get payment => _payment;

  /// Whether the reservation is being asked for.
  bool get isLoading => _isLoading;

  /// What went wrong when asking for the reservation, or `null`.
  String? get errorMessage => _errorMessage;

  /// Whether the API answered that the tourist has no such reservation.
  bool get isNotFound => _isNotFound;

  /// Asks for the reservation. It is also how a failed load is tried again;
  /// it does nothing while a request runs or once the reservation is here.
  Future<void> load() async {
    if (_isLoading || _reservation != null) return;
    _isLoading = true;
    _errorMessage = null;
    _isNotFound = false;
    _notify();

    try {
      final found = await _reservationService.fetchOneOfMine(reservationId);
      if (_isDisposed) return;
      _reservation = found;
      _isNotFound = found == null;
      if (found != null && found.status == _pendingStatus) {
        _payment = PaymentViewModel(
          _reservationService,
          _urlOpener,
          reservation: found,
        )..addListener(_followPayment);
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }
    _isLoading = false;
    _notify();
  }

  /// Passes on what happens to the payment. When the reservation stops
  /// waiting for it, the payment that settled it is asked for too.
  void _followPayment() {
    _notify();
    if (_payment?.stage == PaymentStage.settled && !_hasAskedForPayments) {
      _hasAskedForPayments = true;
      _loadPayments();
    }
  }

  /// Asks for the reservation again, for the payments it has now. The page
  /// already says in which state it is, so a failure changes nothing.
  Future<void> _loadPayments() async {
    try {
      final found = await _reservationService.fetchOneOfMine(reservationId);
      if (found == null) return;
      _reservation = found;
      _notify();
    } catch (e) {
      debugPrint('Error in ReservationDetailViewModel (payments): $e');
    }
  }

  /// Tells the listeners, unless the screen is already closed: an answer may
  /// arrive after it.
  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _payment?.dispose();
    super.dispose();
  }
}
