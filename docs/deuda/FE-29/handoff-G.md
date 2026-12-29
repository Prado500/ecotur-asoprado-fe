# Handoff — FE-29, fase G: confirmar una reserva y llevar al turista a pagar

**Estado: COMPLETA, en tres commits.** Fecha: 2026-12-29. Rama `item/fe-29`.
- `b862376` (`refactor(booking): read the session through the package ViewModel`): **el bloqueante de la auditoría
  de la fase G** (`gaps.md`, bloque "Auditoría Fase G — 2026-12-29"). Lo ejecutó una tercera sesión, con contexto
  nuevo: su parte es la sección "Cierre del bloqueante de la auditoría", justo debajo. El hallazgo sigue escrito
  como [BLOQUEANTE] en `gaps.md`: marcarlo como resuelto le toca al auditor.
- `cc89bd9` (`feat(booking): confirm a reservation and take the tourist to pay`): los mínimos 1 a 7 (reservar, pagar
  en dos toques y los días del calendario en un teléfono estrecho). La fase quedó ahí **parcial,** por la regla de
  parada que trae escrita.
- `f61492c` (`feat(ui): open the e-mails and phones of the footer as links`): **el mínimo 8** (el correo y los
  celulares del pie, y el correo del diálogo "Más información", como enlaces), en su commit propio, como manda esa
  regla. Lo ejecutó otra sesión, con contexto nuevo: su parte es la sección "Cierre del mínimo 8", justo debajo.

`current_target` pasa a `Fase_H`.
**Parada visual: no** (plan, fase G; se mira en la parada de la fase I, Enmienda 10).
**Ningún agente vio estas pantallas en un navegador.** Lo que este documento da son medidas e imágenes del motor de
pruebas, con las fuentes del repositorio.

**Cómo leer este documento.** "Cierre del bloqueante de la auditoría" es lo nuevo, del tercer commit. "Cierre del
mínimo 8" es del segundo, y se conserva entero. Todo lo que va desde "Por qué
se detuvo" en adelante es el handoff del primer commit, tal como se escribió sobre `cc89bd9`: se conserva entero, y
donde decía que el mínimo 8 faltaba lleva ahora una nota entre corchetes que remite al cierre. Las dos líneas de
ese handoff que dejaban al auditor la lectura de la sesión en la vista (desviación 4 y Residual 5) llevan otra nota
entre corchetes, que remite al cierre del bloqueante.

## Cierre del bloqueante de la auditoría (`b862376`)

### Qué pedía el hallazgo, y qué se hizo
El único [BLOQUEANTE] de la auditoría de G (`gaps.md:843`): la página del detalle leía la sesión del servicio, sin
pasar por su ViewModel (`AGENTS.md` §3). Alcance, tal como lo escribe el hallazgo, y lo hecho:

| Lo que pide el hallazgo | Lo hecho | Dónde |
|---|---|---|
| `DetailsViewModel` recibe la sesión por constructor, opcional | Parámetro con nombre `SessionService? session`. La página de fotos, el visor y la de confirmar no lo pasan y no se tocaron | `lib/view_models/details_viewmodel.dart:140-151` |
| la escucha | `_session?.addListener(_notify)` en el constructor. `_notify` es el aviso que el ViewModel ya tenía, el que calla tras `dispose` | `:150` |
| la suelta en `dispose` | `_session?.removeListener(_notify)` | `:313-318` |
| expone lo que la vista necesita | `BookingAccess get bookingAccess`: `signInNeeded` (nadie con sesión), `granted` (puede reservar) o `denied` (con sesión, y su cuenta no reserva) | `:215-230`; el `enum`, `:22-32` |
| `details_screen.dart` deja de leerla (solo la entrega) | Se van el campo `_session`, `Listenable.merge` y las tres lecturas de `isAuthenticated` y `userRole`. La pantalla entrega `widget.sessionService ?? SessionService.shared` al ViewModel, como ya hacen `admin_user_form_screen.dart:65`, `auth_screen.dart:93` y `profile_screen.dart:38`, y escucha solo a su ViewModel | `lib/screens/details_screen.dart:106-120`, `:156-178` y `:194-198` |
| `test/details_viewmodel_test.dart` gana los casos (visitante, turista, administrador y un cambio de sesión) | 9 pruebas, en el grupo `bookingAccess` (abajo, "Pruebas") | `test/details_viewmodel_test.dart:304-413` |
| el ViewModel no puede importar `lib/app_router.dart` | No lo importa. Sus importaciones: `dart:convert`, `flutter/foundation`, el modelo, `catalog_service`, `session_service` y `catalog_viewmodel` | `details_viewmodel.dart:1-7` |
| la regla no se escribe dos veces | Sigue escrita una vez, en `AppRoutes.allowsBooking` (`lib/app_router.dart:100-103`). La pantalla, que ya importaba la tabla de rutas, se la entrega al ViewModel como una función (`allowsBooking: AppRoutes.allowsBooking`); el ViewModel la aplica a la sesión | `details_screen.dart:114-117`; el tipo `BookingRule`, `details_viewmodel.dart:9-16` |

**El trade-off de entregar la regla como función.** La otra forma de no escribirla dos veces era bajarla a un
archivo que tanto la tabla de rutas como el ViewModel pudieran importar (`lib/utils/` o la propia sesión). Eso toca
`lib/app_router.dart` y crea o cambia otro archivo, y el hallazgo admite tres. Con la función entregada, el arreglo
cabe en esos tres y la guarda de la dirección y la página siguen respondiendo con la misma función, que es lo que
la pantalla ya cuidaba ("the page never offers a button that address would turn away"). Lo que cuesta: el ViewModel
tiene un parámetro más, y un valor para cuando no se le da (abajo, decisión 2).

### Arranque
- `git status --short`: sin salida. `HEAD` en `c568a11`.
- **`current_target` estaba en `Fase_H`, no en `Fase_G`.** Mi protocolo pide detenerme si no es mi fase. No me
  detuve: la fase G se cerró (`cc89bd9`, `f61492c`) antes de su auditoría, la auditoría dejó un bloqueante, y el
  encargo de esta sesión (`/implementar FE-29 G`, con el alcance "resolver el único bloqueante de la auditoría de G,
  y nada más") dice que esa diferencia es la esperada. `current_target` se queda en `Fase_H`.
- `git fetch origin` terminó bien (código 0). `git rev-parse --short origin/develop` y el `merge-base` con `HEAD` dan
  `5eaae73`, igual que `Base develop` en `verificacion.md:330`.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código 0): formato 0, análisis 0, **288 pruebas.** Es la
  línea base que dejó `f61492c`. `git status` siguió limpio tras correrla.
