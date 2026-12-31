import 'dart:async';

import 'package:flutter/foundation.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';
import '../services/url_opener_service.dart';

/// Where paying a reservation stands, as the payment panel paints it.
///
/// That the payment page is being asked for is not one of them: it happens
/// over the stage the person tapped on, and [PaymentViewModel.isPaying] says
/// it.
enum PaymentStage {
  /// Nothing was asked for yet: the panel offers to pay.
  idle,

  /// The payment page was opened, and the person is on the way to it.
  opened,

  /// The payment page did not open, and it can be tried again.
  notOpened,

  /// Asking for the payment failed, and it can be asked for again.
  failed,

  /// The API answered that the reservation cannot be paid any more (409).
  notPayable,

  /// The API answered that the reservation is not the tourist's (404).
  notTheirs,

  /// The person came back from the payment page, and the reservation is
  /// still pending as far as the API has said. Whether there is a payment to
  /// confirm is what [PaymentViewModel.isBackWithTransaction] says.
  confirming,

  /// The API gives the transaction the person came back with as one that
  /// was not approved: the reservation can be paid again.
  notApproved,

  /// The API lists an attempt that was not approved, and nobody knows
  /// whether it was the last one: the reservation can be paid again, and
  /// asked about again (ADR-0011).
  attemptNotApproved,

  /// The API answered that the reservation is no longer pending: it says
  /// in which state it is.
  settled,
}

/// State of the payment of one reservation: taking the tourist to the
/// payment page and reading from the API what became of the reservation
/// (ADR-0010).
///
/// Paying takes one tap: [pay] asks for the payment and opens its page. On
/// the web the page takes the place of the application, which starts again
/// when the tourist comes back; the address then carries the transaction.
///
/// What is said of a payment is never decided here. A reservation is paid
/// when the API says so, and a transaction was not approved only when the
/// API lists that very one. One the API does not know yet is being
/// confirmed, and it is asked for again three times without anyone tapping.
///
/// Whoever comes back with the arrow of the browser brings no transaction.
/// Then an attempt that was not approved is told as just that, an attempt,
/// and after paying here only when it was not there before (ADR-0011).
class PaymentViewModel extends ChangeNotifier {
  /// Creates the ViewModel of the payment of [reservation], with nothing
  /// asked for. [returnedTransactionId] is the transaction the tourist came
  /// back from the payment page with, if they did.
  PaymentViewModel(
    this._reservationService,
    this._urlOpener, {
    required Reservation reservation,
    String? returnedTransactionId,
  }) : _reservation = reservation,
       _returnedTransactionId = returnedTransactionId,
       _isBackWithTransaction = returnedTransactionId != null {
    _read(reservation);
    if (_stage == PaymentStage.confirming) _askAgainLater(_waits);
  }

  /// The state of a reservation that still waits for its payment.
  static const String _pendingStatus = 'pending';

  /// The state of a reservation the API takes as paid.
  static const String _confirmedStatus = 'confirmed';

  /// How long to wait before each of the times the API is asked again by
  /// itself, counted from the answer before it. The word of the gateway
  /// takes about seven seconds to reach the API.
  static const List<Duration> _waits = [
    Duration(seconds: 3),
    Duration(seconds: 5),
    Duration(seconds: 8),
  ];

  /// What is said when the API gave no message of its own.
  static const String _unreadableAnswer =
      'No pudimos leer la respuesta del servidor.';

  final ReservationService _reservationService;
  final UrlOpenerService _urlOpener;

  Reservation _reservation;

  /// The transaction the notices speak of, until the reservation is paid
  /// again.
  String? _returnedTransactionId;
  bool _isBackWithTransaction;

