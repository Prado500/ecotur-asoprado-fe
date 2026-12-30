# Handoff — FE-29, fase C: leer el contrato de hoy (paquete, reservas y disponibilidad)

**Estado:** completada · **Commit:** `73f8696` · **Fecha:** 2026-12-26

## Arranque
- `git status --short` daba solo `?? docs/deuda/FE-29/gaps.md` (las auditorías de A y B, sin commitear; no es de
  esta fase: no se editó ni entró en ningún commit). `HEAD` en `63ddc8f`, `current_target` en `Fase_C`.
- `git fetch origin` terminó bien. `origin/develop` y el `merge-base` con `HEAD` son `5eaae73`, igual que
  `Base develop` en `verificacion.md`.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código de salida 0): formato 0, análisis 0, 59 pruebas.
  Es la línea base que dejó la fase B.
- Leídas las "Enmiendas aprobadas" (E1 a E4): ninguna nombra la fase C.

## Archivos tocados (14: los 14 del plan, ninguno más)
`git show --stat 73f8696`:
```
 lib/models/reservation_model.dart                  | 242 +++++++++++++++++
 lib/models/tourist_service_model.dart              |  74 +++++-
 lib/screens/details_screen.dart                    |   2 +-
 lib/services/catalog_service.dart                  |  35 +++
 lib/services/reservation_service.dart              | 135 ++++++++++
 lib/utils/currency_formatter.dart                  |  37 ++-
 lib/utils/date_formatter.dart                      |  50 ++++
 lib/utils/labels.dart                              |  22 ++
 .../admin_create_package_viewmodel.dart            |   2 +-
 test/admin_create_package_viewmodel_test.dart      |   2 +-
 test/formatters_test.dart                          | 102 ++++++++
 test/models_test.dart                              | 285 +++++++++++++++++++++
 test/ui_render_test.dart                           |   2 +-
 test/ui_render_test.mocks.dart                     |  12 +
 14 files changed, 983 insertions(+), 19 deletions(-)
```