- **Leído:** `AGENTS.md`; `progress.json`; de `gaps.md`, el bloque de la auditoría de G entero; del plan, el
  resumen, las decisiones bloqueadas, los criterios del ítem, la regla de alcance, **la fase G entera** y las
  enmiendas 1 a 7, con el comienzo de la 8 (la 2 es la que el hallazgo cita); de este handoff, la cabecera, las desviaciones y los
  residuales del primer commit; las skills `design-system`, `flutter-test-sanitizer` y `commit-author`; y, del
  código, `details_screen.dart`, `details_viewmodel.dart` y su prueba, `app_router.dart`, `session_service.dart`,
  `shell_viewmodel.dart` y su prueba, y la cabecera de `admin_user_form_viewmodel.dart` y de `booking_flow_test.dart`.
- **No leído:** del plan, "Lo que David confirma al aprobar", el contrato, el análisis del redactor, el cuerpo de
  las demás fases, la "Verificación final", la "Revisión visual", los "Residuales", las "Referencias" y las
  enmiendas 8 a 10; `verificacion.md`, salvo la línea de `Base develop`; los ADR; `docs/CONTEXT.md`. Mi protocolo
  dice "`plan.md` completo": es la tercera sesión de esta fase que no lo lee entero.
- **Context7:** no se consultó. El arreglo no usa ninguna API de un paquete que el código no usara ya
  (`ChangeNotifier.addListener` y `removeListener`, que `ShellViewModel` ya llama).

### Archivos tocados (3), los que admite el hallazgo
```
$ git show --stat --format='%h %s' b862376
b862376 refactor(booking): read the session through the package ViewModel

 lib/screens/details_screen.dart        |  33 ++++------
 lib/view_models/details_viewmodel.dart |  63 +++++++++++++++++-
 test/details_viewmodel_test.dart       | 114 +++++++++++++++++++++++++++++++++
 3 files changed, 188 insertions(+), 22 deletions(-)
```
Ningún otro archivo. `git show --check b862376`: sin avisos. No se tocaron `lib/app_router.dart`, las otras tres
pantallas que crean un `DetailsViewModel` (`photo_gallery_screen.dart:84`, `photo_viewer_screen.dart:58`,
`checkout_screen.dart:99`), `booking_card.dart`, ninguna otra prueba, `pubspec.yaml`, ni `gaps.md`.

### El mensaje del commit es mío
El plan no trae un mensaje para este commit: los dos que trae para G ya se usaron (`plan.md:2120-2132` y
`:2136-2159`). Lo escribí con `AGENTS.md` §10 y la skill `commit-author`. Tipo `refactor`: cambia la estructura y no
lo que hace la aplicación. Ámbito `booking`, el de `cc89bd9`. Entero, con `git log -1 --format=%B b862376`:
```text
refactor(booking): read the session through the package ViewModel

The page of a package read the session service itself to decide what
"Reservar" does and whom it is offered to. A view paints the state of
its ViewModel and does not call a service (AGENTS.md section 3); it was
the only screen that did, and the audit of phase G blocked on it.
- DetailsViewModel takes the session through its constructor, listens
  to it, lets go of it when the page closes and says what booking
  takes from whoever looks at the page: signing in first, nothing more,
  or an account that may book.
- Who may book stays written once, in AppRoutes.allowsBooking. The
  ViewModel cannot import the route table, which imports the screens,
  so the page hands the rule over together with the session.
- The pages that only show the package (its photos, the viewer and the
  confirmation) hand over neither, and are not touched.

What the person sees does not change: a visitor is still taken to the
sign-in, a tourist to the confirmation, and an administrator still gets
the notice instead of the button.

Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
```

### Decisiones, y por qué
1. **Un `enum` de tres valores, no dos booleanos.** La vista necesita saber dos cosas (si "Reservar" lleva al
   inicio de sesión, y si a esta persona no se le ofrece), que son tres casos que se excluyen. Es la forma que ya
   usa `AdminUserFormAccess` (`admin_user_form_viewmodel.dart:7-16`), y de ahí salen `granted` y `denied`.
2. **Sin la regla, nadie puede reservar; sin la sesión, nadie tiene sesión.** El hallazgo pide la sesión opcional,
   porque otras tres páginas crean este ViewModel. La regla tiene que ser opcional por lo mismo. Su valor por
   omisión es una función privada que responde siempre que no (`_nobodyMayBook`, `details_viewmodel.dart:18-20`):
   no es una segunda copia de la regla, es la respuesta cerrada de una página que no reserva. Esas tres páginas no
   leen `bookingAccess`. Las dos omisiones tienen su prueba.
3. **El ViewModel no cae en `SessionService.shared`.** Ningún archivo de `lib/view_models/` la nombra
   (`grep -rn 'SessionService.shared' lib/view_models`, 0 líneas): la resuelve la pantalla y la entrega. Así las tres
   páginas que no reservan no escuchan nada que antes no escucharan.
4. **`_book` conserva su forma.** Si hace falta iniciar sesión, abre `/ingresar`; si no, abre la confirmación. No
   añadí un tercer camino para `denied`: a esa persona no se le pinta el botón, igual que antes.
5. **El ViewModel no dice nada de direcciones.** `bookingAccess` devuelve un valor; adónde lleva el botón y a quién
   se le pinta lo sigue decidiendo la pantalla (`AGENTS.md` §3: "devuelve un resultado y la vista decide").

### Lo que ve la persona no cambia: evidencia
Ningún texto, ninguna `Key`, ningún widget ni ninguna medida cambian: el diff de `details_screen.dart` son tres
tramos, los tres de dónde sale el dato. **Ningún agente vio la pantalla.** Medido en el motor de pruebas:
- Las dos pruebas de pantalla que ya cubrían esto siguen pasando sin tocarlas (`test/booking_flow_test.dart:248-266`):
  un turista con un día elegido llega a la confirmación de ese día; un administrador no tiene `booking_submit` y sí
  `booking_blocked`.
- Una comprobación añadida, que no queda en el repositorio (abajo), monta la aplicación entera en la dirección del
  paquete, a 1280 × 800 y a 375 × 667: **sin sesión,** con un día elegido, "Reservar" deja la dirección en
  `/ingresar`; y **con la página abierta,** si entra un administrador se va `booking_submit` y aparece
  `booking_blocked`, y al cerrar la sesión vuelve el botón y se va el aviso. Los cuatro casos pasan (dos por
  tamaño de ventana).

