# Handoff — FE-29, fase I2: el registro con las dos versiones, el logo del diálogo y la barra sobre el pie

**Estado: PARCIAL** en `5bb048f` (`feat(auth): sign up with the two accepted versions`). Hechos los mínimos 1, 2, 3 y 5.
**Falta el mínimo 4 (el logo del diálogo en escritorio):** no se puede hacer sin editar `test/ui_render_test.dart`, que el
plan no nombra entre los archivos de la fase. Lo decide David (sección siguiente).

## Por qué queda parcial: el hallazgo que bloquea
- El mínimo 4 quita el logo del diálogo de ingreso desde 600 px. La prueba 1 de `test/ui_render_test.dart` ("Should render
  the Login screen with its critical input fields") monta el diálogo en la ventana por defecto del motor, 800 × 600, y exige
  `find.byType(AppLogo)` y `find.byType(Image)`, uno de cada (`test/ui_render_test.dart:80-81`). Con el mínimo 4 hecho, falla.
- La lista de archivos de la fase trae `test/ui_render_test.mocks.dart` y no `test/ui_render_test.dart`; el plan dice que
  tocar un archivo de fuera "es un hallazgo: se anota y, si bloquea, se detiene". Bloquea: con el logo fuera la compuerta
  queda en rojo.
- **Lo que hace falta:** permiso de David para editar esas dos líneas y su comentario. La prueba pasaría a comprobar lo
  contrario en escritorio, que es lo que él decidió (`verificacion.md`, punto 13, A.1).

El cambio está probado en una copia fuera del repositorio: 365 pruebas en verde, formato y análisis en 0. Es este.

En `lib/screens/auth_screen.dart`:
```diff
-/// on. The logo, the cross that closes and the selector stay in place; only
-/// the form below them changes between the two modes. After a sign-up, the
-/// form gives its place to the notice that says which inbox to check.
+/// on. The cross that closes and the selector stay in place; only the form
+/// below them changes between the two modes. After a sign-up, the form gives
+/// its place to the notice that says which inbox to check.
...
-/// almost nothing outside it to tap. At both sizes the cross stays in view
-/// while the form scrolls, and nothing but the logo is painted above the
-/// form.
+/// almost nothing outside it to tap; there it covers the top bar, so it
+/// carries the logo itself, which the dialog leaves to the bar behind it. At
+/// both sizes the cross stays in view while the form scrolls.
...
-  /// The logo and the cross, which stay in place, and under them what
-  /// scrolls: the selector and the form of the current mode, or the
-  /// confirmation of a sign-up.
+  /// The cross and, on a phone, the logo, which stay in place, and under
+  /// them what scrolls: the selector and the form of the current mode, or
+  /// the confirmation of a sign-up.
...
-            top: AppSpacing.md,
+            // Without the logo the row is only as tall as the cross, which
+            // goes down to where it stands beside the logo.
+            top: isPhone ? AppSpacing.md : AppSpacing.md + AppSpacing.sm,
...
-              const AppLogo(height: _logoHeight),
+              if (isPhone) const AppLogo(height: _logoHeight),
...
-              AppSpacing.xl,
+              // Under the cross alone the form starts closer.
+              isPhone ? AppSpacing.xl : AppSpacing.xs,
```
En `test/ui_render_test.dart`, prueba 1:
```diff
-        // and the logo is the only image it paints.
+        // and it paints no logo: the bar behind it already shows one.
         expect(find.byKey(const Key('login_close')), findsOneWidget);
-        expect(find.byType(AppLogo), findsOneWidget);
-        expect(find.byType(Image), findsOneWidget);
+        expect(find.byType(AppLogo), findsNothing);
+        expect(find.byType(Image), findsNothing);
```
Medido con ese cambio: la equis queda en el mismo punto con y sin logo (28 px bajo el borde del diálogo, 48 × 48; a 20 px del
borde derecho en escritorio y a 4 en teléfono), con logo a 320, 375 y 599 px y sin él a 600 y 1280 px.

## Arranque
- `git status --short`: solo los cinco archivos generados de `linux/`, `macos/` y `windows/` (fin de línea; `docs/CONTEXT.md`
  §6). No los toqué ni van en el commit. `current_target` era `Fase_I2`.
- `git fetch origin`, bien. `Base develop`, `origin/develop` y `git merge-base HEAD origin/develop`: `038d4a3` los tres.
- Compuerta antes de tocar nada: formato 0, análisis 0, 356 pruebas; es la línea base.

## Leído, y no leído
- **Leído:** `AGENTS.md`; del plan, el resumen, las decisiones bloqueadas, los criterios, la regla de alcance, el apartado
  previo a I2, la fase I2, los residuales y referencias de I2 a I4 y las enmiendas 9 (en parte) a 12; `progress.json`; de
  `verificacion.md`, "Encargo de diseño" (en parte), el punto 13 y la última línea base; las dos skills.
- **No leído:** el resto del plan (las demás fases, las preguntas a David y la verificación final) y el resto de la
  verificación. Lo digo porque el protocolo pide el plan completo. Busqué en él `ui_render_test`.
- **Context7** no conectó. `SliverPaintOrder` y `SliverGeometry` se leyeron en el SDK local (Flutter 3.38.9).

## Archivos tocados (12, los 12 previstos)
`git show --stat --format= 5bb048f`:
```
 lib/screens/auth_screen.dart            |  11 +-
 lib/screens/details_screen.dart         |   3 +-
 lib/services/user_service.dart          |  24 +-
 lib/view_models/register_viewmodel.dart | 252 ++++++++++++---------
 lib/widgets/auth/register_form.dart     |  79 ++++---
 lib/widgets/auth/terms_sheet.dart       |  31 +--
 lib/widgets/catalog/booking_card.dart   |  82 ++++---
 lib/widgets/common/app_shell.dart       |  71 +++++-
 test/api_client_test.dart               |  31 ++-
 test/booking_flow_test.dart             |  70 +++++-
 test/register_viewmodel_test.dart       | 374 +++++++++++++++++++++++---------
 test/ui_render_test.mocks.dart          |  16 +-
 12 files changed, 726 insertions(+), 318 deletions(-)
```

## Qué se hizo, mínimo a mínimo
1. **Los datos.** `UserService.fetchPrivacyPolicy()` lee `GET /usuarios/politica-de-datos`. `registerTourist` pierde
   `dataConsent` y exige las dos versiones aceptadas. Cada una sale del texto cargado; ninguna se muestra.
2. **Las casillas.** Los dos textos se piden a la vez. Mientras falta uno hay un marcador de carga por casilla; si uno falla,
   un solo error con "Reintentar" y ninguna casilla; el botón espera a los dos. La de datos conserva su frase y gana "Leer la
   política", que abre la hoja de los términos (`TermsSheet`), ahora con el título por parámetro.
3. **Los rechazos.** 422 en una versión, bajo su casilla. 409: se piden otra vez los dos textos; se desmarca y se explica solo
   la casilla del que cambió, o las dos; el formulario no se vacía. Con las mismas versiones, y en un 400, el mensaje de la API
   junto al botón. Si tras el 409 un texto no carga, se conserva lo leído: al reintentar se desmarca solo el que cambió.
4. **El logo del diálogo.** Sin hacer (arriba).
5. **La barra.** Es un tramo de la página entre el contenido y el pie (`_SliverBottomBar`, privado de `app_shell.dart`), que
   se pinta abajo de la ventana mientras su sitio no ha llegado. Tiene su propio hueco: al final no tapa ni el contenido ni el
   pie. `paintOrder: SliverPaintOrder.lastIsTop` la pone por encima del contenido.

## Criterio de aceptación (salida real, sobre `5bb048f`)
| Comprobación | Esperado | Salida |
|---|---|---|
| `grep -rnE "['\"]data_consent['\"]" lib` | 1 línea, `admin_user_form_viewmodel.dart` | 1, `:124` |
| `git diff --stat 5bb048f~1 5bb048f -- lib/view_models/admin_user_form_viewmodel.dart` | vacío | vacío |
| `accepted_privacy_policy_version` en `lib/services` | 1 | 1 |
| `_apiClient\.` en `lib/services` | 30 | 30 |
| `bottomNavigationBar` en `lib/widgets/common` | 0 | 0 |
| `git diff 5eaae73 HEAD -- lib/widgets/auth`, la frase de la casilla | 0 | 0 |
| Comprobación de interfaz (tres `grep`) sobre las dos pantallas y los tres widgets | 0 | 0, 0 y 0 |
| Compuerta | PASS | PASS |

Ese criterio pasa entero aunque falte el mínimo 4: ninguna de sus líneas mira el logo.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (365 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Sobre los 12 archivos: `dart format`, "0 changed"; `flutter analyze`, "No issues found!".

## Pruebas
- 356 → 365; `testWidgets`, 57 → 59. Ninguna se borró. Las que enviaban `dataConsent` pasan al contrato nuevo.
- `RegisterViewModel`: todos los casos del plan, más dos: sigue cargando hasta que llegan los dos textos, y el reintento tras
  un 409 cuyos textos no cargaron. Cliente HTTP: el cuerpo exacto y la ruta de la política.
- De pantalla, a 375 × 812, en `booking_flow_test.dart`: dos.
- **Fallan cuando deben** (rotas en una copia): la barra como un tramo cualquiera, la barra sin hueco propio y la barra pintada
  debajo del contenido ponen en rojo las dos de pantalla; no desmarcar la casilla del texto que cambió, cuatro de las del registro.

## Medido con la aplicación montada (prueba temporal, fuera del repositorio; motor de pruebas, no un navegador)
- La barra, de 320 × 568 a 899 × 1400 y con la letra a 1,0 y a 2,0 (12 casos), cada 37 px de recorrido: su borde de abajo
  es el de la ventana hasta que el pie asoma, y desde ahí es el borde de arriba del pie. Ningún desborde.
- Tocar la fecha: a 375 × 667 los días terminan 48 px por encima de la barra. A 320 × 568 el calendario no cabe entero: terminan
  46 px por debajo del borde de la barra y se llega con un poco de desplazamiento.
- Llegar a "Reservar" con el tabulador no mueve la página. A 900 px, sin barra; con administrador a 375 px, sin barra.
- El registro a 320 px (letra al doble), 375 y 1280: carga, error, reintento y las dos hojas, cada una con su título y su texto.

## Desviaciones
1. **El mensaje del commit no es el del plan letra a letra:** le falta el punto "The sign-in dialog drops the logo on
   desktop…", que en `5bb048f` sería falso. Lo demás es idéntico, más la línea `Co-Authored-By`. Ese punto es el del commit que
   cierre la fase.
2. **De forma:** ninguna.

## Textos nuevos que lee la persona (para confirmar)
| Dónde | Texto |
|---|---|
| Casilla de datos, enlace | Leer la política (lo fija el plan) |
| Hoja de la política, título | Política de privacidad |
| Registro, si un texto no carga | No pudimos cargar los textos que debes aceptar para crear tu cuenta. Sin ellos no puedes crearla. |
| Bajo la casilla de datos, si la política cambió | La política de privacidad cambió. Léela y acéptala de nuevo para crear tu cuenta. |

## Qué mirar a mano (parada de I3; no afirmo cómo se ve)
| Pantalla | Ancho | Qué mirar |
|---|---|---|
| Crear cuenta | 375 y 1280 | Las dos casillas, sus dos enlaces y sus dos hojas; **crear una cuenta contra el backend local** |
| Crear cuenta | 375 y 1280 | Cargando; sin conexión, con "Reintentar"; una casilla sin marcar; correo ya registrado |
| Paquete | 375 | La barra acompaña y se detiene encima del pie; tocar la fecha deja los días a la vista; con y sin día elegido; con administrador, sin barra |
| Paquete | 1280 | Nada cambia: la tarjeta, sin barra |
| Diálogo de ingreso | 375 y 1280 | Cuando se cierre el mínimo 4: logo en teléfono, sin logo en escritorio, la equis en su sitio |

## Residuales y dudas
1. **Con el pie más alto que la ventana, la barra sale por arriba** al llegar al final (un teléfono acostado, o la letra al
   doble). Es lo que pide "sube con él"; volver a subir la trae.
2. **Con el teclado, un día del calendario enfocado puede quedar debajo de la barra** en menos de 900 px: Flutter lo lleva al borde de
   la ventana, no al de la barra. No lo medí.
3. **Si el contenido, la barra y el pie no llenaran la ventana, habría un espacio entre la barra y el pie.** No ocurrió en ninguno de
   los tamaños medidos.
4. **Un lector de pantalla oye "…datos personales. Leer la política" como nombre de la casilla de datos:** `ConsentCheckbox` une la
   frase y el enlace. Ese archivo no es de la fase.

## Qué no pude comprobar
Nada en un navegador, en Android ni contra un backend: tampoco que el registro responda 201, ni la forma real del 409 y del 422.

## Para seguir
- Para cerrar I2: el permiso de David, el cambio de arriba y un commit propio. `current_target` sigue en `Fase_I2`.
- Línea base de lo que venga: formato 0, análisis 0, 365 pruebas, 59 `testWidgets`.
