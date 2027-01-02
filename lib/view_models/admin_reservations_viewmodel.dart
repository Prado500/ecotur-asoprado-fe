import 'dart:async';

import 'package:flutter/foundation.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';

/// What the list of the administration shows: everything, or only what
/// ASOPRADO still has to give back.
enum AdminReservationGroup {
  /// The reservations of every tourist.
  all,

  /// The cancelled ones whose refund is not recorded as done.
  pendingRefunds,
}

/// State of the list with the reservations of every tourist, 20 at a time.
///
/// It is narrowed by a text, a state, a package and a range of days of the
/// service, all at once, and it has two orders. Every choice asks for the
/// list again; the text, after a short pause, so a word is asked for once and
/// not letter by letter. The group of the pending refunds already is a choice
/// of state, so the state neither shows nor travels there.
///
/// The API does not say how many reservations there are, so whether there are
/// more is read from the last page: a full one may be followed by another.
class AdminReservationsViewModel extends ChangeNotifier {
  /// Creates the ViewModel on every reservation, with nothing asked for yet.
  AdminReservationsViewModel(this._reservationService);

  /// The states the list can be narrowed by, in the order the page offers
  /// them.
  static const List<String> statuses = [
    'pending',
    'confirmed',
    'cancelled',
    'expired',
    'live',
  ];

  /// The order the page opens with: the last one booked, first.
  static const String newestSort = 'newest';

  /// The order that puts the earliest day of the service first.
  static const String serviceDaySort = 'service_day';

  /// How many reservations are asked for at once.
  static const int pageSize = 20;

  /// The longest text the API takes to search by.
  static const int maxSearchLength = 150;

  /// How long the person stops typing before the text is looked for.
  static const Duration searchPause = Duration(milliseconds: 400);

  /// How many days back and ahead of today the range of days reaches.
  static const int _filterHorizonDays = 365;

  /// What the API calls the group of the pending refunds.
  static const String _pendingRefundsStatus = 'refund_pending';

  final ReservationService _reservationService;

  AdminReservationGroup _group = AdminReservationGroup.all;
  String _searchText = '';
  String? _status;
  int? _packageId;
  DateTime? _dateFrom;
  DateTime? _dateTo;
  String _sort = newestSort;

  /// What the list on show was asked for with. The next page goes with it
  /// too, also while the person types something else.
  ReservationFilters _appliedFilters = const ReservationFilters();

  List<PackageChoice> _packages = const [];
  List<Reservation> _reservations = const [];

  /// How many reservations the API has given. It is not how many are on
  /// show: one that came twice is shown once.
  int _receivedCount = 0;
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasMore = false;
  bool _isLoadingMore = false;
  String? _loadMoreErrorMessage;
  Timer? _searchTimer;
  bool _isDisposed = false;

  /// Counts the times the list was started over. An answer that arrives for
  /// an earlier count belongs to a choice the person already changed.
  int _generation = 0;

  /// The group on show.
  AdminReservationGroup get group => _group;

  /// Whether the state can be chosen in the group on show.
  bool get canFilterByStatus => _group == AdminReservationGroup.all;

  /// The state chosen to look for, or `null` for any.
  String? get status => _status;

  /// The package chosen to look for, or `null` for any.
  int? get packageId => _packageId;

  /// The first day of the range chosen to look in, or `null`.
  DateTime? get dateFrom => _dateFrom;

  /// The last day of the range chosen to look in, or `null`.
  DateTime? get dateTo => _dateTo;

  /// The order of the list, as the API names it.
  String get sort => _sort;

  /// The packages to choose from, or none when they did not arrive: then
  /// there is no choosing, and everything else works.
  List<PackageChoice> get packages => _packages;

  /// Whether the list on show is narrowed by something other than its group.
  /// Without reservations it tells "there are none" from "none matches".
  bool get isFiltered =>
      (_appliedFilters.search ?? '').isNotEmpty ||
      _appliedFilters.serviceId != null ||
      _appliedFilters.dateFrom != null ||
      _appliedFilters.dateTo != null ||
      (canFilterByStatus && _appliedFilters.status != null);

  /// Whether there is something for [clearFilters] to take away: a filter, a
  /// text still to be looked for or another order.
  bool get canClearFilters =>
      isFiltered || _searchText.trim().isNotEmpty || _sort != newestSort;

  /// The earliest day a range can be made of.
  DateTime get firstFilterDay => _dayFromToday(-_filterHorizonDays);

  /// The latest day a range can be made of.
  DateTime get lastFilterDay => _dayFromToday(_filterHorizonDays);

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

  /// The reservations brought so far, in the order of the API.
  List<Reservation> get reservations => _reservations;

  /// Whether the first page is being asked for.
  bool get isLoading => _isLoading;

  /// What went wrong when asking for the first page, or `null`.
  String? get errorMessage => _errorMessage;

  /// Whether there may be more reservations than the ones brought: the last
  /// page arrived full.
  bool get hasMore => _hasMore;