### Criterio (salida real, sobre `b862376`)
| Comprobación | Resultado |
|---|---|
| `grep -rnE 'isAuthenticated\|userRole' lib/screens lib/widgets \| wc -l` (lo que el auditor contó en `cc89bd9~1`) | 0 |
| `grep -nE '_session\|Listenable\.merge' lib/screens/details_screen.dart` | sin salida |
| `grep -n 'SessionService' lib/screens/details_screen.dart` | 2 líneas: el parámetro del widget (`:78`) y la entrega al ViewModel (`:113`) |
| `grep -cE "app_router\|/screens/\|/widgets/\|BuildContext\|SessionService\.shared" lib/view_models/details_viewmodel.dart` | 0 |
| `grep -rn 'allowsBooking' lib`: dónde se escribe la regla | definida en `app_router.dart:100`, usada por la guarda en `:146`, entregada en `details_screen.dart:117`; en el ViewModel, solo el parámetro y su uso |
| `grep -cE "'admin'\|'superadmin'"` en `details_viewmodel.dart` y `details_screen.dart` | 0 y 0 |
| Del criterio de G: `grep -c 'UrlOpenerService'` en el detalle y en su ViewModel; `grep -c 'mailto:'` y `grep -c 'AppLink'` en el detalle | 0, 0, 0 y 2 (sin cambio) |
| Comprobación de interfaz del plan sobre `details_screen.dart` (los tres `grep`) | 0, 0 y 0 |
| `grep -rn 'testWidgets(' test \| wc -l` | 47 (sin cambio) |
| `dart format --output=none --set-exit-if-changed` sobre los 3 archivos | "Formatted 3 files (0 changed)" |
| `flutter analyze` sobre los 3 archivos | "No issues found!" |
| `git diff --stat c568a11 b862376 -- pubspec.yaml pubspec.lock android` | sin salida |

### Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (297 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Antes de tocar nada: formato 0, análisis 0, 288 pruebas. Después: 0, 0 y **297** (288 + 9).

### Pruebas (9 nuevas: de 288 a 297; ninguna borrada ni editada)
Todas en `test/details_viewmodel_test.dart`, grupo `bookingAccess`; el archivo pasa de 38 a 47. La sesión es una
`SessionService()` real sobre `SharedPreferences.setMockInitialValues` (decisión 10 del plan: un doble no avisa a
quien lo escucha), salvo en la séptima. La regla es la real, `AppRoutes.allowsBooking`: es una función pura, no sale
del proceso y es la que la pantalla entrega.
1. Un visitante: `signInNeeded`.
2. Un turista con sesión: `granted`.
3. Un administrador: `denied`.
4. Un superadministrador: `denied`.
5. **Cambio de sesión:** con la página abierta entra un administrador; el ViewModel avisa una vez y responde `denied`.
6. **Sesión vencida** (`SessionService.expire`, el borde de `AGENTS.md` §6): un turista deja de tener sesión; avisa
   una vez y responde `signInNeeded`.
7. Al cerrarse la página deja de escuchar la sesión: con el doble generado `MockSessionService` (el de
   `test/ui_render_test.mocks.dart`, sin regenerar: la firma de `SessionService` no cambió), `removeListener` recibe
   una vez la misma función que recibió `addListener`. Aquí sí va un doble, y la prueba lo dice: la sesión real no
   deja ver a quién escucha (`hasListeners` es un miembro protegido).
8. Sin la regla, ni un turista con sesión puede reservar: `denied`.
9. Sin sesión entregada: `signInNeeded`.

Checklist de `flutter-test-sanitizer`, sobre estas nueve: dobles generados (1); el ViewModel es el real (2); sin
widgets (3); con sus bordes, la sesión vencida y las dos omisiones (4); 5 y 6 no aplican, no hay pantalla ni se
busca nada; ninguna espera (7); un ayudante para montar el ViewModel de la página que reserva, y `tokenWith` de
`session_service_test.dart` (8); nombres que dicen el caso (9); ninguna afirma solo que algo "no lanza" (10).

**El hallazgo no pide una prueba de pantalla, y no añadí ninguna.** "Sin sesión, 'Reservar' abre `/ingresar`" sigue
sin prueba en el repositorio: la midió el auditor y la medí yo, fuera de él. La prueba de pantalla del inicio de
sesión que aparece al reservar es de la fase H (criterio (12) del ítem).

### Comprobaciones añadidas (no quedan en el repositorio)
En la carpeta temporal, que se puede perder:
`C:\Users\dalde\AppData\Local\Temp\claude\s\121478539723\scratchpad\fixG_scratch_test.dart` (se corrió desde `test/`
y se sacó de ahí antes del commit), con cinco casos que pasan: los cuatro de "Lo que ve la persona no cambia" y uno
sobre la sesión real, que tiene quien la escuche tras crear el ViewModel y nadie tras `dispose`, y que cambia
después sin que nada lance. Junto a él, `fixG-gate-before.txt` y `fixG-gate-after.txt`, la salida entera de la
compuerta antes y después.

### Qué mirar a mano
Nada nuevo: esta corrección no cambia lo que se ve. Sirve la fila "Confirmar y pagar" de la "Revisión visual" del
plan, en la parada de la fase I, con tres cosas de la página del paquete, en teléfono y en escritorio:

| Con qué sesión | Qué tiene que pasar |
|---|---|
| Sin sesión | Con un día elegido, "Reservar" abre el inicio de sesión |
| Turista | Con un día elegido, "Reservar" abre "Confirma tu reserva" de ese día |
| Administrador | No hay botón de reservar; se lee "Para reservar necesitas una cuenta de turista." |
| Cualquiera, cerrando la sesión desde la barra con la página abierta | El botón o el aviso cambian sin recargar |

### Desviaciones
1. **`current_target` no era mi fase al arrancar** (arriba, "Arranque"): no me detuve, por el encargo.
2. **No leí el plan entero** (arriba, "No leído").
3. **El mensaje del commit no es del plan** (arriba).
4. **Dos pruebas más que los casos que lista el hallazgo** (las dos omisiones, 8 y 9) y dos que detallan los suyos
   (el superadministrador, 4, y la sesión vencida, 6); la 7 es la de "la suelta en `dispose`".
De forma (criterios 2, 3 y 5): ninguna.

### Residuales y dudas
1. **`gaps.md` sigue diciendo [BLOQUEANTE].** No lo edité: le toca al auditor (`/auditar FE-29 G`). Hasta entonces
   la fase H no debe empezar, aunque `current_target` diga `Fase_H`.
2. **Qué roles son de administrador está escrito en dos sitios desde antes de esta fase:**
   `lib/app_router.dart:170-171` (`_isAdminRole`) y `lib/view_models/shell_viewmodel.dart:28-30`
   (`canOpenAdminPanel`). No es de este hallazgo y no lo toqué. Destino: `docs/backlog.md`, si David lo quiere, o la
   fase L, que lleva la sesión al ViewModel del tablero (Enmienda 2).
3. **Los 11 opcionales de la auditoría de G siguen como estaban.** No se tocó ninguno.
4. **`docs/CONTEXT.md`** no se leyó ni se tocó.

### Qué no pude comprobar
Cómo se ve nada; nada en un navegador, en Android ni contra un backend.

### Para la fase H
- **Línea base: formato 0, análisis 0, 297 pruebas; 47 `testWidgets`.**
- `DetailsViewModel.bookingAccess` es lo que la página del paquete lee para saber si hace falta iniciar sesión
  (`BookingAccess.signInNeeded`). Hoy `_book` abre entonces `AppRoutes.login` (`details_screen.dart:164-178`): el
  diálogo que vuelve a la reserva es de H, y ese es el punto donde entra.

