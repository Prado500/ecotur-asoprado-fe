import 'package:flutter/foundation.dart';
import '../models/audit_log_model.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';
import '../utils/labels.dart';

/// One change of the history of a reservation, in the words a person reads.
class ReservationChange {
  /// Creates a change.
  const ReservationChange({
    required this.what,
    required this.when,
    required this.who,
  });

  /// What happened.
  final String what;

  /// The moment it happened.
  final DateTime when;

  /// Who did it: the system, the tourist, or the cédula of someone else.
  final String who;
}

/// State of the page of one reservation for an administrator: whose it is,
/// its payments, its history in words, and the record of its refund.
///
/// A refund cannot be undone or corrected (ADR-0015). So once the API has
/// recorded it, it is never offered again, even if the reservation cannot be
/// read after it; without an answer it is, because if the first one did
/// arrive the API says so with a 409.
class AdminReservationDetailViewModel extends ChangeNotifier {
  /// Creates the ViewModel of the reservation [reservationId], with nothing
  /// asked for yet.
  AdminReservationDetailViewModel(
    this._reservationService, {
    required this.reservationId,
  });

  /// How many changes of the history are shown before asking for the rest.
  static const int shortHistoryLength = 3;

  /// Who the API says acted when no person did.
  static const String _systemActor = 'system';

  /// What is said when the API gave no message of its own.
  static const String _unreadableAnswer =
      'No pudimos leer la respuesta del servidor.';

  final ReservationService _reservationService;

  /// The id the address of the page carries.
  final int reservationId;

  AdminReservationDetail? _detail;
  RecordedRefund? _recordedRefund;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isNotFound = false;
  bool _showsWholeHistory = false;
  bool _isRecording = false;
  String? _receiptError;
  String? _refundErrorMessage;
  bool _isDisposed = false;

  /// The reservation, as the API last described it, or `null` while it is
  /// not known.
  Reservation? get reservation => _detail?.reservation;

  /// Every payment of the reservation, whatever became of it.
  List<AdminPayment> get payments => _detail?.payments ?? const [];

  /// Whether the reservation is being asked for.
  bool get isLoading => _isLoading;

  /// What went wrong when asking for the reservation, or `null`.
  String? get errorMessage => _errorMessage;

  /// Whether the API answered that there is no such reservation.
  bool get isNotFound => _isNotFound;

  /// The changes on show, the last one first: the newest three, or all of
  /// them after [showWholeHistory].
  List<ReservationChange> get history {
    final trail = _detail?.auditTrail ?? const <AuditLogModel>[];
    final newestFirst = trail.reversed;
    return [
      for (final entry
          in _showsWholeHistory
              ? newestFirst
              : newestFirst.take(shortHistoryLength))
        ReservationChange(
          what: _whatHappened(entry),
          when: entry.timestamp,
          who: _whoDid(entry),
        ),
    ];
  }

  /// Whether the history has more changes than the ones on show.
  bool get hasMoreHistory =>
      !_showsWholeHistory &&
      (_detail?.auditTrail.length ?? 0) > shortHistoryLength;

  /// Whether the tourist is owed a refund that can be recorded here.
  bool get isRefundPending =>
      _recordedRefund == null && (reservation?.hasPendingRefund ?? false);

  /// Whether the refund is recorded as done.
  bool get isRefundDone =>
      _recordedRefund != null || reservation?.refundedAt != null;

  /// Whether there is anything to say of a refund: it is pending, it is done,
  /// or trying to record it told that there is none.
  bool get hasRefundToTell =>
      isRefundPending || isRefundDone || _refundErrorMessage != null;

  /// What is owed, or was given back, for having cancelled the reservation.
  double get refundAmount =>
      _recordedRefund?.amount ?? reservation?.refundAmount ?? 0;

  /// When the refund was recorded, or `null` while it is not.
  DateTime? get refundedAt =>
      _recordedRefund?.refundedAt ?? reservation?.refundedAt;

  /// The receipt the refund was recorded with, or `null` while it is not.
  String? get refundReceipt =>
      _recordedRefund?.receipt ?? reservation?.refundReceipt;

  /// Whether the refund is being recorded, until the reservation is read
  /// again.
  bool get isRecording => _isRecording;

  /// What is wrong with the receipt that was typed, or `null`.
  String? get receiptError => _receiptError;

  /// Why the last attempt to record the refund did not work, or `null`.
  String? get refundErrorMessage => _refundErrorMessage;

