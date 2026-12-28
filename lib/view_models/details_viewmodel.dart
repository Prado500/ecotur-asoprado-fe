import 'dart:convert';

import 'package:flutter/foundation.dart';
import '../models/tourist_service_model.dart';
import '../services/catalog_service.dart';
import 'catalog_viewmodel.dart';

/// What the photos of a package ask for, by how many there are.
enum PhotoLayout {
  /// No photo: the page says so with a state of its own.
  none,

  /// One to four photos: all of them are shown at once.
  few,

  /// Five photos or more: a mosaic of five and a page with all of them.
  mosaic,
}

/// From how many photos a package gets the mosaic and the page that shows
/// them all.
const int mosaicPhotoCount = 5;

/// The layout [photoCount] photos ask for.
PhotoLayout photoLayoutFor(int photoCount) => switch (photoCount) {
  < 1 => PhotoLayout.none,
  < mosaicPhotoCount => PhotoLayout.few,
  _ => PhotoLayout.mosaic,
};

/// The position, from 0, of the photo an address names with [photoNumber]
/// among the [photoCount] photos of a package, or `null` when no photo has
/// that number.
///
/// The address counts as the counter of the viewer does: the first photo
/// is the 1.
int? photoIndexFor(int photoNumber, int photoCount) =>
    photoNumber >= 1 && photoNumber <= photoCount ? photoNumber - 1 : null;

/// The paragraphs of a [description]: one for each line break it brings,
/// in their order and without empty ones.
///
/// The client does not decide where a paragraph ends: a text without line
/// breaks is one paragraph, and an empty text is none.
List<String> descriptionParagraphs(String description) => [
  for (final line in const LineSplitter().convert(description))
    if (line.trim().isNotEmpty) line.trim(),
];

/// What the last paragraph of a description starts with when it lists what
/// the package includes. Capitals do not matter.
const String _includedPrefix = 'Incluye:';

/// A description told apart: the [paragraphs] that describe the package
/// and the labels of what it has [included].
typedef DescriptionParts = ({List<String> paragraphs, List<String> included});

/// Tells apart, in a [description], the text from what the package
/// includes.
///
/// The labels come out of the last paragraph when it starts with
/// `Incluye:`: what follows is cut at each comma, and each piece is a
/// label, written as it came. The full stop that ends the paragraph is not
/// part of the last one, and an empty piece is no label. That paragraph is
/// then left out of the text.
///
/// An `Incluye:` paragraph that is not the last one, or that leaves no
/// label, stays in the text as any other.
///
/// It is a stopgap: the API has no field for what a package includes, so
/// the client reads it from free text. When the API serves the labels they
/// are read from there (backlog FE-31).
DescriptionParts descriptionParts(String description) {
  final paragraphs = descriptionParagraphs(description);
  if (paragraphs.isEmpty) return (paragraphs: paragraphs, included: const []);

  final last = paragraphs.last;
  final listsWhatIsIncluded = last.toLowerCase().startsWith(
    _includedPrefix.toLowerCase(),
  );
  if (!listsWhatIsIncluded) return (paragraphs: paragraphs, included: const []);

  var listed = last.substring(_includedPrefix.length).trim();
  if (listed.endsWith('.')) listed = listed.substring(0, listed.length - 1);
  final included = [
    for (final piece in listed.split(','))
      if (piece.trim().isNotEmpty) piece.trim(),
  ];
  if (included.isEmpty) return (paragraphs: paragraphs, included: const []);

  return (
    paragraphs: paragraphs.sublist(0, paragraphs.length - 1),
    included: included,
  );
}

/// State of the page of one package: the package, the days on which it can
/// be booked and the day the person chose.
///
/// The catalog hands the package over when the person comes from a card.
/// Opened by its address there is none: the API has no route for a single
/// package, so the ViewModel asks for the catalog and looks for the id.
class DetailsViewModel extends ChangeNotifier {
  /// Creates the ViewModel of the package [serviceId]. A [service] with
  /// another id is not the one of this page and is left out.
  DetailsViewModel(
    this._catalogService, {
    required this.serviceId,
    TouristService? service,
  }) : _service = service?.id == serviceId ? service : null {
    _setRangeFromToday();
  }