## Cierre del mínimo 8 (`f61492c`)

### Arranque
- `git status --short`: sin salida. `HEAD` en `d032e76`; `current_target` en `Fase_G`, `partial`, con `cc89bd9`.
- `git fetch origin` terminó bien (código 0). `git rev-parse --short origin/develop` y el `merge-base` con `HEAD` dan
  `5eaae73`, igual que `Base develop` en `verificacion.md:330`.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código 0): formato 0, análisis 0, **285 pruebas.** Es la
  línea base que dejó `cc89bd9`; no es peor que la de la verificación. `git status` siguió limpio tras correrla.
- **Leído:** `AGENTS.md`; `progress.json`; este handoff entero; del plan, el resumen, las decisiones bloqueadas, los
  criterios, "Lo que David confirma al aprobar" (puntos 1 a 24), el contrato, el análisis del redactor, la regla de
  alcance, **la fase F4 entera y la fase G entera,** la "Verificación final", la "Revisión visual", los
  "Residuales", las "Referencias" y las "Enmiendas aprobadas" (1 a 10); de `handoff-F4.md`, "El pie", "Más
  información" y los valores del tema; las skills `design-system` y `flutter-test-sanitizer`; y el ADR-0006.
- **No leído:** el cuerpo de las fases A a F3 y H a L del plan; `verificacion.md`, salvo la línea de `Base develop`
  (el punto 12 G lo conozco por lo que el plan transcribe de él); los ADR 0001 a 0005 y 0007 a 0009;
  `docs/CONTEXT.md`. El ADR-0006 lo leí después de escribir el código, no antes: no cambió nada (no habla de
  `mailto:` ni de `tel:`). Mi protocolo dice "`plan.md` completo".

### Qué se leyó para las API
- **`url_launcher` 6.3.2,** en la caché local (`lib/src/url_launcher_uri.dart:16-58`): `launchUrl(Uri)` sin más
  argumentos va con `LaunchMode.platformDefault` y sin nombre de ventana. Context7
  (`/websites/pub_dev_packages_url_launcher`; avisa de que no sabe si su página es la de la 6.3.2) trae los dos
  esquemas en su tabla y los abre así: `launchUrl(emailLaunchUri)` y `launchUrl(Uri(scheme: 'tel', path: …))`.
- **`url_launcher_web` 2.4.3,** en la caché local (`lib/url_launcher_web.dart:16` y `:81-87`): sin nombre de
  ventana, el destino de `window.open` es `_top` en Safari para `mailto`, `tel` y `sms`, y `''` en los demás
  navegadores. Es lo que el plan ya había leído. **Qué hace Chrome con ese `''` no lo sé:** ver "Qué no pude
  comprobar".
- `AlertDialog.scrollable`, en el SDK local, 3.38.9 (`material/dialog.dart:754-761`): envuelve el título y el
  contenido en una zona que se desplaza y deja los botones a la vista. No está marcado como obsoleto.

### Archivos tocados (9) frente a los que prevé el plan
`git show --stat f61492c`:
```
 lib/screens/details_screen.dart      |  34 ++++++++---
 lib/services/url_opener_service.dart |  23 ++++++-
 lib/theme/app_colors.dart            |   7 +++
 lib/view_models/shell_viewmodel.dart |  24 ++++++--
 lib/widgets/common/app_footer.dart   | 113 +++++++++++++++++++++++++++++------
 lib/widgets/common/app_link.dart     |  42 ++++++++++---
 lib/widgets/common/app_shell.dart    |  48 +++++++++++++--
 test/shell_viewmodel_test.dart       |  52 ++++++++++++++--
 test/ui_render_test.mocks.dart       |   8 +++
 9 files changed, 301 insertions(+), 50 deletions(-)
```
- **Los 4 del mínimo** (`plan.md:2080-2081`): `app_footer.dart`, `app_shell.dart`, `shell_viewmodel.dart` y
  `test/shell_viewmodel_test.dart`.
- **Los 4 que este handoff ya anunciaba** ("Por qué se detuvo"), todos nombrados por la fase:
  `url_opener_service.dart` (el segundo método, `plan.md:2068-2070`), `test/ui_render_test.mocks.dart` (se regenera
  al cambiar la forma del servicio; `dart run build_runner build` escribió ese archivo y ningún otro),
  `details_screen.dart` (el correo del diálogo, `plan.md:2103-2106`) y `app_link.dart` (la variante sobre el verde,
  `plan.md:2105`).
- **Uno que nadie había contado: `lib/theme/app_colors.dart`,** con un valor nuevo, `forestOverlay` (abajo, "El valor
  nuevo del tema"). La fase lista "`lib/theme/` (lo que falte)" (`plan.md:1978`) y la regla de alcance deja añadir
  valores al tema declarándolo (`plan.md:622-624`). Con él el commit son 9 archivos, y la fase, **27 archivos
  distintos entre sus dos commits** (21 y 9; `details_screen.dart`, `url_opener_service.dart` y
  `test/ui_render_test.mocks.dart` están en los dos). El plan preveía 24 "y hasta 28", con el tope en 25
  (ADR-0001): por eso la regla de parada la partió, y ninguno de los dos commits pasa de 25. **Lo juzga el
  auditor.**
- `lib/screens/checkout_screen.dart`, `photo_gallery_screen.dart` y `catalog_screen.dart`, que montan el marco, no
  cambian: no le pasan el servicio, y el marco crea el suyo.

### Qué se hizo
1. **`UrlOpenerService.openContact(String url)`,** el segundo método: `launchUrl(Uri.parse(url))`, sin nombre de
   ventana y sin fijar el modo; devuelve si se entregó, y falso si el paquete lanza. `open`, el de la página de
   pago, no cambia (su cuerpo no tiene una línea tocada).
2. **`ShellViewModel` recibe el servicio por constructor** (`ShellViewModel(sesión, abridor)`) y gana dos métodos:
   `openEmail(dirección)` llama a `openContact('mailto:<dirección>')`, y `openPhone(celular)`, a
   `openContact('tel:<dígitos>')`, quitando los espacios con los que el celular se pinta. Los dos devuelven lo que
   responde el servicio y no avisan a quien escucha: nada del marco cambia.
3. **`AppShell` acepta `urlOpenerService` como parámetro opcional** y, sin él, crea un `UrlOpenerService()`. Entrega
   al pie dos acciones (`onOpenEmail` y `onOpenPhone`), que llaman al ViewModel y no esperan su respuesta: si no se
   abre, no pasa nada más. Y ofrece la del correo a lo que enmarca con `AppShell.emailOpenerOf(context)`.
4. **El pie (`AppFooter`) no llama a ningún servicio:** recibe esas dos acciones, obligatorias. Los dos correos y
   cada uno de los dos celulares son `AppLink.onForest`; el guion entre los celulares, la dirección y el horario
   siguen siendo `Text`. Los dos celulares van en un `Wrap`: si no caben en un renglón, el segundo pasa al
   siguiente. El fondo verde pasa de `ColoredBox` a `Material` (decisión 4).
5. **`AppLink.onForest`,** la variante sobre el verde: el mismo control (48 px de alto como mínimo, `Semantics(link:
   true)`, subrayado, foco), en blanco (`onForest`) y en el peso del texto del pie, con un tono claro bajo el
   puntero, con el foco y al pulsar. `AppLink(...)`, el de fondo claro, pinta lo mismo que antes.
6. **El correo del diálogo "Más información" es un `AppLink`** (`Key('details_more_info_email')`). La frase queda en
   tres piezas dentro de un `Wrap`: "¿Quieres saber más sobre este paquete? Escríbenos a", el enlace y "y te
   responderemos.". `_Includes` pide la acción al marco antes de abrir el diálogo (el diálogo se pinta fuera del
   marco) y se la pasa; el diálogo sigue abierto tras el toque. `DetailsScreen` y `DetailsViewModel` no reciben el
   servicio. El diálogo pasa a `scrollable: true` (desviación 3).

