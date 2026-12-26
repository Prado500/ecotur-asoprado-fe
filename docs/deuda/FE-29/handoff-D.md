# Handoff — FE-29, fase D: dar dirección a las pantallas con `go_router` y quitar la bienvenida

**Estado:** completada · **Commit:** `0cc15af` · **Fecha:** 2026-12-26

## Arranque
- `git status --short` daba solo `?? docs/deuda/FE-29/gaps.md` (las auditorías de A, B y C, sin commitear; no es
  de esta fase: no se editó ni entró en ningún commit). `HEAD` en `7d92823`, `current_target` en `Fase_D`.
- `git fetch origin` terminó bien (código 0). `origin/develop` y el `merge-base` con `HEAD` son `5eaae73`, igual
  que `Base develop` en `verificacion.md`.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código de salida 0): formato 0, análisis 0, 91 pruebas.
  Es la línea base que dejó la fase C.
- Leídos: `AGENTS.md`, el plan entero con "Enmiendas aprobadas" (E1 a E4 nombran la fase L y datos de BE-97;
  ninguna nombra la fase D), `progress.json`, ADR-0005 y ADR-0004, y las skills `design-system` y
  `flutter-test-sanitizer`.

## `go_router`: la versión que quedó y qué se leyó
- `flutter pub add go_router --dry-run` y después `flutter pub add go_router`, los dos con la misma salida:
  `+ go_router 17.5.0 (18.2.1 available)` y `Changed 1 dependency!`.
- `pubspec.yaml`: `go_router: ^17.5.0`. `pubspec.lock`: `version: "17.5.0"`, `sha256`
  `d7a3576cb312649eaa51f2356450aed686085fb58fcdebda5b359aa951eef7ea` (el que anota el plan en "Referencias").
  Un solo paquete nuevo en `pubspec.lock` (8 líneas). El mensaje de commit del plan dice 17.5.0 y es cierto.
- Los archivos generados de complementos no cambian: `git diff --stat 0cc15af~1 0cc15af -- android linux macos
  windows` no da salida.
- **Context7 no se consultó:** solo sirve la documentación de la 18 (plan, "Referencias"). La API se leyó en el
  paquete instalado, `%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\go_router-17.5.0`:
  - `doc/navigation.md` (`go` sustituye la pila; `push` y `pop` con resultado; el `Navigator` se puede seguir
    usando para apilar y cerrar), `doc/redirection.md`, `doc/error-handling.md` (`onException` manda sobre las
    otras formas), `doc/configuration.md` (rutas hijas, `initialLocation`) y `doc/web.md`;
  - `lib/src/router.dart` entero (el constructor; `optionURLReflectsImperativeAPIs`, `:322-340`; cuándo cuenta
    `initialLocation`, `:607-625`; `onException` devuelve la configuración que había, `:270-279`);
  - `lib/src/parser.dart` entero (el `redirect` se aplica a toda navegación que pasa por el analizador, también
    a lo empujado, `:152-219`);
  - `lib/src/configuration.dart:329-338` (`findMatch`) y `:370-524` (el `redirect` de arriba se vuelve a
    evaluar sobre la dirección a la que redirige: las cadenas se resuelven solas);
  - `lib/src/match.dart:431-463` (lo empujado pinta solo la última ruta de su dirección),
    `lib/src/builder.dart:95-125`, `lib/src/route.dart:277-293`, `lib/src/misc/extensions.dart` y
    `example/lib/exception_handling.dart` (el ejemplo oficial llama a `router.go` dentro de `onException`).

