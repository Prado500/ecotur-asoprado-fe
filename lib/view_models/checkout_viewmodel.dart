import 'package:flutter/foundation.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';
import '../services/url_opener_service.dart';
import 'payment_viewmodel.dart';

/// State of the page that confirms a reservation: one package on one day.
///
/// Confirming and paying are one tap (ADR-0010): it creates the reservation
/// and, as soon as the API says it exists, asks for its payment and opens
/// the payment page. From then on the payment has its own state, [payment],
/// and a failure there never creates another reservation.
///
/// The API turns down a booking (409) for several reasons and does not say
/// which with a code. One of them is that the tourist has a reservation
/// without paying, and then no other day would work: after a 409 the
/// tourist's reservations are asked for, and [unpaidReservation] holds that
/// one.
///
/// It does not navigate: the page decides where to go with what this
/// exposes.
class CheckoutViewModel extends ChangeNotifier {
  /// Creates the ViewModel of the reservation of the package [serviceId]
  /// for the day [day].
  CheckoutViewModel(
    this._reservationService,
    this._urlOpener, {
    required this.serviceId,
    required this.day,
  });

  /// What is said when the API answered and its answer could not be read.
  static const String _unreadableAnswer =
      'No pudimos leer la respuesta del servidor.';

  final ReservationService _reservationService;
  final UrlOpenerService _urlOpener;

  /// The id of the package to book.
  final int serviceId;

  /// The day to book: a calendar day.
  final DateTime day;

  bool _isConfirming = false;
  String? _errorMessage;
  bool _needsAnotherDate = false;
  Reservation? _unpaidReservation;

  /// Set as soon as the reservation exists; [payment] exposes it later.
  PaymentViewModel? _payment;
  bool _isDisposed = false;

  /// The state of a reservation that still waits for its payment.
  static const String _pendingStatus = 'pending';

  /// The group that holds every reservation of the tourist.
  static const String _allGroup = 'all';

  /// Whether the tap that confirms is still at work: creating the
  /// reservation and taking the tourist to pay it or, after a 409, looking
  /// for the one they have without paying.
  bool get isConfirming => _isConfirming;

  /// What the API answered when the reservation was not created, or `null`.
  String? get errorMessage => _errorMessage;

  /// Whether the API asked to correct what was sent (400 or 422): with the
  /// same day the answer would be the same, so the way out is another day.
  bool get needsAnotherDate => _needsAnotherDate;

  /// The reservation the tourist has without paying, when the API turned
  /// this one down (409) and there is one; `null` otherwise, also when it
  /// could not be asked for.
  Reservation? get unpaidReservation => _unpaidReservation;

  /// The reservation the API created, as it was last described; `null`
  /// before, and also while [isConfirming].
  Reservation? get reservation => payment?.reservation;

  /// The state of the payment of the reservation; `null` while there is no
  /// reservation to pay, and also while [isConfirming]: the page changes
  /// once, when the payment page is open or something failed.
  PaymentViewModel? get payment => _isConfirming ? null : _payment;

  /// Creates the reservation, asks for its payment and opens the payment
  /// page.
  ///
  /// It does nothing while a request runs or once the reservation exists,
  /// so a second tap never books twice. When creating fails nothing else is
  /// asked for.
  Future<void> confirm() async {
    if (_isConfirming || _payment != null) return;
    _isConfirming = true;
    _errorMessage = null;
    _needsAnotherDate = false;
    _unpaidReservation = null;
    _notify();

    final result = await _reservationService.createReservation(serviceId, day);
    // Whoever closed the page is not taken to pay: the reservation is in
    // their list, and it can be paid from there.
    if (_isDisposed) return;
    final payment = _paymentOf(result);
    if (payment != null) {
      _payment = payment;
      await payment.pay();
      if (_isDisposed) return;
      payment.addListener(_notify);
    } else if (result['statusCode'] == 409) {
      _unpaidReservation = await _findUnpaidReservation();
    }
    _isConfirming = false;
    _notify();
  }

  /// The state of the payment of the reservation a [result] of the API
  /// brings, or `null`, with the reason in [errorMessage], when it brings
  /// none.
  PaymentViewModel? _paymentOf(Map<String, dynamic> result) {
    if (result['success'] != true) {
      final statusCode = result['statusCode'];
      _errorMessage = result['message']?.toString() ?? _unreadableAnswer;
      _needsAnotherDate = statusCode == 400 || statusCode == 422;
      return null;
    }
    try {
      return PaymentViewModel(
        _reservationService,
        _urlOpener,
        reservation: Reservation.fromJson(
          result['data'] as Map<String, dynamic>,
        ),
      );
    } catch (e) {
      debugPrint('Error in CheckoutViewModel reading the reservation: $e');
      _errorMessage = _unreadableAnswer;
      return null;
    }
  }

  /// The reservation the tourist has waiting for its payment, or `null` when
  /// there is none or asking failed: what the API said about the booking is
  /// what the page tells either way.
  Future<Reservation?> _findUnpaidReservation() async {
    try {
      final unpaid = await _reservationService.fetchMine(
        group: _allGroup,
        status: _pendingStatus,
      );
      return unpaid.firstOrNull;
    } catch (e) {
      debugPrint('Error in CheckoutViewModel looking for an unpaid one: $e');
      return null;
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
