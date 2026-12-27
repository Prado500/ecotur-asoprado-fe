# Handoff — FE-29, fase F: el detalle de un paquete, con sus fotos y sus fechas

**Estado:** completada · **Commit:** `7e96c69` · **Fecha:** 2026-12-27 · **Parada visual: sí** (David mira antes de la
fase G)

## Arranque
- `git status --short` sin salida; `HEAD` en `225d1f8`; `current_target` en `Fase_F`.
- `git fetch origin` terminó bien (código 0). `origin/develop` y el `merge-base` con `HEAD` son `5eaae73`, igual
  que `Base develop` en `verificacion.md`.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código de salida 0): formato 0, análisis 0, 135 pruebas.
  Es la línea base que dejó la fase E2.
- Leídos: `AGENTS.md`; el plan (resumen, decisiones bloqueadas, criterios, contrato, análisis del redactor, regla de
  alcance, fase F, "Verificación final", "Revisión visual", "Residuales", "Referencias" y "Enmiendas aprobadas"
  entera: las que nombran esta fase son la 5 y la 6); `progress.json`; `verificacion.md` (línea base, primera adenda
  con su punto 6 y la segunda entera, con su punto 11); `handoff-E.md` y `handoff-E2.md`; los bloques "Auditoría
  Fase E" y "Auditoría Fase E2" de `gaps.md`; ADR-0004 y ADR-0005; y las skills `design-system` y
  `flutter-test-sanitizer`.

## Qué se leyó para las API
- **`go_router` 17.5.0**, en el paquete instalado (`%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\go_router-17.5.0`):
  `lib/src/route.dart:363-371` (un parámetro de ruta admite una expresión regular entre paréntesis, sin paréntesis
  anidados; si no casa, la búsqueda sigue con otras rutas), `lib/src/misc/extensions.dart:26` (`context.go(location,
  extra:)`), `lib/src/state.dart:66-69` (`pathParameters` y `extra`) y `lib/src/match.dart:215-236` (**la clave de la
  página de una ruta es su patrón, no su dirección:** `/paquetes/83` y `/paquetes/84` comparten página; por eso la
  tabla da a la pantalla una clave con el `id`). Context7 no se consultó: solo sirve la documentación de la 18.
- **SDK local, Flutter 3.38.9:** `packages/flutter/lib/src/rendering/shifted_box.dart:32-101` (`RenderShiftedBox`) y
  `rendering/viewport.dart:88-171` (`RenderAbstractViewport.maybeOf` y `getOffsetToReveal`), para la tarjeta que se
  queda a la vista. El análisis no da ningún `deprecated_member_use`.

## Archivos tocados (17) frente a los que prevé el plan (15, 16 con `labels.dart`, y 2 más por la enmienda 6)
`git show --stat 7e96c69`:
```
 lib/app_router.dart                          |  68 +++
 lib/screens/catalog_screen.dart              |  56 +-
 lib/screens/details_screen.dart              | 780 ++++++++++++++++++++-------
 lib/screens/photo_gallery_screen.dart        | 235 ++++++++
 lib/utils/labels.dart                        |  23 +
 lib/view_models/details_viewmodel.dart       | 209 ++++++-
 lib/widgets/catalog/availability_label.dart  |  43 --
 lib/widgets/catalog/booking_card.dart        | 251 +++++++++
 lib/widgets/catalog/image_carousel.dart      | 175 +++---
 lib/widgets/catalog/package_unavailable.dart |  41 ++
 lib/widgets/catalog/photo_mosaic.dart        | 162 ++++++
 lib/widgets/catalog/tourist_card.dart        | 244 ++++-----
 lib/widgets/common/app_calendar.dart         | 288 ++++++++++
 test/app_calendar_test.dart                  | 145 +++++
 test/app_router_test.dart                    |  33 ++
 test/catalog_layout_test.dart                |  39 ++
 test/details_viewmodel_test.dart             | 375 +++++++++++++
 17 files changed, 2675 insertions(+), 492 deletions(-)
```

| Qué | Archivos | En el plan |
|---|---|---|
| Nombrados por la fase (12) | `details_screen.dart`, `details_viewmodel.dart`, `image_carousel.dart`, `availability_label.dart` (borrado con `git rm`, decisión 11), `photo_mosaic.dart`, `booking_card.dart`, `photo_gallery_screen.dart`, `app_calendar.dart`, `tourist_card.dart`, `app_router.dart`, `test/details_viewmodel_test.dart`, `test/app_router_test.dart` | Sí, uno a uno |
| `lib/utils/labels.dart` (1) | El texto de la antelación va ahí, y con él el de las personas | Sí ("solo si el texto de la antelación va ahí") |
| Enmienda 6 (2) | `lib/screens/catalog_screen.dart` y `test/catalog_layout_test.dart` (la prueba de qué tarjetas van anchas) | Sí |
| `lib/theme/` (0 de 3) | Ninguno: no hizo falta ningún valor nuevo | El plan lo deja a "lo que falte" |
| Widget nuevo que el plan no nombra (1), **declarado** | `lib/widgets/catalog/package_unavailable.dart`: el estado "no disponible", que pintan el detalle y la página de fotos | La fase lo admite ("Widgets nuevos: en `lib/widgets/catalog/`") |
| Prueba que el plan no nombra (1), **declarada** | `test/app_calendar_test.dart` | No está en "Pruebas"; ver "Pruebas" |