## Archivos tocados (15: los 15 del plan, ninguno más)
`git show --stat 0cc15af`:
```
 lib/app_router.dart                           | 211 +++++++++++++++++++
 lib/main.dart                                 | 242 ++++------------------
 lib/screens/admin_dashboard_screen.dart       |  24 +--
 lib/screens/admin_kanban_screen.dart          |   8 +-
 lib/screens/auth_screen.dart                  |  22 +-
 lib/screens/profile_screen.dart               |  12 +-
 lib/screens/splash_screen.dart                | 281 --------------------------
 lib/screens/verification_screen.dart          |  11 +-
 lib/theme/app_theme.dart                      | 181 +++++++++++++++++
 lib/widgets/admin/admin_bottom_nav_bar.dart   |  33 +--
 lib/widgets/common/custom_bottom_nav_bar.dart |   9 +-
 pubspec.lock                                  |   8 +
 pubspec.yaml                                  |   1 +
 test/app_router_test.dart                     | 148 ++++++++++++++
 test/ui_render_test.dart                      |  16 +-
 15 files changed, 639 insertions(+), 568 deletions(-)
```
`lib/screens/splash_screen.dart` se borró con `git rm` (autorizado: decisión 11 del plan). En
`admin_kanban_screen.dart` cambian `_closeBoard` y los imports que arrastra (entran `go_router` y
`app_router.dart`, sale `admin_dashboard_screen.dart`); nada más.

## Qué se hizo
1. **`lib/theme/app_theme.dart`:** `buildAppTheme()` y `_fieldBorder`, movidos de `main.dart` sin cambiar un
   valor (solo el nombre de la función y una frase en su comentario).
2. **`lib/app_router.dart`,** el único archivo que arma el enrutador:
   - `AppRoutes`: ocho direcciones como constantes, `tokenParameter` y las dos funciones puras.
     `redirect(Uri location, {required bool isAuthenticated, required String role})` devuelve la dirección a la
     que hay que ir, o `null`. `initialLocation(String role)` devuelve siempre `/` en esta fase.
   - `AppServices`: `authService`, `catalogService`, `userService` (opcionales) y `session`, que es
     `SessionService.shared` si no se le pasa otra. Constructor `const`.
   - `buildAppRouter(AppServices)`: el `GoRouter`, con `initialLocation`, `redirect` (solo llama a la función
     pura con lo que dice la sesión de `AppServices`) y `onException`, que llama a `router.go('/')`. Sin
     `refreshListenable`. Cada pantalla recibe sus servicios y la sesión de `AppServices`.
3. **`lib/main.dart`:** `EcoturApp` es un `StatefulWidget` que recibe `AppServices` (vacío por defecto), crea el
   enrutador una vez en `initState`, lo libera en `dispose` y monta `MaterialApp.router` con
   `buildAppTheme()`. No se toca la estrategia de direcciones: siguen con `#`.
4. **Las siete llamadas que reemplazaban una pantalla son `context.go`:** tras iniciar sesión (el turista a `/`
   y el administrador a `/admin`), tras verificar (`/ingresar`), al cerrar sesión (`/ingresar`), las tres de la
   barra de administración y `_closeBoard` (`/admin`).
5. **Las cinco que apilaban una pantalla que ya tiene dirección:** las dos tarjetas del panel, `context.go`
   (`/admin/paquetes` y `/admin/usuarios`); el perfil (desde el panel y desde la barra del turista) y la
   contraseña, `context.push`.
6. **`test/ui_render_test.dart`:** los 9 `MaterialApp` montan `theme: buildAppTheme()`. Ninguna afirmación
   cambió y las 9 pasan con el tema.

### Las direcciones registradas

| Dirección | Abre | Madre (queda debajo) | `AppRoutes.redirect` la cambia por |
|---|---|---|---|
| `/` | `CatalogScreen` (el catálogo de hoy) | — | `/ingresar` sin sesión; `/admin` con `admin` o `superadmin` |
| `/ingresar` | `AuthScreen` | `/` | — |
| `/recuperar-contrasena` | `PasswordScreen` | `/` | — |
| `/usuarios/verificar-email?token=…` | `VerificationScreen` | `/` | `/` sin `token` o con `token` vacío |
| `/perfil` | `ProfileScreen` | `/` | `/` sin sesión |
| `/admin` | `AdminDashboardScreen` | — | `/` sin rol de administrador |
| `/admin/paquetes` | `AdminKanbanScreen('paquetes')` | `/admin` | `/` sin rol de administrador |
| `/admin/usuarios` | `AdminKanbanScreen('usuarios')` | `/admin` | `/` sin rol de administrador |
| Cualquier otra | — | — | `/` (`onException`) |

