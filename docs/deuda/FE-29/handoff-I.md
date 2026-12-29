# Handoff — FE-29, fase I: mis reservas y el perfil con los datos de la cuenta

**Estado: COMPLETA** en `e8c04f2` (`feat(account): add my reservations and a profile with real data`).
**Parada visual: sí** (Enmienda 10): aquí se detiene `/implementar-item`; David mira G, H e I antes de J.

## Arranque
- `git status --short`: solo ` M docs/deuda/FE-29/gaps.md` (el bloque de la auditoría de H, que no es mío: no lo
  toqué ni lo commiteé; sigue sin commitear).
- `current_target` era `Fase_I`.
- Línea base: `Base develop` es `5eaae73` (`verificacion.md:330`). `git fetch origin` terminó bien.
  `git rev-parse --short origin/develop` da `5eaae73` y `git merge-base HEAD origin/develop`, `5eaae73`.
- Compuerta antes de tocar nada (código de salida 0): formato 0, análisis 0, **326 pruebas**; es lo que dejó H.

## Leído, y no leído
- **Leído:** `AGENTS.md`; del plan, el resumen, las decisiones bloqueadas, los criterios, "Lo que David confirma al
  aprobar", el contrato, el análisis del redactor, la regla de alcance, las fases A a E2 y G a L, la "Verificación
  final", la "Revisión visual", los Residuales, las Referencias y las once enmiendas; `progress.json`; de
  `verificacion.md`, la línea base y los puntos 2 a 6 de la primera adenda (el 6, "Encargo de diseño", entero); la
  skill `design-system`; de `handoff-H.md`, lo que deja para la fase I, sus residuales y qué mirar.
- **No leído línea a línea:** el cuerpo de las fases F, F2, F3 y F4 del plan (`plan.md:1092-1961`). Busqué en todo el
  plan lo que nombra la fase I, "mis reservas", el perfil, `PaymentPanel` y `password_screen`, y en ese tramo no hay
  ninguna mención. Lo digo porque el protocolo pide el plan completo.
- **No leído:** `docs/CONTEXT.md`, los ADR (la fase I no enlaza ninguno) y las segundas adendas de la verificación.
- **Context7:** no se consultó; la fase no usa ninguna API de un paquete que no estuviera ya en el código que toca.

## Archivos tocados (11) frente a los 14 que prevé el plan
| Archivo | Qué |
|---|---|
| `lib/screens/my_reservations_screen.dart` (nuevo) | La página `/mis-reservas` |
| `lib/view_models/my_reservations_viewmodel.dart` (nuevo) | Grupo, páginas de 20 y el pago de cada pendiente |
| `lib/widgets/reservations/reservation_card.dart` (nuevo) | La tarjeta de una reserva |
| `lib/screens/profile_screen.dart` | Rehecha |
| `lib/view_models/profile_viewmodel.dart` | Rehecho: carga, guarda, elimina y cierra sesión |
| `lib/screens/password_screen.dart` | Solo el marco: `AppShell` en lugar de `Scaffold` con barra |
| `lib/widgets/common/app_top_bar.dart` | "Mis reservas" en la cuenta |
| `lib/app_router.dart` | `AppRoutes.myReservations`, su guarda, su ruta, `EntryNotice.emailChanged` |
| `test/my_reservations_viewmodel_test.dart` (nuevo) | 14 pruebas |
| `test/profile_viewmodel_test.dart` (nuevo) | 13 pruebas |
| `test/app_router_test.dart` | 3 pruebas más y una dirección más en la tabla |

**Previstos y no tocados (3):** `lib/screens/catalog_screen.dart` (el plan lo nombra "solo si el aviso de la entrada
necesita otro texto": el texto viaja en `EntryNotice`, y la portada lo pinta tal cual); `lib/theme/` (no faltó
ningún valor); `test/ui_render_test.mocks.dart` (no cambió la forma de ningún servicio: `UserService` ya tenía
`fetchMyProfile`, `updateUser` y `deleteUser`, y `ReservationService`, `fetchMine`).