17 archivos, dentro de los 25. No cambian `pubspec.yaml`, `pubspec.lock`, los archivos generados de complementos,
`web/`, `tool/`, `android/`, `lib/theme/`, `lib/widgets/common/app_shell.dart`, `test/ui_render_test.dart` ni
`test/ui_render_test.mocks.dart` (`git diff --stat 7e96c69~1 7e96c69 -- android linux macos windows ios web
pubspec.yaml pubspec.lock tool .azure-pipelines AGENTS.md CLAUDE.md .claude lib/theme
lib/widgets/common/app_shell.dart test/ui_render_test.dart test/ui_render_test.mocks.dart` no da salida). Ningún
paquete nuevo. Ningún servicio doblado cambió de forma: los dobles no se regeneraron.

## Direcciones nuevas
| Dirección | Qué abre | Quién puede |
|---|---|---|
| `#/paquetes/<id>` (`AppRoutes.package(id)`) | El detalle del paquete. Ruta hija de `/`: debajo queda la portada | Cualquiera, con o sin sesión |
| `#/paquetes/<id>/fotos` (`AppRoutes.packagePhotos(id)`) | La página con todas sus fotos. Ruta hija del detalle | Cualquiera |

El `id` solo admite dígitos (`paquetes/:id(\d+)`): `#/paquetes/abc` no tiene ruta y abre la portada. `#/paquetes`
sin `id` tampoco tiene ruta. Un número demasiado largo para ser un `id` se trata como uno que ningún paquete tiene.
`AppRoutes.redirect` no cambia: las dos direcciones no piden nada, igual que su madre (`/`).

