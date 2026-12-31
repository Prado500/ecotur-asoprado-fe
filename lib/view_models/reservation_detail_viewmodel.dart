import 'package:flutter/foundation.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';
import '../services/session_service.dart';
import '../services/url_opener_service.dart';
import '../utils/date_formatter.dart';
import 'payment_viewmodel.dart';

/// State of the page of one reservation of the tourist: the reservation, its
/// payments, whether it can be cancelled and, while it waits for its payment
/// or the tourist has just come back from paying it, the state of that
/// payment.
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

  /// The state of a reservation that is paid.
  static const String _confirmedStatus = 'confirmed';

  /// What is said when the API gave no message of its own.
  static const String _unreadableAnswer =
      'No pudimos leer la respuesta del servidor.';

  /// What is said when the reservation was cancelled and asking for it again
  /// failed: the person must not take the failure for the one of cancelling.
  static const String _cancelledNotRead =
      'Tu reserva quedó cancelada, pero no pudimos volver a cargarla.';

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
  bool _isCancelling = false;
  bool _wasJustCancelled = false;
  String? _cancelErrorMessage;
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

  /// Whether the page offers to cancel the reservation: the API allows it,
  /// says what is given back, and no payment is on its way (ADR-0013). It
  /// stays while the reservation is being cancelled.
  bool get canCancel {
    final reservation = this.reservation;
    return reservation != null &&
        reservation.canCancel &&
        reservation.refundIfCancelled != null &&
        !_isPaymentOnItsWay;
  }

  /// Whether the reservation is still active, is for today and can no longer
  /// be cancelled. Of one whose day is over there is nothing to say.
  bool get isTooLateToCancel {
    final reservation = this.reservation;
    return reservation != null &&
        !reservation.canCancel &&
        (reservation.status == _pendingStatus ||
            reservation.status == _confirmedStatus) &&
        reservation.reservationDate == todayInColombia();
  }

  /// Whether the reservation is being cancelled, until it is read again.
  bool get isCancelling => _isCancelling;

  /// Whether the reservation was cancelled from this page.
  bool get wasJustCancelled => _wasJustCancelled;

  /// Why the last attempt to cancel did not work, or `null`.
  String? get cancelErrorMessage => _cancelErrorMessage;

  /// Whether the tourist is on the way to pay, or came back with a payment
  /// the API has said nothing of. Cancelling then would leave a whole
  /// payment to be given back.
  bool get _isPaymentOnItsWay {
    final payment = _payment;
    if (payment == null) return false;
    return payment.isPaying ||
        switch (payment.stage) {
          PaymentStage.opened => true,
          PaymentStage.confirming => payment.isBackWithTransaction,
          _ => false,
        };
  }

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
      _errorMessage = _wasJustCancelled
          ? _cancelledNotRead
          : e.toString().replaceAll('Exception: ', '');
    }
    _isLoading = false;
    _notify();
  }

  /// Takes [reservation] as the one of the page, with the state of its
  /// payment when there is something to say of it. The state of the payment
  /// there was before is closed, and with it the question it was waiting to
  /// ask.
  void _take(Reservation reservation) {
    _forgetReservation();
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

  /// Leaves the page without a reservation and without the state of its
  /// payment.
  void _forgetReservation() {
    _payment?.dispose();
    _payment = null;
    _reservation = null;
  }

  /// Takes the tourist to pay the reservation. The transaction they came
  /// back with stops counting, also if the page is loaded again. It does
  /// nothing while the reservation is being cancelled.
  Future<void> pay() async {
    if (_isCancelling) return;
    _returnedTransactionId = null;
    _cancelErrorMessage = null;
    await _payment?.pay();
  }

  /// Cancels the reservation. [expectedRefund] is what the person read that
  /// they get back, as the API wrote it, and it is what is sent even if the
  /// API has said another amount since (ADR-0013).
  ///
  /// Once cancelled the reservation is read again, and so it is after a 409,
  /// which cancels nothing and means that what the page shows is old. After
  /// any other failure nothing changes. It does nothing while it runs, or
  /// when the reservation cannot be cancelled.
  Future<void> cancel(String expectedRefund) async {
    if (_isDisposed || _isCancelling || !canCancel) return;
    final generation = _generation;
    _isCancelling = true;
    _cancelErrorMessage = null;
    _notify();

    final result = await _reservationService.cancelReservation(
      reservationId,
      expectedRefund,
    );
    if (_isDisposed || generation != _generation) return;
    if (result['success'] == true) {
      _wasJustCancelled = true;
      // There is nothing left to say of a payment.
      _returnedTransactionId = null;
    } else {
      _cancelErrorMessage = result['message']?.toString() ?? _unreadableAnswer;
    }

    if (_wasJustCancelled || result['statusCode'] == 409) {
      final found = await _readAgain();
      if (_isDisposed || generation != _generation) return;
      if (found != null) {
        _take(found);
      } else if (_wasJustCancelled) {
        // What the page shows could still be paid, and it was cancelled.
        _forgetReservation();
        _errorMessage = _cancelledNotRead;
      }
    }
    _isCancelling = false;
    _notify();
  }

  /// The reservation as the API has it now, or `null` when it could not be
  /// read.
  Future<Reservation?> _readAgain() async {
    try {
      return await _reservationService.fetchOneOfMine(reservationId);
    } catch (e) {
      debugPrint('Error in ReservationDetailViewModel after cancelling: $e');
      return null;
    }
  }

  /// Brings the reservation when someone signs in, and forgets it when the
  /// session closes: it belongs to whoever was signed in.
  void _followSession() {
    if (!needsSignIn) {
      load();
      return;
    }
    _generation++;
    _forgetReservation();
    _isLoading = false;
    _errorMessage = null;
    _isNotFound = false;
    _isCancelling = false;
    _wasJustCancelled = false;
    _cancelErrorMessage = null;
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
