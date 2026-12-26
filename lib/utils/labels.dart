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

/// Name of one of the groups in which the API lists a tourist's own
/// reservations, as the user reads it.
String reservationGroupLabel(String group) => switch (group) {
  'upcoming' => 'Próximas',
  'past' => 'Pasadas',
  'cancelled' => 'Canceladas',
  'expired' => 'Vencidas',
  _ => group,
};

/// Name of a user role as the user reads it.
String roleLabel(String role) => switch (role) {
  'superadmin' => 'Superadministrador',
  'admin' => 'Administrador',
  'tourist' => 'Turista',
  _ => role,
};