## Qué se hizo, mínimo a mínimo
1. **Dirección propia.** La tarjeta navega con `context.go(AppRoutes.package(id), extra: service)`
   (`tourist_card.dart`, `_openDetails`, el único sitio). La tabla lee `extra` comprobando el tipo, sin `as`
   (`_packageIn`). `DetailsViewModel` recibe el `id` y, si se lo dan, el paquete; un paquete con otro `id` no lo
   acepta. Sin paquete pide `GET /servicios/` y busca el `id`. Estados de la página: marcadores de carga;
   `AppErrorState` con el mensaje del servicio y "Reintentar"; `PackageUnavailable` ("Este paquete no está
   disponible." y el botón "Ver todas las experiencias", que lleva a `/`); y con datos. `DetailsScreen` ya no recibe
   el paquete como parámetro obligatorio: `serviceId` es el obligatorio.
2. **Fotos.** `photoLayoutFor(n)` (`details_viewmodel.dart`) dice qué pide el número de fotos: ninguna, de una a
   cuatro, o cinco o más. Desde 600 px, `PhotoMosaic`; con cinco o más lleva el botón "Mostrar todas las fotos", que
   abre `#/paquetes/<id>/fotos`. En teléfono (menos de 600 px), `ImageCarousel`: una foto a la vez, de borde a borde,
   con el contador "2 / 5" y sin avance automático (se fue el `Timer`). Sin fotos, un panel propio
   (`Key('details_no_photos')`), que no es `AppSkeleton`.
3. **Datos.** El nombre (`h1`), la franja de datos (`Key('details_data_strip')`) con el precio (`formatCop`), el
   grupo (`partySizeLabel(partySize)`), la categoría (`categoryLabel`) y la antelación
   (`minLeadDaysLabel(minLeadDays)`); y la descripción (`Key('details_description')`), un `Text` por cada párrafo de
   `descriptionParagraphs(description)`. Un dato que no llegó no se pinta; una descripción vacía no pinta ni su
   título. Nada dice "Máx.".
4. **Reservar.** Desde 900 px, `BookingCard` al lado del texto. Por debajo, `BookingBar` en `AppShell.bottomBar`,
   con el precio y el botón, y las fechas al final de la página. Dentro, `BookingDates` con sus cuatro estados:
   `AppSkeleton` mientras carga; `AppErrorState` con reintento; un `AppNotice` "Próximamente" si la lista llega
   vacía; y `AppCalendar`. "Reservar" (`AppButton.primary`, `Key('booking_submit')`) se habilita con un día elegido
   y **no hace nada:** su acción es `_DetailsScreenState._book`, un método vacío que la fase G rellena.
5. **Enmienda 6.** `wideCardIndexes(count)` (`catalog_screen.dart`) dice qué tarjetas van anchas donde las demás
   van de a dos: la primera siempre, y la última cuando tras la primera queda un número impar. `TouristCard` cambia
   `isLead` por `isWide` y gana `photoAtEnd`: la que cierra lleva el texto a la izquierda y la foto a la derecha.

## Dónde viven las funciones puras
| Función | Archivo | Qué decide | Prueba |
|---|---|---|---|
| `descriptionParagraphs(String)` | `lib/view_models/details_viewmodel.dart` | Cómo se parte la descripción: un párrafo por salto de línea, sin vacíos | `test/details_viewmodel_test.dart` |
| `minLeadDaysLabel(int)` | `lib/utils/labels.dart` | Cómo se dice la antelación: "Mínimo 1 día", "Mínimo 3 días", o nada | `test/details_viewmodel_test.dart` |
| `partySizeLabel(int)` | `lib/utils/labels.dart` | "1 persona", "4 personas", o nada. Era `_peopleLabel`, privada de la tarjeta (residual de E); la tarjeta escribe ahora `'Para $people'` | `test/details_viewmodel_test.dart` |
| `photoLayoutFor(int)` | `lib/view_models/details_viewmodel.dart` | Cuántas fotos piden qué composición | `test/details_viewmodel_test.dart` |
| `wideCardIndexes(int)` | `lib/screens/catalog_screen.dart` | Qué tarjetas del catálogo van anchas | `test/catalog_layout_test.dart` |
| `monthCells(DateTime)` | `lib/widgets/common/app_calendar.dart` | Las 42 casillas de un mes, de domingo a sábado | `test/app_calendar_test.dart` |

## Decisiones de composición, y por qué
**La página**
1. **Escritorio (desde 900 px), de arriba abajo:** el nombre; las fotos; la franja de datos a todo el ancho; y debajo
   dos columnas: la descripción a la izquierda y la tarjeta de reserva a la derecha (384 px: siete días de 48 px y el
   relleno de la tarjeta). Es el orden de la referencia de Airbnb, con la franja en medio. La franja va a todo el
   ancho y no dentro de la columna del texto porque ahí quedaría pegada al precio de la tarjeta, que ya lo dice.
2. **La primera vista a 1280 × 800 termina en la franja de datos:** la tarjeta de reserva empieza en el píxel 778 de
   800 y solo asoma su borde. Lo que se ve sin bajar es el nombre, las fotos (1120 × 480) y los cuatro datos, el
   precio entre ellos. Elegí fotos grandes antes que subir la tarjeta. **Es lo primero que David tiene que juzgar.**
3. **La tarjeta "fija".** Al bajar, cuando el inicio de su columna sale por arriba, la tarjeta se queda 24 px bajo la
   barra hasta que el final de la columna se la lleva. Lo hace un `RenderObject` pequeño
   (`_PinnedInColumn`, al final de `details_screen.dart`) que solo mueve a su hijo al pintar. **Dos límites:** si la
   tarjeta no cabe en la ventana (mide 634 px; hace falta una ventana de 746 px de alto o más) no se sujeta, porque
   su botón quedaría fuera de alcance; y con una descripción corta no tiene recorrido: la columna del texto es más
   baja que la tarjeta (con una descripción de 677 letras en tres párrafos, a 1280 px, 280 px frente a 634).
4. **Bajo la descripción queda hueco a la izquierda,** por lo mismo: la API da un texto de 1000 letras como mucho, y
   la tarjeta con su calendario es más alta. No lo rellené con nada que la API no dé.
5. **Teléfono (menos de 600 px):** el carrusel primero, de borde a borde, en 4:3 (375 × 281); luego el nombre, la
   franja en dos filas de a dos, la descripción y, al final, "Elige una fecha" con el calendario al ancho de la
   página (cada día, 49 × 48 px). La barra inferior (64 px) lleva a la izquierda el precio y, debajo, una línea azul
   que es un enlace a las fechas ("Elige una fecha", o el día elegido, o "Próximamente"), y a la derecha "Reservar".
   Así el botón, que espera una fecha, nunca deja a la persona sin saber de dónde sacarla.
6. **Entre 600 y 899 px:** una sola columna con la barra inferior, como en teléfono, pero con el nombre arriba y el
   mosaico dentro de los márgenes, como en escritorio. La franja va en dos filas de a dos hasta 899 px y en una sola
   desde 900: por debajo, "Metalmecánico" no cabe en un cuarto del ancho.
7. **"Reservar" es el único naranja.** "Mostrar todas las fotos", "Volver al paquete", "Ver todas las experiencias" y
   "Reintentar" son secundarios.

**Las fotos**
8. **El mosaico crece con las fotos** (`PhotoMosaic`, bloque de 7:3; a 1280 px, 1120 × 480): una llena el bloque;
   dos lo parten por la mitad; con tres, cuatro o cinco la primera conserva su mitad y las demás se reparten la
   otra (dos apiladas; una arriba y dos abajo; cuatro en rejilla). Con más de cinco se ven las cinco primeras.
   Separación de 8 px y esquinas de 6 solo por fuera. **Es la desviación de forma de más abajo.**
9. **Cada foto del mosaico, y la foto del carrusel, abre la página de todas las fotos al tocarla,** con cualquier
   número de fotos. El botón "Mostrar todas las fotos" solo sale con cinco o más, que es cuando no caben todas.
10. **El carrusel no lleva velo ni puntos:** el contador ("2 / 5") va abajo a la derecha, en una píldora `forest` con
    letra blanca (13,5:1). Con una sola foto no hay contador. El toque vive dentro de cada página del carrusel, para
    que comparta el gesto con el deslizamiento.
11. **Sin fotos:** un panel `forest` de 200 px de alto con el icono de paisaje y "Este paquete no tiene fotos."
    (blanco sobre `forest`, 13,5:1). Aquí sí lleva texto, a diferencia del panel de `AppPhoto`: el detalle sabe que
    la lista de fotos llegó vacía. En teléfono va de borde a borde; desde 600 px, con las esquinas de una foto.
12. **La página de todas las fotos** (`PhotoGalleryScreen`): dentro del marco, con "Volver al paquete", el nombre y
    cuántas fotos son. Desde 600 px se compone como el catálogo: la primera ancha (16:9; a 1280 px, 1120 × 630), las
    demás de a dos (3:2, 556 × 371) y, si la última queda sola, ancha. En teléfono, una por fila en 3:2. Las fotos
    no se amplían al tocarlas.

**Los datos**
13. **La franja:** cuatro celdas entre dos líneas finas; en cada una, un icono, un rótulo pequeño y el valor en
    negrita: "Precio / $85.000", "Grupo / 4 personas", "Categoría / Agroturismo" y "Antelación / Mínimo 3 días". El
    precio va solo: no dice si es por persona o por el grupo. Un lector de pantalla oye rótulo y valor juntos.
14. **La descripción** va bajo el título "Sobre esta experiencia", con 12 px entre párrafos y un ancho de línea de
    720 px como mucho. El título anterior, "Acerca del recorrido", afirmaba que todo paquete es un recorrido.

**Las fechas**
15. **El calendario** (`AppCalendar`): el mes arriba ("Diciembre de 2026") entre dos flechas, los días de la semana
    ("dom" a "sáb") y siempre seis filas de 48 px, para que no cambie de alto de un mes a otro. **La semana empieza
    en domingo,** como en los calendarios de Colombia. Un día que se puede reservar va en negrita dentro de un
    círculo con borde; el elegido, en un círculo azul (`info`) con letra blanca; los demás, en gris (`disabledText`)
    y sin círculo. La diferencia no es solo de color. No marca el día de hoy.
16. **Se abre en el mes del primer día reservable,** no en el mes en curso: con varios días de antelación, el mes
    en curso podría no tener nada que elegir. Las flechas van del mes de hoy al de hoy más 365 días, que es hasta
    donde responde la API (una sola petición por paquete; el mismo horizonte que usa el catálogo).
17. **Bajo el calendario, una línea:** "Los días resaltados son los que puedes reservar." y, con un día elegido,
    "Fecha elegida: 31 de diciembre de 2026".
18. **"Próximamente"** es un aviso azul claro (`AppNotice`) en el sitio del calendario, con "Por ahora este paquete
    no tiene fechas para reservar."; "Reservar" queda deshabilitado.
19. **Movimiento:** bajar a las fechas desde la barra dura 300 ms (el mismo de "Ver experiencias"). El calendario
    cambia de mes sin animación.

**El catálogo (enmienda 6)**
20. **Desde 900 px,** la tarjeta que cierra es la que abre, en espejo: texto a la izquierda (dos quintos) y foto a
    la derecha (tres quintos, 672 × 448 a 1280 px), con el nombre en `h2` y dos renglones de descripción.
21. **Entre 600 y 899 px, que la enmienda deja al ejecutor: también va ancha,** porque ahí las tarjetas ya van de a
    dos y el hueco es el mismo. Toma la forma que la primera tiene a ese ancho: la foto encima, en 16:9.
22. **En teléfono no cambia nada:** va una por fila y solo la primera es la grande.
23. **La tarjeta se anuncia como botón** a un lector de pantalla (`Semantics(button: true)`, en `tourist_card.dart`):
    cierra el residual que la auditoría de E dejó para esta fase.

## Desviaciones de forma
1. **Criterio (5), "carrusel con menos": con una a cuatro fotos, desde 600 px no hay carrusel.** Hay el mismo
   mosaico con menos piezas (decisión 8): todas las fotos a la vista a la vez, sin tener que pasarlas. Por qué: la
   adenda pide "otra composición digna con una a cuatro", y un carrusel de dos fotos en una pantalla ancha esconde
   la mitad de lo poco que hay. En teléfono sí es un carrusel, con una a cuatro y con cinco o más.
2. **Criterio (5), dónde empieza el mosaico:** el criterio dice "en teléfono, carrusel con contador"; tomé
   "teléfono" como menos de 600 px. Entre 600 y 899 px va el mosaico, no el carrusel.
3. **Criterio (2):** en teléfono el detalle tiene una barra inferior. Es la que pide el mínimo 4 (precio y botón),
   no una barra de destinos; en escritorio no hay ninguna.
4. **Criterio (3):** en el detalle y en la página de fotos, "Experiencias" no despliega categorías: lleva a la
   portada. Es la desviación 2 de la fase E, que ahora se puede ver por primera vez.

## Textos nuevos o cambiados que lee la persona (para confirmar)
| Dónde | Texto |
|---|---|
| Detalle, franja | "Precio", "Grupo", "Categoría", "Antelación" (rótulos) |
| Detalle, franja, grupo | "1 persona", "N personas" |
| Detalle, franja, antelación | "Mínimo 1 día", "Mínimo N días" |
| Detalle, título de la descripción | "Sobre esta experiencia" *(sustituye a "Acerca del recorrido")* |
| Detalle, sin fotos | "Este paquete no tiene fotos." |
| Detalle, mosaico | "Mostrar todas las fotos" |
| Detalle, carrusel | "1 / 5" (el contador) |
| Fotos, para el lector de pantalla | "Foto 2 de 5" |
| Detalle, fechas | "Elige una fecha" (título en la tarjeta y en la página; enlace en la barra inferior) |
| Detalle, fechas | "Los días resaltados son los que puedes reservar." |
| Detalle, fechas | "Fecha elegida: 31 de diciembre de 2026" |
| Detalle, sin fechas | "Próximamente" y "Por ahora este paquete no tiene fechas para reservar." |
| Detalle, tarjeta de reserva | el precio ("$85.000") y "Para N personas" |
| Detalle, botón | "Reservar" *(sustituye a "Reservar ahora" y a "No disponible")* |
| Calendario | "Enero de 2027" (y los otros once meses), "dom", "lun", "mar", "mié", "jue", "vie", "sáb" |
| Calendario, flechas | "Mes anterior", "Mes siguiente" (texto de ayuda) |
| Calendario, cada día, para el lector de pantalla | "15 de enero de 2027" |
| Paquete que no está | "Este paquete no está disponible." y "Ver todas las experiencias" |
| Página de fotos | "Volver al paquete", "1 foto", "N fotos" |

**Dejan de verse:** "Disponible" y "Próximamente" junto a la categoría del detalle (salían de `is_available`),
"Máx. N personas", el precio con "COP" y sin punto, "Acerca del recorrido", "Reservar ahora" y "No disponible".
La flecha "Volver" del detalle se va con su barra: se vuelve con el logotipo, con "Experiencias" o con "atrás".
Los mensajes de error son los que ya tenía el servicio ("No pudimos cargar los paquetes.", "No pudimos cargar las
fechas disponibles.") y "Reintentar", el del componente. "Para N personas" de la tarjeta del catálogo no cambia.

## Criterio de aceptación de la fase (salida real, sobre `7e96c69`)
```
comprobación de interfaz, sobre details_screen.dart, photo_gallery_screen.dart, catalog_screen.dart,
booking_card.dart, image_carousel.dart, photo_mosaic.dart, package_unavailable.dart y tourist_card.dart
  (1) colores, tamaños, radios, botones, sombras, degradados...   -> 0 líneas
  (2) EdgeInsets y SizedBox con números                           -> 0 líneas
  (3) iconos que no son _outlined                                 -> 0 líneas
la misma, sobre lib/widgets/common/app_calendar.dart (el plan no la pide ahí)
  (1) -> 0 líneas (un Colors.transparent)   (2) -> 0 líneas   (3) -> 0 líneas
grep -rnE 'toStringAsFixed|isAvailable|AvailabilityLabel' lib/screens lib/widgets        -> 0 líneas
grep -rn 'Mostrar todas las fotos' lib | wc -l                                           -> 1
grep -rn 'Future.delayed' lib/view_models/details_viewmodel.dart                         -> 0 líneas
grep -c 'MaterialPageRoute(' lib/widgets/catalog/tourist_card.dart                       -> 0
grep -rn 'minLeadDays' lib/screens/details_screen.dart lib/view_models/details_viewmodel.dart \
     lib/widgets/catalog lib/utils/labels.dart | wc -l                                   -> 3
grep -rn 'MaterialPageRoute(' lib | wc -l                                                -> 5 (eran 6)
grep -rn 'bottomBar' lib            -> app_shell.dart (3 líneas) y details_screen.dart:142, que lo usa
grep -rnE 'import .*(screens|widgets)/|BuildContext|Navigator\.|go_router' lib/view_models | wc -l  -> 0
grep -rnE 'package:http/|abstractions/' lib/screens lib/widgets lib/view_models | wc -l             -> 0
grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l                               -> 19 (eran 14)
grep -c '^version: 0.2.0+1' pubspec.yaml                                                 -> 1
```
Las pruebas de los párrafos y de la antelación existen y pasan. El mensaje del commit es el del plan, letra a letra,
más la línea `Co-Authored-By` (`diff` entre `plan.md:847-859` y `git log -1 --format=%B 7e96c69`: solo esa línea).

Para que el primer `grep` dé 0, el método del ViewModel que dice si un día se puede reservar se llama `isBookable`
y no `isAvailable`.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (186 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Corrida dos veces, antes del commit y otra vez sobre `7e96c69` con el árbol limpio: la misma salida. Sobre los 16
archivos Dart tocados que existen: `dart format --output=none --set-exit-if-changed` da "Formatted 16 files (0
changed)", código 0; `flutter analyze` da "No issues found!", código 0. Además, `flutter build web
--no-web-resources-cdn` termina bien ("✓ Built build\web"); el criterio no lo pide.

## Pruebas (135 de antes y 51 nuevas; ninguna borrada ni editada)
- **`test/details_viewmodel_test.dart` (29, nuevo),** con `MockCatalogService` (el doble generado):
  - *por dirección (5):* el `id` está; no está (y no se piden fechas); el catálogo llega vacío; la API falla (el
    mensaje, deja de cargar y no dice "no disponible"); y el reintento trae el paquete y sus fechas.
  - *desde una tarjeta (2):* con el paquete en memoria no pide el catálogo; un paquete con otro `id` no se acepta.
  - *disponibilidad (5):* se pide de hoy a hoy más 365; con fechas (ordenadas); vacía ("Próximamente"); con fallo; y
    el reintento.
  - *elegir un día (4):* uno ofrecido se guarda y avisa una vez; uno que no está no cambia nada (con y sin día
    elegido antes); volver a pedir las fechas olvida el elegido.
  - *funciones puras (13):* las fotos con 0, 1, 4, 5 y 10; los párrafos (dos, con renglones vacíos, sin saltos y
    vacía); la antelación (singular, plural y menor que 1); y las personas (singular, plural y sin número).
- **`test/catalog_layout_test.dart` (7, nuevo):** `wideCardIndexes` con 0, 1, 2, 3, 4, 6 y 7 paquetes.
- **`test/app_router_test.dart` (20 → 26):** `/paquetes/8` y `/paquetes/8/fotos` no piden sesión y tienen ruta;
  `/paquetes/abc`, `/paquetes/8a`, `/paquetes/abc/fotos` y `/paquetes` no tienen ruta; `AppRoutes.package` y
  `packagePhotos` escriben la dirección.
- **`test/app_calendar_test.dart` (9, nuevo; no está en la lista del plan):** `monthCells` (un mes que empieza en
  domingo, uno que empieza en sábado, febrero bisiesto y no, y siempre 42 casillas) y, con el componente montado
  con el tema: tocar un día que se puede elegir lo entrega; tocar uno que no, nada; se abre en el mes pedido; avanza
  y se detiene en el mes del último día; no retrocede del primero. Lo añadí porque elegir el día equivocado es el
  error que cuesta dinero al reservar, y porque la fase K reutiliza el componente.
- *Tampoco están en la lista del plan:* el catálogo vacío, el paquete con otro `id`, el rango pedido, los dos
  reintentos, que elegir avisa una vez, que recargar olvida el día, y `partySizeLabel`.
- **Comprobado que pueden fallar** (seis cambios hechos a mano y deshechos; los tres archivos quedaron como
  estaban): con `isOdd` en `wideCardIndexes` fallan 5; sin filtrar párrafos vacíos, 2; sin comprobar que el día está
  ofrecido, 2; sin marcar "no disponible", 2; con la semana empezando en lunes, 2; con todos los días habilitados, 1.
- `flutter-test-sanitizer`, como checklist: dobles generados (1); se dobla el servicio y el ViewModel es el real
  (2, 3); por cada camino feliz, un fallo y un borde (4); el calendario se monta con `MaterialApp` y el tema real
  (5); se busca por `Key` y por tipo, y los únicos textos afirmados son los que producen las funciones de texto y el
  mensaje que lanza el doble (6); sin esperas a ciegas (7); `packageWith` se toma de `catalog_viewmodel_test.dart`
  con `show` (8); nombres que dicen el caso (9); ninguna prueba que no pueda fallar (10). No reescribí ninguna
  prueba existente.

**Ninguna prueba del repositorio monta el detalle ni el enrutador.** El plan no lo pide en F (`AGENTS.md` §6: la
prueba de pantalla de reservar llega en G).

## Comprobaciones añadidas (no quedan en el repositorio)
Carpeta temporal, que se puede perder:
`C:\Users\dalde\AppData\Local\Temp\claude\s\420740728660\scratchpad\fe29-F-probe\`. `f_probe_test.dart` monta
`EcoturApp` entera con dobles y las fuentes del repositorio; se corre desde el repositorio con `flutter test
<ruta>`, sin copiar nada dentro. Nueve casos, los nueve en verde y sin ninguna excepción de desborde (salida en
`run3.txt`):
- **F1,** a 1280 × 800: tocar una tarjeta deja la dirección en `/paquetes/1` sin volver a pedir el catálogo; el
  calendario se abre en el mes del primer día reservable; "Reservar" está deshabilitado y elegir un día lo
  habilita; "Mostrar todas las fotos" lleva a `/paquetes/1/fotos`; "Volver al paquete" vuelve a `/paquetes/1`
  **con el día elegido todavía puesto** y sin otra petición del catálogo.
- **F2,** el detalle abierto por su dirección con 0, 1, 2, 3, 4, 5 y 10 fotos, en 13 tamaños de ventana (de
  320 × 568 a 1920 × 1080): carrusel hasta 599 px y mosaico desde 600; contador solo con más de una foto; el botón
  de todas las fotos solo con 5 o más; barra inferior hasta 899 px y tarjeta desde 900. Mosaico: 552 × 237 a 600 px,
  720 × 309 a 768, 852 × 365 a 900 y 1120 × 480 desde 1168.
- **F3,** `/paquetes/999999` pinta "no disponible", sin barra inferior y sin pedir fechas, y su botón lleva a `/`;
  `/paquetes/abc` abre la portada; un número de 26 cifras pinta "no disponible"; `/paquetes/999999/fotos`, también;
  con la API fallando, el error, y "Reintentar" trae el paquete.
- **F4,** las fechas a 375 y a 1280 px: "Próximamente" sin calendario y con "Reservar" deshabilitado; el error y su
  reintento. En teléfono: la barra mide 64 px, su zona de las fechas 215 × 48 y el botón 116 × 48; tocarla sube el
  calendario a la vista; cada día mide 49 × 48; el contador pasa de "1 / 5" a "2 / 5" al deslizar; tocar la foto
  lleva a `/paquetes/1/fotos`.
- **F5,** la tarjeta fija, con una descripción de 1540 px de alto: a 1280 × 900 se queda en el píxel 112 (24 bajo la
  barra) mientras el texto pasa, y al final sube con su columna; un día tocado mientras está sujeta se elige. A
  1280 × 600 no se sujeta (no cabe).
- **F6,** el catálogo con 1, 2, 3, 4, 6 y 7 paquetes a 375, 768 y 1280 px: a 1280 y a 768, con 2, 4 y 6 la última
  mide 1120 (o 720) y lleva `photoAtEnd`; con 1, 3 y 7, solo la primera es ancha; a 375, solo la primera. A 1280 px
  la foto de la última va de 528 a 1200 px (a la derecha).
- **F7,** la página de fotos con 0, 1, 2, 5, 6 y 10 fotos a 375, 768 y 1280 px.
- **F8,** con el catálogo sin responder, el detalle pinta sus marcadores y no lanza.
- **F9, 22 imágenes del motor de pruebas** (`shots\`), con las fuentes reales. **No son lo que se ve en un
  navegador:** es otro motor y las fotos de red no cargan, así que todas las fotos salen como el panel verde "sin
  foto". Sirvieron para corregir tres cosas antes del commit (el nombre sobre el mosaico entre 600 y 899 px, la
  franja de a dos a ese ancho y la proporción de las fotos de la página de fotos en teléfono).

## Qué mirar a mano (parada visual)
Ningún agente vio estas pantallas en el navegador de David, **ni una sola foto real en el mosaico, en el carrusel o
en la página de fotos.** Con el cliente y el backend locales (cliente en el puerto 3000; reinícialo si estaba
encendido antes de `7e96c69`), en Chrome, a **375 px** y a **1280 px**. Paquetes de la demostración, ids 83 a 88,
con cinco fotos; los de prueba anteriores, con una o ninguna. **Para ver dos, tres o cuatro fotos hace falta un
paquete que las tenga:** no sé si hay alguno en tu backend local. En todo: ningún desborde, nada pasa de 1120 px,
un solo botón naranja, ningún texto cortado y ningún control que no lleve a algo (salvo "Reservar", hasta G).

| Pantalla | Estado | Teléfono (375 px) | Escritorio (1280 px) |
|---|---|---|---|
| Detalle | Cinco fotos o más (ids 83 a 88) | El carrusel arriba, de borde a borde, con "1 / 5" abajo a la derecha; al deslizar cambia la foto y el contador; no avanza solo. Tocar la foto abre la página de fotos | El nombre y, debajo, el mosaico: una foto grande a la izquierda y cuatro a la derecha, con 8 px entre ellas y las esquinas redondeadas solo por fuera; abajo a la derecha, el botón blanco "Mostrar todas las fotos". **¿Los recortes de las fotos quedan bien?** Cada foto lleva tinta encima: mira si reacciona bien bajo el puntero; se puede pulsar |
| Detalle | Primera vista (decisión 2) | Carrusel, nombre, la franja y el principio de la descripción; abajo, la barra con el precio y "Reservar" | **A 1280 × 800 la tarjeta de reserva no se ve sin bajar:** solo asoma su borde. Se ven el nombre, las fotos y la franja con el precio. **¿Te vale, o prefieres las fotos más bajas para que asome el precio de la tarjeta?** (es una constante, `PhotoMosaic._aspectRatio`) |
| Detalle | De una a cuatro fotos (desviación 1) | El mismo carrusel; con una sola foto, sin contador | Con una, la foto llena el bloque (1120 × 480, apaisada). Con dos, dos mitades. Con tres, una mitad y dos apiladas. Con cuatro, una mitad, una arriba y dos abajo. Sin el botón "Mostrar todas las fotos"; cada foto abre la página de fotos. **¿Vale esta composición en lugar del carrusel?** |
| Detalle | Sin fotos | Un panel verde oscuro de borde a borde, con el icono de paisaje y "Este paquete no tiene fotos."; no se mueve, no es el bloque gris | El mismo panel, de 200 px de alto, con esquinas, bajo el nombre |
| Detalle | La franja de datos | Dos filas de a dos, entre dos líneas finas: "Precio", "Grupo", "Categoría" y "Antelación", cada uno con su icono y su valor en negrita. **¿Se entienden "Grupo: 4 personas" y "Antelación: Mínimo 3 días"?** | Los cuatro en una fila, a todo el ancho |
| Detalle | Un paquete al que le falte un dato | La celda no sale; las demás se quedan en su sitio | Lo mismo: tres celdas más anchas |
| Detalle | Una descripción con saltos de línea | Un párrafo por salto, con aire entre ellos, bajo "Sobre esta experiencia"; ningún renglón vacío de más | Lo mismo, en la columna de la izquierda (688 px) |
| Detalle | Una descripción larga (hasta 1000 letras) | Entera | Entera. **Debajo queda hueco a la izquierda,** porque la tarjeta es más alta (decisión 4). ¿Molesta? |
| Detalle | La tarjeta de reserva | — | A la derecha: el precio grande, "Para N personas", una línea, "Elige una fecha", el calendario, la línea de ayuda y "Reservar" gris. **Al bajar, con una ventana de 746 px de alto o más y una descripción larga, la tarjeta se queda bajo la barra mientras el texto pasa.** Con las descripciones de hoy casi no tiene recorrido |
| Detalle | La barra inferior | Fija abajo: el precio y, debajo, "Elige una fecha" en azul; a la derecha, "Reservar" gris. Tocar la parte izquierda baja hasta el calendario | No hay barra inferior |
| Fechas | Con días disponibles | El calendario cabe (cada día, 49 × 48 px) y se toca bien; se abre en el mes del primer día que se puede reservar; los días reservables, en negrita dentro de un círculo; los demás, en gris. **¿Se distinguen de un vistazo?** La semana empieza en domingo. **¿Te vale?** | Lo mismo, dentro de la tarjeta (cada día, 48 × 48) |
| Fechas | Elegir un día | El día queda en un círculo azul; bajo el calendario, "Fecha elegida: …"; en la barra, la fecha en lugar de "Elige una fecha"; **"Reservar" pasa a naranja y al pulsarlo no ocurre nada** (lo pone G) | Lo mismo, en la tarjeta. Tocar un día gris no hace nada |
| Fechas | Cambiar de mes | Las flechas pasan de mes; la de la izquierda está apagada en el mes de hoy y la de la derecha, doce meses después. El calendario no cambia de alto | Lo mismo |
| Fechas | Carga (red lenta en DevTools) | Un bloque gris con brillo en el sitio del calendario | Lo mismo |
| Fechas | Error (cortar la red tras cargar la portada, y abrir un paquete) | "No pudimos cargar las fechas disponibles." y "Reintentar" bajo "Elige una fecha"; el resto de la página se ve | Lo mismo, dentro de la tarjeta |
| Fechas | Sin ningún día ("Próximamente": un paquete "En fechas" con las franjas ya pasadas) | Un aviso azul claro, "Próximamente" y "Por ahora este paquete no tiene fechas para reservar."; en la barra, "Próximamente"; "Reservar" gris | El aviso dentro de la tarjeta, sin calendario |
| Todas las fotos | Desde "Mostrar todas las fotos" o tocando una foto | "Volver al paquete", el nombre, "5 fotos" y las fotos, una por fila; se recorren bajando; "Volver al paquete" vuelve | La primera, ancha (1120 × 630); las demás de a dos; con seis, la última ancha. **Al volver, el día que habías elegido sigue elegido** |
| Dirección | Recargar | Recargar en `#/paquetes/83` vuelve al mismo paquete (mientras vuelve a pedirlo pinta sus marcadores de carga) | Lo mismo. Recargar en `#/paquetes/83/fotos` vuelve a las fotos |
| Dirección | Un `id` que no existe | `#/paquetes/999999`: un icono, "Este paquete no está disponible." y "Ver todas las experiencias", que lleva a la portada; sin barra inferior | Lo mismo. `#/paquetes/abc` abre la portada |
| Dirección | "Atrás" y "adelante" del navegador | — | Van y vuelven entre la portada, el paquete y sus fotos. **No lo pude probar: no hay navegador en las pruebas.** Al volver a la portada, mira si conserva la categoría elegida y dónde estabas |
| Dirección | Con la API apagada | Abrir `#/paquetes/83`: "No pudimos cargar los paquetes." y "Reintentar"; al encenderla, "Reintentar" trae el paquete | Lo mismo |
| Marco | En el detalle | Logotipo, "Experiencias" (que aquí lleva a la portada, sin desplegar: desviación 4) y la cuenta | Lo mismo |
| Catálogo | Los seis de la demostración | Sin cambios: una por fila | Uno ancho, dos, dos y **el último ancho, con el texto a la izquierda y la foto a la derecha** |
| Catálogo | Una categoría con cuatro paquetes ("Recreacional") | Sin cambios | Uno ancho, dos y el último ancho, con la foto a la derecha |
| Catálogo | Una categoría con tres o con un número impar | Sin cambios | No cambia: el ancho y filas de a dos completas |
| Catálogo | Tocar una tarjeta | Abre el detalle nuevo y la dirección pasa a `#/paquetes/<id>` | Lo mismo |

Fuera de los dos anchos del plan, por si David quiere mirarlo: **entre 600 y 899 px** el detalle va en una columna,
con el nombre, el mosaico (a 768 px, 720 × 309), la franja de a dos y la barra inferior, y en el catálogo la última
tarjeta sola también va ancha, con la foto encima; **a 320 px** cada día del calendario mide 41 px de ancho, por
debajo de los 48; **a 1280 × 600** la tarjeta de reserva no se sujeta.

## Residuales y dudas
- **"Reservar" se habilita y no hace nada** hasta la fase G. Lo dice el plan.
- **Ningún agente vio una foto real.** El recorte de las fotos en el mosaico (7:3 en total; cada pieza con su
  propia proporción), en el carrusel (4:3) y en la página de fotos (16:9 y 3:2) solo se juzga en la parada.
- **"Atrás" y "adelante" del navegador no se probaron** (no hay navegador en el motor de pruebas).
- **Con "reducir movimiento", en Chrome la bajada a las fechas sigue animada:** es el residual de E2, que David
  aceptó (enmienda 6). El código lo pregunta (`MediaQuery.disableAnimationsOf`).
- **Abrir un paquete por su dirección pide el catálogo dos veces,** una la portada que queda debajo y otra el
  detalle (y tres con la página de fotos), más la disponibilidad de cada paquete, que pide la portada. Lo prevé el
  ADR-0005. Desde una tarjeta no se repite ninguna.
- **Los nombres de los meses están dos veces:** en `lib/utils/date_formatter.dart` (privados, en minúscula) y en
  `app_calendar.dart`. `date_formatter.dart` no es de esta fase. Destino: que exponga el mes con su año, en una
  fase que lo tenga en su lista (K reutiliza el calendario), o fila nueva, baja.
- **La regla "la primera ancha, las demás de a dos, la última sola ancha" está en dos sitios:**
  `wideCardIndexes` (catálogo) y `_photoRows` (página de fotos, privada). Una devuelve posiciones y la otra filas.
  Si se quiere una sola, es una función compartida en `lib/utils/`, que no es de esta fase.
- **`DetailsViewModel` toma el horizonte de 365 días de `CatalogViewModel.availabilityHorizonDays`:** un ViewModel
  importa a otro por una constante. Su sitio natural es `CatalogService`, que no es de esta fase.
- **La página de fotos usa `DetailsViewModel`** solo para traer el paquete (`loadPackage`); no pide fechas.
- **`_PinnedInColumn` es un `RenderObject` propio,** la pieza menos corriente de la fase (unas 70 líneas al final de
  `details_screen.dart`). Con widgets corrientes no hallé cómo sujetar la tarjeta dentro de su columna sin que
  después tapara el pie. Si David prefiere una tarjeta que simplemente esté al lado, sin sujetarse, se quita entero
  y la página no cambia en nada más.
- **El mensaje al abrir un paquete con la API caída es el del catálogo** ("No pudimos cargar los paquetes."), porque
  es lo que se pide.
- **La skill `design-system` dice** que las fotografías llevan "un velo de `forest` de abajo hacia arriba": el
  carrusel ya no lo lleva (no hay texto sobre la foto, solo el contador en su píldora). `photoVeil` solo lo usa
  ya el inicio de sesión. No se añadió ningún valor al tema. Destino: David, con el Residual 12 del plan.
- **Para la fase G:** "Reservar" está en dos sitios, `BookingCard` y `BookingBar` (los dos con
  `Key('booking_submit')`, nunca a la vez), y los dos llaman a `_DetailsScreenState._book`; el día elegido es
  `DetailsViewModel.selectedDay`. Si la reserva pasa a ser ruta hija del detalle, la página del detalle conserva su
  estado mientras tanto (visto con la página de fotos).
- **Para la fase K:** `AppCalendar` recibe `firstDay`, `lastDay`, `isDayEnabled`, `selectedDay`, `initialMonth` y
  `onDaySelected`; no sabe nada de paquetes.
- **Línea base para la fase G:** formato 0, análisis 0, 186 pruebas.
