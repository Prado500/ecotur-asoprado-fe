# Handoff — FE-29, fase G: confirmar una reserva y llevar al turista a pagar

**Estado: PARCIAL, por la regla de parada que la fase trae escrita.** Commit de la fase: `cc89bd9`
(`feat(booking): confirm a reservation and take the tourist to pay`). Fecha: 2026-12-29. Rama `item/fe-29`.
**Hecho:** los mínimos 1 a 7 (reservar, pagar en dos toques y los días del calendario en un teléfono estrecho).
**Falta: el mínimo 8 entero** (el correo y los celulares del pie, y el correo del diálogo "Más información", como
enlaces), que sale a un commit propio. `current_target` sigue en `Fase_G`.
**Parada visual: no** (plan, fase G; se mira en la parada de la fase I, Enmienda 10).
**Ningún agente vio estas pantallas en un navegador.** Lo que este documento da son medidas e imágenes del motor de
pruebas, con las fuentes del repositorio.

## Por qué se detuvo
La fase dice (`plan.md:2086-2088`): "Si al ejecutarla la fase llega a 25 archivos, se detiene antes del mínimo 8, que
sale entero (sus 4 archivos) a un commit propio después de G, y lo dice; el mínimo 7 se queda." La Enmienda 7,
punto 2, lo repite.

La cuenta, hecha al ejecutar:
- Los mínimos 1 a 7 son **21 archivos** (la lista, abajo): los 20 que la fase preveía como mínimo, con 5 archivos
  generados de complementos, más `lib/widgets/catalog/booking_card.dart`.
- El mínimo 8 suma sus 4 (`app_footer.dart`, `app_shell.dart`, `shell_viewmodel.dart` y
  `test/shell_viewmodel_test.dart`): **25.**
- Y pide además `lib/widgets/common/app_link.dart`: **26.** `AppLink` pinta en `AppColors.info` (`#1B3FA8`), que
  sobre el verde del pie (`forest`, `#123524`) da 1,5:1 (cuenta mía con la fórmula de contraste); el enlace sobre el
  verde necesita la variante que la sexta revisión ya preveía (`plan.md:2105-2106`).
- Sin `booking_card.dart` la fase también llegaba a 25 (20 + 4 + `app_link.dart`): la parada no depende de esa
  decisión mía.

**Lo que queda para el commit propio** (mensaje en `plan.md:2120-2132`: `feat(ui): open the e-mails and phones of
the footer as links`). Además de los 4 archivos y de `app_link.dart`, por lo que vi al ejecutar tocará
`lib/services/url_opener_service.dart` (el segundo método, sin nombre de ventana, que su mensaje nombra),
`test/ui_render_test.mocks.dart` (se regenera al cambiar la forma del servicio) y `lib/screens/details_screen.dart`
(el correo del diálogo): 8 archivos. `UrlOpenerService` queda hoy solo con `open`, el de la página de pago.

Del mensaje de G salió el renglón del mínimo 8, como manda la fase (`plan.md:2116-2118`).

## Arranque
- `git status --short`: sin salida. `HEAD` en `498569d`; `current_target` en `Fase_G`, pendiente.
- `git fetch origin` terminó bien (código 0). `git rev-parse --short origin/develop` y el `merge-base` con `HEAD` dan
  `5eaae73`, igual que `Base develop` en `verificacion.md:330`.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código 0): formato 0, análisis 0, 229 pruebas. Es la línea
  base que declara `handoff-F4.md`; no es peor que la de la verificación (formato 0, análisis 0). Tras correrla,
  `git status` no marcó ninguno de los archivos generados.
- La parada visual de F4 está cerrada (segunda adenda, punto 12 H: "la verdad no tengo nada que decir") y su
  auditoría dio 0 bloqueantes (`gaps.md`, "Auditoría Fase F4").
- **Leído:** `AGENTS.md`; `progress.json`; del plan, el resumen, las decisiones bloqueadas, los criterios, "Lo que
  David confirma al aprobar" (puntos 1 a 24), el contrato, el análisis del redactor, la regla de alcance, **la fase G
  entera,** las fases H e I (para no estorbarles), la "Verificación final", la "Revisión visual", los "Residuales",
  las "Referencias" y las "Enmiendas aprobadas" (1 a 10); de `verificacion.md`, la primera adenda entera (el punto 6
  es el encargo de diseño), los puntos 1 a 4 de la segunda y, de su punto 12, los apartados D (desde el 3) a H;
  `handoff-F4.md` entero; el bloque "Auditoría Fase F4" de `gaps.md`; los ADR 0006 y 0007; y las skills
  `design-system` y `flutter-test-sanitizer`.
- **No leído:** el cuerpo de las fases A a F4 y J a L del plan; el cuerpo de `verificacion.md` (líneas 1 a 375) y,
  de su segunda adenda, los puntos 5 a 11 y los apartados A a C del 12; los ADR 0001 a 0005, 0008 y 0009;
  `docs/CONTEXT.md`, salvo la nota de los siete archivos generados. Mi protocolo dice "`plan.md` completo".

