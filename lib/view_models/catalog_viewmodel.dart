import 'package:flutter/foundation.dart';
import '../models/tourist_service_model.dart';
import '../services/catalog_service.dart';

/// State of the public cover: the packages, the category that filters them
/// and which of them have no day to book.
class CatalogViewModel extends ChangeNotifier {
  /// Creates the ViewModel over the service that brings the packages.
  CatalogViewModel(this._catalogService);

  /// How many days ahead the catalog asks about when it looks for a day to
  /// book. The API leaves out the days beyond today plus 365, so asking for
  /// more would say nothing new.
  static const int availabilityHorizonDays = 365;

  final CatalogService _catalogService;

  List<TouristService> _services = [];
  final Set<int> _comingSoonIds = {};
  bool _isLoading = false;
  String? _errorMessage;
  String? _selectedCategory;
  bool _isDisposed = false;

  /// The packages to show: all of them, or only those of
  /// [selectedCategory] when one is chosen.
  List<TouristService> get visibleServices {
    final category = _selectedCategory;
    if (category == null) return _services;
    return _services.where((service) => service.category == category).toList();
  }

  /// The categories that have at least one package, each one once and in
  /// the order in which the API lists their packages. There is no route of
  /// categories: they come out of the packages.
  List<String> get categories {
    final found = <String>{};
    for (final service in _services) {
      if (service.category.isNotEmpty) found.add(service.category);
    }
    return found.toList();
  }

  /// The photos of the strip under the cover: the main photo of each
  /// package that has one, in the order of the API.
  ///
  /// Every package counts, also while [selectedCategory] leaves only some
  /// of the cards: the strip shows what there is, not what is filtered. It
  /// is empty when the catalog is, when asking for it failed and when no
  /// package has a photo.
  List<String> get stripPhotoUrls => [
    for (final service in _services)
      if (service.primaryImageUrl.isNotEmpty) service.primaryImageUrl,
  ];

  /// The category that filters the packages, or `null` when all are shown.
  String? get selectedCategory => _selectedCategory;

  /// Whether the packages are being asked for.
  bool get isLoading => _isLoading;

  /// What went wrong when asking for the packages, or `null`.
  String? get errorMessage => _errorMessage;

  /// Whether the API answered that [service] has no day to book.
  ///
  /// It is false while that answer has not arrived and when asking failed:
  /// "Próximamente" is only said when the API says so.
  bool isComingSoon(TouristService service) =>
      _comingSoonIds.contains(service.id);

  /// Leaves only the packages of [category]; with `null`, shows them all.
  void selectCategory(String? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _notify();
  }

  /// Asks for the packages and, once they are shown, for the days on which
  /// each one can be booked.
  ///
  /// The availability is asked for in parallel and does not hold the list
  /// back: the cards are painted first and a package is marked as coming
  /// soon when its answer arrives empty.
  Future<void> loadCatalog() async {
    _isLoading = true;
    _errorMessage = null;
    _comingSoonIds.clear();
    _notify();

    try {
      _services = await _catalogService.fetchServices();
    } catch (e) {
      _services = [];
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }
    _isLoading = false;
    _notify();

    final today = DateTime.now();
    final from = DateTime(today.year, today.month, today.day);
    final to = DateTime(
      from.year,
      from.month,
      from.day + availabilityHorizonDays,
    );
    await Future.wait([
      for (final service in _services) _loadAvailability(service, from, to),
    ]);
  }

  /// Marks [service] as coming soon when the API answers that no day between
  /// [from] and [to] can be booked. A request that fails states nothing.
  Future<void> _loadAvailability(
    TouristService service,
    DateTime from,
    DateTime to,
  ) async {
    try {
      final days = await _catalogService.fetchAvailability(
        service.id,
        from,
        to,
      );
      if (days.isEmpty && _comingSoonIds.add(service.id)) _notify();
    } catch (_) {
      // Not knowing is not "no days": the card keeps saying nothing.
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
    super.dispose();
  }
}