`git show --stat --format= e8c04f2`:
```
 lib/app_router.dart                            |  51 ++-
 lib/screens/my_reservations_screen.dart        | 188 +++++++++++
 lib/screens/password_screen.dart               |  91 +++--
 lib/screens/profile_screen.dart                | 449 +++++++++++++++++++++----
 lib/view_models/my_reservations_viewmodel.dart | 193 +++++++++++
 lib/view_models/profile_viewmodel.dart         | 280 ++++++++++++++-
 lib/widgets/common/app_top_bar.dart            |  12 +-
 lib/widgets/reservations/reservation_card.dart | 199 +++++++++++
 test/app_router_test.dart                      |  28 ++
 test/my_reservations_viewmodel_test.dart       | 326 ++++++++++++++++++
 test/profile_viewmodel_test.dart               | 287 ++++++++++++++++
 11 files changed, 1978 insertions(+), 126 deletions(-)
```

## Qué se hizo, mínimo a mínimo
1. **`/mis-reservas`.** Ruta hija de `/`; `AppRoutes.redirect` la deja pasar solo a un turista con sesión
   (`allowsBooking`) y manda a `/` a quien no lo es (sin sesión, administrador o superadministrador). La página pinta
   los cuatro grupos con `AppPillSelector` ("Próximas" primero; los rótulos son los de `reservationGroupLabel`) y, por
   grupo, cargando (`Key('reservations_loading')`), vacío (`reservations_empty`), error con reintento
   (`reservations_error`) y con datos (`reservations_list`). Cada reserva: estado con rótulo e icono propio (el color
   no es la única señal), paquete, fecha larga, personas y total. Una reserva `pending` lleva el `PaymentPanel` de G,
   que empieza en "Pagar" y enseña hasta cuándo se puede pagar. De 20 en 20 (`limit` 20 y `offset`), con "Ver más"
   (`reservations_more`, secundario) solo si la última página llegó llena; si pedir más falla, lo cargado se queda y
   el mensaje sale junto al botón (`reservations_more_error`). La cuenta de la barra ofrece "Mis reservas" a un
   turista.
2. **`/perfil`.** Carga `GET /usuarios/mi-perfil` (carga con marcadores, `profile_loading`; error con reintento,
   `profile_error`). Muestra la cédula y el tipo de cuenta, que no se editan, y un formulario con nombres, apellidos,
   celular y correo, con las reglas de `Validators`. "Guardar cambios" envía con `PATCH` solo lo que cambió; sin
   cambios no llama y lo dice; un 422 con `field` deja el mensaje en su campo; cualquier otro fallo, junto al botón
   (`profile_save_error`). Si el correo cambió y la API respondió bien, el ViewModel cierra la sesión y la pantalla va
   a `/` con `EntryNotice.emailChanged`. "Cerrar sesión" va a `/` (antes iba a `/ingresar`). "Eliminar mi cuenta"
   solo se pinta si el `role` de la cuenta es `tourist`: pide confirmación en un diálogo, llama a `DELETE`, cierra la
   sesión y va a `/` con el `message` de la API en `EntryNotice`; si falla, el mensaje sale junto al botón
   (`profile_delete_error`) y la sesión sigue.
3. **Contraseña.** El mismo aviso y el mismo botón dentro de `AppShell`; el título, que iba en la barra de la
   pantalla, es ahora el titular de la página. Las cuatro cadenas son las mismas, letra a letra; el diff las muestra
   movidas porque cambió su sangría.
4. **Teléfono y escritorio.** Mis reservas: una columna de tarjetas dentro de `AppContent` (1120 px); en una tarjeta
   de 720 px o más el panel de pago va al lado (360 px), y por debajo, debajo. El perfil y la contraseña: una columna
   de `AppContent.form` (480 px) a cualquier ancho.

**Límites del plan:** el aviso de la entrada viaja en `extra` de `context.go` hacia `/`; `ProfileViewModel` recibe
`UserService` y `SessionService` por constructor; `/mis-reservas` es ruta hija de `/`. Ningún ViewModel navega ni
recibe un `BuildContext`.