  /// Whether the next page is being asked for.
  bool get isLoadingMore => _isLoadingMore;

  /// What went wrong when asking for the next page, or `null`. What was
  /// already brought stays.
  String? get loadMoreErrorMessage => _loadMoreErrorMessage;

  /// Brings the page up to date each time it comes to the front: the list
  /// with the choices it has and, while there are none, the packages.
  Future<void> refresh() async {
    await Future.wait([load(), if (_packages.isEmpty) _loadPackages()]);
  }

  /// Asks for the first page with every choice made so far, also a text that
  /// was still waiting, and replaces what was brought. It is also how a
  /// failed load is tried again.
  Future<void> load() async {
    _searchTimer?.cancel();
    final generation = ++_generation;
    _appliedFilters = ReservationFilters(
      search: _searchText.trim(),
      status: canFilterByStatus ? _status : _pendingRefundsStatus,
      serviceId: _packageId,
      dateFrom: _dateFrom,
      dateTo: _dateTo,
      sort: _sort,
    );
    _reservations = const [];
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
      _addPage(page);
    } catch (e) {
      if (generation != _generation) return;
      _errorMessage = _messageOf(e);
    }
    _isLoading = false;
    _notify();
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
      final page = await _fetchPage();
      if (generation != _generation) return;
      _addPage(page);
    } catch (e) {
      if (generation != _generation) return;
      _loadMoreErrorMessage = _messageOf(e);
    }
    _isLoadingMore = false;
    _notify();
  }

  /// Shows another [group], with the choices that were already made.
  Future<void> selectGroup(AdminReservationGroup group) async {
    if (group == _group) return;
    _group = group;
    await load();
  }

  /// Looks for the tourists whose name or e-mail has [text], once the person
  /// stops typing. A blank one looks for everyone.
  void search(String text) {
    _searchTimer?.cancel();
    _searchText = text;
    if (text.trim() != (_appliedFilters.search ?? '')) {
      _searchTimer = Timer(searchPause, load);
    }
    _notify();
  }

  /// Looks for the reservations in the state [status], or in any with `null`.
  Future<void> selectStatus(String? status) async {
    if (status == _status) return;
    _status = status;
    await load();
  }

  /// Looks for the reservations of the package [packageId], or of any with
  /// `null`.
  Future<void> selectPackage(int? packageId) async {
    if (packageId == _packageId) return;
    _packageId = packageId;
    await load();
  }

  /// Makes the range of days start on [day]. A day after its end changes
  /// nothing.
  Future<void> selectDateFrom(DateTime day) async {
    if (day == _dateFrom || !canStartOn(day)) return;
    _dateFrom = day;
    await load();
  }

  /// Makes the range of days end on [day]. A day before its start changes
  /// nothing.
  Future<void> selectDateTo(DateTime day) async {
    if (day == _dateTo || !canEndOn(day)) return;
    _dateTo = day;
    await load();
  }

  /// Puts the list in the order [sort], or in the first one with `null`.
  Future<void> selectSort(String? sort) async {
    final chosen = sort ?? newestSort;
    if (chosen == _sort) return;
    _sort = chosen;
    await load();
  }

  /// Takes the text and every filter away, and goes back to the first order.
  /// The group stays.
  Future<void> clearFilters() async {
    if (!canClearFilters) return;
    _searchText = '';
    _status = null;
    _packageId = null;
    _dateFrom = null;
    _dateTo = null;
    _sort = newestSort;
    await load();
  }

  /// Asks for the packages to choose from. Without them the page works, so a
  /// failure is not told to the person.
  Future<void> _loadPackages() async {
    try {
      _packages = await _reservationService.fetchPackageChoices();
      _notify();
    } catch (e) {
      debugPrint('Error in AdminReservationsViewModel with the packages: $e');
    }
  }

  /// Asks for the page after what the API has already given.
  Future<List<Reservation>> _fetchPage() => _reservationService.fetchAll(
    filters: _appliedFilters,
    limit: pageSize,
    offset: _receivedCount,
  );

  /// Adds a [page] that arrived to what was brought.
  ///
  /// A reservation booked meanwhile moves the others one place, and the page
  /// starts with one that was already brought: that one is left out. It is
  /// counted all the same: it is what the API counts from, and what says
  /// whether the page was full.
  void _addPage(List<Reservation> page) {
    final broughtIds = {for (final row in _reservations) row.id};
    _reservations = [
      ..._reservations,
      for (final row in page)
        if (broughtIds.add(row.id)) row,
    ];
    _receivedCount += page.length;
    _hasMore = page.length == pageSize;
  }

  /// The calendar day [days] days from today.
  static DateTime _dayFromToday(int days) {
    final today = DateTime.now();
    return DateTime(today.year, today.month, today.day + days);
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
    _searchTimer?.cancel();
    // An answer still on its way finds another count and is dropped.
    _generation++;
    super.dispose();
  }
}