  /// The transactions that were not approved when the payment page was last
  /// opened from here, one entry per payment and `null` for the ones without
  /// an identifier. Empty until then: every one the API lists counts.
  List<String?> _unapprovedBeforePaying = const [];
  PaymentStage _stage = PaymentStage.idle;
  bool _isPaying = false;
  DateTime? _checkoutExpiresAt;
  String? _errorMessage;
  bool _isRefreshing = false;
  String? _refreshErrorMessage;
  Timer? _nextQuestion;
  bool _isDisposed = false;

  /// The reservation, as the API last described it.
  Reservation get reservation => _reservation;

  /// Where paying stands.
  PaymentStage get stage => _stage;

  /// Whether the person came back with a transaction, so there is a payment
  /// to confirm. It is no longer so when they come back from the payment
  /// page they opened from here: without a transaction nobody knows whether
  /// they paid.
  bool get isBackWithTransaction => _isBackWithTransaction;

  /// Whether the payment is being asked for or its page is being opened.
  bool get isPaying => _isPaying;

  /// What the API answered when asking for the payment did not work, or
  /// `null`.
  String? get errorMessage => _errorMessage;

  /// Until when the reservation can be paid, in UTC, or `null` when the API
  /// has not said.
  DateTime? get expiresAt => _checkoutExpiresAt ?? _reservation.expiresAt;

  /// Whether the API is being asked what became of the reservation.
  bool get isRefreshing => _isRefreshing;

  /// Whether the API said that the reservation is confirmed. It is never
  /// true for having opened the payment page or for coming back from it.
  bool get isConfirmed => _reservation.status == _confirmedStatus;

  /// What went wrong when asking what became of the reservation, or `null`.
  String? get refreshErrorMessage => _refreshErrorMessage;

  /// Whether paying can still lead somewhere.
  bool get _canPay => switch (_stage) {
    PaymentStage.settled ||
    PaymentStage.notPayable ||
    PaymentStage.notTheirs => false,
    _ => true,
  };

  /// Whether what became of the reservation can be asked about: the person
  /// is back from the payment page, or an attempt was not approved and
  /// another one may be on its way.
  bool get _canRefresh =>
      !_isPaying &&
      (_stage == PaymentStage.confirming ||
          _stage == PaymentStage.attemptNotApproved);

  /// Asks for the payment of the reservation and opens its page, with the
  /// address the API sent, untouched.
  ///
  /// It is also how a failure is tried again and how the tourist goes back
  /// to the payment page: asking again while an attempt has no outcome gives
  /// that same attempt. It does nothing while it runs, or once the API gave
  /// an answer that cannot change. The transaction the tourist came back
  /// with stops counting: what follows is about another one.
  Future<void> pay() async {
    if (_isPaying || !_canPay) return;
    _isPaying = true;
    _returnedTransactionId = null;
    _nextQuestion?.cancel();
    _notify();

    final result = await _reservationService.createPayment(_reservation.id);
    // Whoever closed the page in the meantime is not taken out of the one
    // they are on; and an answer that was on its way may have said that
    // there is nothing left to pay.
    if (!_isDisposed && _canPay) await _follow(result);
    _isPaying = false;
    _notify();
  }

