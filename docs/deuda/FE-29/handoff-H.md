# Handoff — FE-29, fase H: iniciar sesión sobre la página, verificar el correo y avisar de la sesión terminada

**Estado: COMPLETA, en dos commits.** Fecha: 2026-12-29. Rama `item/fe-29`.
- `d6d31fc` (`feat(auth): sign in over the page and handle ended sessions`): toda la fase salvo una entrada del
  mínimo 1. Quedó ahí **parcial.**
- `7133cdd` (`fix(auth): open the sign-in from the bar over the current page`): **esa entrada,** en su commit
  propio, como manda la Enmienda 11 del plan (David, 29 dic, 11:36). Lo ejecutó otra sesión, con contexto nuevo: su
  parte es la sección "Cierre de la Enmienda 11", justo debajo.

`current_target` pasa a `Fase_I`.
**Parada visual: no** (plan, fase H; se mira en la parada de la fase I, Enmienda 10).
**Ningún agente vio estas pantallas en un navegador.**

**Cómo leer este documento.** "Cierre de la Enmienda 11" es lo nuevo, del segundo commit. Todo lo que va desde "Por
qué queda parcial" en adelante es el handoff del primer commit, tal como se escribió sobre `d6d31fc`: se conserva
entero, y donde decía que la línea de la barra faltaba lleva ahora una nota entre corchetes que remite al cierre.

## Cierre de la Enmienda 11 (`7133cdd`)

### Qué pedía, y qué se hizo
- **Pedía** (plan, "Enmiendas aprobadas", Enmienda 11, punto 1): en `lib/widgets/common/app_top_bar.dart`, que
  "Iniciar sesión" abra el diálogo con `context.push(AppRoutes.login)` en lugar de `context.go`, y nada más de ese
  archivo.
- **Hecho:** esa llamada, en `lib/widgets/common/app_top_bar.dart:217`, y tres renglones de comentario encima que
  dicen por qué es `push` y que la barra no hace nada con lo que el diálogo devuelve. `git diff 7133cdd~1 7133cdd --
  lib`:
  ```
  -      void openSignIn() => context.go(AppRoutes.login);
  +      // Pushed, not gone to: the sign-in stands over the page the person is
  +      // on, and closing it leaves them there. Nothing is done with what it
  +      // gives back: the bar follows the session by itself.
  +      void openSignIn() => context.push(AppRoutes.login);
  ```
