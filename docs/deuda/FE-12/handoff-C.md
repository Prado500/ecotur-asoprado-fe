# Handoff — FE-12, fase C: las pantallas del turista y la verificación

**Estado:** completada · **Commit:** `0e5fcd6` · **Fecha:** 2026-12-24 · **Parada visual: no** (C se mira tras la fase F,
con D y E)

## Arranque
- `git status --short`: sin salida. Rama `item/fe-12`. `current_target` en `Fase_C`. Último commit, `ed059b2` (E3).
- `git fetch origin` terminó bien; `origin/develop` y el `merge-base` con `HEAD` son `1b3a905`, igual que `Base develop`.
- Compuerta antes de tocar nada: `COMPUERTA: PASS`, código 0; formato 0, análisis 0, pruebas 34. Igual que la línea base
  que E2 fija desde C (la del handoff de B2).
- Leídos: `AGENTS.md`, el plan entero con "Enmiendas aprobadas" (E1, E2 y E3), `progress.json`, `gaps.md`,
  `handoff-B.md`, `handoff-B2.md` y las skills `design-system` y `flutter-test-sanitizer`.
- Context7 (`/websites/api_flutter_dev`): `Image.frameBuilder` y su `frame`, que es nulo hasta que hay un primer cuadro
  que pintar. Los nueve iconos de la fase existen en `_outlined` (lo dice el análisis: 0 problemas).

## Qué se hizo (15 archivos, los de la fase y ninguno más)

| Archivo | Qué cambia |
|---|---|
| `lib/widgets/common/app_photo.dart` (nuevo) | `AppPhoto`: foto de red que llena su caja; mientras carga, si falla o sin dirección pinta `AppSkeleton` |
| `lib/widgets/common/app_nav_bar.dart` (nuevo) | `AppNavBar` y `AppNavItem`: la barra inferior (icono y rótulo, el elegido en `info`, 64 px de alto) |
| `lib/widgets/common/custom_bottom_nav_bar.dart` | Conserva sus cuatro destinos y lo que hace cada uno, y los pinta con `AppNavBar` |
| `lib/widgets/catalog/availability_label.dart` (nuevo) | `AvailabilityLabel`: punto y "Disponible" en `positive`, o "Próximamente" en `inkMuted` |
| `lib/utils/labels.dart` (nuevo) | `categoryLabel`: el rótulo de la categoría o, si no conoce el valor, el valor tal cual |
| `lib/widgets/catalog/tourist_card.dart` | `AppCard`; foto 3:2 con la categoría encima; nombre `h3`; dos líneas de descripción; `AvailabilityLabel`; "Ver detalles", secundario y a todo el ancho |
| `lib/widgets/catalog/image_carousel.dart` | `AppPhoto`, el velo del tema y puntos en `onForest`; ya no fija su alto: llena la caja que le dan |
| `lib/screens/catalog_screen.dart` | Barras como partes del `Scaffold`; título `h1`; todo en `AppContent`; `AppSkeletonList`, `AppEmptyState` y `AppErrorState`; una, dos o tres tarjetas por fila |
| `lib/screens/details_screen.dart` | Teléfono: fotos a sangre y hoja encima. Escritorio: dos columnas. "Reservar ahora" es el `AppButton.primary` de la barra inferior |
| `lib/screens/verification_screen.dart` | `AppContent.form` con una `AppCard`: icono, título `h2`, texto y `AppButton.primary`, en los dos estados |
| `lib/screens/profile_screen.dart` | `AppContent.form`, `AppCard` y "Cerrar sesión" secundario con `isDanger`; el comentario del constructor que dicta el plan |
| `lib/services/catalog_service.dart` | Línea 24, solo el texto: `No pudimos cargar los paquetes.` |
| `lib/widgets/common/grid_pattern_painter.dart`, `diagonal_painter.dart` | Borrados con `git rm` (E1, punto 1) |
| `test/ui_render_test.dart` | Pruebas 2 y 3: buscan por `Key` y por tipo |