### El pie, medido (M8-L3 y M8-L1)
Motor de pruebas, con las fuentes del repositorio, ventana de 800 px de alto. "Pedido" es lo que el marco le
pregunta al pie (`getMaxIntrinsicHeight` con el ancho del visor); "pintado", lo que mide dentro del marco;
"necesita", lo que mide el mismo pie suelto. **En las 72 combinaciones los tres coinciden y no hay ninguna excepción
de desborde** (12 anchos; letra a 1,0, 1,5 y 2,0; bajo una página más alta que la ventana y bajo una vacía): es la
misma comprobación de F4, que la fase pedía conservar.

| Ancho | Letra 1,0 (antes, F4) | Letra 1,5 (antes) | Letra 2,0 (antes) | Desborde |
|---|---|---|---|---|
| 320 px | 486 (413) | 639 (596) | 851 (847) | 0 |
| 360 px | 486 (413) | 591 (565) | 851 (847) | 0 |
| 375 px | **467** (394) | 591 (565) | 815 (805) | 0 |
| 414 px | 467 (394) | 591 (565) | 734 (724) | 0 |
| 600 px | 467 (394) | 517 (474) | 644 (640) | 0 |
| 899 px | 467 (394) | 517 (474) | 569 (559) | 0 |
| 900 px | 234 (207) | 319 (319) | 399 (395) | 0 |
| 1024 px | 234 (207) | 319 (319) | 393 (393) | 0 |
| 1280 px | **234** (207) | 274 (257) | 393 (393) | 0 |
| 1366 px | 234 (207) | 274 (257) | 393 (393) | 0 |
| 1920 px | 234 (207) | 274 (257) | 393 (393) | 0 |
| 2560 px | 234 (207) | 274 (257) | 393 (393) | 0 |

- **El pie crece, porque cada enlace mide 48 px de alto y su texto, 21:** con la letra normal, **de 394 a 467 px a
  375 px de ancho (73 más) y de 207 a 234 a 1280 (27 más).** Los números "antes" son los de `handoff-F4.md`; no los
  volví a medir.
- **Cada enlace:** 48 px de alto y el ancho de su texto: 94,8 px ("318 390 25 25"), 89,7 ("318 415 20 37"), 173,3
  (`asoprado2008@yahoo.es`) y 286,3 (el de quejas). La zona de toque no es más ancha que lo que se lee.
- **Dónde queda cada cosa, a 375 px** (letra normal; "y" desde el borde superior del pie; todo centrado): la placa
  en y = 32; los dos celulares y su guion en un renglón, texto en 141,5 (su zona, de 128 a 176); la dirección en
  176; el correo en 210,5 (zona de 197 a 245); "Atención" en 265 y su horario en 284; "Quejas y reclamos" en 317 y
  su correo en 349,5 (zona de 336 a 384); la frase en 416, en un renglón (a 320 y a 360 px, en dos). Los tres
  renglones del contacto quedan a 34,5 px uno de otro (antes, a 25).
- **A 1280 px:** la placa de 80 a 200,2; el contacto desde x = 456,8, con el texto de los celulares en y = 45,5, la
  dirección en 80 y el correo en 114,5; "Atención" desde x = 913,7, en y = 32, su horario en 51, "Quejas y
  reclamos" en 84 y su correo en 116,5 (zona de 103 a 151, hasta x = 1200); la frase en 183. A 2560 px, lo mismo,
  de 720 a 1840. A 900 px el contacto empieza en 266,8 y los rotulados en 589,7.
- **Los correos y los celulares, con la letra normal:** cada uno en un renglón en los 8 anchos medidos (320, 360,
  375, 600, 899, 900, 1280 y 2560), y los dos celulares, juntos en el mismo. A 320 px el correo de quejas va de
  16,8 a 303,2, como en F4.
- **Con la letra del sistema al doble** (M8-L1b; a 320, 375 y 1280 px): cada celular cabe en un renglón, y a 320
  y a 375 px el segundo pasa al renglón siguiente; `asoprado2008@yahoo.es` se parte en dos a 320 px, y el de
  quejas, en los tres anchos. Ninguno sale del pie; ninguna excepción. Ver Residual M8-3.

### Los enlaces: toque, teclado y lector de pantalla (M8-L2 y M8-L5)
Con el marco montado y el servicio doblado, a 375 y a 1280 px: **4 enlaces en el pie.**

| Enlace | Un toque, o Enter con el foco, pide | Semántica |
|---|---|---|
| 318 390 25 25 | `tel:3183902525` | nombre "318 390 25 25", enlace, con acción de pulsar |
| 318 415 20 37 | `tel:3184152037` | nombre "318 415 20 37", enlace, con acción de pulsar |
| asoprado2008@yahoo.es | `mailto:asoprado2008@yahoo.es` | nombre "asoprado2008@yahoo.es", enlace, con acción de pulsar |
| atencionalciudadanoasoprado@gmail.com | `mailto:atencionalciudadanoasoprado@gmail.com` | nombre, su dirección; enlace, con acción de pulsar |

- `open`, el método que fija `_blank`, no se llama nunca desde el pie (`verifyNever`).
- **Con el tabulador** el foco pasa por los cuatro, en ese orden, y Enter abre el que lo tiene.
- **Con el servicio real** y una plataforma de prueba que anota lo que recibe (sin pasarle nada al marco): los
  cuatro llegan tal cual, con `mode=platformDefault` y `window=null`. Si la plataforma responde falso, o lanza, la
  página no lanza nada y los cuatro enlaces siguen ahí.
- El tono bajo el puntero, con el foco y al pulsar es `forestOverlay` en los tres casos, y el `Material` más
  cercano sobre cada enlace es el del pie (`#123524`). **Que ese tono se vea no lo sé:** es una cuenta de contraste.