## Criterio de aceptación de la fase (salida real, sobre `e8c04f2`)
| Comprobación | Esperado | Salida |
|---|---|---|
| `grep -rn 'Future.delayed' lib/view_models \| wc -l` | 0 | 0 |
| `grep -rn 'Usuario del sistema' lib \| wc -l` | 0 | 0 |
| `grep -c 'fetchMyProfile' lib/view_models/profile_viewmodel.dart` | 1 o más | 1 |
| `grep -rn 'reservas/mias' lib/services \| wc -l` | 1 o más | 1 |
| `git diff --stat e8c04f2~1 e8c04f2 -- lib/screens/password_screen.dart` | no toca sus textos (lo lee el auditor) | `91 ++++++----`, 60 inserciones y 31 borrados: las cuatro cadenas salen como quitadas y puestas, idénticas, por la sangría |
| Comprobación de interfaz (los tres `grep` del plan) sobre `my_reservations_screen.dart`, `profile_screen.dart`, `password_screen.dart` y `reservation_card.dart` | 0 líneas | 0, 0 y 0 |
| Lo mismo, reducido, sobre las líneas añadidas a `app_top_bar.dart` (`lib/widgets/common/`) | 0 | 0 |
| `grep -rnE 'import .*(screens\|widgets)/\|BuildContext\|Navigator\.\|go_router' lib/view_models \| wc -l` | 0 | 0 |
| `grep -rnoE 'Icons\.[a-z_0-9]+' lib \| grep -v '_outlined' \| wc -l` | 0 | 0 |
| `grep -rn "_apiClient\." lib/services \| wc -l` | no cambia | 29 |
| Compuerta | PASS | PASS |