**Archivos generados.** `test/ui_render_test.mocks.dart` entró en el commit, regenerado con
`dart run build_runner build`: 12 líneas añadidas, ninguna escrita a mano (`MockCatalogService.fetchAvailability`).
Está en la lista de la fase. `build_runner` no dejó cambios en `test/api_client_test.mocks.dart` ("wrote 1
output"); no entró. `pubspec.yaml`, `pubspec.lock` y los archivos generados de complementos no cambian
(`git diff --stat HEAD~1 HEAD -- android linux macos windows pubspec.yaml pubspec.lock` no da salida).

## Qué se hizo
1. **`TouristService`:** `maxCapacity` pasa a `partySize` (lee `party_size`) y gana `availabilityMode`,
   `availabilityWindows` (lista de `AvailabilityWindow`, clase nueva en el mismo archivo, con `startDate` y
   `endDate`) y `minLeadDays`. `isAvailable` se queda. Las dos líneas que leían `maxCapacity`
   (`details_screen.dart:254` y `admin_create_package_viewmodel.dart:36`) leen `partySize`.
2. **`reservation_model.dart`:** `Reservation` (las tres formas del contrato; `serviceName`, `createdAt`, `cedula`
   y `touristDeletedAt`, opcionales), `ReservationStatusCounts` (cuatro enteros) y `PaymentCheckout`
   (`reference`, `status`, `amount`, `expiresAt`, `checkoutUrl`). Las horas se guardan en UTC.
3. **`ReservationService`:** `createReservation(serviceId, date)`, `createPayment(reservationId)`,
   `fetchMine({group, limit, offset})`, `fetchAll({filters, limit, offset})` y
   `fetchCountsByStatus({createdFrom, createdTo})`. Las consultas se arman con `Uri(queryParameters:)`. Las dos
   que cambian algo devuelven el mapa del cliente HTTP; las tres que leen devuelven modelos o lanzan
   `Exception` con el `message` de ese mapa.
4. **`CatalogService.fetchAvailability(serviceId, from, to)`:** la lista de días reservables, como `DateTime`.
5. **`currency_formatter.dart`:** `formatCop`. **`date_formatter.dart`:** `formatLongDate`, `formatLocalTime` y
   `formatApiDate`.
6. **`labels.dart`:** `reservationStatusLabel` y `reservationGroupLabel`; un valor desconocido se devuelve tal
   cual.

Lo que decidí donde el plan no lo dice:
- **`ReservationFilters`, una cuarta clase en `reservation_model.dart`.** El plan nombra tres y escribe
  `fetchAll(filters, limit, offset)` sin decir de qué tipo es `filters`. Es ese tipo: siete campos opcionales
  (`cedula`, `serviceId`, `status`, `dateFrom`, `dateTo`, `createdFrom`, `createdTo`) y `toQueryParameters()`,
  una función pura que devuelve solo los filtros puestos, con el nombre de la API y los días en `AAAA-MM-DD`.
  Un texto en blanco (una cédula de espacios) no se envía. Así el nombre de cada parámetro vive junto a los
  demás nombres de la API y no en un ViewModel, y la regla "un filtro que no se usa no se envía" tiene prueba.
- **`expiresAt` es opcional (`DateTime?`) en `Reservation` y en `PaymentCheckout`.** El plan lista como
  opcionales solo los cuatro campos que una forma no trae. El contrato dice que las tres formas traen
  `expires_at`, y no dice si puede llegar `null` (en una reserva confirmada o cancelada, por ejemplo). Con una
  fecha inventada la aplicación mostraría una hora límite que la API no dio. **Duda para David** (abajo).
- **Una hora que llega sin desfase se toma como UTC.** `DateTime.parse` lee `2026-12-26T17:30:00` (sin `Z`)
  como hora local, cinco horas lejos de lo que la API quiso decir. Con `Z` o con `+00:00` da lo mismo que
  antes. El contrato dice "horas en UTC" y no dice con qué forma llegan.
- **Un importe se lee llegue como texto (`"85000.00"`) o como número,** igual que ya se leía `base_price`.
- **Un día (`reservation_date`, las franjas, la disponibilidad) es un `DateTime` a medianoche local:**
  `DateTime.parse('2027-01-15') == DateTime(2027, 1, 15)`. Solo cuentan año, mes y día.
- **Lo que vale un campo que la API no envía en un paquete:** `partySize` 0 (como antes `maxCapacity`),
  `availabilityMode` vacío (no se afirma un modo que la API no dijo), `availabilityWindows` vacía y
  `minLeadDays` 1 (el valor que la propia API usa si no se le envía). Una franja sin sus dos fechas hace fallar
  la lectura del catálogo: el contrato las da siempre.
- **Los tres campos nuevos de `TouristService` son opcionales en el constructor,** con esos mismos valores: así
  las dos pruebas que construían un paquete cambian una línea, como pide el plan. El constructor sigue sin ser
  `const` (hacerlo obligaba a tocar más líneas de esas pruebas por el análisis).
- **En `Reservation`, `party_size_snapshot` se llama `partySize`.**
- **`createPayment` envía un cuerpo vacío (`{}`).** La ruta no recibe cuerpo, pero `ApiClient.post` lo exige y
  `api_client.dart` no es de esta fase.
- **Errores al leer.** En `ReservationService`, si la petición falla se lanza con el `message` del cliente HTTP
  (el de la API, o el de "no llegó respuesta"); si la respuesta llegó y no tiene la forma del contrato, con un
  texto propio. En `CatalogService.fetchAvailability` seguí la costumbre de su archivo (`fetchServices`): un
  solo texto fijo para cualquier fallo. Una respuesta que no es una lista (también `null`) lanza: un fallo no
  se toma nunca por "sin fechas".
- **`formatLocalTime` da solo la hora, en doce horas** ("5:30 p. m."). El plan dice "hora local de una hora
  UTC" y no dice el formato. Una hora límite que cae en otro día necesita su fecha al lado: lo resuelve quien
  la pinte (G e I), con `formatLongDate(momento.toLocal())`.
- **`formatCop` redondea al peso más cercano** y escribe un importe negativo como "-$1.000" (no se espera
  ninguno).
- **`CurrencyInputFormatter._formatThousands` pasó a ser una función privada del archivo, `_groupThousands`,**
  que usan el campo de precio y `formatCop`: el mismo código, movido, para no escribirlo dos veces.

## Criterio de aceptación de la fase (salida real)
```
grep -rnE 'maxCapacity' lib test | grep -v mocks | wc -l      -> 0
grep -rn 'max_capacity' lib                                   -> 1 línea
    lib/view_models/admin_create_package_viewmodel.dart:125:      "max_capacity": int.tryParse(capacityController.text.trim()) ?? 1,
grep -c "_apiClient\." lib/services/reservation_service.dart  -> 5
grep -c 'disponibilidad' lib/services/catalog_service.dart    -> 1
grep -rn 'package:intl' lib | wc -l                           -> 0
```
Además: `grep -rn "_apiClient\." lib/services | wc -l` da 28 (las 22 de antes y 6 nuevas; la "Verificación
final" espera 29 tras la fase H). El mensaje del commit es el del plan, letra a letra (`diff` sin salida,
quitando la línea `Co-Authored-By`).

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (91 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Corrida sobre el árbol que se commiteó en `73f8696` (nada cambió entre la compuerta y el commit). Sobre los 14
archivos tocados: `dart format --output=none --set-exit-if-changed` da "Formatted 14 files (0 changed)", código
0; `flutter analyze` da "No issues found!", código 0.

## Pruebas (59 de antes y 32 nuevas; ninguna borrada ni reescrita)
`test/formatters_test.dart` (15, nuevo):
- `formatCop`: 0, 999, 1000, 85000, 1234567; un precio que llega como `"85000.00"` (leído por el modelo); y el
  redondeo de los centavos *(este último no está en la lista del plan)*.
- `formatLongDate`: "15 de enero de 2027", y un día de una cifra en diciembre.
- `formatApiDate`: ceros a la izquierda; un mes y un día de dos cifras; devuelve el día que envió la API.
- `formatLocalTime`: una hora UTC sale a la hora de su `toLocal()`; los minutos con cero y la mañana;
  medianoche y mediodía como doce. Cada caso parte de una hora del reloj local y entrega ese mismo momento en
  UTC: vale en cualquier zona horaria.

`test/models_test.dart` (17, nuevo):
- `TouristService.fromJson`: el contrato entero; `availability_windows` vacía; campos ausentes.
- `Reservation.fromJson`: la del 201, la de `mias`, y la del administrador con `tourist_deleted_at` nulo y con
  fecha; una hora con desfase y sin él queda en UTC, y `expires_at` nulo queda vacío *(estas dos no están en la
  lista del plan)*.
- *(No están en la lista del plan, y prueban lógica que la fase crea:)* `ReservationStatusCounts.fromJson` (los
  cuatro, y uno ausente cuenta cero); `PaymentCheckout.fromJson` (deja `checkout_url` sin tocar; un importe que
  llega como número); `ReservationFilters.toQueryParameters` (sin filtros, nada; solo el que se pone; uno en
  blanco no se envía; los siete con su nombre y los días en `AAAA-MM-DD`).

Las dos pruebas que construían `TouristService` con `maxCapacity` pasan a `partySize` (una línea cada una).

**Los textos de los formatos se afirman letra a letra:** producirlos es todo lo que hacen esas funciones.

`flutter-test-sanitizer`, como checklist: dobles generados y regenerados en el mismo commit (1); en las pruebas
nuevas no se dobla nada (2); por cada lectura, un campo ausente o nulo (4); sin esperas (7); los JSON de prueba
se fabrican una vez (`packageJson`, `createdReservationJson`, `ownReservationJson`, `adminReservationJson`) (8);
nombres que dicen el caso (9); ninguna prueba que no pueda fallar (10). Los puntos 3, 5 y 6 no aplican: la fase
no prueba ViewModels ni pantallas.

**Comprobación añadida (no queda en el repositorio).** Los dos servicios se ejercitaron contra una red doblada
(`http.runWithClient`, como `test/api_client_test.dart`), 14 casos, todos en verde: el cuerpo de
`POST /reservas/` (`service_id` y `reservation_date` en `AAAA-MM-DD`); un 409 conserva su `statusCode` y su
mensaje; `POST /reservas/41/pagos` con cuerpo `{}`; `fetchMine()` y `fetchAll()` sin argumentos no llevan `?`;
`fetchMine(group: 'past', limit: 20, offset: 20)` pide `/reservas/mias?group=past&limit=20&offset=20`; una
cédula con espacio y `&` viaja codificada (`cedula=10+94%26x`); un 403 lanza con el mensaje de la API; una
respuesta que no es una lista lanza el texto propio; `/reservas/por-estado` con y sin período;
`/servicios/83/disponibilidad?date_from=2027-01-01&date_to=2027-12-31` devuelve los días; `[]` devuelve una
lista vacía; un 422 y un cuerpo `null` lanzan. El archivo se borró antes del commit.

## Textos nuevos o cambiados que lee la persona
Ninguna pantalla los pinta todavía, salvo el último.

| Dónde | Texto |
|---|---|
| `labels.dart`, `reservationStatusLabel` | "Pendiente de pago", "Confirmada", "Cancelada", "Vencida" *(los de la decisión 9 del plan)* |
| `labels.dart`, `reservationGroupLabel` | "Próximas", "Pasadas", "Canceladas", "Vencidas" *(los que nombra la fase I)* |
| `currency_formatter.dart`, `formatCop` | "$85.000" *(signo, sin espacio, punto de miles, sin centavos y sin "COP")* |
| `date_formatter.dart`, `formatLongDate` | "15 de enero de 2027" *(los doce meses, en minúscula)* |
| `date_formatter.dart`, `formatLocalTime` | "5:30 p. m.", "9:05 a. m.", "12:00 p. m." *(doce horas; lo elegí yo)* |
| `reservation_service.dart`, una respuesta que llegó y no tiene la forma del contrato | "No pudimos leer la respuesta del servidor." *(nuevo; lo elegí yo)* |
| `catalog_service.dart`, `fetchAvailability`, cualquier fallo | "No pudimos cargar las fechas disponibles." *(nuevo; lo elegí yo)* |
| `details_screen.dart:254` | "Máx. 6 personas": la cadena no cambia; el número deja de ser 0 |

## Desviaciones de forma
Ninguna: los criterios (2), (3) y (5) no tocan esta fase.

## Qué mirar a mano
Ningún agente vio una pantalla. La fase no tiene parada visual y no cambia el aspecto de ninguna pantalla:
cambia un número en dos sitios.

| Pantalla | Estado | Teléfono (375 px) | Escritorio (1280 px) |
|---|---|---|---|
| Detalle de un paquete (el de hoy) | Con datos, un paquete de la demostración (ids 83 a 88) | Junto al precio dice "Máx. N personas" con el `party_size` del paquete, no "Máx. 0 personas". El precio sigue sin separador y con "COP": cambia en F | Lo mismo |
| Formulario de paquete, al editar (tablero de paquetes, editar uno) | Recién abierto | El campo "Capacidad máxima de turistas" trae el `party_size` del paquete, no 0 | Lo mismo |
| Formulario de paquete | Guardar, al crear o al editar | El cuerpo aún lleva `max_capacity` (no lo toqué): según el plan (fase K) la API lo rechaza con 422. Es lo previsto y no lo comprobé contra `develop` | Lo mismo |
| Catálogo | Carga | Que la lista cargue como antes: la lectura de cada paquete cambió | Lo mismo |

## Residuales y dudas
- **Duda para David: ¿puede `expires_at` llegar `null`?** El contrato no lo dice. Hoy el modelo lo admite; si
  la API lo envía siempre, G e I pueden tratarlo como obligatorio y el modelo se simplifica en una línea.
- **Duda para David: ¿la hora en doce horas ("5:30 p. m.") o en veinticuatro ("17:30")?** Es una línea y sus
  tres pruebas.
- **Los dos servicios no tienen prueba en el repositorio.** El plan pide pruebas de formatos y de modelos, y
  `AGENTS.md` §6 exige las de ViewModel y de cliente HTTP. La comprobación de arriba (14 casos) no se quedó
  porque su archivo no está en la lista de la fase. Guardé una copia fuera del repositorio:
  `C:\Users\dalde\AppData\Local\Temp\claude\s\420740728660\scratchpad\fe29-C-probe_services_test.dart` (una
  carpeta temporal: se puede perder). Si David o el auditor la quieren dentro, es un archivo nuevo en `test/`.
- **`reservationStatusLabel` y `reservationGroupLabel` no tienen prueba:** el plan no la pide en C, y
  `test/labels_test.dart` nace en L.
- **Dos formas de fallar al leer:** `ReservationService` lanza con el mensaje de la API y
  `CatalogService.fetchAvailability`, con un texto fijo, como el resto de su archivo. Un ViewModel que pinte
  el mensaje de la disponibilidad verá siempre el mismo.
- **`"Máx. N personas"` sigue en el detalle** hasta F. La verificación anota que el texto de las personas
  ("Máx.", "para N") no está dicho.
- **`formatLocalTime` no dice el día.** Para una hora límite de mañana, la pantalla tiene que pintar también
  la fecha (G e I).
- **El campo de precio (`CurrencyInputFormatter`) no tiene prueba,** ni antes ni ahora; el código que agrupa
  los miles se movió sin cambiar y ahora lo cubren las de `formatCop`.
- **Línea base para la fase D:** formato 0, análisis 0, 91 pruebas.
