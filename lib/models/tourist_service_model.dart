/// A span of days in which a package can be booked.
///
/// A package whose availability mode is `date_ranges` carries at least one.
/// Both ends are calendar days: only their year, month and day mean
/// something.
class AvailabilityWindow {
  /// Creates a window that goes from [startDate] to [endDate].
  const AvailabilityWindow({required this.startDate, required this.endDate});

  /// Reads a window as the API sends it: `start_date` and `end_date`, both
  /// as `AAAA-MM-DD`.
  factory AvailabilityWindow.fromJson(Map<String, dynamic> json) {
    return AvailabilityWindow(
      startDate: DateTime.parse(json['start_date'].toString()),
      endDate: DateTime.parse(json['end_date'].toString()),
    );
  }

  /// Day the window starts (`start_date`).
  final DateTime startDate;

  /// Day the window ends (`end_date`).
  final DateTime endDate;
}

/// A tourist package as `GET /servicios/` describes it.
class TouristService {
  final int id;
  final String name;
  final String description;
  final String category;
  final double basePrice;

  /// How many people the package is for (`party_size`). A reservation is a
  /// package and a date: the people are fixed here, not chosen when booking.
  final int partySize;

  /// Whether the package is active. It does not say that a day can be
  /// booked: that is what the availability route answers. The package form
  /// sends it back when editing.
  final bool isAvailable;

  /// When the package can be booked: `always` or `date_ranges`. Empty when
  /// the API did not say.
  final String availabilityMode;

  /// The windows of a package in `date_ranges` mode; none in `always` mode.
  final List<AvailabilityWindow> availabilityWindows;

  /// How many days ahead, at least, the package has to be booked.
  final int minLeadDays;

  final List<String> imageUrls;

  /// Creates a package. The three availability values are optional so that a
  /// package can be built from the fields a caller cares about; they default
  /// to what [TouristService.fromJson] gives when the API leaves them out.
  TouristService({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.basePrice,
    required this.partySize,
    required this.isAvailable,
    required this.imageUrls,
    this.availabilityMode = '',
    this.availabilityWindows = const [],
    this.minLeadDays = 1,
  });

  /// Fabricates a [TouristService] instance from a JSON map.
  /// Safely handles nulls, type conversions, and extracts the unique ID from FastAPI.
  ///
  /// A field the API leaves out takes a neutral value instead of failing the
  /// whole list. The minimum lead takes 1, which is what the API itself uses
  /// when a package is created without one.
  factory TouristService.fromJson(Map<String, dynamic> json) {
    List<String> extractedUrls = [];

    if (json['images'] != null && json['images'] is List) {
      extractedUrls = (json['images'] as List)
          .map((img) => img['image_url'].toString())
          .toList();
    }

    List<AvailabilityWindow> windows = [];

    if (json['availability_windows'] is List) {
      windows = (json['availability_windows'] as List)
          .map(
            (window) =>
                AvailabilityWindow.fromJson(window as Map<String, dynamic>),
          )
          .toList();
    }

    return TouristService(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Servicio sin nombre',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      basePrice: double.tryParse(json['base_price'].toString()) ?? 0.0,
      partySize: json['party_size'] ?? 0,
      isAvailable: json['is_available'] ?? false,
      availabilityMode: json['availability_mode'] ?? '',
      availabilityWindows: windows,
      minLeadDays: json['min_lead_days'] ?? 1,
      imageUrls: extractedUrls,
    );
  }

  /// Returns the first URL from the image list, or an empty string if there are no images.
  /// Ideal to be consumed as a cover image by the UI.
  String get primaryImageUrl {
    return imageUrls.isNotEmpty ? imageUrls.first : '';
  }
}