## Qué se leyó para las API
- **`url_launcher` 6.3.2** (lo que resolvió `flutter pub add url_launcher`; `pubspec.yaml` queda con `^6.3.2`). Con
  él entraron `url_launcher_web` 2.4.3, `url_launcher_android` 6.3.30, `url_launcher_ios` 6.4.2,
  `url_launcher_linux` 3.2.3, `url_launcher_macos` 3.2.6, `url_launcher_windows` 3.1.6 y
  `url_launcher_platform_interface` 2.3.2. Context7 (`/websites/pub_dev_packages_url_launcher`) confirma `launchUrl`
  con `LaunchMode.externalApplication` y su registro de cambios; la firma la leí en la caché local,
  `url_launcher-6.3.2/lib/src/url_launcher_uri.dart:16-58`: devuelve verdadero, falso o lanza
  `PlatformException`.
- **`url_launcher_web` 2.4.3, `lib/url_launcher_web.dart:64-87` y `:111-115`:** `openNewWindow` llama a
  `window.open` y **"Always returns `true`, except for disallowed schemes"**, porque abre con `noopener` y no puede
  saber si la ventana se abrió. Es un hallazgo: ver "Residuales y dudas", punto 1.
- `AppLifecycleListener` (`onResume`) y `Listenable.merge`, del núcleo de Flutter 3.38.9; no se consultaron aparte.

## Archivos tocados (21) frente a los que prevé el plan (20 a 23 sin el mínimo 8)
`git show --stat cc89bd9`:
```
 lib/app_router.dart                            |  98 +++++-
 lib/screens/checkout_screen.dart               | 458 +++++++++++++++++++++++++
 lib/screens/details_screen.dart                | 141 ++++++--
 lib/services/url_opener_service.dart           |  30 ++
 lib/view_models/checkout_viewmodel.dart        | 127 +++++++
 lib/view_models/payment_viewmodel.dart         | 241 +++++++++++++
 lib/widgets/catalog/booking_card.dart          |  88 +++--
 lib/widgets/reservations/payment_panel.dart    | 314 +++++++++++++++++
 linux/flutter/generated_plugin_registrant.cc   |   4 +
 linux/flutter/generated_plugins.cmake          |   1 +
 macos/Flutter/GeneratedPluginRegistrant.swift  |   2 +
 pubspec.lock                                   |  64 ++++
 pubspec.yaml                                   |   1 +
 test/app_router_test.dart                      |  98 ++++++
 test/booking_flow_test.dart                    | 393 +++++++++++++++++++++
 test/checkout_viewmodel_test.dart              | 320 +++++++++++++++++
 test/payment_viewmodel_test.dart               | 347 +++++++++++++++++++
 test/ui_render_test.dart                       |  11 +-
 test/ui_render_test.mocks.dart                 | 331 ++++++++++++------
 windows/flutter/generated_plugin_registrant.cc |   3 +
 windows/flutter/generated_plugins.cmake        |   1 +
 21 files changed, 2908 insertions(+), 165 deletions(-)
```
- Son los que la fase nombra, más `booking_card.dart`, que la fase nombra como "uno más, solo si hace falta" para
  el calendario (`plan.md:2082-2083`). Hizo falta, y lo usé también para el aviso al administrador (desviación 3).
- **Los archivos generados que cambiaron son 5,** los que el plan calculó: las dos cabeceras `.h` no cambian.
  `git diff --stat cc89bd9~1 cc89bd9 -- android`: sin salida.
- `lib/theme/`: sin tocar. No hizo falta ningún valor nuevo.
- `test/ui_render_test.dart`: solo `@GenerateMocks` (entran `ReservationService` y `UrlOpenerService`) y sus dos
  `import`. `test/api_client_test.mocks.dart` se regeneró igual: sin cambio.

## Qué se hizo, mínimo a mínimo
1. **`url_launcher`, detrás de `UrlOpenerService`.** `open(String url)` llama a `launchUrl(Uri.parse(url),
   mode: LaunchMode.externalApplication, webOnlyWindowName: '_blank')`, sin `canLaunchUrl`, y devuelve si se abrió;
   si el paquete lanza, o si el texto no es una dirección, devuelve falso. Entra en `AppServices`, con
   `ReservationService` (desviación 7).
2. **La dirección `/paquetes/<id>/reservar?fecha=AAAA-MM-DD`,** ruta hija del paquete
   (`AppRoutes.packageCheckout`). `AppRoutes.redirect` la deja pasar solo a un turista con sesión; a los demás les
   abre la entrada. Recibe el `CatalogService` que la tabla entrega a las páginas públicas (Enmienda 7; ADR-0007,
   punto 3). "Reservar" del detalle la abre con `context.go`, la fecha elegida y el paquete en `extra`; sin sesión
   abre `/ingresar`. A un administrador el detalle no le pinta el botón: en su lugar, un `AppNotice`
   (`Key('booking_blocked')`); en teléfono se va además la barra inferior, que solo llevaba ese botón.
