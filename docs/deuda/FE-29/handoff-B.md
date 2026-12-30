# Handoff — FE-29, fase B: una sola sesión, y un 401 la cierra

**Estado:** completada · **Commit:** `5eee978` · **Fecha:** 2026-12-26

## Arranque
- `git status --short` daba solo `?? docs/deuda/FE-29/gaps.md` (la auditoría de la fase A, sin commitear; no es de
  esta fase: no se editó ni entró en ningún commit). `HEAD` en `fec1b2e`, `current_target` en `Fase_B`.
- `git fetch origin` terminó bien. `origin/develop` y el `merge-base` con `HEAD` son `5eaae73`, igual que
  `Base develop` en `verificacion.md`.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código de salida 0): formato 0, análisis 0, 44 pruebas.
  Es la línea base que dejó la fase A.

## Archivos tocados (13: los 12 del plan y uno más, ver "Hallazgo")
`git show --stat 5eee978`:
```
 lib/abstractions/api_client.dart        |  92 ++++++++++++++++------
 lib/main.dart                           |   5 ++
 lib/screens/admin_user_form_screen.dart |   2 +-
 lib/screens/auth_screen.dart            |   2 +-
 lib/screens/catalog_screen.dart         |   2 +-
 lib/screens/profile_screen.dart         |   4 +-
 lib/services/auth_service.dart          |   4 +-
 lib/services/session_service.dart       |  55 ++++++++++++++
 lib/services/user_service.dart          |   9 +--
 lib/view_models/login_viewmodel.dart    |   4 +-
 test/api_client_test.dart               | 120 +++++++++++++++++++++++++++++
 test/session_service_test.dart          | 130 ++++++++++++++++++++++++++++++++
 test/ui_render_test.mocks.dart          |  31 ++++++++
 13 files changed, 423 insertions(+), 37 deletions(-)
```

## Qué se hizo
1. **`SessionService`:** `static final SessionService shared`; `readToken()`; `expire()` (borra el token, deja
   `isAuthenticated` en falso, `sessionExpired` en verdadero y avisa); `acknowledgeExpiry()` (baja la marca).
   `establishSession` también la baja. `establishSession`, `destroySession` y `checkExistingSession` conservan
   nombre y firma.
2. **`ApiClient`:** constructor `ApiClient({SessionService? session})`, con `SessionService.shared` por defecto.
   Pide el token a la sesión en `_request` y en `postMultipart`; ya no importa `shared_preferences`. Un 401 a una
   petición que llevaba token llama a `expire()` y después devuelve el error de siempre. El `try` de `_request`
   quedó en dos: pedir (sin `statusCode` si falla) y leer (con `statusCode` y texto propio si falla).
3. **`main()`** espera `SessionService.shared.checkExistingSession()` antes de `runApp`.
4. **Las cuatro pantallas** usan `SessionService.shared` como valor por defecto. En `profile_screen.dart` la línea
   pasó de 80 columnas y `dart format` la partió en tres.
5. **Textos:** los nueve de la tabla del plan (lista abajo).

Lo que decidí donde el plan no lo dice:
- **`expire()` deja además el rol en `tourist`,** como `destroySession()`: una sesión cerrada no conserva el rol
  de quien estaba. El plan nombra el token, `isAuthenticated` y `sessionExpired`; no nombra el rol.
- **`acknowledgeExpiry()` avisa a quien escucha solo si la marca estaba subida.** El plan dice "baja esa marca".
- **Leer el token va dentro del `try` de pedir:** si falla, la petición no salió y no llegó respuesta.
- **`postMultipart` gana el cierre ante un 401, y conserva su único `try` y su texto**
  ("Falla al procesar la subida de archivos."): el plan parte solo el `try` de `_request`.
- **`destroySession()` no baja la marca.** El plan no lo pide.

