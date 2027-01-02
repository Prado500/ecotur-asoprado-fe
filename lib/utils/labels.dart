/// Turns the values the API uses into the words a person reads.
///
/// Each function knows the values of one field. A value it does not know is
/// returned as it arrives, so a value the API adds later is still shown.
library;

import 'date_formatter.dart';

/// Name of a package category as the user reads it.
String categoryLabel(String category) => switch (category) {
  'agroturismo' => 'Agroturismo',
  'recreacional' => 'Recreacional',
  'metalmecanico' => 'Metalmecánico',
  'otro' => 'Otro',
  _ => category,
};

/// How many people a package is for, as the user reads it: "1 persona",
/// "4 personas". It is `null` when the API gave no number to say.
///
/// It says the number and nothing else: the contract does not say whether
/// the price is for each of them or for all.
String? partySizeLabel(int partySize) => switch (partySize) {
  < 1 => null,
  1 => '1 persona',
  _ => '$partySize personas',
};

/// How many days ahead, at least, a package has to be booked, as the user
/// reads it: "Mínimo 1 día", "Mínimo 3 días". It is `null` when the API gave
/// no number to say.
///
/// It says how many days and nothing else: whether there is a day to book is
/// what the availability answers.
String? minLeadDaysLabel(int minLeadDays) => switch (minLeadDays) {
  < 1 => null,
  1 => 'Mínimo 1 día',
  _ => 'Mínimo $minLeadDays días',
};

/// What an entry of the audit log did, as the user reads it.
String auditActionLabel(String action) => switch (action) {
  'CREATE' => 'Creación',
  'UPDATE' => 'Actualización',
  'SOFT_DELETE' => 'Eliminación',
  'RECOVER' => 'Recuperación',
  _ => action,
};

/// What kind of record an entry of the audit log is about, as the user reads
/// it.
String auditEntityLabel(String entity) => switch (entity) {
  'User' => 'Usuario',
  'TouristService' => 'Paquete',
  'Reservation' => 'Reserva',
  'PaymentAttempt' => 'Pago',
  _ => entity,
};

/// State of a reservation as the user reads it.
///
/// These are the four states the API sends; `pending` is a reservation that
/// still waits for its payment.
String reservationStatusLabel(String status) => switch (status) {
  'pending' => 'Pendiente de pago',
  'confirmed' => 'Confirmada',
  'cancelled' => 'Cancelada',
  'expired' => 'Vencida',
  _ => status,
};

/// What an administrator can look for reservations by, as they read it: one
/// of the four states or `live`, the ones that hold their day.
String reservationStatusFilterLabel(String status) => switch (status) {
  'live' => 'Vigentes',
  _ => reservationStatusLabel(status),
};

/// How a payment ended, as the user reads it. A `pending` one has no outcome:
/// the gateway has not told it.
String paymentStatusLabel(String status) => switch (status) {
  'pending' => 'Sin resultado',
  'approved' => 'Aprobado',
  'declined' => 'Rechazado',
  'voided' => 'Anulado',
  'error' => 'Con error',
  _ => status,
};

/// Name of one of the groups in which the API lists a tourist's own
/// reservations, as the user reads it.
String reservationGroupLabel(String group) => switch (group) {
  'upcoming' => 'Próximas',
  'past' => 'Pasadas',
  'cancelled' => 'Canceladas',
  'expired' => 'Vencidas',
  'all' => 'Todas',
  _ => group,
};

/// A moment the API gave in UTC, as the user reads it: its day and its time
/// of day, both local ("10 de enero de 2027, 10:30 a. m."). The spaces of the
/// time do not break, so a line never ends in the middle of "a. m.".
String momentLabel(DateTime moment) {
  final time = formatLocalTime(moment).replaceAll(' ', '\u00A0');
  return '${formatLongDate(moment.toLocal())}, $time';
}

/// Name of a user role as the user reads it.
String roleLabel(String role) => switch (role) {
  'superadmin' => 'Superadministrador',
  'admin' => 'Administrador',
  'tourist' => 'Turista',
  _ => role,
};