3. **Primer toque.** `CheckoutScreen` pinta el resumen (la foto y el nombre del paquete, su categoría, la fecha
   larga, las personas y el precio) y un solo camino, "Confirmar reserva", que llama a `POST /reservas/`. 400 y 422:
   el mensaje de la API, y el botón pasa a ser "Elegir otra fecha", que vuelve al paquete. 409 y cualquier otro
   fallo: el mensaje de la API, y el botón sigue ahí para reintentar. Con el 201, `CheckoutViewModel` crea el
   `PaymentViewModel` de esa reserva y le pide el pago, sin otro toque.
4. **Segundo toque (`PaymentPanel`).** Con la respuesta del pago: `amount`, el día y la hora local de `expires_at`,
   y un solo botón, "Ir a pagar", que entrega `checkout_url` a `UrlOpenerService.open` en ese mismo toque, sin
   ningún `await` antes. Si pedir el pago falla: el mensaje, el `total_amount` y el plazo de la reserva, y
   "Reintentar", que solo llama a `createPayment`. 409 y 404, cada uno su estado y su título, con el mensaje de la
   API y sin botón. Si el servicio que abre responde falso, se dice y el botón sigue. Un panel cuyo ViewModel no ha
   pedido nada empieza en "Pagar" (lo usará la fase I).
5. **Después de abrir.** El panel dice "Estamos confirmando tu pago" (`Key('payment_confirming')`), con el estado
   que la API dio por última vez, "Actualizar estado" y "Volver a la página de pago". `refresh()` se llama con ese
   botón y al volver a la aplicación (`AppLifecycleListener.onResume`). Solo un estado distinto de `pending` que
   traiga `GET /reservas/mias` cierra la espera; "Confirmada" solo se pinta entonces.
6. **Teléfono y escritorio.** Por debajo de 900 px, el resumen arriba y la acción debajo, a todo el ancho. Desde
   900 px, dos columnas dentro de 1120 px: la acción a la izquierda (480 px como mucho) y el resumen a la derecha
   (400 px).
7. **Los días del calendario, de 48 px.** Por debajo de 900 px el bloque de las fechas sale de `AppContent` y
   lleva su propio margen lateral: `((ancho − 336) / 2)` acotado entre 0 y el margen de la página
   (`_datesSideMargin`; los 336 px son `_calendarTouchWidth = AppSizes.touchTarget * 7`). El título "Elige una
   fecha" y los textos bajo el calendario conservan el margen de la página (`BookingDates.sideInset`): solo la
   rejilla lo cede. Tabla, abajo.

## El calendario, medido (mínimo 7)
Motor de pruebas, `DetailsScreen` con un paquete y un día reservable, ventana de 800 px de alto. "Día" es la celda
entera, que es lo que recibe el toque.

| Ancho de ventana | Día (ancho × alto) | La rejilla va de… a… | Título y textos empiezan en |
|---|---|---|---|
| 320 px | **45,71** × 48 | 0 a 320 (de borde a borde) | 16 |
| 336 px | **48,00** × 48 | 0 a 336 | 16 |
| 360 px | **48,00** × 48 | 12 a 348 | 16 |
| 367 px | **48,00** × 48 | 15,5 a 351,5 | 16 |
| 368 px | 48,00 × 48 | 16 a 352 | 16 |
| 375 px | 49,00 × 48 | 16 a 359 | 16 |
| 414 px | 54,57 × 48 | 16 a 398 | 16 |
| 599 px | 60,00 × 48 | 16 a 436 | 16 |
| 600 y 899 px | 60,00 × 48 | 24 a 444 | 24 |
| 900 y 1280 px | 48,00 × 48 | en la tarjeta | — |

- De 336 px en adelante, 48 px o más. Desde 368 px, lo mismo que antes de la fase (la auditoría de F midió 49,0 a
  375 px, 46,9 a 360 y 41,1 a 320).
- Las mismas cifras con sesión de turista y de administrador; ninguna excepción en los 24 casos.

## La página de confirmar, medida
Motor de pruebas, **con las fuentes del repositorio** (`shots_probe_test.dart`), turista con sesión, un paquete sin
fotos. "y" desde el borde superior de la ventana.

| Ventana | Antes de confirmar | Con el pago listo |
|---|---|---|
| 375 × 667 | Título en y = 148; resumen de 203 a 444; **"Confirmar reserva" de 536 a 584;** "Elegir otra fecha" de 592 a 640. Los dos, dentro de la primera vista | La página baja sola hasta el botón pulsado: "Tu reserva está creada" de 85 a 141; el importe en 180; el plazo de 212 a 254 (dos renglones); "Ir a pagar" de 270 a 318 |
| 1280 × 800 | Título en 148; resumen de 207 a 448, de x = 800 a 1200; "Confirmar reserva" de 275 a 323, de x = 80 a 560 | "Tu reserva está creada" de 207 a 263; el importe en 302; el plazo en 334, en un renglón; "Ir a pagar" de 371 a 419 |

