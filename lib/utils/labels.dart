/// Turns the values the API uses into the words a person reads.
///
/// Each function knows the values of one field. A value it does not know is
/// returned as it arrives, so a value the API adds later is still shown.
library;

/// Name of a package category as the user reads it.
String categoryLabel(String category) => switch (category) {
  'agroturismo' => 'Agroturismo',
  'recreacional' => 'Recreacional',
  'metalmecanico' => 'Metalmecánico',
  'otro' => 'Otro',
  _ => category,
};