  /// Asks for the reservation. It is also how a failed load is tried again.
  /// It does nothing while a request runs or once the reservation is here.
  Future<void> load() async {
    if (_isLoading || _detail != null) return;
    _isLoading = true;
    _errorMessage = null;
    _isNotFound = false;
    _notify();

    try {
      _detail = await _reservationService.fetchOne(reservationId);
      _isNotFound = _detail == null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }
    _isLoading = false;
    _notify();
  }

  /// Shows every change. They are already here: nothing is asked for.
  void showWholeHistory() {
    _showsWholeHistory = true;
    _notify();
  }

  /// Whether [receipt] can be sent. A blank one cannot, and [receiptError]
  /// says so.
  bool checkReceipt(String receipt) {
    _receiptError = receipt.trim().isEmpty ? 'Escribe el comprobante.' : null;
    _notify();
    return _receiptError == null;
  }

  /// Forgets what was wrong with the receipt: the person is changing it.
  void clearReceiptError() {
    if (_receiptError == null) return;
    _receiptError = null;
    _notify();
  }

  /// Records the refund with [receipt].
  ///
  /// After it, and after a 409, which means that what the page shows is old,
  /// the reservation is read again. A 422 is about the receipt; any other
  /// failure leaves everything as it was, to be tried again. It does nothing
  /// while it runs, when nothing is owed or with a blank receipt.
  Future<void> recordRefund(String receipt) async {
    if (_isDisposed || _isRecording || !isRefundPending) return;
    if (!checkReceipt(receipt)) return;
    _isRecording = true;
    _refundErrorMessage = null;
    _notify();

    final sent = receipt.trim();
    final result = await _reservationService.recordRefund(reservationId, sent);
    if (_isDisposed) return;
    final statusCode = result['statusCode'];

    // A 200 whose body could not be read is a refund that was recorded too.
    if (result['success'] == true || statusCode == 200) {
      final data = result['data'];
      _recordedRefund = data is Map<String, dynamic>
          ? RecordedRefund.fromJson(data)
          : RecordedRefund(receipt: sent);
      await _readAgain();
    } else {
      final message = result['message']?.toString() ?? _unreadableAnswer;
      if (statusCode == 422) {
        _receiptError = message;
      } else {
        _refundErrorMessage = message;
      }
      if (statusCode == 409) await _readAgain();
    }
    _isRecording = false;
    _notify();
  }

  /// Puts the reservation as the API has it now in place of the one here,
  /// which stays when it cannot be read.
  Future<void> _readAgain() async {
    try {
      _detail = await _reservationService.fetchOne(reservationId) ?? _detail;
    } catch (e) {
      debugPrint('Error in AdminReservationDetailViewModel reading again: $e');
    }
  }

  /// What a change of the history did, in words. One the client does not
  /// know is told by what it is about and by what was done to it, never with
  /// the data of the API.
  String _whatHappened(AuditLogModel entry) {
    final entity = auditEntityLabel(entry.entityName);
    final changes = entry.changes ?? const <String, dynamic>{};
    final status = changes['status'];

    return switch ((entry.entityName, entry.action)) {
      ('Reservation', 'CREATE') => 'Reserva creada',
      ('Reservation', 'UPDATE') when status is Map =>
        '$entity: ${reservationStatusLabel('${status['old']}')} → '
            '${reservationStatusLabel('${status['new']}')}',
      ('Reservation', 'UPDATE') when changes.containsKey('refunded_at') =>
        'Devolución registrada',
      // A second transaction of the same attempt is stored with its outcome:
      // nobody started it here.
      ('PaymentAttempt', 'CREATE')
          when status is String && status != 'pending' =>
        '$entity: ${paymentStatusLabel(status)}',
      ('PaymentAttempt', 'CREATE') => 'Pago iniciado',
      ('PaymentAttempt', 'UPDATE') when status is Map =>
        '$entity: ${paymentStatusLabel('${status['old']}')} → '
            '${paymentStatusLabel('${status['new']}')}',
      _ => '$entity: ${auditActionLabel(entry.action)}',
    };
  }

  /// Who made a change. The API gives a cédula and no name.
  String _whoDid(AuditLogModel entry) {
    if (entry.performedBy == _systemActor) return 'Sistema';
    if (entry.performedBy == reservation?.cedula) return 'El turista';
    return entry.performedBy;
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