Las cadenas se resuelven solas: `/admin` sin sesión va a `/` y de ahí a `/ingresar`.

Lo que decidí donde el plan no lo dice:
- **`redirect` recibe un `Uri`,** no un texto: el plan dice "la dirección pedida", y el enrutador ya la entrega
  así (`state.uri`), con su consulta, que hace falta para leer `token`.
- **Cualquier dirección que empiece por `/admin/` pide rol de administrador,** tenga ruta o no: las que
  registren J, K y L quedan guardadas sin tocar la función.
- **Un `token` vacío (`?token=`) cuenta como ausente,** como hacía `main.dart`.
- **`AppRoutes.tokenParameter`** (`'token'`): el nombre del parámetro se escribe una vez.
- **`_childPath`,** función privada de `app_router.dart`: saca el tramo de una ruta hija de su dirección
  completa, para no escribir cada dirección dos veces.
- **Al cerrar sesión y al salir de la verificación se va a `/ingresar`,** que es adonde iban, y no a `/`.
- **`buildAppRouter` recibe `AppServices` como parámetro obligatorio;** el valor por defecto lo pone `EcoturApp`.
- **`AppRoutes` vive en `app_router.dart`, como dice el plan, y las pantallas lo importan:** hay un import de
  ida y vuelta entre ese archivo y siete de `lib/screens/` y `lib/widgets/`. Dart lo admite y el análisis no
  lo marca.