`git diff --stat e8c04f2~1 e8c04f2 -- pubspec.yaml pubspec.lock lib/theme lib/services lib/widgets/common/app_shell.dart
lib/view_models/shell_viewmodel.dart lib/screens/catalog_screen.dart lib/widgets/reservations/payment_panel.dart` no da
salida.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (356 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
`dart format --output=none --set-exit-if-changed` sobre los 11 archivos: "0 changed", código 0.
`flutter analyze` sobre los 11: "No issues found!".

## Pruebas (30 nuevas: de 326 a 356; ninguna borrada ni editada; 57 `testWidgets`, como antes)
- **`test/my_reservations_viewmodel_test.dart` (14).** Abre en `upcoming` y pide 20 desde 0; carga hasta que la API
  responde; grupo vacío; fallo con reintento; cambiar de grupo pide ese grupo; el grupo ya puesto no pide nada; la
  respuesta tardía del grupo que se dejó no pisa al nuevo; una página de 20 ofrece más y la siguiente se pide con
  `offset` 20 y se añade; una página corta no ofrece más ni llama; una siguiente vacía retira "Ver más"; si la
  siguiente falla, lo cargado se queda, se dice por qué y se puede reintentar; una segunda llamada mientras dura no
  pide otra vez; solo una pendiente tiene pago, sin nada pedido; una pendiente de una página posterior también, y la
  de la primera conserva el suyo.
- **`test/profile_viewmodel_test.dart` (13).** Carga correcta y fallida con reintento; guardar envía solo lo que
  cambió, sin espacios; no llama si no cambió nada; no llama si un valor no pasa su regla; un 422 con campo lo marca
  hasta que se edita; un fallo sin campo se dice junto al botón y la cuenta queda como estaba; cambiar el correo
  cierra la sesión y lo indica; un correo rechazado deja la sesión abierta; eliminar cierra la sesión y devuelve el
  mensaje; si eliminar falla, la sesión sigue; a un administrador no se le ofrece y pedirlo no llama; cerrar sesión.
  La sesión es una `SessionService()` real sobre almacenamiento vacío; `UserService` es el doble generado.
- **`test/app_router_test.dart` (+3).** `/mis-reservas` se queda con un turista, abre la entrada sin sesión y con
  administrador o superadministrador; y la tabla real tiene ruta para ella.
- **Checklist `flutter-test-sanitizer`:** dobles generados (los de `ui_render_test.mocks.dart`, sin regenerar); el
  sujeto es el real; fallo y borde por cada camino feliz; ningún texto afirmado que no venga de la API; ninguna
  espera a ciegas; los ayudantes repetidos se importan (`listedReservation`, `answered`, `rejected`, `tokenWith`).
- **Ninguna prueba de pantalla nueva:** el plan no lista ninguna para esta fase. Ver la duda 8.

## Comprobaciones añadidas (no quedan en el repositorio)
Una prueba de pantalla temporal, borrada antes del commit, que monta la aplicación entera (`EcoturApp`, con su tema,
la tabla real, dobles y sesión propia). Copia, con la salida, en la carpeta temporal, que se puede perder:
`C:\Users\dalde\AppData\Local\Temp\claude\s\474432185190\scratchpad\phase_i_smoke_test.dart`, `smoke-I.txt`,
`gate-before.txt` y `gate-after-I.txt`. Sus 25 casos pasaron:
- Mis reservas, el perfil (con el diálogo de eliminar abierto y cancelado) y la contraseña, a 320 × 568, 375 × 667 y
  1280 × 800, con la letra del sistema a 1 y a 2: **ningún desborde** (con la letra de las pruebas, que es más ancha
  que la del cliente). Encontró uno, que arreglé antes del commit: la cédula y el tipo de cuenta en una fila
  desbordaban con la letra al doble; ahora van el rótulo arriba y el valor debajo.
- Mis reservas: 20 tarjetas y un solo panel de pago; "Pagar" pide el pago y deja el botón que lo abre; "Ver más" trae
  la página siguiente y se retira; "Vencidas" y "Pasadas" (vacío) cambian de grupo.
- La barra: a un turista le ofrece "Mis reservas", que abre `/mis-reservas`; a un administrador, no.
  `/mis-reservas` sin sesión abre `/`.
- Perfil: sin cambios, el aviso; un 422 con `field: phone` pinta su mensaje bajo el celular y no junto al botón, y se
  va al editarlo; guardar bien pinta el aviso de éxito; cambiar el correo deja `/`, sin sesión, con el aviso de
  `EntryNotice.emailChanged`; el error de carga y su reintento rellenan el formulario; eliminar que falla pinta su
  aviso y sigue en `/perfil`; eliminar bien deja `/`, sin sesión, con el `message` de la API; la flecha vuelve a `/`
  sin cerrar la sesión; a un administrador no se le pinta "Eliminar mi cuenta".

Medidas del motor de pruebas (anchos fiables; los altos son de la letra de las pruebas, no de la real):
| Ventana | Tarjeta pendiente | Tarjeta sin pago | Campo del perfil |
|---|---|---|---|
| 320 × 568 | 288 px de ancho, panel debajo | 288 px | 288 px |
| 375 × 667 | 343 px, panel debajo | 343 px | 343 px |
| 1280 × 800 | 1120 px, panel al lado (360 px) | 1120 px | 480 px |

## Decisiones de composición, y por qué
1. **El estado va primero en la tarjeta,** con su icono, y el paquete debajo como titular: en un teléfono un nombre
   largo y "Pendiente de pago" no caben en un renglón.
2. **Colores del estado** (pares que ya existen en el tema, sobre `surface`): pendiente, `info`; confirmada,
   `positive`; cancelada y vencida, `inkMuted`. El naranja no se usa para un estado: es del botón.
3. **Quién crea el pago de cada pendiente es el ViewModel de la página** (`paymentOf`), como hace
   `CheckoutViewModel`: la tarjeta solo pinta, y no recibe servicios.
4. **El perfil guarda sus cuatro cajas de texto en la pantalla** y entrega los textos a `save(...)`: el ViewModel
   compara con la cuenta, valida y decide qué viaja.
5. **El perfil usa `AppShell`** y una flecha de volver arriba (`Navigator.maybePop`): desde la barra vuelve a la
   portada; abierto desde el panel del administrador, al panel.

## Desviaciones de forma (criterios 2, 3 y 5)
Ninguna.

## Desviaciones respecto del plan
1. **"Mis reservas" de la barra se decide dentro de `app_top_bar.dart`** (`isSignedIn` y no `canOpenAdminPanel`), no
   en `ShellViewModel`: ni `shell_viewmodel.dart` ni `app_shell.dart` están entre los archivos de la fase. La barra
   dice en su comentario que quien decide qué ofrece la cuenta es quien la construye; aquí deduce una de otra.
   Destino: la fase J, que sí nombra `app_shell.dart` y `app_top_bar.dart`, puede pasarlo al ViewModel.
2. **La pantalla de contraseña gana un parámetro opcional, `sessionService`,** para que la tabla le entregue la
   sesión como a las demás (ADR-0005: ninguna pantalla de la tabla usa su valor por defecto). Es parte del marco.
3. **El mensaje del commit** es el del plan, letra a letra, más la línea `Co-Authored-By` de la herramienta.

## Textos nuevos que lee la persona (para confirmar)
| Dónde | Texto |
|---|---|
| Barra, menú de la cuenta (turista) | Mis reservas |
| Mis reservas, titular | Mis reservas |
| Mis reservas, grupo vacío | No tienes reservas próximas. · No tienes reservas pasadas. · No tienes reservas canceladas. · No tienes reservas vencidas. |
| Mis reservas, botón | Ver más |
| Tarjeta de reserva, rótulos | Fecha · Grupo · Total |
| Tarjeta de reserva, si la API no trae el nombre del paquete | Reserva |
| Perfil, datos que no se editan | Cédula · Tipo de cuenta (con el rótulo de `roleLabel`) |
| Perfil, campos | Nombres · Apellidos · Celular (opcional) · Correo electrónico |
| Perfil, bajo el correo | Si lo cambias, cerraremos tu sesión para que entres con el correo nuevo. |
| Perfil, botón principal | Guardar cambios |
| Perfil, tras guardar | Guardamos tus datos. |
| Perfil, sin cambios | No cambiaste ningún dato. |
| Perfil, botón y diálogo | Eliminar mi cuenta |
| Diálogo de eliminar | ¿Eliminar tu cuenta? · Si la eliminas, cerraremos tu sesión en este dispositivo. · Cancelar |
| Portada, tras cambiar el correo | Guardamos tu correo nuevo y cerramos tu sesión. Inicia sesión de nuevo con ese correo. |
| Portada, tras eliminar, solo si la API no trae `message` | Tu cuenta fue eliminada. |
| Perfil, si la API falla sin mensaje | No pudimos leer la respuesta del servidor. (ya existía en otras pantallas) |

"Mi perfil", "Cerrar sesión" y los cuatro textos de la contraseña ya existían. Los rótulos de los grupos y de los
estados son los de `labels.dart`. El diálogo de eliminar no dice qué pasa con la cuenta ni si se puede recuperar: el
contrato no lo afirma.

## Qué mirar a mano (parada visual; aquí, lo que es de I)
A 375 px y a 1280 px, en Chrome, con el backend local. **No afirmo cómo se ve nada de esto: no lo vi.**

| Pantalla | Estado | Qué mirar |
|---|---|---|
| Barra, con sesión de turista | Menú de la cuenta | "Mis reservas", "Mi perfil" y "Cerrar sesión"; con administrador, "Panel de administración" y sin "Mis reservas" |
| Mis reservas | Con datos | Los cuatro grupos; cada tarjeta con su estado (icono y rótulo), paquete, fecha, grupo y total. **A 1280 px la tarjeta ocupa los 1120 px con el texto a la izquierda:** mira si una reserva sin pago se ve vacía a la derecha |
| Mis reservas | Una pendiente | El panel con "Total a pagar", "Puedes pagar hasta el…" y "Pagar"; a 1280 px, al lado; a 375 px, debajo de una línea. **El total sale dos veces** (duda 2) |
| Mis reservas | Varias pendientes | **Un botón naranja por cada una** (duda 1) |
| Mis reservas | Pagar | "Pagar" → "Ir a pagar" → la pestaña de Wompi → "Estamos confirmando tu pago"; tras pagar y "Actualizar estado", el estado de la tarjeta cambia |
| Mis reservas | Vacío, carga y error | Un grupo sin reservas; red lenta (marcadores); API apagada (error y "Reintentar") |
| Mis reservas | Más de 20 en un grupo | "Ver más" trae las siguientes y se retira |
| Perfil | Con datos | La cédula y el tipo de cuenta arriba; los cuatro campos con tus datos; "Guardar cambios" naranja; "Cerrar sesión"; "Eliminar mi cuenta" en rojo, solo con cuenta de turista |
| Perfil | Editar el teléfono | El aviso de éxito junto al botón; recargar conserva el cambio |
| Perfil | Vaciar el teléfono y guardar | **Qué responde el backend** (duda 3) |
| Perfil | Un valor mal escrito y un 422 del backend (un correo ya usado) | El mensaje bajo su campo |
| Perfil | Cambiar el correo | Vuelves a la portada, sin sesión, con el aviso arriba |
| Perfil | Eliminar | El diálogo; "Cancelar" no hace nada; al confirmar, la portada con el mensaje de la API |
| Perfil | Con sesión de administrador, desde el control del panel que abre el perfil (`admin_dashboard_screen.dart:101`; no abrí ese archivo) | Los datos, sin "Eliminar mi cuenta"; la flecha vuelve al panel. El marco es el del turista hasta la fase J |
| Contraseña | Desde "¿Olvidaste tu contraseña?" y por su dirección (`#/recuperar-contrasena`) | El aviso y el botón dentro del marco, con barra y pie; el botón vuelve |
| Direcciones | `#/mis-reservas` sin sesión y con administrador | Abren la portada; recargar en `#/mis-reservas` y en `#/perfil` con sesión conserva la página |

## Residuales y dudas
1. **Un botón naranja por cada reserva pendiente.** El plan pide el `PaymentPanel` de G en cada pendiente, y su
   botón es `AppButton.primary`; con dos pendientes hay dos naranjas en la página, contra "una por pantalla".
   `payment_panel.dart` es de la fase G y no lo toqué. Destino: David, en la parada.
2. **En una pendiente el total sale dos veces:** en la tarjeta ("Total") y en el panel ("Total a pagar"). El mínimo 1
   pide el total en cada reserva, y el panel deja de enseñarlo en cuanto se abre la página de pago. Destino: David.
3. **Un teléfono vaciado viaja como `"phone": null`.** El contrato dice que `PATCH` recibe "los campos que cambian" y
   no dice cómo se quita un teléfono. Elegí `null` porque es como la API entrega una cuenta sin teléfono, y una
   cadena vacía es lo que el registro ya evita enviar. No lo comprobé contra el backend: si responde 422, el mensaje
   sale bajo el campo. Lo fija una prueba (`profile_viewmodel_test.dart`, la primera de "saving"). Destino: David,
   contra el backend; si hay que cambiarlo es una línea del ViewModel.
4. **El aviso de la entrada lleva `Key('session_ended_notice')` también para el correo cambiado y la cuenta
   eliminada,** y el comentario de `CatalogScreen` sigue hablando solo de la sesión terminada: no toqué ese archivo.
5. **El perfil valida los cuatro campos al guardar, también los que no cambiaron:** una cuenta cuyo nombre guardado no
   pase las reglas de hoy no podría guardar otro campo sin corregirlo.
6. **`UserModel.fromJson` pone "Usuario" y "Desconocido"** si la API no trae nombres (`lib/models/user_model.dart:30-31`,
   que no es de la fase): el perfil los pintaría como si fueran de la cuenta.
7. **Tras pagar, la reserva sigue en el grupo en que estaba** hasta cambiar de grupo o recargar; su tarjeta sí
   enseña el estado nuevo, que lee del pago. La lista no se vuelve a pedir sola.
8. **Pagar desde "Mis reservas" no tiene prueba de pantalla en el repositorio.** El plan no la lista para esta fase
   (las de pagar son de G, sobre la confirmación), y `AGENTS.md` §6 nombra "pagar". Lo comprobé con la prueba
   temporal de arriba. Destino: el auditor o David.
9. **La contraseña, abierta desde el diálogo de inicio de sesión, queda encima de él con su barra:** "Iniciar sesión"
   de esa barra empujaría otro diálogo. Abierta por su dirección, "Volver al inicio de sesión" deja la portada, como
   antes. No comprobé ninguno de los dos en un navegador.
10. **Los ayudantes `rows`, `profileJson` y `cedula` son públicos en sus archivos de prueba,** como los que ya
    importan otras pruebas (Residual 34 del plan).

## Qué no pude comprobar
- Cómo se ve nada. Nada en un navegador ni en Android.
- Nada contra un backend: ni `GET /reservas/mias`, ni `PATCH` y `DELETE /usuarios/{cedula}` (qué trae cada 200, el
  nombre que llega en `field` en un 422, el `message` del borrado), ni el 403 de un administrador.
- `flutter build web`.

## Para la fase J
- **Línea base: formato 0, análisis 0, 356 pruebas; 57 `testWidgets`.**
- `AppRoutes.myReservations` y `EntryNotice.emailChanged` existen. `ProfileScreen` recibe `userService` y
  `sessionService`; `PasswordScreen`, `sessionService`.
- "Mis reservas" en `app_top_bar.dart` sale de `!canOpenAdminPanel` (desviación 1): si J pasa los destinos del
  administrador al ViewModel del marco, puede llevarse esto.
- `admin_dashboard_screen.dart:101` abre el perfil con `context.push(AppRoutes.profile)`; la flecha del perfil
  cierra lo empujado.