## Hallazgo: un archivo más que los 12 del plan
`test/ui_render_test.mocks.dart` entró en el commit, regenerado con `dart run build_runner build` (31 líneas
añadidas, ninguna escrita a mano: los cuatro miembros nuevos de `MockSessionService`). La fase B cambia la forma
de `SessionService`, que `test/ui_render_test.dart:30` dobla. Lo apoyan `AGENTS.md` §6 ("un doble siempre tiene
la forma de la clase real"), el estándar 1 de `flutter-test-sanitizer` (el `*.mocks.dart` va en el mismo commit)
y el plan, en "Qué congelan las pruebas" ("se regenera cuando cambia la forma de un servicio doblado [...] y donde
haga falta"). La lista de archivos de la fase B no lo nombra: por eso va aquí. No era bloqueante: sin regenerar,
la compuerta también pasaba.

`build_runner` reescribió también `test/api_client_test.mocks.dart` con el mismo contenido y otro fin de línea
(`git diff` vacío). No entró en el commit; `git add` sobre él solo refrescó el índice, sin dejar nada preparado.

## Criterio de aceptación de la fase (salida real)
```
grep -rnE '\bSessionService\(\)' lib | wc -l             -> 1
    lib/services/session_service.dart:17:  static final SessionService shared = SessionService();
grep -rl 'SharedPreferences' lib                         -> lib/services/session_service.dart
grep -rnE "'(Unexpected|Please)[^']*'" lib | wc -l       -> 0
grep -rn 'Verifique su internet' lib | wc -l             -> 0
grep -rn 'Revisa tu conexión' lib | wc -l                -> 0
grep -cE '\b401\b' lib/abstractions/api_client.dart      -> 3
```

## Compuerta al terminar (`dart tool/check.dart` sobre `5eee978`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (59 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Sobre los 13 archivos tocados: `dart format --output=none --set-exit-if-changed` da "Formatted 13 files
(0 changed)", código 0; `flutter analyze` da "No issues found!", código 0.

## Pruebas (44 de antes y 15 nuevas; ninguna borrada ni reescrita)
`test/api_client_test.dart` (6 nuevas; las 7 de antes no se tocaron):
- la petición lleva `Authorization: Bearer <token>` con el token guardado;
- un 401 con token cierra la sesión, sube `sessionExpired`, deja el almacenamiento sin token (lo lee otra
  `SessionService`) y devuelve `statusCode` 401 con el mensaje de la API;
- un 401 sin token no marca nada ni avisa a quien escucha;
- otro error (403) con token deja la sesión abierta *(no está en la lista del plan)*;
- una excepción de red da un mensaje y ningún `statusCode`;
- un 200 cuyo cuerpo no es JSON da su código, un mensaje que lo lleva y que no es el de "no llegó respuesta".

`test/session_service_test.dart` (9, nuevo):
- restaurar con token (sesión y rol leídos de él) y sin token;
- un token que no es un JWT, uno cuyo cuerpo no se puede decodificar y uno sin rol dan `tourist`;
- `expire()` avisa una vez, cierra y borra; iniciar sesión después baja la marca;
- `acknowledgeExpiry()` baja la marca y la sesión sigue cerrada; cerrar sesión a propósito no la sube *(estas dos
  no están en la lista del plan)*.

Cada prueba crea su `SessionService()` sobre `SharedPreferences.setMockInitialValues({})`; ninguna usa
`SessionService.shared` de forma explícita. Las cuatro pruebas de antes de `ApiClient` siguen llamando a
`ApiClient()`, que ahora toma la compartida: con el almacenamiento vacío no la cambian.

**Los dos textos de red no se afirman letra a letra** (`AGENTS.md` §6: no vienen de la API). Se afirma lo que
hacen: uno no lleva `statusCode`; el otro lo lleva, lo nombra y es distinto del primero. El plan dice "devuelve
el texto nuevo"; si David o el auditor quieren la cadena exacta en la prueba, es una línea.

Comprobación añadida (no queda en el repositorio): quitando `&& carriedToken` de `api_client.dart`, la prueba
"a 401 to a request without a token" falla (`+12 -1`); con el archivo restaurado byte a byte, `+13`.

`flutter-test-sanitizer`, como checklist sobre las pruebas de la fase: dobles generados (1), solo se dobla la red
(2), fallo y borde por cada camino (4), se afirma texto solo cuando lo da la API (6), sin esperas (7), ayudantes
`signedInSession`, `answerGetsWith` y `tokenWith` una vez (8), nombres que dicen el caso (9), ninguna prueba que
no pueda fallar (10). Los puntos 3 y 5 no aplican: la fase no prueba ViewModels ni pantallas.

## Textos nuevos o cambiados que lee la persona
| Dónde | Antes | Ahora |
|---|---|---|
| `api_client.dart` (no llegó respuesta) | Falla de conexión a la red. Verifique su internet. | No recibimos respuesta del servidor. Inténtalo de nuevo en un momento. |
| `api_client.dart` (llegó un 2xx y no se pudo leer) | el texto de la fila anterior | El servidor respondió (código 200), pero no pudimos leer su respuesta. *(el código que llegue)* |
| `api_client.dart` (llegó un error y no se pudo leer) | Error inesperado del servidor (Código: 502) | El servidor respondió (código 502), pero no pudimos leer su respuesta. *(la misma cadena, escrita una vez)* |
| `auth_service.dart` (iniciar sesión) | Unexpected network error during login. | No pudimos iniciar sesión. Inténtalo de nuevo. |
| `auth_service.dart` (verificar) | Unexpected network error during verification. | No pudimos verificar tu correo. Inténtalo de nuevo. |
| `user_service.dart` (registro) | No pudimos crear tu cuenta. Revisa tu conexión e inténtalo de nuevo. | No pudimos crear tu cuenta. Inténtalo de nuevo. |
| `user_service.dart` (perfil) | Unexpected network error loading profile. | No pudimos cargar tu perfil. |
| `login_viewmodel.dart` (campos vacíos) | Please enter your email and password. | Escribe tu correo y tu contraseña. |
| `login_viewmodel.dart` (correo mal escrito) | Please enter a valid email address. | Escribe un correo válido. |

Son los de la tabla del plan, letra a letra. No se añadió ninguno más.

## Desviaciones de forma
Ninguna: los criterios (2), (3) y (5) no tocan esta fase.

## Qué mirar a mano
Ningún agente vio una pantalla. La fase no tiene parada visual y no cambia el aspecto de ninguna pantalla:
cambia textos y lo que pasa con la sesión. Los avisos salen donde salían (hoy, avisos flotantes).

| Pantalla | Estado | Teléfono (375 px) | Escritorio (1280 px) |
|---|---|---|---|
| Inicio de sesión | Pulsar el botón con los campos vacíos | El aviso dice "Escribe tu correo y tu contraseña."; entero, sin cortarse | Lo mismo |
| Inicio de sesión | Un correo sin `@` | "Escribe un correo válido." | Lo mismo |
| Inicio de sesión | Contraseña equivocada (401 sin token) | El mensaje de la API, como antes; nada más cambia | Lo mismo |
| Inicio de sesión | Con el backend apagado | "No recibimos respuesta del servidor. Inténtalo de nuevo en un momento."; si cabe en el aviso en dos líneas | Lo mismo |
| Arranque | Recargar la página (F5) con sesión iniciada, y sin ella | La aplicación arranca (no se queda en la pantalla de carga) y abre lo mismo que antes de esta fase: la bienvenida y el inicio de sesión (eso cambia en D). Con sesión, la clave `flutter.jwt_token` sigue en el almacenamiento del navegador | Lo mismo |
| Cualquiera con sesión de administrador (tablero, panel) | Token cambiado a mano (herramientas del navegador, Application, Local Storage, esa misma clave) y una acción que pida algo a la API | El mensaje del 401 sale como antes y la clave desaparece del almacenamiento. **Nada lleva todavía a la entrada ni pinta "sesión terminada": eso es la fase H** | Lo mismo |
| Perfil | Cerrar sesión | Lleva a donde llevaba, y la clave desaparece del almacenamiento | Lo mismo |

Los otros cuatro textos (`auth_service.dart` y `user_service.dart`) están en un `catch` que hoy no se alcanza
mirando: el cliente HTTP ya devuelve su propio resultado en vez de lanzar. Se leen en la tabla de arriba.

## Residuales y dudas
- **Nadie escucha todavía `sessionExpired`.** Tras un 401 con token la sesión queda cerrada y sin token, pero la
  pantalla abierta sigue ahí con el mensaje del 401. Lo previsto: lo conecta la fase H.
- **Varios 401 a la vez llaman a `expire()` varias veces** (una pantalla que lanza dos peticiones con el mismo
  token vencido): la marca se sube y se avisa una vez por respuesta. Si la raíz baja la marca entre una y otra,
  el aviso saldría dos veces. Para la fase H; no lo cambié porque el plan fija qué hace `expire()`.
- **Una contraseña equivocada con un token viejo guardado cuenta como "401 con token":** la petición de inicio
  de sesión lleva el token que haya, y el 401 cierra esa sesión y sube la marca. Es lo que el plan pide letra a
  letra ("la petición llevaba token"), y hoy es fácil de alcanzar: al recargar, la bienvenida lleva siempre
  al inicio de sesión (`splash_screen.dart:67-69`), también con sesión guardada. En esta fase no se ve (nadie
  escucha la marca). Duda para David y para la fase H: si una contraseña equivocada debe poder dar el aviso de
  "sesión terminada".
- **Si el almacenamiento del navegador está bloqueado, `main()` no llega a `runApp`:**
  `checkExistingSession()` se espera sin `try`, como dice el plan. Antes la misma llamada iba sin esperar desde
  el catálogo. No lo envolví: el plan no lo pide. Duda para David.
- **`ApiClient` puede lanzar si `expire()` falla** (borrar del almacenamiento); antes `_request` no lanzaba
  nunca. Es el mismo riesgo que ya tiene `destroySession()`.
- **`catalog_screen.dart:55` sigue llamando a `checkExistingSession()`** sobre la compartida, que `main()` ya
  restauró: sobra, y no es de esta fase (el plan pide una línea en esa pantalla). Se va cuando la portada se
  rehace (E).
- **`postMultipart` sigue con un solo `try`:** una subida sin respuesta y una respuesta ilegible dan el mismo
  texto, sin `statusCode`. El plan parte solo `_request`. Destino propuesto: fila nueva, baja, o la fase K, que
  toca el formulario de paquete; no la escribí.
- **Línea base para la fase C:** formato 0, análisis 0, 59 pruebas.