`git show --stat 0e5fcd6`: `15 files changed, 1002 insertions(+), 957 deletions(-)` (4 nuevos, 9 modificados, 2 borrados).

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (34 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Se corrió sobre el árbol que se commiteó. Sobre los 13 `.dart` que quedan: `dart format --output=none
--set-exit-if-changed` → `Formatted 13 files (0 changed)`, código 0; `flutter analyze` → `No issues found!`. Formato,
análisis y pruebas, igual que la línea base (0, 0 y 34).

## Criterio de aceptación

| Comprobación | Esperado | Resultado |
|---|---|---|
| Primera comprobación de archivos repintados, en las cuatro pantallas, `tourist_card.dart`, `image_carousel.dart`, `availability_label.dart` y `custom_bottom_nav_bar.dart` | 0 | 0 |
| Segunda comprobación (espaciados), en los mismos ocho | 0 | 0 |
| `grep -rnE 'DESTACADO\|Disponible Hoy' lib test` | 0 | 0 |
| `git show --numstat 0e5fcd6 -- lib/services` | `1 1` | `1	1	lib/services/catalog_service.dart` |
| Compuerta | PASS; el plan dice 12 pruebas y E2 lo lleva a 34 | PASS, 34 |

Los dos componentes nuevos de `lib/widgets/common/` (`app_photo.dart` y `app_nav_bar.dart`): las dos comprobaciones dan 0
también, aunque el criterio no los cuenta.

De la "Verificación final" (con lo recalculado por E1, E2 y E3), lo que ya se puede medir:

| Comprobación | Resultado |
|---|---|
| `Navigator.push*` en `lib/` | 11 `push`, 2 `pushAndRemoveUntil`, 6 `pushReplacement`, como antes |
| `grep -rl 'Próximamente' lib` | solo `lib/widgets/catalog/availability_label.dart` |
| Iconos sin `_outlined` en los diez archivos de `lib/screens` y `lib/widgets` de la fase | 0 |
| `0xFF006875` y `0xFF13678A` en los archivos de la fase | 0 |
| `git diff --name-only 1b3a905 HEAD -- lib/view_models lib/abstractions` | `api_client.dart` y `register_viewmodel.dart` (los de B2), y ninguno más |
| `git diff --name-only 1b3a905 HEAD -- lib/services` | `catalog_service.dart` y `user_service.dart`, y ninguno más |
| `git diff --stat 1b3a905 HEAD -- lib/models pubspec.lock tool` | sin salida |
| `pubspec.yaml`, `web/`, `android/`, pipelines, `lib/main.dart`, `lib/theme/` entre `ed059b2` y `0e5fcd6` | sin cambios |
| `grep -rn 'GridPatternPainter\|DiagonalLinesPainter' lib test` | 0 líneas |
| `grep -rl 'HoverZoomWrapper' lib` | 4: él, `app_card` y las dos pantallas de D. Será 2 tras D |
| `grep -rl 'CircularProgressIndicator' lib` | `app_button.dart` y cinco pantallas de D y E; ninguna de C |
| `grep -rn 'Failed to load' lib test` | 2 líneas, las de `user_service.dart`, que son de D |
| `grep -c 'testWidgets(' test/ui_render_test.dart` · `grep -c 'find.text(' …` | 9 · 26 (eran 30; las que quedan son de D y E) |
| `flutter build web --no-web-resources-cdn --output <fuera del repositorio>` | `✓ Built`, código 0 |
| Mensaje del commit contra el del plan (`diff`) | idéntico, más la línea `Co-Authored-By` (decisión 10) |

## Pruebas: 34, las mismas (ninguna nueva, ninguna borrada; 2 editadas)
- **Prueba 2 (catálogo):** deja `find.text('SERVICIOS TURÍSTICOS')` y `find.text('ECOTUR ASOPRADO')`; busca
  `Key('catalog_title')`, `find.byType(CustomBottomNavBar)` y `find.byType(AppEmptyState)`, y conserva su `verify`.
- **Prueba 3 (verificación):** deja sus dos textos; busca `Key('verification_title')` y `Key('verification_submit')`.
- `test/ui_render_test.dart`: `9 4` en `--numstat` (cinco líneas son los dos `import` nuevos y su comentario). Los dobles
  no se regeneraron: ninguna firma de servicio cambió.
- **Que pueden fallar:** se rompieron tres cosas a propósito (quitar la barra inferior, pintar el vacío con un `Text` y
  no con `AppEmptyState`, e invertir el estado de la verificación) y fallaron las dos pruebas (`Found 0 widgets with type
  "CustomBottomNavBar"`, `Found 0 widgets with key [<'verification_submit'>]`); después se restauró el código.
- **Checklist `flutter-test-sanitizer`:** dobles generados (1); se doblan los servicios (2); buscan por `Key` y por tipo (6);
  sin esperas a ciegas (7); ninguna afirma solo "no lanza" (10). El estándar 5 (el tema real) sigue sin cumplirse por
  decisión del plan: es el residual 8 del handoff de B2.

## Evidencia añadida: dos pruebas desechables (49 y 2 casos, todos en verde)
Fuera del repositorio. Monta las pantallas reales con el tema real (leído de `EcoturApp`) y dobles de los servicios, con
`TargetPlatform.android` y `TargetPlatform.windows`, a 320, 375, 700 y 1280 px de ancho por 800 de alto. En ningún caso
hubo una excepción de desborde ni un toque que no llegara a su control. **Encontró un defecto que la compuerta no ve:**
la barra inferior del detalle ocupaba toda la pantalla (`AppContent` toma todo el alto que le ofrecen) y tapaba la flecha
de volver; corregido antes del commit (ver "Hallazgo para D y E").

Medidas (las de Windows y Android son idénticas):

| Ancho | Tarjetas por fila | Tarjeta (ancho) | Foto de la tarjeta | Barra inferior · destino | Detalle: fotos | Detalle: botón | Perfil y verificación: tarjeta |
|---|---|---|---|---|---|---|---|
| 320 | 1 | 288 | 288 × 192 | 320 × 64 · 80 × 64 | 320 × 350, desde y = 0 | 288 × 48 | 288 de ancho |
| 375 | 1 | 343 | 343 × 228,7 | 375 × 64 · 93,8 × 64 | 375 × 350, desde y = 0 | 343 × 48 | 343 |
| 700 | 2 | 314 | 314 × 209,3 | 700 × 64 · 120 × 64 | 700 × 350, desde y = 0 | 652 × 48 | 480, centrada |
| 1280 | 3 | 357,3 | 357,3 × 238,2 | 1280 × 64 · 120 × 64 | 544 × 408, de x = 80 a 624 | 544 × 48, de x = 656 a 1200 | 480, centrada |

También comprobó:
- **Catálogo, carga:** tantas columnas de `AppSkeletonList` como columnas de tarjetas; ninguna rueda.
- **Catálogo, error:** `AppErrorState` con el mensaje del servicio; "Reintentar" vuelve a pedir (2 llamadas) y, con una
  lista vacía, pinta `AppEmptyState`. El título sigue arriba en los tres estados.
- **Catálogo, con datos:** las tarjetas de una fila tienen el mismo alto y sus botones quedan a la misma altura; de
  borde a borde, una fila no pasa de 1120 px; con cinco paquetes, a 375 px se construye una tarjeta y a 700, cuatro: la
  lista crea sus filas al desplazarse. "Agroturismo" con su nombre; un valor que el cliente no conoce, tal cual; con la
  categoría vacía, nada. Ningún "DESTACADO".
- **Catálogo, administrador:** flecha de volver, "Catálogo público" y ninguna barra inferior. Turista: la marca, el icono
  del menú con su texto "Menú" y la barra.
- **Barra del turista:** "Reservas" y "Mapa" no hacen nada; "Perfil" abre el perfil.
- **Detalle:** "Ver detalles" lo abre. A 1280 px el nombre queda a la derecha de las fotos y el botón, bajo la columna de
  datos; por debajo de 900 px las fotos van de borde a borde desde arriba y el nombre empieza bajo ellas. La flecha mide
  48 × 48 (56 × 56 en escritorio) y vuelve al catálogo. "Máx. 10 personas", "Disponible", "Reservar ahora".
- **Detalle, reservar:** al tocar, el botón se bloquea y muestra la rueda; a los 2 s vuelve a su estado, como antes.
- **Detalle, no disponible y sin fotos:** "Próximamente", "No disponible", botón deshabilitado, ningún punto.
- **Detalle, dos fotos:** dos puntos, 16 px por encima de la hoja; a los 5 s pasa sola a la segunda. Un arrastre que
  empieza sobre el velo, a 50 px del borde de abajo, pasa a la segunda foto (a 375 y a 1280 px).
- **Perfil:** "Cerrar sesión" llama una vez a `destroySession` y deja solo el inicio de sesión.
- **Verificación:** la tarjeta queda centrada en la ventana. Con un rechazo de la API, su mensaje sale en el aviso
  flotante y la tarjeta sigue igual; mientras dura la petición el botón se bloquea con la rueda; con éxito, "¡Cuenta
  activada!" y un botón que deja solo el inicio de sesión.

**Límite de esa evidencia:** la letra de prueba es un cuadrado por carácter, y **una foto de red siempre falla en una
prueba**: lo que se montó es el bloque gris de una foto rota. Dice qué mide cada cosa y que nada desborda ni lanza; no
dice cómo se ve.

## Lo que David mira a mano (tras la fase F; aquí, lo de C)
`flutter run -d chrome`, a **375 px** y a **1280 px**. Necesita la API con al menos un paquete con varias fotos, uno sin
foto y uno no disponible.

| Pantalla | Estado | A 375 px | A 1280 px |
|---|---|---|---|
| Verificación | Inicial (`/#/usuarios/verificar-email?token=x`) | Tarjeta a lo ancho, con margen; icono azul, título, texto y botón naranja | Tarjeta de 480 px en mitad de la ventana |
| Verificación | Token falso | Aviso rojo abajo; la tarjeta no cambia | Igual; el aviso no pasa de 480 px |
| Verificación | Enviando · token real | Botón bloqueado con la rueda · "¡Cuenta activada!" con icono verde y botón al inicio de sesión | Igual |
| Catálogo | Cargando | Bloques grises del tamaño de una tarjeta, uno por fila | Tres columnas de bloques |
| Catálogo | Vacío | Icono y "Aún no hay paquetes disponibles." bajo el título | Igual, centrado |
| Catálogo | Error (API apagada) | "No pudimos cargar los paquetes." y "Reintentar" | Igual |
| Catálogo | Con datos | Una tarjeta por fila; la categoría en una etiqueta blanca sobre la foto; "Ver detalles" con borde, no naranja | Tres por fila, a 1120 px como mucho; las tarjetas de una fila, del mismo alto y con los botones alineados |
| Catálogo | Paquete sin foto · foto que tarda | Bloque gris en el sitio de la foto, sin icono de imagen rota | Igual |
| Catálogo | Como administrador (desde el tablero) | Flecha de volver, "Catálogo público", sin barra inferior | Igual |
| Barra del turista | — | Cuatro destinos repartidos; "Catálogo" en azul y en negrita | Los cuatro juntos en el centro (480 px), no repartidos por toda la ventana |
| Detalle | Disponible, varias fotos | Fotos de borde a borde desde arriba; flecha en un disco blanco; hoja redondeada encima; puntos blancos sobre el velo verde; botón naranja abajo | Fotos a la izquierda (4:3) y datos a la derecha; barra superior blanca con la flecha; el botón, bajo la columna de datos |
| Detalle | "Próximamente" | Punto y texto grises; botón apagado "No disponible" | Igual |
| Detalle | Sin fotos | Bloque gris arriba, sin velo ni puntos | Igual, a la izquierda |
| Detalle | Reservar | El botón se bloquea 2 s con la rueda y vuelve (no reserva: FE-13) | Igual |
| Perfil | Única | Tarjeta con el icono y los dos textos; "Cerrar sesión" rojo, con borde | Columna de 480 px |
| Perfil | Cerrar sesión | Vuelve al inicio de sesión | Igual |

Puntos donde un defecto es más probable, porque dependen de lo que solo se ve:
1. **El velo sobre las fotos del detalle:** cubre el tercio de abajo, del 90 % de `forest` a transparente. Puede oscurecer
   de más una foto que no lleva texto encima. Es una constante (`_veilFraction`, en `image_carousel.dart`).
2. **La hoja del detalle en teléfono:** es del color de la página (`canvas`), no blanca, y sube 24 px sobre las fotos.
3. **El disco blanco de la flecha** sobre la foto, y la barra de estado del teléfono encima de la foto.
4. **La barra inferior a 1280 px:** los cuatro destinos juntos en el centro.
5. **La barra superior del catálogo:** lleva una línea debajo; la del perfil y la de contraseña, no.
6. **El detalle entre 600 y 900 px:** usa la composición de teléfono; las fotos son una franja ancha de 350 px de alto.
7. **Nombres largos en la tarjeta:** se cortan a dos líneas con puntos suspensivos.
8. **Las fotos reales:** el recorte 3:2 de la tarjeta y el 4:3 del detalle en escritorio.

## Decisiones que el plan no dictaba
Cada una vive en un solo sitio. Ninguna añade un valor fuera de la skill ni un paquete.

### Las que alcanzan a pantallas fuera de la fase
1. **`AppNavBar` agrupa sus destinos en 480 px, centrados,** cuando la ventana es más ancha. La hereda
   `AdminBottomNavBar` en D: los destinos del administrador también quedarán juntos en escritorio.
2. **`AppNavBar`, lo demás:** el destino elegido se distingue por el color (`info`) y por el peso del rótulo
   (`labelStrong` frente a `label`), para que el color no sea la única señal; rótulo de 13 px en una línea; 64 px de alto;
   línea `line` arriba, sin sombra; un destino sin acción no reacciona al toque ni al ratón. Cada destino se anuncia como
   botón, y el elegido, como seleccionado. También es lo que verá D.
3. **`AppPhoto` no anuncia "Cargando" cuando la foto falta o falló:** pinta el mismo bloque gris, pero un lector de
   pantalla no lo lee. Y el gris llega a las esquinas de la caja (el bloque de `AppSkeleton` las redondea 6 px): la forma
   la pone quien la contiene. Necesita una caja con alto y ancho. La usará E en las imágenes del paquete.
4. **`AppPhoto` usa `frameBuilder`, no `loadingBuilder`** (las "Referencias" del plan citan el segundo): el primero avisa
   cuando hay un cuadro que pintar también donde no llega el avance de la descarga.
5. **`labels.dart` es una lista de funciones sueltas** (`categoryLabel`), no una clase; compara el valor exacto que usa la
   API (`agroturismo`, en minúsculas). D y E añaden las suyas ahí.
6. **El mensaje nuevo de `catalog_service.dart`** lo dicta el plan, pero `fetchServices` lo usa también el tablero de
   paquetes: si esa carga falla, ese texto es el que llegaría allí.

### Las de las cuatro pantallas de la fase
**Catálogo**
7. Las tarjetas de una fila tienen el alto de la más alta, y la disponibilidad y el botón quedan abajo, alineados.
8. El nombre en la tarjeta ocupa dos líneas como mucho (antes, las que hicieran falta). En el detalle sale entero.
9. Solo "Ver detalles" abre el detalle, como antes: la tarjeta no es un control y no crece con el ratón.
10. La etiqueta de la categoría: radio de tarjeta, `labelStrong`, una línea.
11. La barra superior conserva la línea que tenía debajo; el título va centrado, como antes.
12. El icono del menú sigue sin ser un botón (antes tampoco lo era): icono en `inkMuted` con el texto "Menú" al dejar el
    ratón quieto.
13. Carga: dos bloques de 420 px por columna. Vacío: el icono por defecto de `AppEmptyState`. Error: sin icono, porque
    `AppErrorState` no lo lleva.
14. El título y su frase se desplazan con la lista (antes quedaban fijos y la lista se movía en lo que sobraba).

**Detalle**
15. Dos columnas desde 900 px; por debajo, la composición de teléfono.
16. Fotos: 350 px de alto en teléfono, como antes; 4:3 y radio de tarjeta en escritorio.
17. La hoja es de `canvas` y sube 24 px sobre las fotos. Con `surface` se vería el corte donde termina la hoja.
18. La flecha: en teléfono, sobre un disco `surface` de 48 px; en escritorio, en una barra normal con línea debajo.
19. El velo cubre el tercio inferior y solo se pinta si hay fotos (antes, 80 px de negro al 50 %, siempre). Los puntos
    son todos `onForest`; el de la foto actual es más ancho (24 px frente a 8) y cambia de ancho en 200 ms. Ni el velo
    ni los puntos impiden deslizar las fotos (probado). Antes, la franja de abajo no respondía: eso se leyó en el
    código anterior, no se ejecutó.
20. `ImageCarousel` gana `bottomInset`, para que los puntos queden por encima de la hoja.
21. La barra inferior: línea arriba, sin sombra. En escritorio el botón tiene el ancho de la columna de datos y va
    debajo de ella, en vez de medir 1120 px.
22. Mientras "reserva", el botón queda bloqueado y conserva su rótulo (antes seguía activo y solo mostraba la rueda).
23. Categoría en `labelStrong` e `inkMuted` y sin mayúsculas; si viene vacía, nada. Precio en `ink`. Capacidad en
    `bodySmallStrong` e `inkMuted`. Descripción en `body`.

**Verificación**
24. El icono va solo, sin círculo de fondo: `info` al empezar y `positive` al terminar. El título del éxito es `ink`
    (antes, verde). La tarjeta lleva 24 px de margen interior y queda centrada también en vertical.

**Perfil**
25. El icono va solo, en `inkMuted`. "Configuración y cuenta" es texto de apoyo (antes, una pastilla gris). El botón
    mide 48 px de alto (antes, 56). El título de la barra sigue centrado.

## Hallazgo para D y E
**`AppContent` ocupa todo el alto que le ofrecen** (su `Align` no encoge en vertical). Dentro de una página que se
desplaza no se nota; dentro de un `bottomNavigationBar`, o de cualquier hueco con alto limitado, se queda con toda la
pantalla **sin lanzar ninguna excepción**: las pruebas de la compuerta no lo ven. En el detalle se resolvió envolviéndolo
en un `Column` con `MainAxisSize.min` (`lib/screens/details_screen.dart`, barra inferior). `app_content.dart` no es de
esta fase y no se tocó. Si D o E ponen botones en una barra inferior con `AppContent`, les pasará lo mismo.

## Lo que no se pudo comprobar
- Cómo se ve ninguna pantalla, en ningún ancho. Ningún agente la ve.
- **Una foto que carga bien.** En las pruebas toda foto de red falla, así que el camino "cargando → foto" de `AppPhoto`
  no se ejecutó nunca: se leyó en la documentación de `frameBuilder`. Tampoco el recorte de una foto real.
- La API real: ni `GET /servicios/` ni `GET /usuarios/verificar-email` se llamaron. Los estados salen de dobles.
- En un navegador: deslizar las fotos con el ratón (en las pruebas el arrastre es de dedo), el texto "Menú" al dejar el ratón quieto, el foco con el tabulador
  y el historial tras cerrar sesión.
- Las fuentes reales: anchos, y dónde parte cada texto (con la letra de prueba, "Verificar mi cuenta" parte en dos
  líneas a 320 px; con DM Sans debería caber).
- Un lector de pantalla: las etiquetas están puestas; nadie las ha oído.
- Android: no se construyó ni se ejecutó. La web sí compila.

## Residuales y dudas
1. **La línea bajo la barra superior se decide pantalla a pantalla** (catálogo y detalle en escritorio la llevan; perfil
   y contraseña, no), porque el tema no es de esta fase. Si se quiere en todas, es una línea en `appBarTheme`
   (`lib/main.dart`). Lo decide David al mirar.
2. **`ProfileViewModel.loadUserProfile` avisa a los 500 ms aunque la pantalla ya se haya cerrado**
   (`lib/view_models/profile_viewmodel.dart`). Leído, no reproducido: en modo de depuración, `ChangeNotifier` lanza si
   se le avisa después de `dispose`. Es de antes y el ViewModel no es de esta fase. Destino propuesto: FE-26.
3. **El precio sigue sin separador de miles** (Residual 5 del plan) y **"Máx. 0 personas"** sale si la API no manda la
   capacidad (FE-21). No se tocaron.
4. **`CatalogScreen` sigue usando `SessionService` directamente** (`docs/CONTEXT.md` §2). No se tocó.
5. **Las pruebas de pantalla siguen sin montar el tema de la aplicación** (va como nota a FE-13 según E2).
6. **Los siete archivos generados de `docs/CONTEXT.md` §6:** ninguno salió como modificado, tampoco tras el build web.
7. **`docs/backlog.md` no se tocó:** los residuales 1 y 2 quedan aquí para que la sesión Mentor les ponga destino.