### El diálogo "Más información" (M8-L4)
Sobre `DetailsScreen`, con cinco etiquetas de prueba y **el servicio real** (el detalle no recibe el doble):

| Ventana | Diálogo (antes, F4) | Cómo cae la frase | Zona del enlace |
|---|---|---|---|
| 320 × 568 | 240 × 303 (240 × 279) | La primera parte en 3 renglones; el correo, solo; "y te responderemos.", solo | 176,9 × 48 |
| 375 × 667 | 295 × 279 (295 × 255) | La primera parte en 2 renglones; el correo, solo; "y te responderemos.", solo | 176,9 × 48 |
| 1280 × 800 | 528 × 231 (528 × 207) | La primera parte en un renglón; en el siguiente, el correo y "y te responderemos." | 176,9 × 48 |

- Un toque en el correo entrega a la plataforma `mailto:asoprado2008@yahoo.es`, con `mode=platformDefault` y
  `window=null`, **y el diálogo sigue abierto.** Después se cierra con Escape (los tres anchos; "Cerrar" y el toque
  fuera no los volví a medir: su código no cambió). Semántica: nombre "asoprado2008@yahoo.es", enlace, con acción
  de pulsar.
- **El correo va en 14 px, negrita, y la frase en 16:** es el `AppLink` de fondo claro, sin cambios, dentro del
  texto del diálogo. Ver "Qué mirar a mano".
- **Con la letra del sistema al doble:** a 320 × 568 el diálogo mide 240 × 520 (todo el alto que tiene) y el texto
  **se desplaza 134 px;** "Cerrar" queda debajo, a la vista. A 375 × 667 (295 × 608) y a 1280 × 800 (496 × 382) cabe
  entero. Ninguna excepción en las seis combinaciones.

### El valor nuevo del tema, con su contraste
| Valor | Dónde | Qué es | Contraste (cuenta con la fórmula de WCAG, `contrast.dart`) |
|---|---|---|---|
| `AppColors.forestOverlay` | `app_colors.dart` | `0x33FFFFFF`, `onForest` al 20 %: el tono de un enlace del pie bajo el puntero, con el foco y al pulsar. El que Material da por defecto es oscuro y el verde lo esconde | Sobre `forest` se distingue a **1,87:1**; el texto `onForest` encima queda a **7,19:1** |

Pares que el enlace usa y ya existían: `onForest` sobre `forest`, **13,46:1** (el texto de cada enlace del pie);
`info` sobre `surface`, 9,04:1 (el enlace del diálogo, que es blanco). **Por qué hace falta la variante:** `info`
sobre `forest` da **1,49:1.** Es el mismo valor y el mismo motivo que `viewerOverlay`, del visor de fotos; es un
valor aparte porque el tema nombra por uso.

### Decisiones de composición, y por qué
1. **Sobre el verde el enlace es blanco, subrayado y en peso normal (400), no en negrita.** Medido suelto (M8-L6),
   el correo de quejas pide 277,1 px en peso normal y **295,7 en negrita,** y un teléfono de 320 px deja 288: en
   negrita se partiría en dos renglones con la letra normal, que es lo que F4 dejó resuelto. (Dentro del pie el
   texto hereda un espacio entre letras y el peso normal mide 286,3; la negrita ahí no la medí.) En peso normal
   mide lo mismo que en F4. Lo que dice que es un enlace es el subrayado: el color es el del texto de al lado.
2. **El nombre de cada enlace para el lector de pantalla es lo que se lee** (el número o la dirección), con el papel
   de enlace. No añadí "Llamar al…" ni "Escribir a…": serían textos nuevos que nadie pidió.
3. **Entre los renglones del contacto ya no hay separación propia** (antes, 4 px): los 48 px de cada enlace dejan
   13,5 px de aire sobre su texto y bajo él.
4. **El fondo del pie es un `Material` verde, no un `ColoredBox`.** Un enlace pinta su tono de foco en el `Material`
   más cercano; con una caja de color por medio, ese tono quedaba pintado detrás del verde.
5. **En escritorio las tres piezas del pie siguen alineadas por arriba, y por eso el primer renglón del contacto
   queda 13,5 px más abajo que "Atención"** (45,5 frente a 32): es el aire del enlace. Los últimos renglones casi
   coinciden (114,5 y 116,5). La otra forma, bajar la columna de "Atención" ese mismo aire, obliga al pie a conocer
   cuánto mide por dentro un enlace: no la hice. Es de "Qué mirar a mano".
6. **Bajo "Quejas y reclamos" su correo queda más separado que el horario bajo "Atención"** (32,5 px del rótulo a
   su dato, frente a 19). Mismo motivo.
7. **La acción llega a lo que el marco enmarca con `context.findAncestorStateOfType`,** en un método estático de
   `AppShell`, y no con un `InheritedWidget`: es una acción, no un dato que obligue a repintar. Fuera de un marco no
   hace nada.
8. **En el diálogo el correo es una pieza aparte de la frase** (un `Wrap`, como la casilla de datos del registro), no
   un tramo dentro del renglón: así es un control con sus 48 px y su foco. A cambio, en teléfono queda solo en su
   renglón.

### Desviaciones de forma (criterios 2, 3 y 5)
**Ninguna.** El criterio (2), "zonas de toque de 48 px", se cumple a lo alto en los cinco enlaces nuevos. A lo
ancho cada zona mide lo que su texto: 89,7 px la más estrecha.

### Desviaciones respecto del plan
1. **9 archivos, y el plan cuenta "sus 4" para este commit** (arriba, "Archivos tocados"). Cuatro de los otros
   cinco los nombra la fase; el noveno es `app_colors.dart`.
2. **`AppLink.onForest` cambia el peso además del color** (decisión 1). El plan dice "su color sale del tema"; del
   peso no habla.
3. **El diálogo pasa a `scrollable: true`.** El plan no lo pide. Con la letra al doble, a 320 × 568, y sin ese
   parámetro, el último renglón de la frase se pintaba en el sitio del botón "Cerrar" (medido antes de ponerlo: la
   frase de 438 a 534 y el botón de 436 a 484, sin ninguna excepción). Cómo quedaba ahí el diálogo de F4 no lo medí.
4. **`ColoredBox` → `Material` en el pie** (decisión 4) y **la separación del contacto, de 4 a 0 px** (decisión 3).
5. **Una `Key` nueva, `details_more_info_email`,** que el plan no nombra.
6. **`test/shell_viewmodel_test.dart`: además de ganar casos, cambian su `setUp`** (el constructor recibe ahora el
   servicio) **y su comentario de cabecera** (decía "nada se dobla aquí"). El cuerpo de las seis pruebas que había
   no tiene una línea tocada.
7. **El ADR-0006 lo leí tarde, y el plan no lo leí entero** (arriba, "No leído").