**Desbordes: ninguno en 112 combinaciones** (`checkout_probe_test.dart`, con la letra de las pruebas, que es más
ancha que la real): 14 estados (antes de confirmar; 409; 422; pago listo; la pestaña no se abre; confirmando; falla
al actualizar; confirmada; vencida; falla al pedir el pago; 409 y 404 del pago; paquete que no está; error del
catálogo) × 4 ventanas (320 × 568, 375 × 667, 800 × 600 y 1280 × 800) × la letra del sistema a 1,0 y a 2,0. En todas,
un botón naranja como mucho y ningún botón de menos de 48 px de alto.

## Decisiones de composición, y por qué
1. **La acción a la izquierda y el resumen a la derecha, en escritorio.** El plan dice "el resumen a un lado y un
   solo camino"; no dice cuál. La acción es lo que la persona hace, y va donde empieza a leer.
2. **El resumen lleva la foto del paquete, pequeña (96 × 72 px), junto al nombre.** Sin foto, o si no descarga, el
   mismo panel que usa el catálogo.
3. **Tras confirmar, la página no cambia de dirección ni de forma:** el título pasa de "Confirma tu reserva" a "Tu
   reserva", el resumen gana "Total" y "Estado" (los de la reserva) y la columna de la acción pasa a ser un aviso
   verde, "Tu reserva está creada.", y el panel de pago.
4. **Con un 400 o un 422, "Confirmar reserva" se va** y el botón naranja es "Elegir otra fecha": con el mismo día
   la respuesta sería la misma. Con un 409 o un fallo de red, "Confirmar reserva" se queda.
5. **Mientras se confirma el pago, el botón naranja es "Actualizar estado"** y "Volver a la página de pago" es
   secundario: tras abrir la pasarela, lo que la persona viene a hacer es saber qué pasó.
6. **El plazo se escribe con su día:** "Puedes pagar hasta el 10 de enero de 2027, 10:45 a. m.". `formatLocalTime`
   solo da la hora, y su propio comentario pide la fecha al lado. Sin punto final: la hora ya acaba en el de "m.".
7. **A un administrador, en teléfono, se le quita la barra inferior** y el aviso va bajo el calendario; en
   escritorio, el aviso ocupa el sitio del botón dentro de la tarjeta.

## Desviaciones de forma (criterios 2, 3 y 5)
1. **Criterio (2), "zonas de toque de 48 px": a 320 px de ancho cada día mide 45,71 px,** de borde a borde. Es lo
   que la fase prevé y la Enmienda 7 acepta (`plan.md:2058-2060`; Residual 24).
2. **De los criterios (3) y (5): ninguna.**

## Desviaciones respecto del plan
1. **El mínimo 8 no está hecho** (arriba, "Por qué se detuvo"). La fase queda `partial`.
2. **Antes de confirmar, el resumen dice "Precio", no "Total".** El mínimo 3 pide "total con `formatCop`". Antes
   del 201 lo único que el cliente tiene es `base_price`, y el detalle ya lo pinta sin decir si es por persona o por
   todo, porque el contrato no lo dice (`details_screen.dart`, comentario de `_DataStrip`). "Total" aparece con el
   `total_amount` de la reserva. Si David prefiere "Total" desde el principio, es una palabra.
3. **`booking_card.dart` lleva dos cambios, y el plan lo nombraba solo para el calendario:** `BookingDates.sideInset`
   (mínimo 7) y `BookingCard.blockedMessage` (el aviso al administrador, mínimo 2). El botón vive en esa tarjeta: sin
   tocarla no se puede quitar.
4. **La pantalla del detalle lee la sesión** (`isAuthenticated` y `userRole`) y la escucha, para decidir qué hace
   "Reservar" y a quién no se lo ofrece. La regla no vive en la pantalla: es `AppRoutes.allowsBooking`, la misma
   función pura que guarda la dirección, con sus pruebas. La otra forma, que `DetailsViewModel` reciba la sesión,
   son dos archivos que la fase no nombra (`details_viewmodel.dart` y su prueba). **Lo juzga el auditor** (`AGENTS.md`
   §3: "la vista no llama a un servicio").
5. **Una dirección de confirmar sin fecha, o con algo que no es un día** (`?fecha=2027-02-30`, `?fecha=mañana`),
   abre la página de su paquete, donde se elige. El plan no lo dice. Sin sesión, o con un administrador, manda lo
   otro: la entrada.
