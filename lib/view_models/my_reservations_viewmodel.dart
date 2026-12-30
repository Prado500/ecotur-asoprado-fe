import 'package:flutter/foundation.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';
import '../services/url_opener_service.dart';
import 'payment_viewmodel.dart';

/// State of the page with the tourist's own reservations: one of the five
/// groups of the API at a time, 20 reservations at a time.
///
/// The group that holds them all can be narrowed by state and by a range of
/// days of the service. The other groups already are a choice of state and
/// date, so the filters neither show nor travel there; they are kept for
/// when the person comes back to it.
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
    _allGroup,
  ];

  /// The group that holds every reservation, the only one with filters.
  static const String _allGroup = 'all';

  /// The states a reservation can be looked for by, in the order the page
  /// offers them.
  static const List<String> statuses = [
    _pendingStatus,
    'confirmed',
    'cancelled',
    'expired',
  ];

  /// How many days back and ahead of today the range of days reaches.
  static const int filterHorizonDays = 365;

  /// How many reservations are asked for at once.
  static const int pageSize = 20;

  /// The state of a reservation that still waits for its payment.
  static const String _pendingStatus = 'pending';

  final ReservationService _reservationService;
  final UrlOpenerService _urlOpener;

  String _group = groups.first;
  String? _status;
  DateTime? _dateFrom;
  DateTime? _dateTo;
  List<Reservation> _reservations = const [];

  /// How many reservations the API has given of the group. It is not how
  /// many are on show: one that came twice is shown once.
  int _receivedCount = 0;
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

  /// Whether the group on show can be narrowed with the filters.
  bool get canFilter => _group == _allGroup;

  /// The state chosen to look for, or `null` for any.
  String? get status => _status;

  /// The first day of the range chosen to look in, or `null`.
  DateTime? get dateFrom => _dateFrom;

  /// The last day of the range chosen to look in, or `null`.
  DateTime? get dateTo => _dateTo;

  /// Whether some filter narrows the group on show. Without reservations it
  /// tells "you have none" from "none matches".
  bool get isFiltered =>
      canFilter && (_status != null || _dateFrom != null || _dateTo != null);

  /// The earliest day a range can be made of.
  DateTime get firstFilterDay => _dayFromToday(-filterHorizonDays);

  /// The latest day a range can be made of.
  DateTime get lastFilterDay => _dayFromToday(filterHorizonDays);

  /// Whether the range can start on [day]: not after the day it ends on.
  bool canStartOn(DateTime day) {
    final dateTo = _dateTo;
    return dateTo == null || !day.isAfter(dateTo);
  }

  /// Whether the range can end on [day]: not before the day it starts on.
  bool canEndOn(DateTime day) {
    final dateFrom = _dateFrom;
    return dateFrom == null || !day.isBefore(dateFrom);
  }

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
    _receivedCount = 0;
    _hasMore = false;
    _isLoading = true;
    _errorMessage = null;
    _isLoadingMore = false;
    _loadMoreErrorMessage = null;
    _notify();

    try {
      final page = await _fetchPage();
      if (generation != _generation) return;
      _replaceReservations(page);
      _countPage(page);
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

  /// Looks for the reservations in the state [status], or in any with
  /// `null`, and asks for the first page of them.
  Future<void> selectStatus(String? status) async {
    if (status == _status) return;
    _status = status;
    await load();
  }

  /// Makes the range of days start on [day] and asks for its first page. A
  /// day after the end of the range changes nothing.
  Future<void> selectDateFrom(DateTime day) async {
    if (day == _dateFrom || !canStartOn(day)) return;
    _dateFrom = day;
    await load();
  }

  /// Makes the range of days end on [day] and asks for its first page. A
  /// day before the start of the range changes nothing.
  Future<void> selectDateTo(DateTime day) async {
    if (day == _dateTo || !canEndOn(day)) return;
    _dateTo = day;
    await load();
  }

  /// Takes every filter away and asks for the first page of the group.
  Future<void> clearFilters() async {
    if (!isFiltered) return;
    _status = null;
    _dateFrom = null;
    _dateTo = null;
    await load();
  }

  /// Asks for the page after the last one and adds it to what was brought.
  ///
  /// A reservation booked meanwhile moves the others one place, and the page
  /// starts with one that was already brought: that one is left out.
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
      final page = await _fetchPage();
      if (generation != _generation) return;
      final broughtIds = {for (final row in _reservations) row.id};
      final newRows = [
        for (final row in page)
          if (broughtIds.add(row.id)) row,
      ];
      _reservations = [..._reservations, ...newRows];
      _addPayments(newRows);
      _countPage(page);
    } catch (e) {
      if (generation != _generation) return;
      _loadMoreErrorMessage = _messageOf(e);
    }
    _isLoadingMore = false;
    _notify();
  }

  /// Asks for the page after what the API has already given, narrowed by
  /// the filters when the group takes them.
  Future<List<Reservation>> _fetchPage() {
    return _reservationService.fetchMine(
      group: _group,
      status: canFilter ? _status : null,
      dateFrom: canFilter ? _dateFrom : null,
      dateTo: canFilter ? _dateTo : null,
      limit: pageSize,
      offset: _receivedCount,
    );
  }

  /// Takes note of a [page] that arrived. It counts every row the API gave,
  /// also the ones left out: they are what the API counts from, and what
  /// says whether the page was full.
  void _countPage(List<Reservation> page) {
    _receivedCount += page.length;
    _hasMore = page.length == pageSize;
  }

  /// The calendar day [days] days from today.
  static DateTime _dayFromToday(int days) {
    final today = DateTime.now();
    return DateTime(today.year, today.month, today.day + days);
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