### Textos nuevos que lee la persona
**Ninguno.** Los cinco datos del pie dicen lo mismo, letra a letra; entre los dos celulares, donde había
" - " dentro de una sola cadena, hay ahora un guion con 4 px a cada lado. La frase del diálogo es la misma, partida
en tres piezas en el código.

### Criterio de aceptación del mínimo 8 (salida real, sobre `f61492c`)
```
grep -c 'mailto:' lib/view_models/shell_viewmodel.dart                     -> 1   (antes 0)
grep -c 'tel:' lib/view_models/shell_viewmodel.dart                        -> 1   (antes 0)
grep -c 'UrlOpenerService' lib/widgets/common/app_footer.dart              -> 0
grep -c 'Km 1 vía Prado - Purificación' lib/widgets/common/app_footer.dart -> 1
grep -c '7:00 am - 12:30 pm y 2:00 pm - 6:00 pm' …/app_footer.dart         -> 1
grep -c 'asoprado2008@yahoo.es' lib/widgets/common/app_footer.dart         -> 1
grep -c 'atencionalciudadanoasoprado@gmail.com' …/app_footer.dart          -> 1
grep -c '318 390 25 25' lib/widgets/common/app_footer.dart                 -> 1
grep -c '318 415 20 37' lib/widgets/common/app_footer.dart                 -> 1
grep -rl 'package:url_launcher' lib                                        -> lib/services/url_opener_service.dart
grep -c 'UrlOpenerService' lib/screens/details_screen.dart                 -> 0
grep -c 'UrlOpenerService' lib/view_models/details_viewmodel.dart          -> 0
grep -c 'mailto:' lib/screens/details_screen.dart                          -> 0
grep -rn 'asoprado2008@yahoo.es' lib | wc -l                               -> 1
grep -cE "['\"](Dirección|Correo electrónico|Celular|Horario de atención)['\"]" …/app_footer.dart -> 0
grep -c 'AppLink' lib/widgets/common/app_footer.dart                       -> 2   (antes 0)
grep -c 'AppLink' lib/screens/details_screen.dart                          -> 2   (antes 1)
```
Y lo que la fase y F4 ya pedían, que sigue igual: `canLaunchUrl` en `lib`, 0; `Future.delayed` en
`lib/view_models`, 1; `SelectionArea` en `lib`, 0; `LayoutBuilder` en `app_footer.dart`, 0;
`TextDecoration.underline` en `lib`, 1; `'Atención'`, "Quejas y reclamos" y la frase del pie, 1 cada uno; "Más
información" en `details_screen.dart`, 2; "Quieres saber más" y "te responderemos", 1 y 1; las tres comprobaciones
de capas, 0, 0 y 0; `^version: 0.2.0+1`, 1; `testWidgets`, 47. La comprobación de interfaz sobre
`details_screen.dart`: 0, 0 y 0 líneas; sobre `app_footer.dart`, `app_link.dart` y `app_shell.dart` (colores,
tamaños, pesos y radios; medidas a mano): 0 y 0. `grep -rnE 'mailto:|tel:' lib | wc -l` da 4: dos en
`shell_viewmodel.dart` y dos en los comentarios de `url_opener_service.dart`; en `lib/screens` y `lib/widgets`, 0.

El mensaje del commit es el del plan (`plan.md:2120-2132`) más la línea `Co-Authored-By`: el `diff` entre los dos
solo da eso. Los 9 archivos se añadieron uno a uno.

### Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (288 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Corrida sobre el árbol que es `f61492c`, justo antes del commit; antes de tocar nada dio formato 0, análisis 0 y
285 pruebas. Sobre los 9 archivos Dart tocados: `dart format --output=none --set-exit-if-changed` da "Formatted 9
files (0 changed)", código 0; `flutter analyze` da "No issues found!", código 0. `flutter build web` no se corrió.

### Pruebas (3 nuevas: de 285 a 288; ninguna borrada)
- **`test/shell_viewmodel_test.dart` (3 más, 9),** las que la fase lista (`plan.md:2089-2092`), con
  `MockUrlOpenerService`, el doble generado: abrir un correo llama al servicio con `mailto:` y la dirección exacta,
  una vez, y a nada más; abrir un celular, con `tel:` y los diez dígitos, sin los espacios con los que se pinta; y
  si el servicio responde falso, los dos métodos responden falso, no lanzan y no avisan a quien escucha.
- **Ninguna de pantalla,** como manda la fase ("ninguna más"; `AGENTS.md` §6: abrir un correo no cuesta dinero ni
  deja a nadie fuera). Que el pie y el diálogo llegan hasta el servicio lo dicen las comprobaciones de fuera.
- `flutter-test-sanitizer`, como checklist, sobre las 3: doble generado y regenerado en el mismo commit; se dobla
  el borde y la sesión es la real; el ViewModel se prueba sin widgets; se afirman las llamadas con sus argumentos
  (`mailto:` y `tel:` son el contrato del ViewModel) y lo que devuelve; ningún `Future.delayed`.
- **Sin prueba en el repositorio:** `UrlOpenerService.openContact` (envuelve un complemento, como `open`).