  /// Does what the [result] of asking for the payment calls for: opens the
  /// payment page, or keeps the reason why there is none to open.
  Future<void> _follow(Map<String, dynamic> result) async {
    if (result['success'] != true) {
      final statusCode = result['statusCode'];
      // The payment may have confirmed the reservation already: the API is
      // asked before anything is said.
      if (statusCode == 409 && await _isNoLongerPending()) return;
      _errorMessage = result['message']?.toString() ?? _unreadableAnswer;
      _stage = switch (statusCode) {
        409 => PaymentStage.notPayable,
        404 => PaymentStage.notTheirs,
        _ => PaymentStage.failed,
      };
      return;
    }

    final PaymentCheckout checkout;
    try {
      checkout = PaymentCheckout.fromJson(
        result['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Error in PaymentViewModel reading the checkout: $e');
      _errorMessage = _unreadableAnswer;
      _stage = PaymentStage.failed;
      return;
    }
    _checkoutExpiresAt = checkout.expiresAt;
    _unapprovedBeforePaying = [
      for (final payment in _reservation.unapprovedPayments)
        payment.gatewayTransactionId,
    ];
    final isOpen = await _urlOpener.open(checkout.checkoutUrl);
    _stage = isOpen ? PaymentStage.opened : PaymentStage.notOpened;
  }

  /// Reads the reservation again and says whether it stopped waiting for its
  /// payment. When it could not be read, the answer is no.
  Future<bool> _isNoLongerPending() async {
    try {
      final found = await _reservationService.fetchOneOfMine(_reservation.id);
      if (found != null) _read(found);
    } catch (e) {
      debugPrint('Error in PaymentViewModel after a 409: $e');
    }
    return _stage == PaymentStage.settled;
  }

  /// Asks the API what became of the reservation, once the person is back
  /// from the payment page or while an attempt is told as not approved.
  ///
  /// It does nothing at any other moment. When the API does not have the
  /// reservation nothing changes: the client does not guess a state.
  Future<void> refresh() async {
    // Whoever asks after the page was opened is back from it.
    if (_stage == PaymentStage.opened) {
      _stage = PaymentStage.confirming;
      _isBackWithTransaction = false;
    }
    if (!_canRefresh || _isRefreshing) return;
    _isRefreshing = true;
    _refreshErrorMessage = null;
    _notify();

    try {
      final found = await _reservationService.fetchOneOfMine(_reservation.id);
      if (found != null) _read(found);
    } catch (e) {
      _refreshErrorMessage = e.toString().replaceAll('Exception: ', '');
    }
    _isRefreshing = false;
    _notify();
  }

  /// Takes [reservation] as the newest one and moves to the stage it leads
  /// to: its own state rules over everything, and only while it is pending
  /// there is something to say of the transaction the tourist came back
  /// with. Without one, a pending reservation changes nothing unless it
  /// brings an attempt that was not approved and that counts.
  void _read(Reservation reservation) {
    _reservation = reservation;
    if (reservation.status != _pendingStatus) {
      _stage = PaymentStage.settled;
      return;
    }
    final transactionId = _returnedTransactionId;
    if (transactionId == null) {
      // An answer that was on its way when the person tapped to pay does
      // not move what they are looking at.
      final canTellOfAttempt = _stage == PaymentStage.idle || _canRefresh;
      if (canTellOfAttempt && _hasNewUnapproved(reservation)) {
        _stage = PaymentStage.attemptNotApproved;
      }
      return;
    }
    final wasNotApproved = reservation.unapprovedPayments.any(
      (payment) => payment.gatewayTransactionId == transactionId,
    );
    _stage = wasNotApproved
        ? PaymentStage.notApproved
        : PaymentStage.confirming;
  }

  /// Whether [reservation] brings a payment that was not approved and was not
  /// there when the payment page was last opened from here. They are matched
  /// one to one, because several may have no identifier.
  bool _hasNewUnapproved(Reservation reservation) {
    final known = [..._unapprovedBeforePaying];
    return reservation.unapprovedPayments.any(
      (payment) => !known.remove(payment.gatewayTransactionId),
    );
  }

  /// Asks the API again once per entry of [waits], each one after the
  /// answer to the one before, and stops as soon as there is something to
  /// say. After the last one the person can still ask.
  void _askAgainLater(List<Duration> waits) {
    if (waits.isEmpty) return;
    _nextQuestion = Timer(waits.first, () async {
      await refresh();
      final isStillWaiting =
          !_isDisposed &&
          _returnedTransactionId != null &&
          _stage == PaymentStage.confirming;
      if (isStillWaiting) _askAgainLater(waits.sublist(1));
    });
  }

  /// Tells the listeners, unless the screen is already closed: an answer may
  /// arrive after it.
  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _nextQuestion?.cancel();
    super.dispose();
  }
}