6. **`refresh()` busca la reserva en los cuatro grupos de `GET /reservas/mias`,** uno tras otro (`upcoming`,
   `expired`, `cancelled`, `past`), con `limit` 100, hasta encontrarla. El plan dice "lee `GET /reservas/mias`". Sin
   `group` la API solo da las próximas: una reserva vencida dejaría de salir y la página diría "confirmando" para
   siempre. Si no está en ninguno, no se inventa un estado: sigue "confirmando". **No leí en el backend en qué
   grupo sale una reserva pendiente cuyo plazo venció:** es una lectura del contrato del plan.
7. **`AppServices` gana también `reservationService`.** El plan nombra solo `UrlOpenerService`; sin el otro, la
   prueba de pantalla no puede doblar las reservas.
8. **La página de confirmar usa `DetailsViewModel` solo para traer el paquete** (`loadPackage`), como ya hace la
   página de fotos. No pide la disponibilidad.
9. **Pruebas que el plan no lista** (abajo, "Pruebas"): las dos "sobre el servicio real", "Reservar" desde el
   detalle, el aviso al administrador, volver a la aplicación, y varios bordes de los dos ViewModels.
10. **No leí el plan entero** (arriba, "No leído").

## Textos nuevos que lee la persona (para confirmar)
| Dónde | Texto |
|---|---|
| Confirmar, título | "Confirma tu reserva"; tras confirmar, "Tu reserva" |
| Confirmar, frase | "Al confirmar creamos tu reserva y te mostramos cómo pagarla." |
| Confirmar, botones | "Confirmar reserva", "Elegir otra fecha" |
| Resumen, rótulos | "Fecha", "Grupo", "Precio"; tras confirmar, "Total" y "Estado" |
| Confirmar, aviso | "Tu reserva está creada." |
| Panel, mientras llega el pago | "Estamos preparando tu pago." |
| Panel, pago listo | "Total a pagar"; "Puedes pagar hasta el 10 de enero de 2027, 10:45 a. m."; "Ir a pagar"; "La página de pago se abre aparte. Cuando termines, vuelve aquí." |
| Panel, la página no se abre | "No pudimos abrir la página de pago. Inténtalo de nuevo." |
| Panel, falla al pedir el pago | "No pudimos preparar el pago" (título; debajo, el mensaje de la API o del cliente HTTP); "Reintentar" |
| Panel, 409 | "Esta reserva ya no se puede pagar" (título; debajo, el mensaje de la API) |
| Panel, 404 | "Esta reserva no está en tu cuenta" (título; debajo, el mensaje de la API) |
| Panel, tras abrir | "Estamos confirmando tu pago"; "Si ya pagaste, actualiza en un momento para ver el estado de tu reserva."; "Estado de tu reserva: Pendiente de pago"; "Actualizar estado"; "Volver a la página de pago" |
| Panel, confirmada | "Confirmada" (título, de `reservationStatusLabel`); "Ya no tienes nada pendiente por pagar en esta reserva." |
| Panel, otro estado | "Vencida" o "Cancelada" (título); "Esta reserva ya no está pendiente de pago." |
| Panel, sin pedir nada (fase I) | "Pagar" |
| ViewModels, respuesta que no se puede leer | "No pudimos leer la respuesta del servidor." (la frase que ya usa `ReservationService`) |
| Detalle, administrador | "Para reservar necesitas una cuenta de turista." |

## Criterio de aceptación de la fase (salida real, sobre `cc89bd9`)
```
grep -c 'url_launcher' pubspec.yaml                                        -> 1
grep -rl 'package:url_launcher' lib                                        -> lib/services/url_opener_service.dart
grep -rn 'canLaunchUrl' lib | wc -l                                        -> 0
grep -rn 'Future.delayed' lib/view_models | wc -l                          -> 1   (el perfil, hasta I)
grep -rn 'Estamos confirmando tu pago' lib | wc -l                         -> 1
comprobación de interfaz, sobre checkout_screen.dart, details_screen.dart,
  payment_panel.dart y booking_card.dart: (1), (2) y (3)                   -> 0, 0 y 0 líneas
git diff --stat cc89bd9~1 cc89bd9 -- android                               -> sin salida
grep -c 'SessionService.shared' test/booking_flow_test.dart                -> 0
grep -rnE 'import .*(screens|widgets)/|BuildContext|Navigator\.|go_router' lib/view_models | wc -l -> 0
grep -rnE 'package:http/|abstractions/' lib/screens lib/widgets lib/view_models | wc -l           -> 0
grep -rl 'package:go_router' lib/services lib/models lib/abstractions lib/utils lib/theme | wc -l -> 0
grep -c '^version: 0.2.0+1' pubspec.yaml                                   -> 1
grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l                 -> 47  (antes, 34)
```
Del "criterio que suma", lo del mínimo 7 se cumple (la tabla de anchos, con 48 px o más de 336 px en adelante). **Lo
del mínimo 8 no,** porque no está hecho: `grep -rnE 'mailto:|tel:' lib | wc -l` da 0 y `grep -c 'AppLink'
lib/widgets/common/app_footer.dart` da 0. `grep -rn 'asoprado2008@yahoo.es' lib | wc -l` sigue dando 1.