### Comprobaciones añadidas (no quedan en el repositorio)
Carpeta temporal, que se puede perder:
`C:\Users\dalde\AppData\Local\Temp\claude\s\121478539723\scratchpad\fe29-G8-probe\`. Se corren desde la raíz del
repositorio con `flutter test <ruta>`, sin copiar nada dentro. Todas en verde sobre `f61492c`.
- **`foot_probe_test.dart`** (`run-foot.txt`): M8-L3, la tabla del pie. Es la de F4, con el pie nuevo.
- **`links_probe_test.dart`** (`run-links.txt`): M8-L1 y L1b, dónde queda cada texto y cada enlace del pie, a 8
  anchos y con la letra al doble; M8-L2, el toque, el tabulador y la semántica; M8-L4, el diálogo a tres ventanas
  y dos tamaños de letra; M8-L5, el servicio real sobre una plataforma que anota.
- **`width_probe_test.dart`** (`run-width.txt`): M8-L6, el ancho de cada enlace en peso 400 y en 700.
- **`contrast.dart`** (se corre con `dart run`): las cuentas de contraste.
- `criteria.sh` y `criteria.txt`; `gate-after.txt`; `commit-msg.txt`.
- **No hice imágenes** del motor de pruebas: no enseñan lo que este commit cambia (el subrayado y el tono del foco
  hay que verlos en un navegador).

### Qué mirar a mano (en la parada de la fase I; fila "Pie: enlaces" de la "Revisión visual" del plan)
**Ningún agente vio estas pantallas en un navegador.** La tabla dice lo que el código está escrito para pintar y lo
que hay que confirmar. Con el cliente local reiniciado, en Chrome, a **375 px** y a **1280 px**; el pie es el mismo
en la portada, en el detalle, en las fotos y en la página de confirmar.

| Pantalla | Estado | Teléfono (375 px) | Escritorio (1280 px) |
|---|---|---|---|
| Pie | Cualquier página del marco | Los dos celulares y los dos correos, en blanco y **subrayados;** la dirección y el horario, sin subrayar. Los cinco datos, letra a letra. **El pie mide 73 px más de alto: ¿se ve suelto?** | Lo mismo. **El primer renglón del contacto empieza 13,5 px más abajo que "Atención" y que el borde de la placa: ¿molesta?** (decisión 5; la otra forma está escrita ahí) |
| Pie | "Quejas y reclamos" | Su correo queda más separado del rótulo que el horario de "Atención" (decisión 6) | Lo mismo |
| Pie | Un toque en un correo | Abre el programa de correo con esa dirección. **Mira que no quede una pestaña vacía** | Lo mismo. Si el equipo no tiene programa de correo, puede no pasar nada: el dato sigue a la vista |
| Pie | Un toque en un celular | **En un teléfono de verdad (Android):** abre el marcador con los diez dígitos, sin prefijo de país (Residual 25 del plan) | En un ordenador, lo que el sistema tenga para `tel:`, o nada. **Mira que no quede una pestaña vacía** |
| Pie | Con el tabulador | — | El foco pasa por los dos celulares y los dos correos, en ese orden, y **se ve cuál lo tiene** (un tono claro sobre el verde, 1,87:1); Enter lo abre. Con el ratón encima, el mismo tono |
| Más información | El diálogo | El correo, azul y subrayado, solo en su renglón, entre las dos partes de la frase. **Va en 14 px, negrita, y la frase en 16: ¿se ve bien, o prefieres el correo al tamaño de la frase?** | La primera parte en un renglón y, debajo, el correo y "y te responderemos." |
| Más información | Un toque en el correo | Abre el programa de correo y **el diálogo sigue abierto;** se cierra con "Cerrar", con Escape y pulsando fuera | Lo mismo |
| Safari (si lo tienes a mano) | Un correo o un celular | El paquete pide abrirlo en la misma ventana, sin pestaña nueva | Lo mismo |

### Residuales y dudas
- **M8-1. Qué hace Chrome con un `mailto:` o un `tel:` abierto sin nombre de ventana no lo comprobé.** El paquete
  llama a `window.open(url, '', 'noopener,noreferrer')` fuera de Safari. El mensaje del commit, que es el del plan,
  dice "must not open a tab"; lo que el código garantiza es que no se pide `_blank`. Si en Chrome quedara una
  pestaña vacía, habría que volver a `openContact` y decidir qué nombre de ventana pedir para estos dos esquemas:
  no lo ensayé. Destino: David, al mirarlo; fila "Pie: enlaces" de la revisión visual.
- **M8-2. En la web `launchUrl` responde verdadero siempre** (Residual 1 de abajo): lo que devuelven `openEmail` y
  `openPhone` ahí no dice si se abrió algo. Nadie lo usa: el marco no hace nada con la respuesta.
- **M8-3. Un enlace que se parte en dos renglones alinea el segundo a la izquierda de su caja,** también en
  teléfono, donde el pie va centrado: lo dice el código de `AppLink`, que no centra su texto. Solo pasa con la
  letra del sistema agrandada (medido a 2,0). Antes, como texto, iba centrado. Arreglarlo es un parámetro más en
  `AppLink`. Destino: se acepta, o fila nueva, baja.
- **M8-4. Los celulares no llevan prefijo de país** (Residual 25 del plan): `tel:3183902525`. Destino: David.
- **M8-5. La desalineación de 13,5 px en escritorio** (decisión 5) y el aire bajo "Quejas y reclamos" (decisión 6):
  los juzga David al mirar.
- **M8-6. `AppShell.urlOpenerService` no lo pasa hoy ninguna pantalla:** lo pide la fase (`plan.md:2067-2068`) para
  que una prueba pueda doblarlo, y las comprobaciones de fuera lo usan. Ninguna prueba del repositorio lo usa
  todavía.
- **M8-7. `docs/CONTEXT.md`** puede seguir diciendo que la fase G está por ejecutar o parcial: no es mío.

### Qué no pude comprobar
- Cómo se ve nada de esto: ni el subrayado, ni el tono del foco, ni el pie más alto.
- Que un correo abre el programa de correo y un celular el marcador, en ningún navegador ni en Android. Lo medido
  llega hasta lo que el cliente entrega a la plataforma.
- Si Chrome deja una pestaña vacía (M8-1), y lo que hace Safari.
- `flutter build web`.

### Para las fases H e I
- **Línea base para lo que siga: formato 0, análisis 0, 288 pruebas, 47 `testWidgets`.**
- **`ShellViewModel` recibe dos argumentos:** una prueba que lo construya le pasa `MockUrlOpenerService`.
- **`AppFooter` ya no es `const`** y pide sus dos acciones; solo lo monta `AppShell`.
- **Fase H:** el diálogo de inicio de sesión se pinta fuera del marco, como el de "Más información": si necesitara
  abrir un correo, la acción se toma dentro del marco con `AppShell.emailOpenerOf(context)` y se le pasa.
- `AppLink.onForest` es para el verde del pie y nada más: sobre otro fondo oscuro no está medido.

---
*De aquí en adelante, el handoff del primer commit (`cc89bd9`), como se escribió.*

## Por qué se detuvo
*[Cerrado: el mínimo 8 está hecho en `f61492c`; ver "Cierre del mínimo 8". Lo que sigue explica por qué salió a un
commit propio.]*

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
1. **El mínimo 8 no está hecho** (arriba, "Por qué se detuvo"). La fase queda `partial`. *[Cerrado en `f61492c`:
   la fase queda `completed`.]*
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
   §3: "la vista no llama a un servicio"). *[El auditor lo dejó como bloqueante. Cerrado en `b862376`: "Cierre del
   bloqueante de la auditoría".]*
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
*[Sobre `f61492c` se cumple: la salida está en "Criterio de aceptación del mínimo 8".]*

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
5. **La vista lee la sesión** (desviación 4): lo juzga el auditor. *[Cerrado en `b862376`.]*
6. **En qué grupo sale una reserva pendiente vencida** (desviación 6): no leído en el backend.
7. **El contacto del pie y el correo del diálogo siguen siendo texto:** es el mínimo 8, pendiente. *[Cerrado en
   `f61492c`.]*
8. **La fila "Pie: enlaces (fase G)" de la "Revisión visual" del plan** no se puede mirar hasta ese commit. *[Ya
   se puede: "Cierre del mínimo 8", "Qué mirar a mano".]*
9. **`docs/CONTEXT.md`** puede seguir diciendo que la fase G está por ejecutar: no es mío.

## Para quien cierre el mínimo 8, y para las fases H e I
*[El mínimo 8 está cerrado. La línea base vigente es la de "Cierre del mínimo 8": 288 pruebas.]*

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