  final CatalogService _catalogService;

  /// The id the address of the page carries.
  final int serviceId;

  TouristService? _service;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isUnavailable = false;

  List<DateTime> _availableDays = const [];
  bool _isLoadingDays = false;
  bool _hasDaysAnswer = false;
  String? _daysErrorMessage;
  DateTime? _selectedDay;
  late DateTime _firstDay;
  late DateTime _lastDay;
  bool _isDisposed = false;

  /// The package, or `null` while it is not known.
  TouristService? get service => _service;

  /// Whether the catalog is being asked for the package.
  bool get isLoading => _isLoading;

  /// What went wrong when asking for the package, or `null`.
  String? get errorMessage => _errorMessage;

  /// Whether the API answered and the package is not in the catalog: it
  /// does not exist or it is not active.
  bool get isUnavailable => _isUnavailable;

  /// The days on which the package can be booked, from the earliest.
  List<DateTime> get availableDays => _availableDays;

  /// Whether the days are being asked for.
  bool get isLoadingDays => _isLoadingDays;

  /// What went wrong when asking for the days, or `null`.
  String? get daysErrorMessage => _daysErrorMessage;

  /// Whether the API answered that the package has no day to book. It is
  /// false while that answer has not arrived and when asking failed.
  bool get isComingSoon => _hasDaysAnswer && _availableDays.isEmpty;

  /// The first and the last day the API was asked about.
  DateTime get firstDay => _firstDay;

  /// See [firstDay].
  DateTime get lastDay => _lastDay;

  /// The day the person chose, or `null`.
  DateTime? get selectedDay => _selectedDay;

  /// Whether there is a day chosen to book.
  bool get canBook => _selectedDay != null;

  /// Whether the API listed [day] among those that can be booked.
  bool isBookable(DateTime day) => _availableDays.contains(_dayOf(day));

  /// Brings what the page needs: the package, unless the catalog already
  /// handed it over, and then its days.
  Future<void> load() async {
    if (_service == null) await loadPackage();
    if (_service != null) await loadAvailability();
  }

  /// Asks for the catalog and looks for the package in it.
  Future<void> loadPackage() async {
    _isLoading = true;
    _errorMessage = null;
    _isUnavailable = false;
    _notify();

    try {
      final services = await _catalogService.fetchServices();
      _service = services
          .where((service) => service.id == serviceId)
          .firstOrNull;
      _isUnavailable = _service == null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }
    _isLoading = false;
    _notify();
  }

  /// Asks for the days on which the package can be booked, from today to as
  /// far ahead as the API answers about. A day chosen before is forgotten:
  /// the new answer may not bring it.
  Future<void> loadAvailability() async {
    _setRangeFromToday();
    _isLoadingDays = true;
    _daysErrorMessage = null;
    _hasDaysAnswer = false;
    _availableDays = const [];
    _selectedDay = null;
    _notify();

    try {
      final days = await _catalogService.fetchAvailability(
        serviceId,
        _firstDay,
        _lastDay,
      );
      _availableDays = [for (final day in days) _dayOf(day)]..sort();
      _hasDaysAnswer = true;
    } catch (e) {
      _daysErrorMessage = e.toString().replaceAll('Exception: ', '');
    }
    _isLoadingDays = false;
    _notify();
  }

  /// Chooses [day] to book. A day the API did not list changes nothing.
  void selectDay(DateTime day) {
    final chosen = _dayOf(day);
    if (!_availableDays.contains(chosen) || chosen == _selectedDay) return;
    _selectedDay = chosen;
    _notify();
  }

  void _setRangeFromToday() {
    _firstDay = _dayOf(DateTime.now());
    _lastDay = DateTime(
      _firstDay.year,
      _firstDay.month,
      _firstDay.day + CatalogViewModel.availabilityHorizonDays,
    );
  }

  /// [moment] as a calendar day: only its year, its month and its day.
  static DateTime _dayOf(DateTime moment) =>
      DateTime(moment.year, moment.month, moment.day);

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