El mensaje del commit es el del plan (`plan.md:2136-2159`) sin los tres renglones del mínimo 8 y con la línea
`Co-Authored-By`: el `diff` entre los dos solo da eso. `git show --check cc89bd9`: sin avisos. Los 21 archivos se
añadieron uno a uno.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (285 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Corrida sobre el árbol que es `cc89bd9`, justo antes del commit; antes de tocar nada dio formato 0, análisis 0 y
229 pruebas. Sobre los 14 archivos Dart tocados: `dart format --output=none --set-exit-if-changed` da "Formatted 14
files (0 changed)", código 0; `flutter analyze` da "No issues found!", código 0. `flutter build web` no se corrió.

## Pruebas (56 nuevas: de 229 a 285; ninguna borrada ni editada)
- **`test/checkout_viewmodel_test.dart` (13).** Reserva creada, con el `id` y el día; 409 (mensaje, sin reserva);
  400 y 422 (piden otra fecha); sin respuesta, y reintentar crea; respuesta sin los campos de una reserva; una
  segunda pulsación mientras dura no llama otra vez, y otra con la reserva ya creada tampoco. **Los dos toques:** con
  el 201 se pide el pago una vez y no se abre nada; si crear falla, el pago no se pide; si pedir el pago falla, la
  reserva queda expuesta y reintentar llama a `createPayment` y no a `createReservation`; y avisa a quien escucha.
  **Sobre el servicio real** (con la red doblada): el cuerpo que sale es `{"service_id": 8, "reservation_date":
  "2027-03-05"}` y el pago se pide en `/reservas/77/pagos`.
- **`test/payment_viewmodel_test.dart` (19).** Empieza sin pedir nada; expone `amount`, `expiresAt` y `checkoutUrl`
  tal como llegó; 409 y 404, cada uno su estado; lo que la API no va a cambiar no se vuelve a pedir; sin respuesta
  se puede reintentar; tras abrir, "confirmando"; si el servicio que abre responde falso, se dice y un segundo toque
  abre; pendiente sigue confirmando; confirmada pasa a confirmada; una reserva que ya no está entre las próximas se
  busca en los otros grupos; si no está en ninguno, nada cambia; fallo al actualizar. **Sobre el servicio real:** un
  201 y un 200 dejan el mismo estado. El cliente HTTP no entrega el código de una respuesta correcta
  (`api_client.dart`, rama de éxito), así que "201 y 200 dan lo mismo" solo se puede probar desde la red.
- **`test/booking_flow_test.dart` (13 `testWidgets`),** con `EcoturApp`, su tema, su tabla de rutas y una
  `SessionService()` propia. **Reservar:** el resumen; al confirmar, una llamada y el botón deshabilitado mientras
  dura; un 409 pinta el mensaje de la API; un 422 lleva de vuelta al paquete; con el 201, una llamada a
  `createPayment` sin otro toque; "Reservar" desde el detalle, con un día elegido, abre la confirmación de ese día;
  un administrador no tiene botón. **Pagar:** el importe, el plazo y un solo botón, que entrega la `checkout_url`
  exacta y deja `Key('payment_confirming')`; la pestaña que no se abre; el 409 del pago; el fallo de red, con la
  reserva a la vista y un reintento que no crea otra; "Confirmada" no aparece hasta que `fetchMine` la trae; y
  volver a la aplicación pregunta a la API.
- **`test/app_router_test.dart` (11 más, 41):** la guarda de la dirección nueva, `allowsBooking`, la dirección con
  sus ceros, el día que se lee de ella y la tabla de rutas.
- `flutter-test-sanitizer`, como checklist, sobre las 56: dobles generados (`MockReservationService` y
  `MockUrlOpenerService`, nuevos en `test/ui_render_test.mocks.dart`; `MockClient`, el que ya había); se dobla el
  borde; se busca por `Key` o por tipo; los textos que se afirman son mensajes de la API, el nombre del paquete que
  da la API y valores leídos por las funciones del cliente (`formatCop`, `formatLongDate`,
  `reservationStatusLabel`); ningún `Future.delayed`; los datos de prueba viven una vez
  (`checkout_viewmodel_test.dart`) y los otros dos archivos los importan.
- **Sin prueba en el repositorio:** `UrlOpenerService` (envuelve un complemento; el plan no la pide; comprobación
  fuera, abajo) y el ancho de los días del calendario (la fase dice "ninguna prueba nueva").

## Comprobaciones añadidas (no quedan en el repositorio)
Carpeta temporal, que se puede perder:
`C:\Users\dalde\AppData\Local\Temp\claude\s\199198158844\scratchpad\fe29-G-probe\`. Se corren desde la raíz del
repositorio con `flutter test <ruta>`, sin copiar nada dentro. Todas en verde sobre `cc89bd9`.
- **`calendar_probe_test.dart`** (`run-calendar.txt`): la tabla del calendario, a 12 anchos, con turista y con
  administrador.
- **`checkout_probe_test.dart`** (`run-checkout.txt`): las 112 combinaciones de la página de confirmar.
- **`shots_probe_test.dart`** (`run-shots.txt`; con `--update-goldens`): las medidas con las fuentes del
  repositorio y **24 imágenes del motor de pruebas** (`shots\`), a 375 × 667, 360 × 740 y 1280 × 800. **No son lo que
  se ve en un navegador:** es otro motor, los iconos salen como cuadros y las fotos de red no cargan. Me sirvieron
  para ver que nada se monta encima de nada; con ellas encontré y quité un punto doble al final del plazo
  ("a. m..").
- **`opener_probe_test.dart`** (`run-opener.txt`): qué recibe la plataforma de `UrlOpenerService`. Una dirección
  como la de Wompi (con `signature:integrity=…`) llega **igual, carácter a carácter,** con
  `PreferredLaunchMode.externalApplication` y la ventana `_blank`. Una dirección mal formada llega normalizada por
  `Uri` (`HTTPS://Checkout.Wompi.co/p/?a=%2b&b=c d` sale `https://checkout.wompi.co/p/?a=%2B&b=c%20d`): `launchUrl`
  solo acepta un `Uri`. Si la plataforma responde falso, lanza, o el texto no es una dirección, el servicio responde
  falso.
- `gate-after.txt` (la compuerta entera) y `commit-msg.txt`.

## Qué mirar a mano (en la parada de la fase I; aquí, lo que es de G)
**Ningún agente vio estas pantallas en un navegador.** La tabla dice lo que el código está escrito para pintar y lo
que hay que confirmar. Con el cliente y el backend locales (reinicia el cliente: entró un paquete), en Chrome, a
**375 px** y a **1280 px**, con sesión de turista.

| Pantalla | Estado | Teléfono (375 px) | Escritorio (1280 px) |
|---|---|---|---|
| Detalle | Turista, con un día elegido | "Reservar", en la barra inferior, abre la página de confirmar con ese día | "Reservar", en la tarjeta, lo mismo; la barra de direcciones dice `#/paquetes/83/reservar?fecha=…` |
| Detalle | Sin sesión | "Reservar" abre la página vieja de inicio de sesión, que lleva a la portada (la vuelta a la reserva es de H) | Lo mismo |
| Detalle | Administrador | Sin barra inferior; bajo el calendario, "Para reservar necesitas una cuenta de turista." | En la tarjeta, ese aviso en el sitio del botón |
| Confirmar | Antes de confirmar | El resumen arriba (foto pequeña, nombre, fecha, grupo, precio) y debajo la frase, "Confirmar reserva" y "Elegir otra fecha". **¿Se ve el botón sin bajar en tu teléfono?** (a 375 × 667 acaba en el píxel 584) | La acción a la izquierda y el resumen a la derecha. **¿Te vale ese reparto, o el resumen a la izquierda?** |
| Confirmar | "Precio" | **Antes de confirmar dice "Precio"; después, "Total"** (desviación 2). ¿Lo prefieres "Total" desde el principio? | Lo mismo |
| Confirmar | Al confirmar | El botón gira y no admite otro toque; luego "Tu reserva está creada.", el importe, el plazo con su día y **un solo botón, "Ir a pagar"** | Lo mismo; el resumen gana "Total" y "Estado: Pendiente de pago" |
| Confirmar | Una fecha que la API rechaza (400 o 422) | El mensaje de la API en rojo y "Elegir otra fecha", que vuelve al paquete con el calendario | Lo mismo |
| Confirmar | 409 (una reserva que la API no admite ahora) | El mensaje de la API, sin prometer cuándo; "Confirmar reserva" sigue | Lo mismo |
| Pagar | "Ir a pagar" | **Abre Wompi en otra pestaña, y Chrome no la bloquea.** La aplicación se queda y dice "Estamos confirmando tu pago" | Lo mismo |
| Pagar | Al volver a la pestaña | Pregunta sola por el estado. **Si el aviso de Wompi tarda (unos 7 s en tus rondas), seguirá "Pendiente de pago":** "Actualizar estado" lo vuelve a pedir | Lo mismo |
| Pagar | Tras pagar | "Confirmada", en verde, y en el resumen "Estado: Confirmada" | Lo mismo |
| Pagar | Sin pagar | "Volver a la página de pago" abre la misma página. **Mira qué pasa cuando vence el plazo** (desviación 6: no leí en qué grupo sale) | Lo mismo |
| Pagar | Con la API apagada justo tras confirmar | "Tu reserva está creada.", "No pudimos preparar el pago", el total, el plazo y "Reintentar", que no crea otra reserva | Lo mismo |
| Direcciones | — | — | Recargar en la página de confirmar la deja en "Confirma tu reserva" (Residual 3); `#/paquetes/83/reservar` sin fecha abre el paquete; sin sesión, la portada |
| Calendario | A 360 px y a 336 px de ancho (filas del plan) | Cada día, de 48 px; la rejilla llega 4 px más cerca de cada borde que el resto de la página a 360, y de borde a borde a 336. **¿Molesta que el calendario no esté alineado con los textos?** | Sin cambios |

Fuera de los dos anchos del plan: **entre 600 y 899 px** la página de confirmar va apilada y sus botones ocupan
todo el ancho (752 px a 800 px de ventana).

## Residuales y dudas
1. **En la web, `launchUrl` responde verdadero aunque el navegador bloquee la pestaña** (`url_launcher_web` 2.4.3,
   `lib/url_launcher_web.dart:66-70`, leído en la caché local). El ADR-0006 dice, en sus consecuencias, que responde
   falso. El cliente está escrito para el falso (lo dice y deja reintentar; es lo que pasa en Android si no hay
   navegador), pero en un navegador que bloquee la pestaña la página pasaría a "Estamos confirmando tu pago" sin
   haber abierto nada. Lo salva "Volver a la página de pago", que está ahí. Como la pestaña se abre con un toque, no
   debería bloquearse: **hay que verlo en Chrome.** Destino: David; la frase del ADR-0006 es suya (un ADR aceptado
   no lo edita un agente).
2. **Reintentar "Confirmar reserva" tras un fallo de red puede crear dos reservas** si la primera petición llegó a
   la API y lo que se perdió fue la respuesta. El plan pide el reintento; qué responde la API a una segunda reserva
   del mismo paquete y día no lo leí. Destino: David, al conectar; o el backend.
3. **Recargar la página de confirmar después de confirmar la devuelve a "Confirma tu reserva":** la reserva recién
   creada no viaja en la dirección. Pulsar otra vez pediría otra reserva. Desde la fase I se la encuentra en "Mis
   reservas". Destino: se acepta, o fila nueva, baja.
4. **Si la sesión vence mientras se confirma** (401), la página pinta el mensaje de la API y no se mueve: llevar a
   la portada con el aviso es de la fase H.
5. **La vista lee la sesión** (desviación 4): lo juzga el auditor.
6. **En qué grupo sale una reserva pendiente vencida** (desviación 6): no leído en el backend.
7. **El contacto del pie y el correo del diálogo siguen siendo texto:** es el mínimo 8, pendiente.
8. **La fila "Pie: enlaces (fase G)" de la "Revisión visual" del plan** no se puede mirar hasta ese commit.
9. **`docs/CONTEXT.md`** puede seguir diciendo que la fase G está por ejecutar: no es mío.

## Para quien cierre el mínimo 8, y para las fases H e I
- **Mínimo 8.** `UrlOpenerService` solo tiene `open`, que fija `_blank`; el segundo método va sin nombre de
  ventana. `AppLink` no admite otro color: sobre `forest` hace falta una variante (`onForest` da 13,46:1 y
  `onForestMuted`, 9,64:1, medidos en `handoff-F4.md`). `ShellViewModel` no recibe todavía el servicio. Tras cambiar
  `UrlOpenerService`, `dart run build_runner build` regenera `test/ui_render_test.mocks.dart`.
- **Fase H.** `_book()` de `details_screen.dart` abre hoy `/ingresar` con `context.go` cuando no hay sesión: ahí
  entra el `context.push<bool>` y el `context.go` a `AppRoutes.packageCheckout(id, día)`. La prueba
  `booking_flow_test.dart` no cubre "sin sesión": es de `auth_flow_test.dart`.
- **Fase I.** `PaymentPanel(viewModel: PaymentViewModel(reservas, abridor, reservation: fila))` empieza en "Pagar"
  (`Key('payment_request')`): un toque pide el pago y otro lo abre. El panel no dice de qué reserva es: lo dice
  quien lo monta.
- **Línea base para lo que siga:** formato 0, análisis 0, 285 pruebas, 47 `testWidgets`.

## Qué no pude comprobar
- Cómo se ve nada de esto: ningún agente ve una pantalla. Las imágenes de `shots\` son del motor de pruebas.
- Nada contra un backend: ni `POST /reservas/`, ni el pago, ni Wompi. Que pedir el pago sin toque "no choca con el
  backend" lo comprueba David al conectar (ADR-0006).
- Que Chrome no bloquea la pestaña de pago, y qué responde `launchUrl` en ese caso (Residual 1).
- Que volver a la pestaña dispara la consulta en un navegador: en el motor de pruebas, sí
  (`handleAppLifecycleStateChanged`).
- Android: que `checkout_url` abre el navegador.
- `flutter build web`.