## Criterio de aceptación de la fase (salida real, sobre `0cc15af`)
```
grep -cE '^  go_router:' pubspec.yaml                                   -> 1
grep -A8 '^  go_router:' pubspec.lock | grep -c 'version: "17\.'        -> 1
grep -rn 'SplashScreen' lib test | wc -l                                -> 0
grep -rnE 'Navigator\.(pushReplacement|pushAndRemoveUntil)' lib | wc -l -> 0
grep -rn 'MaterialPageRoute(' lib | wc -l                               -> 6
    lib/screens/admin_kanban_screen.dart:106, :119, :130, :140 y :147
    lib/widgets/catalog/tourist_card.dart:105
grep -cE 'onGenerateRoute|initialRoute' lib/main.dart                   -> 0
grep -c 'MaterialApp.router' lib/main.dart                              -> 1
grep -rl 'GoRouter(' lib                                                -> lib/app_router.dart
grep -rn 'usePathUrlStrategy' lib | wc -l                               -> 0
grep -rl 'package:go_router' lib/view_models lib/services lib/models lib/abstractions -> (nada)
grep -c 'theme: buildAppTheme()' test/ui_render_test.dart               -> 9
grep -c 'ThemeData(' lib/main.dart                                      -> 0
git diff --stat 0cc15af~1 0cc15af -- android linux macos windows        -> (sin salida)
git ls-files lib/screens/splash_screen.dart | wc -l                     -> 0
```
El mensaje del commit es el del plan, letra a letra (`diff` sin salida, quitando la línea `Co-Authored-By`).

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (107 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Corrida dos veces, antes del commit y otra vez sobre `0cc15af` con el árbol limpio: la misma salida. Sobre los
12 archivos Dart tocados que existen: `dart format --output=none --set-exit-if-changed` da "Formatted 12 files
(0 changed)", código 0; `flutter analyze` da "No issues found!", código 0. Además, `flutter build web
--no-web-resources-cdn` termina bien ("✓ Built build\web"); el criterio no lo pide.

## Pruebas (91 de antes y 16 nuevas; ninguna borrada ni reescrita)
`test/app_router_test.dart` (16, nuevo), sin montar pantallas:
- `AppRoutes.redirect` (13): `/` sin sesión (`/ingresar`), con turista (no cambia), con administrador y con
  superadministrador (`/admin`); la verificación con `token` (no cambia), sin él y con él vacío (`/`); `/perfil`
  sin sesión (`/`) y con ella (no cambia); `/admin` y `/admin/usuarios` con turista (`/`), `/admin` y
  `/admin/paquetes` sin sesión (`/`), y `/admin` y `/admin/usuarios` con administrador (no cambian);
  `/ingresar` y `/recuperar-contrasena` no cambian.
- La tabla real (3), tras `TestWidgetsFlutterBinding.ensureInitialized()` y con una `SessionService()` propia:
  cada dirección de `AppRoutes` tiene ruta; el enlace del correo, escrito a mano
  (`/usuarios/verificar-email?token=abc`: es el contrato con el backend), tiene ruta; `/no-existe` y
  `/admin/no-existe` no la tienen.

*No están en la lista del plan:* el superadministrador en `/`, el `token` vacío, la administración sin sesión,
las dos direcciones que no piden nada, el enlace del correo a mano y `/admin/no-existe`.

`flutter-test-sanitizer`, como checklist: no se dobla nada en la prueba nueva (1, 2); por cada camino feliz, sus
bordes (4); las 9 de pantalla montan ya el tema real (5); sin esperas (7); la preparación que se repite vive en
`redirectFor` y `hasRoute` (8); nombres que dicen el caso (9); ninguna prueba que no pueda fallar (10). Los
puntos 3 y 6 no aplican.

**Comprobación añadida (no queda en el repositorio).** Como nada de `go_router` se había ensayado, monté la
aplicación entera (`EcoturApp` con dobles y una `SessionService` real sobre `SharedPreferences.setMockInitialValues`)
en una prueba temporal de 12 casos, todos en verde. Lo que se observó:
- sin sesión, la aplicación abre `AuthScreen` en `/ingresar`, con `CatalogScreen` montado debajo;
- sin sesión, arrancar en `/no-existe` o en `/admin/usuarios` termina en `/ingresar`;
- arrancar en `/usuarios/verificar-email?token=abc` abre la verificación; tras verificar, el botón lleva a
  `/ingresar` y la dirección ya no lleva el token; sin `token`, no se abre la verificación;
- iniciar sesión como turista deja `CatalogScreen` en `/` (el mismo que estaba debajo: `fetchServices` se llamó
  una vez); como administrador, `AdminDashboardScreen` en `/admin`, sin catálogo debajo;
- "¿Olvidaste tu contraseña?" pone `PasswordScreen` encima, la dirección sigue en `/ingresar`, y la flecha vuelve;
- con turista: el perfil desde la barra queda encima (la dirección sigue en `/`), la flecha vuelve y "Cerrar
  sesión" lleva a `/ingresar`; `/perfil` por su dirección abre el perfil; pedir `/admin` deja en `/`;
- con administrador: arranca en `/admin`; la tarjeta abre `/admin/paquetes`; la barra inferior pasa a
  `/admin/usuarios`; "Cerrar" y la flecha vuelven a `/admin`; "Opciones adicionales" pone el perfil encima y
  cerrar sesión lleva a `/ingresar`; desde el tablero, "Catálogo público" (que aún se apila con el
  `Navigator`) se abre y se cierra, y después la barra inferior sigue navegando;
- el botón atrás del sistema sobre `/ingresar`: ver el primer residual.

Copia fuera del repositorio:
`C:\Users\dalde\AppData\Local\Temp\claude\s\420740728660\scratchpad\fe29-D-probe_router_test.dart` (carpeta
temporal: se puede perder). Las pruebas de pantalla que el plan pide llegan en G y en H.

## Textos nuevos o cambiados que lee la persona
Ninguna cadena de pantalla cambió. Lo nuevo que se lee está en la barra de direcciones del navegador:

| Dónde | Texto |
|---|---|
| Barra de direcciones | `#/`, `#/ingresar`, `#/recuperar-contrasena`, `#/perfil`, `#/admin`, `#/admin/paquetes`, `#/admin/usuarios` *(los del plan)* |
| Barra de direcciones | `#/usuarios/verificar-email?token=…` *(no cambia: es la del correo)* |
| Bienvenida | "ECOTUR ASOPRADO" y "Cargando…" dejan de verse: la pantalla se borró |

## Desviaciones de forma
Ninguna: los criterios (2), (3) y (5) no tocan esta fase.

## Qué mirar a mano
Ningún agente vio una pantalla. La fase no tiene parada visual y no cambia el aspecto de ninguna pantalla, pero
cambia cómo se llega a todas. Con el cliente y el backend locales, en Chrome, a 375 px y a 1280 px:

| Pantalla | Estado | Teléfono (375 px) | Escritorio (1280 px) |
|---|---|---|---|
| Arranque | Sin sesión, recarga sin caché | Tras la pantalla de carga de `web/index.html` sale el inicio de sesión, sin la bienvenida del avión | Lo mismo; la barra dice `#/ingresar` |
| Inicio de sesión | Entrar como turista | Se llega al catálogo de hoy | La barra dice `#/`; recargar se queda en el catálogo |
| Inicio de sesión | Entrar como administrador | Se llega al panel | La barra dice `#/admin`; recargar se queda en el panel |
| Inicio de sesión | "¿Olvidaste tu contraseña?" | Se abre encima y la flecha y el botón vuelven | La barra sigue en `#/ingresar` (lo empujado no cambia la dirección) |
| Verificación | Abrir el enlace del correo (`#/usuarios/verificar-email?token=…`), verificar y pulsar "Ir al inicio de sesión" | Se llega al inicio de sesión | La barra pasa a `#/ingresar`, sin el token; tras entrar, tampoco lo lleva |
| Verificación | El enlace sin `token` | Abre el inicio de sesión (sin sesión) | Lo mismo |
| Catálogo (turista) | "Perfil" en la barra inferior | El perfil se abre encima y la flecha vuelve al catálogo | La barra sigue en `#/` |
| Perfil | "Cerrar sesión", desde el catálogo y desde el panel | Se llega al inicio de sesión | La barra dice `#/ingresar`; "atrás" del navegador no devuelve una pantalla con sesión |
| Perfil | Escribir `#/perfil` con sesión y sin ella | Con sesión, el perfil; sin ella, el inicio de sesión | Lo mismo |
| Panel | Las tarjetas "Administrar paquetes" y "Administrar usuarios" | Abren su tablero; la flecha vuelve al panel | La barra dice `#/admin/paquetes` y `#/admin/usuarios`; recargar se queda en el tablero |
| Panel | "Opciones adicionales" | El perfil se abre encima y la flecha vuelve al panel | La barra sigue en `#/admin` |
| Tablero | La barra inferior ("Inicio", "Paquetes", "Usuarios") y la "X" | Cada una lleva a su pantalla. **El tablero muestra ahora siempre la flecha de volver,** también al llegar por la barra inferior (antes, por ahí no la mostraba) | Lo mismo; "atrás" y "adelante" del navegador recorren lo visitado |
| Tablero | Crear, editar, "Catálogo público" y la auditoría (se siguen apilando como antes) | Se abren y se cierran como antes; después, la barra inferior sigue respondiendo | Lo mismo; la barra de direcciones no cambia al abrirlos |
| Direcciones | `#/no-existe` | Sin sesión, el inicio de sesión; con turista, el catálogo; con administrador, el panel | Lo mismo |
| Direcciones | `#/admin` y `#/admin/usuarios` sin sesión y con turista | Sin sesión, el inicio de sesión; con turista, el catálogo | Lo mismo |
| Android | El botón atrás del sistema en el inicio de sesión, sin sesión | Ver el primer residual: queda el catálogo de hoy a la vista | — |

## Residuales y dudas
- **Hallazgo (no bloqueante): cerrar una página no pasa por la guarda.** Sin sesión, `/ingresar` queda sobre el
  catálogo (lo que el plan pide: "queda montado, sin verse"). Un `pop` sobre el inicio de sesión (el botón
  atrás de Android, o cualquier `Navigator.pop`) lo deja a la vista en `/`, sin sesión: `go_router` no vuelve a
  evaluar `redirect` al cerrar una página. Lo observé en la comprobación añadida (tras el botón atrás: `AuthScreen`
  0, `CatalogScreen` 1, dirección `/`). Antes de esta fase, ese botón salía de la aplicación (por el código: el
  inicio de sesión era la única ruta de la pila; no lo corrí). No se muestra nada que pida sesión
  (`GET /servicios/` es pública; "Perfil" vuelve a abrir el inicio de sesión), y la fase E hace de `/` la
  portada pública, que es justo ese estado. En la web, "atrás" del navegador no es un `pop`: cambia la
  dirección y pasa por la guarda (leído en `parser.dart:92-119` y `:297-305`; no comprobado en un navegador).
  No lo cambié: el plan manda las rutas hijas y no nombra otra cosa. **Para David y el auditor:** si no debe
  verse ni durante una fase, hace falta una decisión.
- **Mismo origen, con administrador:** si un administrador abre por su dirección `#/perfil`, `#/ingresar` o
  `#/recuperar-contrasena` y pulsa la flecha, queda en `/` con el catálogo en su forma de administrador, cuya
  flecha ya no tiene adónde volver. Solo pasa escribiendo esas direcciones a mano; E cambia `/` para todos.
- **Un comentario quedó viejo y no lo toqué:** `lib/screens/admin_kanban_screen.dart:269-270` dice que el tablero
  se alcanza "from the bottom bar, which replaces the screen". Ya no es así (el tablero es ruta hija de `/admin`
  y por eso muestra siempre la flecha). El plan limita ese archivo a `_closeBoard`; lo rehace la fase L.
- **Sin sesión, al arrancar se pide el catálogo una vez** (`GET /servicios/`, pública), porque queda montado
  debajo del inicio de sesión. Es lo que dice el plan; al entrar un turista, ese mismo catálogo es el que se ve.
- **`AppRoutes.initialLocation(role)` no usa su parámetro en esta fase** (el plan: "siempre `/`") y no tiene
  prueba: la añade E, cuando decide algo.
- **Lo que se abre con `push` no cambia la barra de direcciones** (el perfil, la contraseña): recargar con el
  perfil abierto desde el panel vuelve al panel. Es el Residual 1 del plan.
- **"Atrás" en el navegador vuelve a la dirección del enlace de verificación,** con su token ya usado
  (ADR-0005, "Consecuencias"). No lo comprobé: pide un navegador.
- **Nada de esto se vio en un navegador ni en un teléfono.** Lo comprobado son las 16 pruebas, la prueba
  temporal de 12 casos sobre la aplicación montada y que la versión web compila.
- **`AGENTS.md` §2 sigue diciendo "navegación con `Navigator`"** (Residual 10 del plan): lo cambia David.
- **Las seis `MaterialPageRoute(` que quedan** (cinco en el tablero y una en la tarjeta) solo apilan; se van en F
  y en L, como dice el plan.
- **Línea base para la fase E:** formato 0, análisis 0, 107 pruebas. `assets/images/portada-01.jpg` está en el
  repositorio (`git ls-files` la encuentra).