- **La prueba de pantalla que la enmienda ofrecía ("si... puede comprobarlo sin tocar otro archivo de `lib/`... la
  gana"): entra,** en `test/auth_flow_test.dart`, grupo `the sign-in opened from the bar`. Monta la aplicación en la
  dirección de un paquete, sin sesión, pulsa "Iniciar sesión" de la barra y comprueba que el inicio de sesión está
  abierto con `DetailsScreen` pintada debajo; cierra con `Key('login_close')` y comprueba que sigue `DetailsScreen`,
  que la dirección es la del paquete y que no hay sesión.

### Arranque
- `git status --short`: sin salida. `HEAD` en `136d366`. `current_target`: `Fase_H` (`partial`).
- **Línea base vigente.** `Base develop` en `verificacion.md:330`: `5eaae73`. `git fetch origin` terminó bien
  (refrescado). `git rev-parse --short origin/develop`: `5eaae73`. `git merge-base HEAD origin/develop`: `5eaae73`.
  Los dos coinciden.
- **Compuerta antes de tocar nada** (`dart tool/check.dart`, código de salida 0):
  ```
  ==================== RESUMEN ====================
  format    PASS  (0 files need formatting)
  analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
  tests     PASS  (325 passed, 0 failed)
  =================================================
  COMPUERTA: PASS
  ```
  Igual a lo que dejó `d6d31fc` (formato 0, análisis 0, 325 pruebas).

### Leído, y no leído
- **Leído:** `AGENTS.md`; de `plan.md`, la regla de alcance, la fase H entera y "Enmiendas aprobadas" (las once);
  `progress.json`; `verificacion.md` entera, con sus dos adendas; este handoff, como estaba sobre `d6d31fc`; del
  ADR-0005, la decisión, las consecuencias y las alternativas (sus puntos 4 y 8 son los de este cambio); y las
  skills `design-system` y `flutter-test-sanitizer`.
- **No leído: el resto del plan** (pesa unos 308 KB y la herramienta no lo entrega de una vez), ni los demás ADR, ni
  `gaps.md`, ni `docs/CONTEXT.md`. Leí lo que gobierna este cambio.
- **No se consultó Context7:** `context.push` ya se usa en el repositorio (`lib/screens/details_screen.dart:177`,
  `lib/screens/auth_screen.dart:150`, `lib/screens/admin_dashboard_screen.dart:101`); no entra ninguna API nueva.

### Archivos tocados (2)
`git show --stat 7133cdd`:
```
 lib/widgets/common/app_top_bar.dart |  5 ++++-
 test/auth_flow_test.dart            | 35 ++++++++++++++++++++++++++++-------
 2 files changed, 32 insertions(+), 8 deletions(-)
```
- `app_top_bar.dart`: el que admite la Enmienda 11. `test/auth_flow_test.dart`: ya era de la fase H.
- Ningún otro archivo de `lib/`, ni `pubspec.yaml`, ni generados.

### Criterio de la Enmienda 11, punto 2 (salida real, sobre `7133cdd`)
| Comprobación | Pide | Da |
|---|---|---|
| `grep -c 'context.go(AppRoutes.login)' lib/widgets/common/app_top_bar.dart` | 0 (era 1) | 0 |
| `grep -c 'context.push' lib/widgets/common/app_top_bar.dart` | 1 o más (era 0) | 1 |
| `git diff --stat 7133cdd~1 7133cdd -- lib` | solo ese archivo | `lib/widgets/common/app_top_bar.dart \| 5 ++++-` |
| Compuerta | PASS | PASS |
| Prueba de pantalla desde la barra en un paquete | si se puede sin tocar otro archivo de `lib/` | entra (abajo) |

**El criterio de la fase H, entero, otra vez sobre `7133cdd`:**

| Comprobación | Pide | Da |
|---|---|---|
| `grep -rn 'UIHelpers.showSnackBar' lib/screens/auth_screen.dart lib/screens/verification_screen.dart` | 0 líneas | 0 |
| `grep -rn 'Verificación de seguridad' lib` | 0 líneas | 0 |
| `grep -rn 'prado_splash' lib pubspec.yaml` | 0 líneas | 0 |
| `grep -c 'reenviar-verificacion' lib/services/auth_service.dart` | 1 | 1 |
| `grep -c 'sessionExpired' lib/main.dart` | 1 o más | 1 |
| `grep -rnE 'import .*(screens\|widgets)/\|BuildContext\|Navigator\.\|go_router' lib/view_models` | 0 líneas | 0 |
| `grep -c 'SessionService.shared' test/auth_flow_test.dart` | 0 | 0 |
| Comprobación de interfaz (los tres `grep` de la regla de alcance) sobre `auth_screen.dart`, `verification_screen.dart`, `catalog_screen.dart`, `details_screen.dart` y los seis de `lib/widgets/auth/` | 0 líneas | 0, 0 y 0 |
| `grep -rn '_BrandPhoto' lib \| wc -l` | 0 | 0 |
| `grep -rn 'ECOTUR' lib \| wc -l` | 0 | 0 |
| `grep -rl 'asoprado_logo' lib` | solo `app_logo.dart` | `lib/widgets/common/app_logo.dart` |
| `grep -rn 'AppLogo(' lib/screens lib/widgets/auth \| wc -l` | 1 o más | 1 |
| `grep -rn "Key('login_close')" lib \| wc -l` | 1 o más | 1 |
| `grep -rn 'photoVeil' lib \| wc -l` | sale o se declara | 0 |

Además: `grep -rnE 'isAuthenticated|userRole|sessionExpired|readToken' lib/screens lib/widgets`, 0 líneas.

### Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (326 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Sobre los dos archivos tocados: `dart format --output=none --set-exit-if-changed`, "Formatted 2 files (0 changed)";
`flutter analyze`, "No issues found!". Totales: formato 0 y análisis 0, como la línea base.

### Pruebas (1 nueva: de 325 a 326; ninguna borrada; 57 `testWidgets`, eran 56)
- **Nueva,** `test/auth_flow_test.dart`: `the sign-in opened from the bar` / `stands over the page of the package,
  and closing it leaves that page, not the cover`.
- **Que puede fallar:** con `context.go` otra vez en la barra (puesto a mano y devuelto a su sitio), esa prueba
  falla y las otras nueve del archivo pasan:
  ```
  Expected: exactly one matching candidate
    Actual: _TypeWidgetFinder:<Found 0 widgets with type "DetailsScreen": []>
  00:03 +9 -1: Some tests failed.
  ```
- **Una prueba que ya existía cambia una expresión, no lo que comprueba:** el buscador del botón de la cuenta
  (`find.descendant(of: find.byType(AppTopBar), matching: find.byType(AppButton))`) pasa a una variable, `barSignIn`,
  que usan la prueba nueva y la de la sesión vencida, que lo tenía escrito dentro. Es para no repetirlo (checklist,
  punto 8).
- **Checklist de `flutter-test-sanitizer`.** 1, sin dobles nuevos. 2, se doblan los servicios; la aplicación y la
  sesión son las reales. 5, la aplicación montada con su tema. 6, por `Key` y por tipo; ningún texto. 7, sin esperas
  a ciegas. 8, el buscador compartido (arriba); lo que el handoff de `d6d31fc` anotó de los ayudantes repetidos con
  `test/booking_flow_test.dart` sigue igual. 9 y 10: sí. Los puntos 3 y 4 no aplican: no cambia ningún ViewModel.

### Qué mirar a mano (en la parada de la fase I)
A 375 px y a 1280 px, en Chrome. **No afirmo cómo se ve nada de esto.**

| Pantalla | Estado | Qué mirar |
|---|---|---|
| Un paquete, sin sesión | Pulsar "Iniciar sesión" de la barra (en teléfono, el icono de persona) | Que el diálogo quede sobre el paquete y no sobre la portada; al cerrarlo con la equis, con Escape o pulsando fuera, que sigas en el paquete |
| La página de fotos de un paquete, sin sesión | Igual | Lo mismo, sobre la página de fotos |
| Un paquete, sin sesión | Entrar como turista desde la barra | Que el diálogo se cierre, sigas en el paquete y la barra pase a ofrecer la cuenta |
| Un paquete, sin sesión | Entrar como administrador desde la barra | Que vayas al panel |
| Cualquiera de las anteriores | La barra de direcciones del navegador y el botón "atrás" | Qué dirección queda con el diálogo abierto y qué hace "atrás" tras cerrarlo |
| Portada, tras una sesión terminada | Pulsar "Iniciar sesión" de la barra y cerrar el diálogo | Si el aviso de la sesión terminada sigue arriba |

### Desviaciones
Ninguna respecto de la Enmienda 11. El mensaje del commit es el suyo, letra a letra, más la línea `Co-Authored-By`
de la herramienta.

### Residuales y dudas
1. **La prueba nueva cubre un paquete, en escritorio (1280 × 800), y cerrar con la equis.** No cubre la página de
   fotos, ni el icono de persona por debajo de 900 px (es la misma función, `openSignIn`), ni iniciar sesión desde
   la barra: el cierre con `pop(true)` y el paso del administrador a su panel están probados desde "Reservar".
2. **Lo que el handoff de `d6d31fc` esperaba de esta línea, sin comprobar por mí:** que el aviso de la sesión
   terminada se quede bajo el diálogo abierto desde la barra (su Residual 3) y que `#/ingresar` deje de quedar en el
   historial del navegador (su Residual 7). Lo primero lo midió aquel ejecutor con una comprobación de fuera; lo
   segundo no lo vio nadie. Ninguna prueba del repositorio afirma ninguno de los dos.
3. **La pantalla vieja de perfil sigue yendo a `/ingresar` con `context.go`** (`lib/screens/profile_screen.dart:61`,
   según el handoff de `d6d31fc`; no la abrí): es de la fase I.

### Qué no pude comprobar
- Cómo se ve. Nada en un navegador ni en Android; nada contra un backend; `flutter build web`.

### Comprobaciones añadidas (no quedan en el repositorio)
En la carpeta temporal, que se puede perder: `C:\Users\dalde\AppData\Local\Temp\claude\s\474432185190\scratchpad\`
- `gate-before.txt` y `gate-after.txt`, la salida entera de la compuerta.

### Para la fase I
- **Línea base: formato 0, análisis 0, 326 pruebas; 57 `testWidgets`.**
- `app_top_bar.dart`, que la fase I también nombra, ya abre el inicio de sesión con `push`.

## Por qué queda parcial
[Cerrado en `7133cdd`: sección "Cierre de la Enmienda 11", arriba.]

**El mínimo 1 dice que `/ingresar` "se pinta encima de la pantalla en la que estaba la persona". Desde "Reservar" lo
cumple. Desde "Iniciar sesión" de la barra, no del todo.**

- La barra abre el inicio de sesión con `context.go(AppRoutes.login)`
  (`lib/widgets/common/app_top_bar.dart:214`). `go` sustituye la pila por la que arma la dirección: la portada y,
  encima, el diálogo.
- En la portada no se nota: debajo queda la portada, que es donde estaba la persona.
- **En la página de un paquete o en la de sus fotos, sí:** al pulsar "Iniciar sesión" de la barra, lo que queda bajo
  el velo es la portada, y al cerrar el diálogo (con la equis, con Escape o pulsando fuera) la persona queda en la
  portada, no en el paquete. Lo contradicen el mínimo 1, el punto 8 del ADR-0005 ("se abre sobre la página en la que
  está la persona") y la fila "Inicio de sesión y registro" de la "Revisión visual" ("deja a la persona donde
  estaba").
- **El arreglo es una línea:** `context.push(AppRoutes.login)` en lugar de `context.go(AppRoutes.login)`. Nada más:
  con un turista dentro, la barra cambia sola (su ViewModel escucha la sesión), y a un administrador lo lleva a su
  panel el propio diálogo.
- **No lo hice porque `app_top_bar.dart` no está entre los archivos de la fase H** y sí entre los de las fases I y J
  (`plan.md:2261` y `:2309`): tocarlo es tocar código de otra fase. Mi protocolo lo prohíbe y pide anotarlo.
- **Qué lo desbloquea:** que David, o el auditor, digan dónde va esa línea: en un commit propio de la fase H (como
  el cierre del mínimo 8 de G), o en la fase I, que ya nombra ese archivo. No lo ensayé: lo que sí está probado es el
  mismo mecanismo desde "Reservar" (`context.push<bool>`), y, en una comprobación de fuera, el diálogo empujado sobre
  la portada.

## Arranque
- `git status --short`: sin salida. `HEAD` en `3a9fc0e`. `current_target`: `Fase_H`.
- **Línea base vigente.** `Base develop` en `verificacion.md:330`: `5eaae73`. `git fetch origin` terminó bien
  (refrescado). `git rev-parse --short origin/develop`: `5eaae73`. `git merge-base HEAD origin/develop`: `5eaae73`.
  Los dos coinciden.
- **Compuerta antes de tocar nada** (`dart tool/check.dart`, código de salida 0):
  ```
  ==================== RESUMEN ====================
  format    PASS  (0 files need formatting)
  analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
  tests     PASS  (297 passed, 0 failed)
  =================================================
  COMPUERTA: PASS
  ```
  Igual a lo que dejó G (formato 0, análisis 0, 297 pruebas); 47 `testWidgets`.

## Leído, y no leído
- **Leído:** `AGENTS.md`; de `plan.md`, el resumen, "Objetivo y decisiones bloqueadas", los criterios, "Lo que David
  confirma al aprobar", el contrato, "Análisis del redactor", la regla de alcance, la fase H entera, la cabecera de la
  fase I, "Verificación final", "Revisión visual", "Residuales", "Referencias" y "Enmiendas aprobadas" (las diez);
  `progress.json`; de `verificacion.md`, la línea base, el punto 3 y el punto 6 de la adenda ("Encargo de diseño") y el
  punto 12 G.5; de `handoff-G.md`, "Para la fase H", "Para las fases H e I" y "Para quien cierre el mínimo 8, y para
  las fases H e I"; el ADR-0005, puntos 4 a 9; y las skills `design-system` y `flutter-test-sanitizer`.
- **No leído: el cuerpo de las fases A a G y J a L del plan,** ni los ADR 0004 y 0006 a 0009, ni `docs/CONTEXT.md`, ni
  `gaps.md`. El plan pesa unos 305 KB; leí lo que gobierna esta fase.

## Qué se leyó para las API
No se consultó Context7: el plan dice que no sirve la documentación de `go_router` 17.5.0 ("Referencias"). Leído en la
caché local y en el SDK local (Flutter 3.38.9):
- `go_router` 17.5.0 (`pubspec.lock:283-290`): `lib/src/pages/custom_transition_page.dart` (`opaque`,
  `barrierDismissible`, `barrierColor`, `barrierLabel` y las dos duraciones); `lib/src/misc/extensions.dart`
  (`push<T>`, `pop<T>`, `canPop`); `lib/src/delegate.dart:100-108` y `:138-200` (cerrar una página empujada completa
  su `Future` con el resultado y la quita de la pila).
- `Dialog` y `Dialog.fullscreen` (`packages/flutter/lib/src/material/dialog.dart`): `alignment`, `insetPadding`,
  `constraints`; el diálogo ya descuenta el teclado (`viewInsets`); fuera de su superficie no absorbe el toque, que
  llega al velo.
- Ninguna API obsoleta: `flutter analyze` da 0.

## Archivos tocados (19) frente a los 22 que prevé el plan
`git show --stat d6d31fc`:
```
 assets/images/prado_splash.jpeg                | Bin 147289 -> 0 bytes
 lib/app_router.dart                            |  90 ++++-
 lib/main.dart                                  |  21 +
 lib/screens/auth_screen.dart                   | 515 +++++++++++--------------
 lib/screens/catalog_screen.dart                |  36 +-
 lib/screens/details_screen.dart                |  19 +-
 lib/screens/verification_screen.dart           | 232 ++++++-----
 lib/services/auth_service.dart                 |  19 +
 lib/theme/app_colors.dart                      |  14 +-
 lib/view_models/login_viewmodel.dart           |  93 +++--
 lib/view_models/verification_viewmodel.dart    | 129 +++++--
 lib/widgets/auth/resend_verification_form.dart | 135 +++++++
 pubspec.yaml                                   |   1 -
 test/app_router_test.dart                      |  17 +
 test/auth_flow_test.dart                       | 324 ++++++++++++++++
 test/login_viewmodel_test.dart                 | 169 ++++++++
 test/ui_render_test.dart                       |  23 ++
 test/ui_render_test.mocks.dart                 |  10 +
 test/verification_viewmodel_test.dart          | 168 ++++++++
 19 files changed, 1551 insertions(+), 464 deletions(-)
```
- **De los 22 previstos, 17.** Los cinco de `lib/widgets/auth/` que ya existían no hicieron falta ("solo si lo
  necesitan"): el registro vive dentro del diálogo sin tocarlo.
- **Dos más, de los que la regla de alcance admite:** un widget nuevo en una carpeta que la fase nombra,
  `lib/widgets/auth/resend_verification_form.dart`, y un archivo del tema, `lib/theme/app_colors.dart`.
- `pubspec.lock`, los siete archivos generados, `android/`, `web/`, `tool/`, `AGENTS.md`, `CLAUDE.md` y `.claude/`:
  sin tocar (`git diff --stat HEAD~1 HEAD` sobre ellos, sin salida). El número de versión, igual.
- `test/ui_render_test.mocks.dart` se regeneró con `dart run build_runner build`: `AuthService` ganó un método.

## Qué se hizo, mínimo a mínimo
1. **`/ingresar` sobre la página.** La ruta usa `pageBuilder` con `CustomTransitionPage<bool>`, `opaque: false`,
   `barrierDismissible: true` y el velo del tema (`lib/app_router.dart:347-351`). Sigue siendo hija de `/`: abierta
   por su dirección, debajo queda la portada. "Reservar" sin sesión espera `context.push<bool>(AppRoutes.login)`
   (`details_screen.dart:177`) y, si vuelve `true` y quien entró puede reservar, sigue con `context.go` a la
   confirmación con la fecha elegida y el paquete en `extra`. El diálogo cierra con `context.pop(true)` tras un inicio
   correcto de un turista; a un administrador lo lleva él mismo a su panel con `context.go`
   (`AppRoutes.signInDestination`). Qué hace "Reservar" lo sigue decidiendo `DetailsViewModel.bookingAccess`: la
   pantalla no lee la sesión. **Lo que falta de este mínimo está arriba.**
2. **Inicio de sesión.** El error va junto al formulario, sobre el botón: `AppNotice` con `Key('login_error')`
   (`auth_screen.dart:419`), y se queda hasta el siguiente intento. Conserva "¿Olvidaste tu contraseña?". Bajo el
   botón, siempre, el enlace "¿No te llegó el correo de verificación?" (`Key('login_resend_toggle')`), que abre debajo
   el formulario de reenvío, con el correo ya escrito si la persona lo había tecleado.
3. **Registro.** `RegisterForm`, `RegisterSuccess`, la casilla de datos, los términos y los requisitos de la
   contraseña, sin una línea cambiada. Solo cambió lo que los rodea.
4. **Verificación.** Dentro de `AppShell`, en una columna de formulario (`AppContent.form`: 480 px en escritorio, a
   todo el ancho menos el margen en teléfono). El título pasa a "Verificación de tu correo". Tras un 200, el `message`
   de la API en un aviso (`Key('verification_message')`) y el botón "Iniciar sesión". Ante un fallo, su mensaje sobre
   el botón (`Key('verification_error')`) y, debajo, el formulario que pide otro enlace
   (`Key('verification_resend')`): pide el correo, llama a `AuthService.resendVerification`
   (`POST /usuarios/reenviar-verificacion`) y pinta su `message`. Es el mismo widget que usa el inicio de sesión.
5. **Sesión terminada.** `EcoturApp` escucha la sesión de `AppServices` (`lib/main.dart:70-89`): cuando
   `sessionExpired` sube, baja la marca (`acknowledgeExpiry`) y llama a `router.go('/')` con
   `EntryNotice.sessionEnded` en `extra`. La portada lo pinta **antes de la foto**, como primer bloque de la página
   (`catalog_screen.dart:175`, `Key('session_ended_notice')`). Ningún ViewModel navega ni importa `go_router`.
6. **La foto de collage se fue:** `git rm assets/images/prado_splash.jpeg` y su línea de `pubspec.yaml`. Con ella,
   `_BrandPhoto`, `_CabinPhoto` y los dos "ECOTUR ASOPRADO".
7. **Diálogo solo.** Sin foto: la única imagen que pinta es el logo. `AppLogo(height: 64)`, el de una pieza. Equis
   fija arriba a la derecha (`Key('login_close')`, 48 × 48 px, `Icons.close_outlined`, con el nombre "Cerrar" para el
   lector de pantalla), que no se desplaza con el formulario. Escape y el toque fuera lo cierran por
   `barrierDismissible`. Cerrar devuelve `false` o nada: quien lo abrió desde "Reservar" se queda en el paquete.

## Decisiones de composición, y por qué
1. **En teléfono (menos de 600 px) el diálogo ocupa toda la ventana** (`Dialog.fullscreen`), con la equis arriba a
   la derecha y sin foto. Un diálogo con márgenes dejaría el formulario de registro en una caja estrecha y casi nada
   fuera donde pulsar (punto 23 del plan). La página de debajo no se ve mientras está abierto; al cerrar, está donde
   estaba. Lo juzga David (Enmienda 9, punto 3).
2. **Desde 600 px el diálogo cuelga de arriba, no va centrado:** deja libre el 6 % del alto de la ventana (24 px
   como mínimo) y abajo, el margen de la página. Así el selector "Iniciar sesión / Registro" no salta cuando el
   formulario corto da paso al largo, que era lo que cuidaba la pantalla vieja. Ancho: 544 px como mucho (un
   formulario de 480 y 32 a cada lado).
3. **El logo a la izquierda y la equis a la derecha, en un renglón que no se desplaza;** debajo se desplazan el
   selector y el formulario.
4. **El reenvío está plegado tras su enlace en el inicio de sesión** ("siempre a la vista" es el camino, no el
   formulario): abierto de entrada, el diálogo no cabría en un portátil.
5. **Lo que la API responde al reenvío se pinta como aviso informativo, no como éxito:** responde lo mismo haya o no
   una cuenta (contrato), así que el cliente no sabe si salió un correo.
6. **El botón de reenviar es secundario,** para que el naranja siga siendo uno por pantalla ("Iniciar sesión" o
   "Verificar mi cuenta").
7. **El aviso de la portada es un bloque propio encima de la foto,** dentro del ancho del contenido, no un texto
   sobre ella: sobre la foto habría que medir su contraste, y empujaría el título centrado.
8. **Tras verificar, la página vuelve a su comienzo.** Quien bajó hasta el botón después de un fallo se quedaba
   mirando el pie al acortarse la página, sin ver la respuesta. Lo encontró la comprobación de fuera (abajo).

## Medido en el motor de pruebas, con las fuentes del repositorio
Nadie lo vio: son rectángulos que da el motor, con Bricolage Grotesque y DM Sans cargadas. "y" desde el borde superior
de la ventana.

**Inicio de sesión, recién abierto**

| Ventana | Superficie del diálogo | Equis | "Iniciar sesión" | Enlace del reenvío |
|---|---|---|---|---|
| 320 × 568 | toda la ventana | x 268-316, y 28-76 | y 558-606: **38 px por debajo de la primera vista** | y 614-662 |
| 360 × 640 | toda la ventana | x 308-356, y 28-76 | y 558-606, a la vista | y 614-662: 22 px por debajo |
| 375 × 667 | toda la ventana | x 323-371, y 28-76 | y 499-547 | y 555-603 |
| 800 × 600 | x 128-672, y 36-576 | x 604-652, y 64-112 | y 535-583: 7 px bajo el borde del diálogo | y 591-639, desplazando |
| 1366 × 650 | x 411-955, y 39-626 | x 887-935, y 67-115 | y 538-586 | y 594-642: 16 px bajo el borde |
| 1280 × 720 | x 368-912, y 43-670 | x 844-892, y 71-119 | y 542-590 | y 598-646 |
| 1280 × 800 | x 368-912, y 48-675 | x 844-892, y 76-124 | y 547-595 | y 603-651 |
| 2560 × 1440 | x 1008-1552, y 86-713 | x 1484-1532, y 114-162 | y 585-633 | y 641-689 |

- El logo mide 120 × 72 px con su placa (64 px el dibujo) en todas.
- A 320 y a 360 px de ancho el título y la frase de bienvenida ocupan dos renglones cada uno; a 375, uno.
- **La equis no se mueve:** misma posición antes y después de un error, con el reenvío abierto y en el registro, en
  los ocho tamaños.
- Con el 403 de una cuenta sin verificar, a 1280 × 800: el error de y 547 a 603 y el botón de 619 a 667, los dos
  dentro del diálogo (y 48-747). A 375 × 667: error de 499 a 579 y botón de 595 a 643, a la vista.

**Verificación**

| Ventana | Al abrir | Tras un fallo | Verificada, habiendo bajado antes |
|---|---|---|---|
| 375 × 667 | título y 200-270 (dos renglones); botón y 350-398 | error y 104-208; botón 224-272; reenvío 329-532 | título 152-222; mensaje 246-326; "Iniciar sesión" 350-398 |
| 1280 × 800 | título y 200-235; botón y 315-363; columna x 400-880 | error 315-395; botón 411-459; reenvío 516-719 | título 200-235; mensaje 259-339; "Iniciar sesión" 363-411 |

**Aviso de la sesión terminada**

| Ventana | Aviso | Título de la portada |
|---|---|---|
| 320 × 568 | x 16-304, y 104-208 | y 407-487 |
| 375 × 667 | x 16-359, y 104-184 | y 424-504 |
| 1280 × 800 | x 80-1200, y 104-160 | y 461-527 |
| 2560 × 1440 | x 720-1840, y 104-160 | y 730-796 |

**Desbordes.** Con la letra de las pruebas, que es más ancha que la real, y sobre el código que se commiteó: ninguna
excepción de desborde en 66 combinaciones: tres recorridos (el inicio de sesión con un rechazo, el reenvío abierto y
respondido y el paso al registro; la verificación con fallo y con éxito; y la portada con el aviso) × 11 ventanas
(320 × 568, 360 × 640, 375 × 667, 599 × 800, 600 × 800, 800 × 600, 1280 × 600, 1366 × 650, 1280 × 720, 1280 × 800 y
2560 × 1440) × la letra del sistema a 1,0 y a 2,0. De las 66, una no terminó, y no por un desborde: a 320 × 568 con
la letra al doble el aviso llena lo que queda de ventana, la portada empieza debajo y la comprobación no encontró su
título en la primera vista (con la letra de las pruebas; con la real no lo medí). El registro enviado vacío, con
todos sus errores a la vez, solo se recorrió antes del último ajuste del margen del diálogo, en 8 ventanas y las dos
letras, sin excepciones.

## Desviaciones de forma (criterios 2, 3 y 5)
Ninguna. La equis, las dos píldoras del selector y los enlaces miden 48 px de alto.

## Desviaciones respecto del plan
1. **El mínimo 1 no se cumple desde la barra fuera de la portada** (arriba). [Cerrado en `7133cdd`.]
2. **Al administrador lo lleva a su panel el propio diálogo,** con `context.go`, no "la pantalla que lo abrió". El
   diálogo se abre también desde la barra y por su dirección, donde nadie espera su respuesta. La regla es una
   función pura nueva, `AppRoutes.signInDestination`, con sus pruebas; `initialLocation` ya no dice "y tras iniciar
   sesión".
3. **`VerificationViewModel` sirve también al inicio de sesión,** que lo crea sin token y solo le pide el reenvío.
   El plan lista las pruebas del reenvío en ese ViewModel y dice "el mismo formulario sirve al inicio de sesión"; la
   otra forma era un ViewModel más, en un archivo que la fase no nombra. `token` pasa a ser un parámetro con nombre.
4. **`EntryNotice`,** una clase pequeña en `lib/app_router.dart`, es lo que viaja en `extra`; la portada recibe su
   texto en `notice`. La tabla de rutas no se lo entrega si ya hay sesión: tras iniciar sesión sobre la portada, el
   aviso se va.
5. **`LoginViewModel`:** una respuesta que llega después de cerrar el diálogo ya no abre una sesión; una respuesta
   correcta sin `access_token` se trata como fallo; `clearError()` se va (nadie lo usa: el error se queda hasta el
   siguiente intento).
6. **Tema.** Entra `AppColors.dialogScrim` (negro al 54 %, el velo que Material pone tras cualquier diálogo; nada se
   escribe encima, así que no hay contraste que medir). Sale `AppColors.photoVeil`, que solo usaba la foto.
   `AppTextStyles.displayLarge` y `displaySmall` se quedan: los usa el `textTheme` (`app_theme.dart:52-54`); su
   comentario ("Brand over a photo") queda viejo y no lo toqué.
7. **Tras verificar, la página vuelve a su comienzo** (decisión 8). El plan no lo pide.
8. **La prueba 2 de `test/ui_render_test.dart` usa una ventana de 800 × 2400 px** (Enmienda 9, punto 2; F4 no se la
   había dado). Comprueba lo mismo. Medido: a 800 × 600 el mensaje del catálogo vacío va de y 692 a 824, fuera de la
   ventana (lo encontraba porque asoman 8 px de su caja); a 800 × 2400, de 2204 a 2336, entero dentro.
9. **Pruebas que el plan no lista** (abajo).
10. **No leí el plan entero** (arriba).

## Textos nuevos que lee la persona (para confirmar)
| Dónde | Texto |
|---|---|
| Portada, sesión terminada (del plan) | Tu sesión terminó. Inicia sesión de nuevo para continuar. |
| Diálogo, equis y velo (lector de pantalla y ayuda emergente) | Cerrar |
| Diálogo, nombre para el lector de pantalla | Acceso a tu cuenta |
| Inicio de sesión, enlace | ¿No te llegó el correo de verificación? |
| Reenvío, título | Pide otro enlace de verificación |
| Reenvío, frase | Escribe el correo con el que creaste tu cuenta. |
| Reenvío, botón | Pedir otro enlace |
| Reenvío, si la API acepta y no escribe mensaje | Recibimos tu solicitud. |
| Reenvío o verificación, si fallan sin mensaje | Algo salió mal. Inténtalo de nuevo. |
| Reenvío, si el servicio lanza | No pudimos pedir otro enlace. Inténtalo de nuevo. |
| Verificación, título (sustituye a "Verificación de seguridad") | Verificación de tu correo |
| Verificación, frase (sustituye a "Estás a un paso de activar tu cuenta…") | Toca el botón para confirmar el correo de tu cuenta en Ecotur ASOPRADO. |
| Verificación, botón tras el 200 (sustituye a "Ir al inicio de sesión") | Iniciar sesión |
| Verificación, si la API confirma y no escribe mensaje | El servidor confirmó la verificación. |

Se van "¡Cuenta activada!" y "Tu correo quedó verificado. Ya puedes iniciar sesión.": los escribía el cliente. Los
mensajes de la API se pintan como llegan, también el 403 del inicio de sesión, que viene de usted.

## Criterio de aceptación de la fase (salida real, sobre `d6d31fc`)
| Comprobación | Pide | Da |
|---|---|---|
| `grep -rn 'UIHelpers.showSnackBar' lib/screens/auth_screen.dart lib/screens/verification_screen.dart` | 0 líneas | 0 |
| `grep -rn 'Verificación de seguridad' lib` | 0 líneas | 0 |
| `grep -rn 'prado_splash' lib pubspec.yaml` | 0 líneas | 0 |
| `grep -c 'reenviar-verificacion' lib/services/auth_service.dart` | 1 | 1 |
| `grep -c 'sessionExpired' lib/main.dart` | 1 o más | 1 |
| `grep -rnE 'import .*(screens\|widgets)/\|BuildContext\|Navigator\.\|go_router' lib/view_models` | 0 líneas | 0 |
| `grep -c 'SessionService.shared' test/auth_flow_test.dart` | 0 | 0 |
| Comprobación de interfaz (los tres `grep` de la regla de alcance) sobre `auth_screen.dart`, `verification_screen.dart`, `catalog_screen.dart`, `details_screen.dart` y los seis de `lib/widgets/auth/` | 0 líneas | 0, 0 y 0 |
| Compuerta | PASS | PASS |
| **Mínimo 7:** `grep -rn '_BrandPhoto' lib \| wc -l` | 0 | 0 |
| `grep -rn 'ECOTUR' lib \| wc -l` | 0 | 0 |
| `grep -rl 'asoprado_logo' lib` | solo `app_logo.dart` | `lib/widgets/common/app_logo.dart` |
| `grep -rn 'AppLogo(' lib/screens lib/widgets/auth \| wc -l` | 1 o más | 1 |
| `grep -rn "Key('login_close')" lib \| wc -l` | 1 o más | 1 |
| `AppColors.photoVeil` | sale o se declara | sale: `grep -rn 'photoVeil' lib`, 0 |

De la "Verificación final", lo que toca a esta fase: `git ls-files assets/images | wc -l`, 3; las seis `Key` de
"Límites" siguen, cada una una vez; `git diff HEAD~1 HEAD -- lib/widgets/auth | grep -cE '^[+-].*Acepto la política
de privacidad'`, 0; `grep -rnE 'isAuthenticated|userRole|sessionExpired|readToken' lib/screens lib/widgets`, 0 líneas.

## Compuerta al terminar (`dart tool/check.dart`, sobre `d6d31fc`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (325 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Sobre los 17 archivos Dart tocados: `dart format --output=none --set-exit-if-changed`, 0 cambios; `flutter analyze`,
"No issues found!". Totales: formato 0 y análisis 0, como la línea base.

## Pruebas (28 nuevas: de 297 a 325; ninguna borrada; 56 `testWidgets`, eran 47)
- **`test/login_viewmodel_test.dart` (7).** Las tres del plan: correcto (guarda el token en una sesión real y
  devuelve el rol), la API rechaza (su mensaje, sin sesión) y campos vacíos (sin llamar al servicio). Y cuatro más:
  mientras se envía está cargando y el error anterior se fue; un correo mal escrito; una respuesta correcta sin
  token; y una respuesta que llega con el diálogo ya cerrado.
- **`test/verification_viewmodel_test.dart` (9).** Las cinco del plan: el 200 expone el `message`; un fallo expone
  el suyo y ofrece el reenvío; el reenvío correcto expone su `message`; el reenvío sin respuesta; un correo mal
  escrito no llama al servicio. Y cuatro más: un 200 sin `message`; no se envía dos veces mientras carga; pedir otra
  vez olvida lo anterior; y sin token también se puede pedir el reenvío.
- **`test/auth_flow_test.dart` (9), la aplicación entera con su tema y una `SessionService()` propia por prueba.**
  El inicio de sesión al reservar: "Reservar" lo abre con el paquete pintado debajo; una contraseña rechazada pinta
  `Key('login_error')` con el mensaje de la API y no cierra; un inicio correcto cierra y abre la confirmación de esa
  fecha; **la equis deja el paquete, con su fecha, y no abre la confirmación** (mínimo 7). La sesión vencida: con
  turista en la página de confirmar, `expire()` lleva a la portada, que pinta `Key('session_ended_notice')` dentro de
  la primera vista, con la marca bajada, y la barra abre el inicio de sesión. **Es la prueba que la segunda auditoría
  de G echó en falta.** Y cuatro que el plan no lista: Escape y el toque fuera cierran; un administrador que entra
  desde ahí va a su panel; abierto por su dirección queda sobre la portada y cerrar la deja; y la portada no dice nada
  a quien no perdió una sesión.
- **`test/app_router_test.dart` (3):** `AppRoutes.signInDestination`.
- **`test/ui_render_test.dart`, sin pruebas nuevas.** La 1 gana la equis, el logo y que no hay otra imagen; la 2, la
  ventana alta; la 3 monta la verificación con una sesión real, dentro de `AppShell`, y comprueba que nada se envía
  ni se ofrece el reenvío antes de pulsar.
- **Que las de pantalla pueden fallar:** rotas a mano cuatro cosas, una cada vez, y devuelto todo a su sitio
  (`cmp` contra la copia): sin `barrierDismissible`, falla la de Escape; sin entregar el aviso a la portada, la de la
  sesión vencida; con `context.go` en lugar de `push` en "Reservar", cinco; sin escuchar la sesión, la de la sesión
  vencida.

**Checklist de `flutter-test-sanitizer`.** 1, dobles generados y regenerados: sí. 2 y 3, se dobla el servicio y el
ViewModel es el real: sí; la sesión es la real sobre `SharedPreferences` de prueba. 4, fallos y bordes: sí. 5, la
aplicación montada con su tema: sí. 6, por `Key` o por tipo; texto solo el de la API: sí. 7, sin esperas a ciegas: sí.
**8, preparación sin duplicar: no del todo.** `openAt`, `tapOn`, `tap`, `address` e `isEnabled` de
`test/auth_flow_test.dart` repiten los de `test/booking_flow_test.dart`, que los tiene dentro de su `main()`:
compartirlos pide tocar ese archivo, que no es de esta fase. 9 y 10: sí.

## Comprobaciones añadidas (no quedan en el repositorio)
En la carpeta temporal, que se puede perder: `C:\Users\dalde\AppData\Local\Temp\claude\s\121478539723\scratchpad\`
- `phaseH_probe_test.dart` (las medidas con las fuentes del repositorio; se corrió desde `test/` y se sacó de ahí
  antes del commit) y `phaseH_probe2_test.dart` (el aviso bajo un diálogo empujado: sigue al cerrar y se va al iniciar
  sesión).
- `phaseH_probe_sweep_test.dart`, con `phaseH-sweep-final-double-false.txt` y `phaseH-sweep-final-double-true.txt`
  (las 66 combinaciones con la letra de las pruebas, sobre el código commiteado); `phaseH-probe-2.txt` y
  `phaseH-probe-3.txt` (el recorrido anterior, con el registro enviado vacío); `phaseH-probe-real.txt` y
  `phaseH-probe-real-2.txt` (las tablas de arriba); `phaseH-probe-esc.txt` (Escape con el cursor dentro de un campo
  cierra, en teléfono y en escritorio).
- `gate-before.txt` y `phaseH-gate-after.txt`, la salida entera de la compuerta.

## Qué mirar a mano (en la parada de la fase I; aquí, lo que es de H)
A 375 px y a 1280 px, en Chrome. **No afirmo cómo se ve nada de esto.**

| Pantalla | Estado | Qué mirar |
|---|---|---|
| Inicio de sesión, escritorio | Desde "Reservar" con un día elegido, sin sesión | El diálogo sobre el paquete, que se ve bajo el velo; el logo de una pieza, sin foto; la equis arriba a la derecha. Si cuelga bien de arriba o lo prefieres centrado |
| Inicio de sesión, teléfono | Igual | Ocupa toda la pantalla, con la equis a la vista. **¿Te vale, o quieres un diálogo con márgenes?** |
| Inicio de sesión | Contraseña equivocada | El error en rojo sobre el botón, no flotando |
| Inicio de sesión | Cuenta sin verificar (403) | El mensaje de la API y, bajo el botón, "¿No te llegó el correo de verificación?", que abre el formulario con el correo ya puesto; el mensaje que devuelve el reenvío |
| Inicio de sesión | Cerrar con la equis, con Escape y pulsando fuera | Sigues en el paquete, con el día marcado. En teléfono no hay "fuera": la equis y "atrás" |
| Inicio de sesión | Entrar como turista desde "Reservar" | Se cierra y abre "Confirma tu reserva" de ese día |
| Inicio de sesión | Entrar como administrador | Vas al panel |
| **Inicio de sesión desde la barra, en un paquete** | Pulsar "Iniciar sesión" arriba | **Hoy debajo queda la portada, no el paquete: es lo que falta** [Cerrado en `7133cdd`: qué mirar ahora, en "Cierre de la Enmienda 11".] |
| Registro | Dentro del diálogo, las dos pestañas | El selector no salta al cambiar; el formulario largo se desplaza y la equis se queda; términos, casilla de datos y requisitos, como antes |
| Verificación | Abrir el enlace del correo | Dentro del marco, con barra y pie; columna centrada en escritorio |
| Verificación | Enlace caducado (400) | El mensaje de la API sobre el botón y, debajo, el formulario para pedir otro enlace |
| Verificación | Enlace válido (200) | El mensaje de la API y "Iniciar sesión"; tras pulsarlo, la dirección ya no lleva el token |
| Sesión terminada | Con un token caducado, cualquier acción | Vuelves a la portada con el aviso azul claro arriba, antes de la foto; la barra ofrece "Iniciar sesión" |

## Residuales y dudas
1. **La barra** (arriba). Bloquea que la fase esté completa. [Cerrado en `7133cdd`.]
2. **A 320 × 568 el botón "Iniciar sesión" queda 38 px por debajo de la primera vista;** a 360 × 640, el enlace del
   reenvío, 22 px. Se llega bajando. Lo provoca que el título y la frase ocupen dos renglones. Destino: David, al
   mirar; arreglarlo es quitar la frase o achicar el título en teléfono.
3. **El aviso de la sesión terminada se pierde al recargar** (viaja en `extra`, sin `extraCodec`: ADR-0005, punto 9)
   **y al abrir el inicio de sesión desde la barra,** porque ese `go` arma la pila sin él. Con la línea que falta se
   quedaría hasta iniciar sesión (comprobado con el diálogo empujado).
4. **Una sesión que termina con la persona en una página pública** (un paquete, por ejemplo) también la lleva a la
   portada. Es lo que el mínimo 5 dice; lo anoto porque pierde la página.
5. **Si la sesión termina con una hoja o un diálogo de Material abiertos** (los términos, "Más información"), no
   comprobé qué queda encima tras ir a la portada.
6. **El diálogo no pone el cursor en el primer campo al abrirse:** `AppTextField` no tiene ese parámetro y
   `app_text_field.dart` no es de esta fase. Escape funciona igual. Destino: fila nueva, baja.
7. **Abrir el diálogo desde la barra deja `#/ingresar` en el historial del navegador:** "atrás" tras cerrarlo lo
   vuelve a abrir sobre la portada. Es el Residual 1 del plan; con la línea que falta, desde la barra dejaría de pasar.
8. **Los ayudantes de las dos pruebas de flujo están repetidos** (checklist, punto 8). Destino: fila nueva, baja.
9. **Qué escribe la API en el 200 de `verificar-email` y en el del reenvío** lo sé por el contrato del plan, no por
   haberlo visto: si no trae `message`, el cliente pinta una frase suya (tabla de textos).
10. **`docs/CONTEXT.md`** no se leyó ni se tocó.

## Qué no pude comprobar
- Cómo se ve nada: ni el velo, ni el diálogo, ni el aviso. Las medidas son del motor de pruebas.
- Nada en un navegador ni en Android: Escape y el toque fuera en Chrome, el teclado del teléfono sobre el diálogo,
  "atrás" del navegador con el diálogo abierto.
- Nada contra un backend: ni el inicio de sesión, ni el 403, ni el reenvío, ni la verificación, ni un 401 real.
- `flutter build web`.

## Para la fase I
- **Línea base: formato 0, análisis 0, 325 pruebas; 56 `testWidgets`.**
- **El aviso de la entrada ya existe:** `context.go(AppRoutes.home, extra: EntryNotice('texto'))`
  (`lib/app_router.dart:192`). La portada lo pinta con `Key('session_ended_notice')`, sea cual sea el texto, y la
  tabla no lo entrega si hay sesión: quien navegue con él tiene que haber cerrado la sesión antes.
- **`app_top_bar.dart:214`** es la línea que falta de H, si David decide que vaya con la fase I. [Ya no falta:
  `7133cdd`, por la Enmienda 11.]
- `LoginViewModel` ya no tiene `clearError()`. `VerificationViewModel` recibe `token` con nombre.
- `MockAuthService` ya trae `resendVerification`.
- La pantalla vieja de perfil sigue yendo a `/ingresar` con `context.go` (`profile_screen.dart:61`): abre el diálogo
  sobre la portada.
