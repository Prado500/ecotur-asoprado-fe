# Handoff — FE-29, fase F3: las dos páginas del paquete y el visor de fotos

**Estado: COMPLETA** · **Commits:** `2cd436b` (la fase) y `b5b92e1` (el cierre) · **Fecha:** 2026-12-28 · **Parada visual: sí, sin hacer**

**Lo primero que hay que leer ahora: "Cierre de la fase", al final de este documento.** Todo lo que va desde aquí
hasta el anexo es el handoff de la pasada parcial, tal como se escribió sobre `2cd436b`: se conserva sin tocar, y
donde dice que el pie lanza o que falta `test/package_addresses_test.dart`, eso ya no es así desde `b5b92e1`.

## Por qué se detuvo
**Hallazgo bloqueante, de la fase F2: el pie lanza una excepción cada vez que una página del marco se monta por
primera vez debajo de otra.** Es lo que pasa al abrir o recargar por su dirección un paquete, sus fotos o el visor.

- **Qué exige el plan.** `test/package_addresses_test.dart`, las pruebas 21 a 24: montan `EcoturApp` por una
  dirección (`/paquetes/1`, `/paquetes/1/fotos`, `/paquetes/1/fotos/2` y `/paquetes/1/fotos/9`). Y dice: "Si no se
  puede, el ejecutor se detiene y lo dice; no la sustituye por otra" (`plan.md:1490-1493`).
- **Qué pasa.** Las cuatro fallan en el primer cuadro, antes de llegar a nada de F3:
  ```
  RenderBox was not laid out: RenderFractionalTranslation#… NEEDS-LAYOUT NEEDS-PAINT
  #2  RenderBox.size (rendering/box.dart:2251)
  #3  RenderFractionalTranslation.applyPaintTransform (rendering/proxy_box.dart:3072)
  #4  RenderObject.getTransformTo (rendering/object.dart:3586)
  #5  _SelectionContainerState.getTransformTo (widgets/selection_container.dart:208)
  #6  MultiSelectableSelectionContainerDelegate._compareScreenOrder (widgets/selectable_region.dart:2549)
  #11 MultiSelectableSelectionContainerDelegate._flushAdditions (widgets/selectable_region.dart:2446)
  #13 MultiSelectableSelectionContainerDelegate._scheduleSelectableUpdate.runScheduledTask
  ```
- **La causa, leída en el SDK local (Flutter 3.38.9).** El pie envuelve los cinco datos de contacto en un
  `SelectionArea` (`lib/widgets/common/app_footer.dart:65-83`, de F2). Al montarse, `SelectionArea` ordena sus textos
  por su posición en la pantalla (`_flushAdditions`, que llama a `getTransformTo`), y eso pide el tamaño de todo lo
  que tiene por encima. Una página que se monta ya tapada por otra no se ha medido nunca: `RenderBox.size` lanza.
  Una dirección hija deja montadas a sus madres (ADR-0005, punto 4), así que abrir `/paquetes/1` monta la portada,
  tapada desde el primer cuadro, con su pie.
- **No es de F3: reproducido sin nada de F3.** Con una copia de `7b05bc8` (el commit anterior a esta fase) fuera del
  repositorio, y dobles en lugar de la red, abrir `/paquetes/1` y `/paquetes/1/fotos` lanza lo mismo; abrir `/` no.
  Con una copia de `8246976` (antes de F2), las mismas cuatro aperturas no lanzan nada. Salidas: `head-probe.txt` y
  `preF2-probe.txt` (carpeta de "Comprobaciones añadidas").
- **Tampoco es solo de las pruebas: tiene una consecuencia para la persona, medida en el motor de pruebas sobre
  `7b05bc8`.** Abriendo en `/`, arrastrar el ratón sobre el correo del pie y pulsar Ctrl+C copia
  "asoprado2008@yahoo.es". Abriendo en `/paquetes/1` y volviendo a la portada, el mismo gesto no copia nada
  (`head-selection.txt`). En un navegador nadie lo ha visto.
- **Cuándo pasa.** Siempre que una página con el marco se monta por primera vez debajo de otra: al abrir o recargar
  por su dirección un paquete (la portada queda debajo), sus fotos (la portada y el paquete) o el visor (las tres);
  y también al navegar a una dirección cuyas madres no estaban montadas (medido: de `/paquetes/2` a
  `/paquetes/2/fotos/1` con `go`). Navegando paso a paso (portada, paquete, fotos, visor) no pasa: cada página se
  midió cuando estaba arriba. La auditoría de F2 no lo vio porque llegó al paquete navegando desde la portada.
- **Por qué no lo arreglé.** El arreglo está en `lib/widgets/common/app_footer.dart`. El plan lo nombra entre lo
  que F3 no toca (`plan.md:1458-1461`), y mi protocolo dice que tocar un archivo de otra fase es un hallazgo y que
  me detenga si bloquea.
- **Lo que sí comprobé, para que se sepa que F3 no tiene otro problema detrás.** En una copia fuera del
  repositorio, con el código de F3 y **quitando solo el `SelectionArea` del pie**, las cuatro pruebas pasan
  (`wt-addr-nosel2.txt`). Con el pie del repositorio, fallan las cuatro. La prueba está escrita y va entera en el
  anexo de este documento; no está en el commit, porque con ella la compuerta sale en rojo.
- **Qué hace falta para cerrar F3.** (1) Que David decida quién arregla el pie y cómo: es un cambio en un archivo
  de F2. (2) Añadir `test/package_addresses_test.dart` (el del anexo) y volver a correr la compuerta. (3) La parada
  visual. No propongo el arreglo: probé en la copia el más simple (cada dato como `SelectableText`, sin
  `SelectionArea`) y cambia el alto del pie (desborda 21 px a 1280 px), así que no es una línea.

**Segundo obstáculo, este sí de las pruebas y con salida dentro de F3.** En una prueba de widget todas las fotos
de red fallan (el motor responde 400). Una foto de una página tapada no tiene quien la escuche (`Image` deja de
escuchar con `TickerMode` apagado, `widgets/image.dart:1126-1129`), y su fallo llega al motor de pruebas como un
error. Con el visor arriba, las cinco fotos de la página de fotos, debajo, lo provocan. La prueba del anexo deja
pasar ese error y solo ese (`NetworkImageLoadException`), y lo dice en un comentario. Es una decisión mía que el
plan no trae: queda para que David o el auditor la juzguen cuando la prueba entre.

## Arranque
- `git status --short`: solo ` M docs/deuda/FE-29/gaps.md`, el bloque de la auditoría de F2, que no es mío y no
  toqué. `HEAD` en `7b05bc8`; `current_target` en `Fase_F3`.
- `git fetch origin` terminó bien (código 0). `origin/develop` y el `merge-base` con `HEAD` son `5eaae73`, igual
  que `Base develop` en `verificacion.md:330`.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código de salida 0): formato 0, análisis 0, 203 pruebas.
  Es la línea base que dejó la fase F2.
- Leídos: `AGENTS.md`; el plan (resumen, decisiones bloqueadas, criterios, "Lo que David confirma al aprobar",
  contrato, análisis del redactor, regla de alcance, las fases A a F3, "Verificación final", "Revisión visual",
  "Residuales", "Referencias" y "Enmiendas aprobadas" entera: la 7 cambia la propuesta (m)); `progress.json`;
  `verificacion.md` (línea base, el punto 6 de la primera adenda y el punto 12 de la segunda, apartados A a E);
  ADR-0007 y ADR-0008; `handoff-F.md` y `handoff-F2.md`; los bloques "Auditoría Fase F" y "Auditoría Fase F2" de
  `gaps.md`; y las skills `design-system` y `flutter-test-sanitizer`.

## Qué se leyó para las API
Context7 no se consultó: el plan ya dice que no sirve la documentación de `go_router` 17.5.0 ni sabe si su página
de Flutter es la de la 3.38.9. Cada cosa, leída en la caché local y en el SDK local:
- **`go_router` 17.5.0** (`%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\go_router-17.5.0`):
  `lib/src/information_provider.dart:108-135` (con `neglect`, la dirección se sustituye: `replace: true`; con una
  navegación corriente, `replace: false`); `doc/navigation.md:52-62` (`Router.neglect(context, () =>
  context.go(...))`); `lib/src/match.dart:210-272` (la clave de la página sale del patrón de la ruta).
- **Flutter 3.38.9** (`packages/flutter/lib/src/`): `widgets/router.dart:545-574` (`Router.neglect`);
  `widgets/selectable_region.dart:2410-2450` y `:2549`, `widgets/selection_container.dart:205-209` y
  `rendering/box.dart:2250-2251` (la causa del hallazgo); `widgets/image.dart:1126-1129` (el segundo obstáculo).
- **`flutter_test`:** `lib/src/window.dart:462-469` (`defaultRouteNameTestValue`) y `lib/src/binding.dart:877-880`
  y `:1209` (el motor repone `FlutterError.onError` al acabar cada prueba).
- **`http` 1.6.0:** `lib/src/client.dart:42`, `:167` y `:228` (`runWithClient` guarda la red doblada en la zona;
  `Client()` la toma de ahí).
- `Future.whenComplete`: si su función devuelve un `Future`, espera a que termine. Me costó una prueba colgada:
  ver "Pruebas".

El análisis no da ningún `deprecated_member_use`.

## Archivos tocados (13) frente a los que prevé el plan (14, hasta 17)
`git show --stat 2cd436b`:
```
 lib/app_router.dart                     |  57 +++++-
 lib/screens/details_screen.dart         | 198 ++++++++++++++++---
 lib/screens/photo_gallery_screen.dart   |  79 +++++---
 lib/screens/photo_viewer_screen.dart    | 196 +++++++++++++++++++
 lib/services/catalog_service.dart       |  66 ++++++-
 lib/theme/app_colors.dart               |  17 ++
 lib/view_models/details_viewmodel.dart  |  56 ++++++
 lib/widgets/catalog/photo_viewer.dart   | 334 ++++++++++++++++++++++++++++++++
 lib/widgets/common/app_back_button.dart |  24 ++-
 test/app_router_test.dart               |  21 ++
 test/catalog_service_test.dart          | 253 ++++++++++++++++++++++++
 test/details_viewmodel_test.dart        |  83 ++++++++
 test/photo_viewer_test.dart             | 126 ++++++++++++
 13 files changed, 1446 insertions(+), 64 deletions(-)
```

| Qué | Archivos | En el plan |
|---|---|---|
| Nombrados por la fase, hechos (13) | Los nueve de `lib/` y `test/details_viewmodel_test.dart`, `test/app_router_test.dart`, `test/photo_viewer_test.dart` (nuevo) y `test/catalog_service_test.dart` (nuevo) | Sí, uno a uno |
| **Nombrado por la fase, sin hacer (1)** | `test/package_addresses_test.dart` | Sí. **Es lo que falta** |
| Opcionales de la fase (0 de 3) | No se tocaron `lib/theme/app_text_style.dart` ni `lib/theme/app_dimens.dart`, y "qué incluye" no tiene archivo propio: son dos widgets privados de `details_screen.dart` | — |

`git diff --stat 2cd436b~1 2cd436b --` sobre la lista del criterio (`lib/main.dart`, lo de F2, `AppShell`,
`ShellViewModel`, `tourist_card.dart`, `booking_card.dart`, `image_carousel.dart`, `photo_mosaic.dart`,
`app_calendar.dart`, la administración, `lib/models`, `lib/abstractions`, `pubspec.yaml`, `pubspec.lock` y las
pruebas de `ui_render` y de `api_client` con sus dobles) no da salida; y además sobre `android linux macos windows
ios web tool .azure-pipelines AGENTS.md CLAUDE.md .claude`, tampoco. Ningún paquete nuevo; ningún doble regenerado.
`docs/deuda/FE-29/gaps.md` sigue modificado y sin commitear, como estaba al empezar.

## Direcciones nuevas
| Dirección | Qué abre | Quién puede |
|---|---|---|
| `#/paquetes/<id>/fotos/<n>` (`AppRoutes.packagePhoto(id, n)`) | El visor, en la foto `n`. Ruta hija de la página de fotos: debajo quedan las fotos, el paquete y la portada | Cualquiera, con o sin sesión |

`n` cuenta desde 1, como el contador. Solo admite dígitos (`:foto(\d+)`; el nombre del parámetro,
`AppRoutes.photoNumberParameter`): `#/paquetes/8/fotos/abc`, `#/paquetes/8/fotos/3/x` y `#/paquetes/abc/fotos/3`
no tienen ruta y abren la portada. Un número demasiado largo es uno que ninguna foto tiene. `AppRoutes.redirect` no
cambia. La página lleva `ValueKey<int>(id)`: el número de foto no entra en la clave.

## Qué se hizo, mínimo a mínimo
1. **La flecha de volver.** `AppBackButton` gana `onPressed`, opcional (sin él hace lo de antes, `Navigator.maybePop`;
   las seis pantallas viejas no cambian), y `overPhoto` (ver "Desviaciones respecto del plan"). En el detalle,
   `Key('details_back')`, lleva a `/` con `context.go`; en las fotos, `Key('gallery_back')`, lleva al paquete con
   el paquete en `extra`, y **sustituye al botón "Volver al paquete"**. Está en los cuatro estados de cada página
   (cargando, error, paquete que no está y con datos).
2. **La página de fotos pierde el rótulo.** Se van `_photoCountLabel` y su texto. "Foto 2 de 5", para el lector de
   pantalla, se queda.
3. **El visor.**
   - `PhotoViewer` (`lib/widgets/catalog/photo_viewer.dart`): recibe `photoUrls`, `index`, `onIndexChanged` y
     `onClose`. No importa `go_router` ni sabe de paquetes. No cambia de foto por su cuenta: avisa, y enseña la
     nueva cuando le llega el `index` nuevo. Lleva un `PageView` (el dedo, y también el ratón arrastrando) y
     `AppPhoto` con `BoxFit.contain`.
   - `PhotoViewerFrame` (mismo archivo): el fondo negro, "Cerrar" con su equis arriba a la izquierda, el contador
     centrado y Escape. Lo usan `PhotoViewer` y los tres estados sin foto de la pantalla, para que cerrar funcione
     igual en todos. Las teclas se atienden con `CallbackShortcuts`, y el marco toma el foco al montarse
     (`Focus(autofocus: true)`): no hace falta pulsar antes dentro.
   - `PhotoViewerScreen` (`lib/screens/photo_viewer_screen.dart`): sin `AppShell`. Usa `DetailsViewModel`
     (`loadPackage`), no un ViewModel nuevo. Estados: cargando (un `AppSkeleton`; "Cerrar" ya funciona), error
     con "Reintentar", `Key('viewer_no_photo')` y la foto.
   - **Cambiar de foto** navega con `context.go` a la dirección de la otra foto **dentro de `Router.neglect`**
     (enmienda 7 y ADR-0008): es la única línea de `lib/` que lo nombra (`photo_viewer_screen.dart:87`). **Cerrar**
     lleva a `AppRoutes.packagePhotos(id)` con `context.go`.
   - **Abrirlo:** cada foto de la página de fotos es ahora un `InkWell` sobre la foto, que navega con `context.go`
     a su dirección con el paquete en `extra`. El mosaico y el carrusel del detalle siguen abriendo la página de
     fotos.
   - **Qué foto es un número** lo decide `photoIndexFor(photoNumber, photoCount)`, en `details_viewmodel.dart`.
4. **"Qué incluye".** `descriptionParts(description)`, en `details_viewmodel.dart`, devuelve los párrafos y las
   etiquetas; `descriptionParagraphs` no cambia y sus cuatro pruebas tampoco. El bloque (`Key('details_includes')`)
   es `_Includes`, con una `_IncludedLabel` por etiqueta, en un `Wrap`. Sin etiquetas no se pinta ni el título.
   El comentario de la función dice que es provisional `(backlog FE-31)`.
5. **Las peticiones.** `CatalogService({bool sharesRequestsInFlight = false})`. Con él, `fetchServices` devuelve
   la petición en curso (`_servicesInFlight`) y `fetchAvailability` la del mismo paquete y rango
   (`_availabilityInFlight`, por la ruta con su consulta); al terminar, con respuesta o con fallo, se olvidan.
   `buildAppRouter` crea una vez `publicCatalog` (el de `AppServices` o, si no viene, uno que comparte) y lo
   entrega a la portada, al paquete, a sus fotos y al visor. Las dos rutas de la administración siguen con
   `services.catalogService`.

## Dónde viven las funciones puras
| Función | Archivo | Qué decide | Prueba |
|---|---|---|---|
| `descriptionParts(String)` | `lib/view_models/details_viewmodel.dart` | Qué párrafos son texto y qué etiquetas salen del último, si empieza por `Incluye:` | `test/details_viewmodel_test.dart` |
| `photoIndexFor(int, int)` | `lib/view_models/details_viewmodel.dart` | Qué foto es un número de la dirección, o ninguna | `test/details_viewmodel_test.dart` |

## Decisiones de composición, y por qué
**La flecha**
1. **Va en un renglón propio, encima del nombre,** en escritorio y entre 600 y 899 px, y en los estados sin
   paquete. Es el mismo sitio en las dos páginas y en todos los estados. Cuesta alto: ver la decisión 6.
2. **En teléfono, con el paquete cargado, va sobre la foto del carrusel,** arriba a la izquierda (a 8 px de cada
   borde), sobre una placa redonda `surface` con la flecha en `ink`: se lee sobre cualquier foto, también sobre el
   panel verde de "sin fotos". No ocupa un renglón.
3. **Su texto de ayuda es "Volver" en las dos páginas.** No dice adónde.

**"Qué incluye"**
4. **En escritorio va en la columna del texto, encima de "Sobre esta experiencia",** no a todo el ancho. Ahí
   ocupa parte del hueco que la auditoría de F midió bajo la descripción, y no empuja la tarjeta de reserva.
5. **Las etiquetas tienen las esquinas de una tarjeta (6 px), no forma de píldora,** fondo `surface`, borde
   `line`, una marca de verificación en `positive` y el texto en `bodySmall`. Las píldoras de este cliente son
   botones o selectores ("Experiencias"): la esquina distinta es lo que dice que no se pulsan. No llevan tinta ni
   foco. Una etiqueta más larga que el ancho parte su texto dentro de ella.
6. **A 1280 px la tarjeta de reserva empieza en el píxel 814** (antes de esta fase, el 778). Los 36 px son la
   flecha: 8 de margen, 48 de la flecha y 4 hasta el nombre, en lugar de los 24 de margen de antes. En una ventana
   de 800 px de alto ya no asoma ni su borde. "Qué incluye" no la mueve.

**El visor**
7. **Las flechas van en los márgenes, no sobre la foto,** desde 600 px: 64 px a cada lado. La foto usa el resto.
8. **En teléfono (menos de 600 px) no hay flechas:** la foto va de borde a borde y se pasa con el dedo. Es lo que
   hace el visor de Airbnb, que David puso de modelo; la "Revisión visual" del plan tampoco las nombra a 375 px.
9. **Al pasar a la foto de al lado, la foto se desliza (0,25 s);** a cualquier otra (una dirección escrita a
   mano), o con "reducir movimiento", cambia de una vez. El deslizamiento dice hacia qué lado se fue.
10. **Lo que va sobre el negro:** "Cerrar" y el contador en `bodySmallStrong`, blancos. El contador va centrado
    en la barra, no en una píldora como en el carrusel: aquí el fondo siempre es negro.
11. **Mientras llega el catálogo** se ve un `AppSkeleton` (el bloque gris con brillo), que es también lo que
    `AppPhoto` pinta mientras una foto descarga. Una foto que no descarga pinta el panel verde de `AppPhoto`,
    llenando su sitio.
12. **Los mensajes sin foto** van en blanco sobre el negro, con un botón secundario (blanco, de píldora).
13. **La transición de la página del visor** es la de cualquier página: no se cambió (`pageBuilder` no se usa).

## Cada valor nuevo del tema, con su contraste
| Valor | Qué es | Contraste |
|---|---|---|
| `AppColors.viewerBackdrop` | `#000000`, el fondo del visor | — |
| `AppColors.onViewer` | `#FFFFFF`, el texto y los iconos sobre él | 21,00:1 |
| `AppColors.viewerOverlay` | `0x33FFFFFF` (blanco al 20 %): el tono de "Cerrar" y de las flechas bajo el puntero, con el foco y al pulsar. **El plan no lo nombra.** El tono que Material da por defecto es oscuro, y sobre negro no se ve | Sobre el negro queda `#333333`: 1,66:1 contra el fondo; el texto blanco encima, 12,63:1 |

Pares que ya existían y se usan en sitios nuevos: `ink` sobre `surface` (la placa de la flecha, el texto de una
etiqueta y el botón de los mensajes del visor), 15,47:1; `positive` sobre `surface` (la marca de una etiqueta),
5,38:1. La cuenta es la del guion de F2 (`pairs.py`), repetida aquí.

## Peticiones al abrir por su dirección (lo que el criterio pide al handoff)
**Medido solo en la copia fuera del repositorio, con el `SelectionArea` del pie quitado** (con el pie del
repositorio la aplicación lanza antes: ver "Por qué se detuvo"). El servicio real sobre la red doblada, con seis
paquetes:

| Dirección abierta | `GET /servicios/` | `GET /servicios/<id>/disponibilidad`, por paquete (1 a 6) | Antes (auditoría de F) |
|---|---|---|---|
| `/` | 1 | 1, 1, 1, 1, 1, 1 | 1, y una por paquete |
| `/paquetes/1` | **1** | **1**, 1, 1, 1, 1, 1 | 2 del catálogo y 2 del paquete 1 |
| `/paquetes/1/fotos` | **1** | **1**, 1, 1, 1, 1, 1 | 3 del catálogo |
| `/paquetes/1/fotos/2` | **1** | **1**, 1, 1, 1, 1, 1 | — (el ADR-0007 calculaba 4 del catálogo) |

Dentro del repositorio, lo que sí queda probado es el servicio (`test/catalog_service_test.dart`, 5 pruebas): que
comparte, que no guarda respuestas y que un fallo llega a todos.

## "Atrás" y "adelante", tal como queda
- **Cambiar de foto no añade una entrada al historial** (ADR-0008). Medido en la copia: lo que el enrutador le
  dice al navegador al pasar dos fotos y cerrar es `replace: true`, `replace: true`, `replace: false`. "Atrás",
  por tanto, sale del visor de una vez, a donde se estaba antes de abrirlo.
- **Abrir el visor y cerrarlo** son una entrada cada uno.
- **"Adelante" no recorre las fotos vistas.** Recargar abre la foto que se estaba viendo.
- **"Atrás" o "adelante" hacia una página ya cerrada** la monta de nuevo sin `extra` y pide el catálogo una vez
  (propuesta (o), aceptada). **Y con el hallazgo de F2 sin arreglar, si esa página queda debajo de otra, lanza.**
- **Nadie lo probó en un navegador:** el motor de pruebas no tiene historial. Lo medido es lo que el enrutador
  envía.

## Desviaciones de forma (criterios 2, 3 y 5)
1. **Criterio (5), el visor en teléfono no tiene flechas** (decisión 8). El mínimo 3 dice "una flecha a cada
   lado" y, a la vez, "en teléfono, con el dedo"; la revisión visual a 375 px pide "ajustada al ancho" y "se pasa
   con el dedo", sin flechas. Hice eso: con flechas de 48 px en los márgenes, a 375 px la foto perdería 128 px de
   ancho. Las teclas de flecha siguen funcionando.
2. **Criterio (2):** ninguna. La flecha mide 48 × 48 px en las dos páginas y a todos los anchos medidos; "Cerrar",
   97,5 × 48; las flechas del visor, 48 × 48.
3. **Criterio (3):** ninguna; "Experiencias" no se toca.

## Desviaciones respecto del plan
1. **Falta `test/package_addresses_test.dart`** (pruebas 21 a 24). Ver "Por qué se detuvo". Con ello fallan dos
   líneas del criterio: los tres archivos de prueba (hay dos) y los 34 `testWidgets` (hay 30).
2. **`AppBackButton` gana dos parámetros, no uno:** además de `onPressed`, `overPhoto`, que le pone la placa
   `surface`. El plan dice "gana para eso una acción opcional" y, aparte, que en teléfono "la flecha se lee sobre
   cualquier foto". La placa va en el componente y no en la pantalla porque así la tinta del botón se pinta sobre
   ella; por fuera quedaría tapada.
3. **`AppColors.viewerOverlay`** no está entre lo que el plan dice que F3 añade al tema ("el negro del visor" y
   "lo que va encima"). Lo admite la regla de alcance (valores de `lib/theme/`, declarados).
4. **`PhotoViewerFrame`** es un segundo widget público en `photo_viewer.dart`. El plan nombra dos piezas
   (`PhotoViewer` y su pantalla); el marco es lo que comparten para que "Cerrar" y Escape sirvan en los cuatro
   estados. No es un archivo más.
5. **22 pruebas donde el plan cuenta 20** (de la 1 a la 20). El caso (5) de "qué incluye" son dos pruebas (un
   trozo vacío; nada detrás de `Incluye:`) y el (14) de las direcciones también (no pide sesión; tiene ruta),
   porque el archivo separa la función pura de la tabla.
6. **El commit de documentación no se llama "…completion".** El protocolo fija `docs(progress): record FE-29 F3
   completion`; como la fase no está completa, se llama `docs(progress): record FE-29 F3 as partial`.
7. **`test/catalog_service_test.dart` trae un ayudante, `HeldNetwork`,** que envuelve el doble generado de la red
   (`MockClient`, de `api_client_test.mocks.dart`, sin regenerar): guarda cada petición y no la responde hasta
   que la prueba lo dice. Lo importa la prueba del anexo. No es un doble escrito a mano de una clase del cliente.
8. **Lo que el plan deja al ejecutor y queda declarado arriba:** dónde va "qué incluye" en escritorio (decisión
   4), el aspecto de las etiquetas (5), dónde va la flecha (1 y 2) y el visor en teléfono (8).

## Textos nuevos o cambiados que lee la persona (para confirmar)
| Dónde | Texto |
|---|---|
| Detalle, bloque nuevo | "Qué incluye" (título) y cada etiqueta, tal como viene en la descripción |
| Detalle y página de fotos, flecha (texto de ayuda y nombre para el lector de pantalla) | "Volver" (ya existía en el componente) |
| Visor, arriba a la izquierda | "Cerrar" |
| Visor, contador | "2 / 5" |
| Visor, flechas (texto de ayuda y nombre para el lector de pantalla) | "Foto anterior" y "Foto siguiente" |
| Visor, cada foto, para el lector de pantalla | "Foto 2 de 5" (el mismo de la página de fotos) |
| **Visor, una foto que no existe** | **"Esta foto no existe."** y el botón **"Ver todas las fotos"** |
| Visor, con la API caída | "No pudimos cargar los paquetes." (el del servicio) y "Reintentar" |
| Visor, mientras carga, para el lector de pantalla | "Cargando" (el del marcador) |

**Dejan de verse:** "Volver al paquete", "1 foto" y "N fotos", en la página de fotos; y el párrafo `Incluye: …`
dentro de "Sobre esta experiencia", cuando es el último y deja alguna etiqueta. Ninguna mayúscula sostenida.
"Esta foto no existe." se dice también de un paquete que no está o que no tiene fotos: el camino lleva a la
página de fotos, que dice cuál de las dos cosas pasa.

## Criterio de aceptación de la fase (salida real, sobre `2cd436b`)
```
comprobación de interfaz, sobre details_screen.dart, photo_gallery_screen.dart, photo_viewer_screen.dart
y lib/widgets/catalog/photo_viewer.dart
  (1) colores, tamaños, radios, botones, sombras, degradados...   -> 0 líneas
  (2) EdgeInsets y SizedBox con números                           -> 0 líneas
  (3) iconos que no son _outlined                                 -> 0 líneas
grep -nE 'Color\(0x|\bColors\.|fontSize:|fontFamily:|circular\(|FontWeight\.|broken_image' \
     lib/widgets/common/app_back_button.dart | grep -v 'Colors\.transparent'             -> 0 líneas
grep -c 'AppBackButton' lib/screens/details_screen.dart                                  -> 2
grep -c 'AppBackButton' lib/screens/photo_gallery_screen.dart                            -> 1
grep -c '_photoCountLabel' lib/screens/photo_gallery_screen.dart                         -> 0
grep -cE "'1 foto'|fotos'" lib/screens/photo_gallery_screen.dart                         -> 0
grep -c 'Volver al paquete' lib/screens/photo_gallery_screen.dart                        -> 0
grep -c 'packagePhoto(' lib/app_router.dart                                              -> 1
grep -c 'packagePhoto(' lib/screens/photo_gallery_screen.dart                            -> 1
grep -c 'packagePhoto(' lib/screens/photo_viewer_screen.dart                             -> 1
grep -rnE 'showDialog|Dialog\.fullscreen' <las tres del visor> | wc -l                   -> 0
grep -c 'package:go_router' lib/widgets/catalog/photo_viewer.dart                        -> 0
grep -rn 'Router.neglect' lib | wc -l                                                    -> 1 (enmienda 7)
grep -rn "Key('viewer_no_photo')" lib | wc -l                                            -> 1
grep -rn 'Incluye:' lib | wc -l                                                          -> 3
grep -rn "Key('details_includes')" lib | wc -l                                           -> 1
grep -c 'catalogService: services.catalogService' lib/app_router.dart                    -> 2
grep -rnE 'import .*(screens|widgets)/|BuildContext|Navigator\.|go_router' \
     lib/view_models lib/services | wc -l                                                -> 0
grep -rn 'MaterialPageRoute(' lib | wc -l                                                -> 5
grep -rnE 'Navigator\.push' lib | wc -l                                                  -> 5
git ls-files test/catalog_service_test.dart test/package_addresses_test.dart \
     test/photo_viewer_test.dart | wc -l                                  -> 2   NO CUMPLE (pide 3)
grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l                -> 30  NO CUMPLE (pide 34)
git diff --stat 2cd436b~1 2cd436b -- <la lista del criterio>                             -> sin salida
grep -rnE 'package:http/|abstractions/' lib/screens lib/widgets lib/view_models | wc -l  -> 0
grep -rnE 'FLUTTER_TEST|Platform\.environment|TickerMode\.of' lib | wc -l                -> 0
grep -c '^version: 0.2.0+1' pubspec.yaml                                                 -> 1
```
El mensaje del commit es el del plan, letra a letra, más la línea `Co-Authored-By` (`diff` entre
`plan.md:1543-1563` y `git log -1 --format=%B 2cd436b`: solo esa línea). `git show --check 2cd436b`: sin avisos.
**El mensaje dice que abrir por la dirección pide el catálogo una vez: es cierto del código, y en el repositorio
no hay todavía una prueba que lo demuestre.**

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (225 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Corrida dos veces, antes del commit y otra vez sobre `2cd436b`: la misma salida. Sobre los 13 archivos Dart
tocados: `dart format --output=none --set-exit-if-changed` da "Formatted 13 files (0 changed)", código 0;
`flutter analyze` da "No issues found!", código 0. **Pasa porque la prueba que falta no está:** con
`test/package_addresses_test.dart` dentro, sus cuatro casos fallan (corrida sola, en la copia: 0 en verde y 4 en
rojo). `flutter build web` no se corrió.

## Pruebas (203 de antes y 22 nuevas; ninguna borrada, ningún caso editado)
`git diff --numstat 2cd436b~1 2cd436b -- test`: 21 y 0, 253 y 0, 83 y 0, 126 y 0. Ningún renglón quitado.
- **`test/details_viewmodel_test.dart` (29 → 38).** `descriptionParts` (6): un último párrafo "Incluye: guía,
  chaleco salvavidas, refrigerio." da tres etiquetas, sin el punto, y el texto sin él; sin ese párrafo, ninguna
  etiqueta y todos los párrafos; un `Incluye:` que no es el último se queda como texto; "incluye:" e "INCLUYE:"
  valen; un trozo vacío no es etiqueta; y `Incluye:` sin nada detrás (tres formas) no da etiquetas y se queda
  como texto. `photoIndexFor` (3): con cinco fotos, el 1, el 3 y el 5; el 0, el 6 y el -1, ninguna; sin fotos,
  ninguna.
- **`test/app_router_test.dart` (26 → 30):** `AppRoutes.packagePhoto(8, 3)` escribe `/paquetes/8/fotos/3`; esa
  dirección no pide sesión; tiene ruta; y `/paquetes/8/fotos/abc`, `/paquetes/8/fotos/3/x` y
  `/paquetes/abc/fotos/3` no la tienen.
- **`test/photo_viewer_test.dart` (4, nuevo; `testWidgets`, el componente en un `MaterialApp` con
  `buildAppTheme()`):** enseña la foto pedida con su contador ("2 / 5", el único texto que se afirma); las teclas
  de flecha, sin pulsar antes dentro, y las flechas piden la siguiente y la anterior, y en la primera y en la
  última no hay flecha ni la tecla pide nada; "Cerrar" y Escape piden cerrar; con una foto, ni flechas ni
  contador, y las teclas no piden nada.
- **`test/catalog_service_test.dart` (5, nuevo; `CatalogService` y `ApiClient` reales sobre la red doblada, que no
  responde hasta que la prueba lo dice):** dos llamadas antes de la respuesta son una petición y las dos reciben
  los paquetes; tras la respuesta, otra llamada es otra petición (y recibe el catálogo nuevo); un fallo llega a
  las dos y la siguiente vuelve a pedir; la disponibilidad se comparte por paquete y rango, y otro paquete u otro
  rango piden aparte; y un servicio creado sin el parámetro pide dos veces.
  - **Esta prueba encontró un defecto mío antes del commit:** la limpieza de la disponibilidad era
    `whenComplete(() => mapa.remove(clave))`, que devuelve la propia petición; `whenComplete` espera al `Future`
    que su función devuelva, así que la petición se esperaba a sí misma y nunca terminaba. Arreglado (un bloque
    en lugar de una flecha, con su comentario, `catalog_service.dart:87-92`).
- **`test/package_addresses_test.dart` (4): no está.** Texto entero, en el anexo.
- `test/ui_render_test.dart` y sus dobles no se editan; sus 9 pruebas pasan.
- **Comprobado que pueden fallar** (18 cambios, uno a uno, sobre una copia fuera del repositorio; salida en
  `mut\result.txt`; sin cambiar, las 77 pruebas de los cuatro archivos pasan). Los 18, detectados. Servicio: sin
  compartir nunca, fallan 2; sin olvidar la petición, 2; compartiendo por paquete sin mirar el rango, 1;
  compartiendo sin el parámetro, 1. "Qué incluye": dejando el punto, 3; solo con la mayúscula, 1; sin quitar el
  párrafo del texto, 2; con un trozo vacío como etiqueta, 2; con cualquier párrafo `Incluye:`, 1. Número de foto
  desde 0, 2. Visor: pidiendo más allá de la primera y de la última, 2; sin tomar el foco, 2; flechas y contador
  con una foto, 1; flecha anterior en la primera, 1; sin Escape, 1; contador desde 0, 1. Rutas: el número de foto
  como cualquier texto, 1; la dirección contando desde 0, 1.
- `flutter-test-sanitizer`, como checklist: dobles generados, y lo único doblado es la red (1, 2); las funciones
  puras se prueban sin widgets (3); camino feliz, fallo de la API y bordes (4); el visor se monta con `MaterialApp`
  y el tema real (5); se busca por `Key` y por tipo, y los textos afirmados son el contador y lo que producen las
  dos funciones (6); cada espera es un `pumpAndSettle` o dejar salir las peticiones, sin `Future.delayed` (7);
  `HeldNetwork`, `jsonAnswer`, `packageJson` y `pumpViewer`, una vez (8); nombres que dicen el caso (9); ninguna
  prueba que no pueda fallar (10). No reescribí ninguna prueba existente.

## Comprobaciones añadidas (no quedan en el repositorio)
Carpeta temporal, que se puede perder:
`C:\Users\dalde\AppData\Local\Temp\claude\s\615146031917\scratchpad\fe29-F3-probe\`.
- **`f3_probe_test.dart`** (se corre desde el repositorio con `flutter test <ruta>`, sin copiar nada dentro; usa
  los dobles de `test/ui_render_test.mocks.dart` y las fuentes del repositorio; llega a cada página navegando paso
  a paso, por el hallazgo). Salida en `run2.txt`, en verde:
  - **Q1,** el detalle a 1280 × 800, 375 × 667 y 768 × 1024. A 1280: flecha en (80, 96), 48 × 48; nombre en el
    148; franja en el 707; "Qué incluye" en (80, 814), 374 × 77; "Sobre esta experiencia" en el 923, sin el
    párrafo `Incluye:`; **tarjeta de reserva en (816, 814), 384 × 634.** A 375: flecha en (8, 72) sobre la foto;
    nombre en el 369; franja en el 459; "Qué incluye" en el 617, 343 × 122; descripción en el 771. A 768: flecha
    en (24, 72); "Qué incluye" en el 670. Un solo `FilledButton` en los tres. La flecha lleva a `/`.
  - **Q2,** a 320, 360, 375, 599, 600, 768, 899, 900, 1024, 1280 y 1920 px, con seis etiquetas largas (la más
    larga, de 57 letras) y un nombre de 69 letras: ninguna excepción de desborde; un paquete sin el párrafo no
    pinta el bloque.
  - **Q3,** la página de fotos a 1280 y a 375 px: la flecha es un `AppBackButton` en (80, 96) y en (16, 72);
    ningún texto dice "foto" ni "Volver"; tocar la primera foto lleva a `/paquetes/1/fotos/1` sin pedir el
    catálogo; la flecha lleva a `/paquetes/1` sin pedirlo.
  - **Q4,** el visor a 1280 × 800, 375 × 667, 320 × 568, 1920 × 1080 y 600 × 900. Caja de la foto: 1152 × 720,
    375 × 587, 320 × 488, 1792 × 1000 y 472 × 820; `BoxFit.contain`. "Cerrar" en (8, 8), 97,5 × 48; el contador,
    centrado. Flechas de 48 × 48 a 8 px de cada borde desde 600 px; por debajo, ninguna. Deslizar pasa a la foto
    4 y la dirección cambia; flecha derecha, a la 5; otra vez, se queda, y no hay flecha "siguiente". Al encoger
    la ventana la caja se reajusta, sin excepción. Escape lleva a `/paquetes/1/fotos`.
  - **Q5,** una sola foto: sin flechas ni contador, caja de 1280 × 720. El 0, el 6, un paquete sin fotos, uno que
    no está y un número de 26 cifras: `Key('viewer_no_photo')` con "Esta foto no existe." y "Ver todas las
    fotos", sin cambiar la dirección; su botón lleva a `/paquetes/1/fotos`. `/paquetes/1/fotos/abc`,
    `/paquetes/1/fotos/3/x` y `/paquetes/abc/fotos/3` abren `/`. Con la API fallando: el mensaje, "Reintentar" y
    "Cerrar"; al reintentar, el visor en la foto 2.
  - **Q6,** la flecha está en el paquete que no está y en el error, en las dos páginas, a 1280 y a 375 px.
- **`head\` y `preF2\`:** copias de `7b05bc8` y de `8246976` (`git archive`, con un `.env` de relleno que solo
  dice `API_URL=http://localhost:8000`: no leí ni copié el del repositorio). `zz_open_by_address_probe_test.dart`
  (salidas `head-probe.txt` y `preF2-probe.txt`) y `zz_footer_selection_probe_test.dart` (`head-selection.txt`).
- **`wt\`:** copia de `7b05bc8` con `lib/` y `test/` de esta fase encima. Ahí se corrió la prueba del anexo con el
  pie del repositorio (4 en rojo) y con su `SelectionArea` quitado (4 en verde, `wt-addr-nosel2.txt`), y la cuenta
  de peticiones con seis paquetes. Al acabar, su `lib/` es otra vez idéntico al del repositorio.
- **`pending\package_addresses_test.dart`:** la prueba que falta, igual que la del anexo.
- **`mut\run_mut.py`** y `mut\result.txt`: los 18 cambios de "Comprobado que pueden fallar".
- `gate-before.txt`, `gate-after.txt` y `gate-commit.txt`: las tres corridas de la compuerta.

## Qué mirar a mano (parada visual de F3, que también recoge lo de F2)
**Ningún agente vio estas pantallas en un navegador, ni una sola foto real en el visor.** La tabla dice lo que el
código está escrito para pintar y lo que hay que confirmar, no lo que alguien vio. **Antes de mirar:** reinicia el
cliente local (puerto 3000) y carga los textos nuevos de los seis paquetes (`actualizar_textos.py`): sin el
párrafo `Incluye:`, ningún paquete enseña "Qué incluye". En Chrome, a **375 px** y a **1280 px**; paquetes de la
demostración, ids 83 a 88. Lo de F2 (portada, franja, placa y pie) está en `handoff-F2.md`, "Qué mirar a mano", y
en el bloque "Auditoría Fase F2" de `gaps.md`.

**Con el hallazgo sin arreglar, cada recarga de las filas "Dirección" deja un error en la consola del navegador**
("RenderBox was not laid out" con el cliente de depuración). La página de arriba debería pintarse igual: el
error es del pie de las páginas que quedan debajo. **No lo sé de cierto: nadie lo ha visto en un navegador.**

| Pantalla | Estado | Teléfono (375 px) | Escritorio (1280 px) |
|---|---|---|---|
| Detalle | La flecha de volver | Arriba a la izquierda, sobre la foto del carrusel, en una placa blanca redonda. **¿Se lee sobre todas las fotos? ¿Tapa algo?** | En un renglón propio, encima del nombre, a la izquierda. **La flecha queda 12 px hacia dentro del borde del texto** (es un botón de 48 px con el dibujo en el centro). ¿Molesta? |
| Detalle | Adónde lleva la flecha | A la portada. **Mira si conserva la categoría elegida y por dónde ibas** | Lo mismo |
| Detalle | La flecha sin paquete | Con la red lenta, con la API apagada y en `#/paquetes/999999`: la flecha arriba a la izquierda, en un renglón | Lo mismo |
| Detalle | "Qué incluye" (ids 83 a 88) | Bajo la franja de datos y antes de "Sobre esta experiencia": el título y las etiquetas, cada una con una marca verde, en recuadros de esquinas suaves; las que no caben pasan al renglón siguiente | En la columna de la izquierda, encima de "Sobre esta experiencia"; la tarjeta de reserva, a su derecha, empieza a la misma altura (píxel 814). **¿Te gusta cómo se ve?** Si no, la otra forma son etiquetas fijas en el código |
| Detalle | "Qué incluye", el texto | "Sobre esta experiencia" ya no repite el párrafo; la última etiqueta no lleva punto | Lo mismo |
| Detalle | Un paquete sin ese párrafo (los de prueba anteriores) | No hay bloque ni título | Lo mismo |
| Detalle | Primera vista | Sin cambios, salvo la flecha sobre la foto | **A 1280 × 800 la tarjeta de reserva ya no asoma** (empieza en el 814; antes, en el 778). Se ven la flecha, el nombre, las fotos y la franja con el precio |
| Página de fotos | Arriba | La flecha, y debajo el nombre. Ya no dice "5 fotos" ni hay botón "Volver al paquete" | Lo mismo |
| Página de fotos | Volver | La flecha lleva al paquete, con el día elegido puesto | Lo mismo |
| Página de fotos | Tocar una foto | Abre el visor en esa foto | Lo mismo. **Mira si la foto reacciona bajo el puntero** |
| Página de fotos | Con una foto y sin fotos | Con una, se puede pulsar; sin fotos, "Este paquete no tiene fotos." | Lo mismo |
| Visor | Con cinco fotos | Fondo negro de borde a borde, sin barra ni pie. Arriba a la izquierda, "✕ Cerrar"; arriba, en el centro, "3 / 5". La foto, entera y ajustada al ancho. **Sin flechas:** se pasa con el dedo | Lo mismo, con una flecha a cada lado, en el margen negro. La foto entera, sin recortar, ajustada a la ventana |
| Visor | Pasar de foto | Con el dedo: la foto sigue al dedo; el contador y la dirección cambian | Con las flechas, con las teclas de flecha (sin pulsar antes dentro) y arrastrando con el ratón. La foto se desliza un cuarto de segundo |
| Visor | Primera y última | — | En la primera no hay flecha izquierda; en la última, no hay derecha. La foto no se mueve de sitio por eso |
| Visor | Cambiar el tamaño de la ventana | — | La foto se reajusta |
| Visor | Una sola foto | Sin contador | Sin flechas ni contador; la foto usa todo el ancho |
| Visor | Cerrar | "Cerrar" deja la página de fotos como estaba | "Cerrar" y Escape, lo mismo |
| Visor | Mientras una foto descarga | **Un bloque gris con brillo que llena el sitio de la foto, sobre el negro. ¿Molesta?** | Lo mismo |
| Visor | Bajo el puntero y con el foco (tabulador) | — | "Cerrar" y las flechas se aclaran un poco. **Mira si se nota** |
| Dirección del visor | Recargar | — | Con la foto 3 abierta, la barra dice `#/paquetes/83/fotos/3` y cambia al pasar de foto. **Recargar vuelve a abrir el visor en esa foto** (antes, un instante, el bloque gris). Las teclas funcionan sin pulsar dentro |
| Dirección del visor | Una foto que no existe | — | `#/paquetes/83/fotos/99`: sobre negro, "Esta foto no existe." y "Ver todas las fotos", que lleva a las fotos. `#/paquetes/83/fotos/abc` abre la portada |
| Dirección del visor | "Atrás" del navegador | — | **Tras pasar tres fotos, "atrás" sale del visor de una vez,** a la página de fotos (ADR-0008). "Adelante" vuelve al visor, en la última foto que viste. **Nadie lo probó en un navegador** |
| Dirección del visor | Con la API apagada | — | Recargar en el visor: sobre negro, "No pudimos cargar los paquetes." y "Reintentar"; "Cerrar" funciona |
| Peticiones | Pestaña "Red", filtro `servicios` | — | Recargar en `#/paquetes/83`, en `#/paquetes/83/fotos` y en `#/paquetes/83/fotos/2` deja, cada vez, **una petición de `servicios/` y una de `servicios/83/disponibilidad`** (más una por cada uno de los otros paquetes). Desde una tarjeta de la portada no sale ninguna del catálogo |
| **Pie de la portada, tras recargar en un paquete (el hallazgo)** | — | — | Recarga en `#/paquetes/83`, vuelve a la portada con la flecha, baja al pie e intenta seleccionar un correo con el ratón. **En el motor de pruebas, sobre el commit anterior a esta fase, no se puede.** Abriendo directamente en la portada, sí |

Fuera de los dos anchos del plan: **entre 600 y 899 px** el detalle lleva la flecha en su renglón, encima del
nombre, y el visor lleva flechas (a 600 px la foto mide 472 px de ancho).

## Residuales y dudas
- **El hallazgo bloqueante** pide una decisión de David: quién arregla el pie y cómo. Mientras, F3 queda parcial.
- **El filtro de `NetworkImageLoadException` en la prueba del anexo** (segundo obstáculo): decisión para cuando la
  prueba entre. La otra forma es darle a la prueba fotos que sí descarguen, que pide doblar `HttpClient`.
- **Una foto que falla al descargar mientras su página está tapada deja un error en la consola,** también fuera
  de las pruebas (lo mismo que arriba, en un navegador). No rompe nada: al destaparse, `AppPhoto` pinta su panel.
  Pasa desde que hay páginas apiladas (fase F). Destino: Residuales.
- **La tarjeta de reserva baja 36 px en escritorio** (decisión 6). Si David quiere recuperarlos, la flecha puede
  ir en el mismo renglón que el nombre, a su izquierda: desalinea el nombre de las fotos.
- **El visor en teléfono no tiene flechas** (desviación de forma 1). Quien use un lector de pantalla en un
  teléfono pasa de foto con el gesto de desplazamiento del lector; no lo probé.
- **El tono de "Cerrar" y de las flechas con el foco del teclado es flojo** (1,66:1 contra el negro), como el que
  Material da en el resto del cliente sobre fondo claro.
- **"Esta foto no existe." también se dice de un paquete que no está.** Si David prefiere otro texto ahí, es un
  estado más.
- **`CatalogService` crea su `ApiClient` con la sesión compartida** (`SessionService.shared`, como antes de esta
  fase): la prueba del anexo monta la aplicación con su propia `SessionService()`, pero el servicio real lee el
  token de la compartida. Sin sesión abierta, como en esa prueba, no hay diferencia.
- **Las dos páginas y el visor repiten ocho renglones** para crear su `DetailsViewModel` y pedir el paquete.
- **`ADR-0005`, línea 78,** dice de `Router.neglect` "no hace falta y no se hace": lo supersede en ese punto el
  ADR-0008, ya aceptado.
- **La skill `design-system`** no lista `viewerBackdrop`, `onViewer` ni `viewerOverlay` (Residual 13 del plan).
- **Para quien retome F3:** con el pie arreglado, copiar el anexo a `test/package_addresses_test.dart`, correr la
  compuerta (deben salir 229 pruebas y 34 `testWidgets`) y commitear. El anexo importa `HeldNetwork`,
  `availabilityPath`, `catalogPath`, `jsonAnswer` y `packageJson` de `test/catalog_service_test.dart`, que ya
  están en `2cd436b`.
- **Para la fase G:** la página de confirmar la reserva recibe `publicCatalog` en la tabla (enmienda 7, punto 3).
  `_book` sigue vacío. El detalle ya calcula `descriptionParts` una vez por pintado.
- **Línea base para lo que siga:** formato 0, análisis 0, 225 pruebas, 30 `testWidgets`.

## Qué no pude comprobar
- Cómo se ve nada de esto: ningún agente ve una pantalla.
- "Atrás", "adelante" y recargar en un navegador. Lo medido es lo que el enrutador le envía.
- Las peticiones contra la red de verdad: se contaron con el servicio real sobre la red doblada, y solo en la
  copia sin el `SelectionArea` del pie.
- Qué hace el hallazgo en un navegador y en un cliente compilado: lo reproduje en el motor de pruebas, que corre
  con las comprobaciones de depuración.
- Una foto real en el visor: en las pruebas ninguna foto de red descarga, y todas salen como el panel verde.
- El visor con un lector de pantalla, con la letra del sistema agrandada y en Android (el "atrás" del sistema).
- `flutter build web`.

## Anexo: la prueba que falta (`test/package_addresses_test.dart`)
Con el pie del repositorio falla en sus cuatro casos; con el `SelectionArea` del pie quitado, pasa en los cuatro.
Además de lo que pide el plan, la prueba 23 pulsa una tecla de flecha tras abrir por la dirección y comprueba lo
que el enrutador le dice al navegador sobre el historial (ADR-0008).

```dart
import 'package:ecotur_app/app_router.dart';
import 'package:ecotur_app/main.dart';
import 'package:ecotur_app/screens/catalog_screen.dart';
import 'package:ecotur_app/screens/details_screen.dart';
import 'package:ecotur_app/screens/photo_gallery_screen.dart';
import 'package:ecotur_app/screens/photo_viewer_screen.dart';
import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/utils/date_formatter.dart';
import 'package:ecotur_app/widgets/catalog/photo_viewer.dart';
import 'package:ecotur_app/widgets/common/app_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog_service_test.dart'
    show HeldNetwork, availabilityPath, catalogPath, jsonAnswer, packageJson;

// The whole application is mounted by an address, as a reload or a link
// opens it: with its real route table, the real CatalogService that table
// builds and the real HTTP client. The network is the only thing doubled.

void main() {
  late HeldNetwork network;

  setUpAll(() {
    dotenv.loadFromString(envString: 'API_URL=http://localhost:8000');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    network = HeldNetwork();
  });

  /// Mounts the application at [address], on a desktop window, with a
  /// session of its own that nobody opened.
  Future<void> openAt(WidgetTester tester, String address) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.defaultRouteNameTestValue = address;
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    // A widget test answers 400 to every photo. A photo on a page that is
    // covered by another has nobody listening, so its failure is reported
    // as an error of the test. It is the only error left aside here: these
    // tests are about requests and addresses, not about photos.
    final reportError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exception is NetworkImageLoadException) return;
      reportError?.call(details);
    };
    addTearDown(() => FlutterError.onError = reportError);

    await tester.pumpWidget(
      EcoturApp(services: AppServices(session: SessionService())),
    );
    // Lets the requests of every page that was mounted reach the network.
    await tester.pump();
  }

  /// Makes the API answer the catalog with two packages of five photos,
  /// the 1 and the 2, and lets the pages take the answer in.
  Future<void> catalogArrives(WidgetTester tester) async {
    network.answer(
      catalogPath,
      jsonAnswer(200, [packageJson(1), packageJson(2)]),
    );
    await tester.pump();
  }

  /// Makes the API answer the days of the two packages, which the cover
  /// asks for, with one day ten days from now, and lets the pages come to
  /// rest.
  Future<void> daysArrive(WidgetTester tester) async {
    final day = formatApiDate(DateTime.now().add(const Duration(days: 10)));
    network.answer(availabilityPath(1), jsonAnswer(200, [day]));
    network.answer(availabilityPath(2), jsonAnswer(200, [day]));
    await tester.pumpAndSettle();
  }

  /// The address the router is at.
  String address(WidgetTester tester) => GoRouter.of(
    tester.element(find.byType(CatalogScreen, skipOffstage: false)),
  ).state.uri.toString();

  /// Address of the photo the viewer has on screen.
  String photoInViewer(WidgetTester tester) => tester
      .widget<AppPhoto>(
        find.descendant(
          of: find.byType(PhotoViewer),
          matching: find.byType(AppPhoto),
        ),
      )
      .url;

  /// Collects what the router tells the browser about its history from now
  /// on: each entry is whether the address replaced the one before it.
  List<bool> historyReplacements(WidgetTester tester) {
    final replacements = <bool>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.navigation, (call) async {
      if (call.method == 'routeInformationUpdated') {
        final arguments = call.arguments as Map<Object?, Object?>;
        replacements.add(arguments['replace'] == true);
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.navigation, null),
    );
    return replacements;
  }

  group('opened by its address', () {
    testWidgets('a package asks for the catalog once and, with it, for its '
        'days once', (tester) async {
      await network.run(() async {
        await openAt(tester, '/paquetes/1');
        expect(network.requestsTo(catalogPath), 1);

        await catalogArrives(tester);

        expect(network.requestsTo(availabilityPath(1)), 1);
        expect(network.requestsTo(catalogPath), 1);

        await daysArrive(tester);
        expect(find.byType(DetailsScreen), findsOneWidget);
        expect(find.byKey(const Key('details_name')), findsOneWidget);
        expect(network.requestsTo(availabilityPath(1)), 1);
        expect(network.requestsTo(catalogPath), 1);
      });
    });

    testWidgets('the photos of a package ask for the catalog once', (
      tester,
    ) async {
      await network.run(() async {
        await openAt(tester, '/paquetes/1/fotos');
        expect(network.requestsTo(catalogPath), 1);

        await catalogArrives(tester);
        await daysArrive(tester);

        expect(find.byType(PhotoGalleryScreen), findsOneWidget);
        expect(find.byKey(const Key('gallery_back')), findsOneWidget);
        expect(network.requestsTo(catalogPath), 1);
        expect(network.requestsTo(availabilityPath(1)), 1);
      });
    });

    testWidgets('the viewer asks for the catalog once and opens on the '
        'photo of its address; another photo changes the address without '
        'a request or a history entry, and closing leads to the photos', (
      tester,
    ) async {
      await network.run(() async {
        await openAt(tester, '/paquetes/1/fotos/2');
        expect(network.requestsTo(catalogPath), 1);

        await catalogArrives(tester);
        await daysArrive(tester);

        expect(network.requestsTo(catalogPath), 1);
        expect(photoInViewer(tester), 'https://fotos.test/1-2.jpg');
        expect(
          tester.widget<Text>(find.byKey(const Key('viewer_counter'))).data,
          '2 / 5',
        );

        final replacements = historyReplacements(tester);

        await tester.tap(find.byKey(const Key('viewer_next')));
        await tester.pumpAndSettle();
        expect(address(tester), '/paquetes/1/fotos/3');
        expect(photoInViewer(tester), 'https://fotos.test/1-3.jpg');

        // After a reload nobody has clicked inside: the keys still work.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(address(tester), '/paquetes/1/fotos/4');
        expect(photoInViewer(tester), 'https://fotos.test/1-4.jpg');

        // Each photo took the place of the one before it in the history.
        expect(replacements, [true, true]);
        expect(network.requestsTo(catalogPath), 1);

        await tester.tap(find.byKey(const Key('viewer_close')));
        await tester.pumpAndSettle();
        expect(address(tester), '/paquetes/1/fotos');
        expect(find.byType(PhotoViewerScreen), findsNothing);
        expect(find.byType(PhotoGalleryScreen), findsOneWidget);
        // Leaving the viewer is an entry of its own.
        expect(replacements, [true, true, false]);
        expect(network.requestsTo(catalogPath), 1);
      });
    });

    testWidgets('the viewer says that a photo no package has does not '
        'exist, and leads to the photos', (tester) async {
      await network.run(() async {
        await openAt(tester, '/paquetes/1/fotos/9');

        await catalogArrives(tester);
        await daysArrive(tester);

        expect(find.byKey(const Key('viewer_no_photo')), findsOneWidget);
        expect(find.byType(PhotoViewer), findsNothing);
        expect(address(tester), '/paquetes/1/fotos/9');

        await tester.tap(find.byKey(const Key('viewer_no_photo_gallery')));
        await tester.pumpAndSettle();

        expect(address(tester), '/paquetes/1/fotos');
        expect(find.byType(PhotoGalleryScreen), findsOneWidget);
        expect(network.requestsTo(catalogPath), 1);
      });
    });
  });
}
```

## Cierre de la fase (segunda pasada, 2026-12-28, commit `b5b92e1`)
Pasada de cierre, no una reimplementación: resuelve los dos hallazgos [BLOQUEANTE] del bloque "Auditoría Fase F3"
de `gaps.md` como dicta la enmienda 8 del plan (`plan.md:2503-2547`), y nada más. Los once opcionales de ese bloque
no se tocaron.

### Estado de cada bloqueante
| Bloqueante de `gaps.md` | Estado | Con qué |
|---|---|---|
| Falta `test/package_addresses_test.dart` (pruebas 21 a 24) | **Cerrado** | El archivo entra con el texto del anexo de este documento, byte a byte (`git show b5b92e1:test/package_addresses_test.dart` comparado con `cmp` contra las líneas 531 a 752 de este archivo en `9b86af6`: idénticos). Sus cuatro casos pasan. El filtro de `NetworkImageLoadException` se queda como estaba: lo aceptó el auditor |
| El pie lanza cuando una página del marco se monta por primera vez debajo de otra | **Cerrado en el motor de pruebas** | En `lib/widgets/common/app_footer.dart` salen `DefaultSelectionStyle.merge` y `SelectionArea`; `AppColors.selectionOnForest` sale de `lib/theme/app_colors.dart` porque no le quedaba ningún uso. **En un navegador no lo ha visto nadie, ni antes ni después** |

### Arranque
- `git status --short`: sin salida. `gaps.md` ya estaba commiteado (`9b86af6`); no lo toqué. `HEAD` en `9b86af6`;
  `current_target` en `Fase_F3`, con la fase en `partial`.
- `git fetch origin` terminó bien (código 0). `origin/develop` y el `merge-base` con `HEAD` son `5eaae73`, igual que
  `Base develop` en `verificacion.md:330`.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código de salida 0): formato 0, análisis 0, 225 pruebas.
  Es lo que dejó `2cd436b`; no es peor que la línea base de la verificación (formato 0, análisis 0).
- Leídos: `AGENTS.md`; el plan (resumen, decisiones bloqueadas, criterios, "Lo que David confirma al aprobar",
  contrato, análisis del redactor, regla de alcance, las fases F2 y F3 enteras, "Verificación final", "Revisión
  visual", "Residuales", "Referencias" y "Enmiendas aprobadas" entera); `progress.json`; los bloques "Auditoría
  Fase F2" y "Auditoría Fase F3" de `gaps.md`; este handoff con su anexo; y las skills `design-system` y
  `flutter-test-sanitizer`. **No releí en esta pasada** las fases A a F ni G a L del plan, los ADR ni
  `verificacion.md` más allá de su línea base: esta pasada no toca nada de lo que dicen.
- Ninguna API nueva: el cambio quita dos widgets y un color. Context7 no se consultó.

### Archivos tocados (3)
`git show --stat b5b92e1`:
```
 lib/theme/app_colors.dart          |   6 -
 lib/widgets/common/app_footer.dart |  37 +++----
 test/package_addresses_test.dart   | 222 +++++++++++++++++++++++++++++++++++++
 3 files changed, 238 insertions(+), 27 deletions(-)
```
| Archivo | Qué cambia | Quién lo autoriza |
|---|---|---|
| `lib/widgets/common/app_footer.dart` (de F2) | Salen `DefaultSelectionStyle.merge` y `SelectionArea`, y el comentario del color de la selección, que hablaba de ellos. La `Column` de los cinco datos queda igual, dos niveles menos sangrada (de ahí los 37 renglones: 16 y 21). El comentario de la clase decía "text that can be selected and copied, not links"; ahora dice que son texto corriente, que no se pueden seleccionar, y por qué | Enmienda 8, punto 1 |
| `lib/theme/app_colors.dart` | Sale `selectionOnForest` con su comentario (6 renglones) | Enmienda 8, punto 1: "sale del tema si no le queda uso" |
| `test/package_addresses_test.dart` (nuevo) | La prueba del anexo, sin quitarle ni cambiarle nada | Enmienda 8, punto 3 |

Los textos del pie, los estilos, el orden y la composición (una columna por debajo de 900 px; dos filas, de tres y
de dos, desde 900 px) no cambian: `_contact`, `_ContactRow` y `_ContactLine` no tienen ni un renglón tocado.
Ningún paquete nuevo; `pubspec.yaml` y `pubspec.lock`, sin cambios; ningún doble regenerado.

### El alto del pie, antes y después (enmienda 8, punto 1)
Medido en el motor de pruebas, con las fuentes del repositorio y el pie dentro del marco real (`AppShell`), antes
del cambio (sobre `9b86af6`) y después (sobre el árbol que es `b5b92e1`). "Página larga" es una página más alta que
la ventana, donde el pie mide lo que pide; bajo una "página corta" (vacía) el pie llena lo que la ventana deja, como
ya hacía.

| Ventana | Pie bajo una página larga, antes | Después | Pie bajo una página corta, antes | Después |
|---|---|---|---|---|
| 375 × 667 | 375 × **494** | 375 × **494** | 375 × 603 | 375 × 603 |
| 1280 × 800 | 1280 × **273** | 1280 × **273** | 1280 × 712 | 1280 × 712 |

Además, a 320 × 568, 600 × 900, 899 × 800, 900 × 800 y 1920 × 1080: 494, 473, 473, 273 y 273 px bajo una página
larga, antes y después. La comprobación imprime, por cada ventana y cada página, la caja del pie, la de la placa
y la de cada texto (posición dentro del pie, ancho y alto, tamaño de letra, peso, color y alineación): **210
renglones, idénticos antes y después** (`cmp`). Ninguna excepción en ninguna de las 14 corridas. Es una medida,
no una vista: nadie miró el pie en una pantalla.

### Criterios de la enmienda 8, punto 4 (salida real, sobre `b5b92e1`)
```
grep -rn 'SelectionArea' lib | wc -l                                            -> 0   (antes, 1)
grep -rn 'selectionOnForest' lib | wc -l                                        -> 0   (antes, 2)
grep -rn 'DefaultSelectionStyle' lib | wc -l                                    -> 0   (no lo pide el criterio)
grep -c 'asoprado2008@yahoo.es' lib/widgets/common/app_footer.dart              -> 1
grep -c 'atencionalciudadanoasoprado@gmail.com' lib/widgets/common/app_footer.dart -> 1
grep -c '318 390 25 25 - 318 415 20 37' lib/widgets/common/app_footer.dart      -> 1
grep -c 'Km 1 vía Prado - Purificación' lib/widgets/common/app_footer.dart      -> 1
grep -c '7:00 am - 12:30 pm y 2:00 pm - 6:00 pm' lib/widgets/common/app_footer.dart -> 1
git diff --stat b5b92e1~1 b5b92e1 -- lib
   lib/theme/app_colors.dart          |  6 ------
   lib/widgets/common/app_footer.dart | 37 ++++++++++++++++---------------------
   2 files changed, 16 insertions(+), 27 deletions(-)
```
El mensaje del commit es el del punto 5 de la enmienda, letra a letra (`diff` entre `plan.md:2532-2543`, sin su
sangría, y `git log -1 --format=%B b5b92e1`: solo la línea `Co-Authored-By`). `git show --check b5b92e1`: sin
avisos.

### Criterio de aceptación de F3, entero (salida real, sobre `b5b92e1`)
```
comprobación de interfaz, sobre details_screen.dart, photo_gallery_screen.dart, photo_viewer_screen.dart
y lib/widgets/catalog/photo_viewer.dart                                          -> 0, 0 y 0 líneas
grep ... lib/widgets/common/app_back_button.dart | grep -v 'Colors\.transparent' -> 0 líneas
grep (el de F2) sobre app_footer.dart, app_logo.dart y app_top_bar.dart          -> 0 líneas
grep -c 'AppBackButton' lib/screens/details_screen.dart                          -> 2
grep -c 'AppBackButton' lib/screens/photo_gallery_screen.dart                    -> 1
grep -c '_photoCountLabel' lib/screens/photo_gallery_screen.dart                 -> 0
grep -cE "'1 foto'|fotos'" lib/screens/photo_gallery_screen.dart                 -> 0
grep -c 'Volver al paquete' lib/screens/photo_gallery_screen.dart                -> 0
grep -c 'packagePhoto(' (app_router, photo_gallery_screen, photo_viewer_screen)  -> 1, 1 y 1
grep -rnE 'showDialog|Dialog\.fullscreen' <las tres del visor> | wc -l           -> 0
grep -c 'package:go_router' lib/widgets/catalog/photo_viewer.dart                -> 0
grep -rn 'Router.neglect' lib | wc -l                                            -> 1 (enmienda 7)
grep -rn "Key('viewer_no_photo')" lib | wc -l                                    -> 1
grep -rn 'Incluye:' lib | wc -l                                                  -> 3
grep -rn "Key('details_includes')" lib | wc -l                                   -> 1
grep -c 'catalogService: services.catalogService' lib/app_router.dart            -> 2
grep -rnE 'import .*(screens|widgets)/|BuildContext|Navigator\.|go_router' \
     lib/view_models lib/services | wc -l                                        -> 0
grep -rn 'MaterialPageRoute(' lib | wc -l                                        -> 5
grep -rnE 'Navigator\.push' lib | wc -l                                          -> 5
git ls-files test/catalog_service_test.dart test/package_addresses_test.dart \
     test/photo_viewer_test.dart | wc -l                                         -> 3   (antes, 2)
grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l                       -> 34  (antes, 30)
grep -rn EcoturApp test | wc -l                                                  -> 1   (antes, 0)
grep -rnE 'package:http/|abstractions/' lib/screens lib/widgets lib/view_models | wc -l -> 0
grep -rnE 'FLUTTER_TEST|Platform\.environment|TickerMode\.of' lib | wc -l        -> 0
grep -c '^version: 0.2.0+1' pubspec.yaml                                         -> 1
git diff --stat b5b92e1~1 b5b92e1 -- <la lista del criterio de F3>
   lib/widgets/common/app_footer.dart | 37 ++++++++++++++++---------------------
   1 file changed, 16 insertions(+), 21 deletions(-)
```
**La última línea no sale vacía, y es lo que la enmienda 8 autoriza:** el criterio de F3 pide que esa lista "no dé
salida" (`plan.md:1525-1532`), y la lista nombra `app_footer.dart`. Sobre `2cd436b`, el commit de la fase, sigue sin
dar salida; sobre el de cierre da ese archivo y ningún otro de la lista. La enmienda lo dice con su propio
renglón: "`git diff --stat` de este commit sobre `lib/` toca solo `app_footer.dart` y, si hace falta,
`app_colors.dart`".

### Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (229 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Antes de tocar nada, la misma compuerta dio formato 0, análisis 0 y 225 pruebas, código 0. Sobre los tres
archivos tocados: `dart format --output=none --set-exit-if-changed` da "Formatted 3 files (0 changed)", código 0;
`flutter analyze` da "No issues found!", código 0. `flutter build web` no se corrió.

### Pruebas (225 de antes y 4 nuevas; ninguna borrada, ningún caso editado)
- **`test/package_addresses_test.dart` (4, nuevo; `testWidgets`).** Monta `EcoturApp` por una dirección, a
  1280 × 800, con su propia `SessionService()` sin sesión abierta, el `CatalogService` y el `ApiClient` reales, y la
  red doblada con el doble generado (`HeldNetwork`, de `test/catalog_service_test.dart`), que no responde hasta que
  la prueba lo dice. Corrida sola: 4 en verde.
  - (21) `/paquetes/1`: 1 petición del catálogo y, con él, 1 de disponibilidad del paquete 1.
  - (22) `/paquetes/1/fotos`: 1 petición del catálogo y 1 de disponibilidad del paquete 1.
  - (23) `/paquetes/1/fotos/2`: 1 petición del catálogo; el visor abre en la segunda foto ("2 / 5"); "siguiente"
    deja la dirección en `/paquetes/1/fotos/3` y la tecla de flecha, en `/paquetes/1/fotos/4`, sin otra petición y
    sustituyendo la entrada del historial (`replace`: verdadero, verdadero); "Cerrar" deja `/paquetes/1/fotos`, con
    una entrada propia (falso).
  - (24) `/paquetes/1/fotos/9`, con cinco fotos: `Key('viewer_no_photo')`, la dirección no cambia, y su botón lleva
    a `/paquetes/1/fotos`.
- **Comprobado que puede fallar, y que el bloqueante era real.** En una copia de `9b86af6` fuera del repositorio
  (`git archive`, con un `.env` de relleno que solo dice `API_URL=http://localhost:8000`; el del repositorio no se
  leyó ni se copió) y la prueba dentro: **0 en verde y 4 en rojo,** con "RenderBox was not laid out:
  RenderFractionalTranslation…" bajo `MultiSelectableSelectionContainerDelegate._flushAdditions`
  (`widgets/selectable_region.dart:2446`). En el repositorio, con el arreglo: 4 en verde. No repetí la corrida del
  auditor sin el filtro de `NetworkImageLoadException` (`gaps.md`: fallan la 23 y la 24): la doy por buena.
- `flutter-test-sanitizer`, como checklist, sobre la prueba nueva: lo único doblado es la red, con el doble
  generado (1, 2); la aplicación se monta entera, con su tema (5); se busca por `Key` y por tipo, y lo único que se
  afirma como texto es el contador del visor y la dirección de cada foto (6); cada espera es un `pump` o un
  `pumpAndSettle` tras soltar una respuesta (7); los ayudantes de la red se importan, no se repiten (8); los
  nombres dicen el caso (9); las cuatro pueden fallar (10). No reescribí ninguna prueba: el plan pedía no
  cambiarle nada.

### Qué cambia a la vista, y qué mirar a mano
**Ningún agente vio el pie en un navegador.** Lo que el código hace ahora, y lo que hay que confirmar:

| Pantalla | Estado | Teléfono (375 px) | Escritorio (1280 px) |
|---|---|---|---|
| Pie (el mismo en la portada, el detalle y las fotos) | Con los cinco datos | Debe verse como antes de este commit: la placa, la frase y los cinco datos, centrados, en una columna, sin cortar un correo. **Lo único que cambia:** mantener el dedo sobre un correo ya no lo selecciona | Como antes: centrado, dos filas (tres datos y dos). **Lo único que cambia:** arrastrar el ratón sobre un dato ya no lo selecciona (antes salía un fondo verde claro) ni Ctrl+C lo copia. No son enlaces: lo serán en la fase G |
| Detalle, página de fotos y visor | Abiertos o recargados por su dirección (`#/paquetes/83`, `#/paquetes/83/fotos`, `#/paquetes/83/fotos/2`) | — | Con la consola del navegador abierta: **no debe salir "RenderBox was not laid out"**. Si antes de este commit salía, ya no; si nunca salió en el navegador, tampoco ahora. Vuelve a la portada con la flecha y baja al pie: se ve entero |

Lo demás de la parada visual de F3 no cambia: las tablas "Qué mirar a mano" de este documento y de
`handoff-F2.md`, y los bloques "Revisión visual" de `gaps.md`, con dos filas que este cierre deja viejas: en este
documento, la última de "Qué mirar a mano" ("Pie de la portada, tras recargar en un paquete (el hallazgo)"); en
`handoff-F2.md:113`, "se seleccionan y se copian"; y en `plan.md:2199`, "un correo se puede seleccionar y copiar".
La fila corregida es la de `gaps.md`, "Pie (fila de F2, corregida por la enmienda 8)".

### Textos que lee la persona
Ninguno cambia: ni uno entra ni uno sale. Los cinco datos y la frase del pie, letra a letra, como los dejó F2.

### Desviaciones respecto del plan
1. **`progress.json` lleva dos hashes en `commit` de la fase:** `"2cd436b, b5b92e1"`. La fase tiene dos commits
   de código, cada uno con el mensaje que el plan le fija (el de la fase y el de la enmienda 8). El protocolo
   habla de "hash corto", uno; preferí que el archivo diga los dos a que calle uno.
2. **Este handoff se amplía, no se reescribe.** El protocolo dice "escribe `handoff-<fase>.md`"; el de la pasada
   parcial tiene las decisiones, las medidas y el anexo que `gaps.md` cita por número de línea
   (`handoff-F3.md:525-753`, `:576-585`). Cambié la cabecera (los mismos renglones, 3 y 5 a 7, para no mover
   ninguna línea) y añadí esta sección al final.
3. **El comentario de la clase `AppFooter` cambia,** además de quitarse los dos widgets: decía que los datos se
   pueden seleccionar y copiar, y habría quedado falso (`AGENTS.md` §5). No nombra el widget quitado por su
   nombre, para que el criterio `grep -rn 'SelectionArea' lib` dé 0.
4. **El criterio de F3 sobre `git diff --stat` da una línea en el commit de cierre** (`app_footer.dart`): ver
   arriba. Lo autoriza la enmienda 8.

### Residuales y dudas
- **Qué hace el arreglo en un navegador y en un cliente compilado, no lo sabe nadie.** Ni el defecto ni su
  arreglo se han visto fuera del motor de pruebas.
- **Que los datos ya no se pueden seleccionar ni copiar lo deduzco del código** (un `Text` sin región de
  selección alrededor no se selecciona); no lo medí con un gesto en el motor de pruebas.
- **El filtro de `NetworkImageLoadException`** sigue en la prueba, en sus cuatro casos; el auditor lo aceptó y
  dejó como residual lo que hay detrás: una foto que falla al descargar mientras su página está tapada deja un
  error en la consola (`gaps.md`, bloque de F3).
- **Con la letra del sistema al doble, el pie desborda 42 px a 1280 × 800** (`gaps.md`, bloque de F2, sexto
  hallazgo). No lo toqué ni lo volví a medir: no es de este cierre.
- **`plan.md:2199` y `:2203`** ("Revisión visual") siguen con las dos celdas que las enmiendas 7 y 8 dejaron
  viejas. El plan no es mío: lo anotó el auditor y queda para la sesión Mentor.
- **`handoff-F2.md` y el bloque "Auditoría Fase F2" de `gaps.md`** siguen nombrando `selectionOnForest` y el
  `SelectionArea` del pie: son historia de aquella fase y no se editan.
- **La skill `design-system`** nunca listó `selectionOnForest`: con él fuera del tema, ahí no queda nada por hacer
  sobre ese valor (Residual 13 sigue por lo demás).
- **Para la fase G:** el correo y los celulares del pie pasan a ser enlaces (enmienda 7, punto 3); `_ContactLine`
  sigue pintando cada valor con un `Text`.
- **Línea base para lo que siga:** formato 0, análisis 0, 229 pruebas, 34 `testWidgets`.

### Comprobaciones añadidas (no quedan en el repositorio)
Carpeta temporal, que se puede perder:
`C:\Users\dalde\AppData\Local\Temp\claude\s\149021431502\scratchpad\f3close\`.
- `footer_probe_test.dart` (se corre desde el repositorio con `flutter test <ruta>`, sin copiar nada dentro):
  monta `AppShell` con una página vacía y con una larga, en 7 tamaños de ventana, con las fuentes del
  repositorio, e imprime las cajas del pie. Salidas: `footer_before.txt` y `footer_after.txt`.
- `pre\`: copia de `9b86af6` (`lib`, `test`, `assets`, `pubspec.yaml`, `pubspec.lock` y
  `analysis_options.yaml`), con el `.env` de relleno y la prueba nueva. Salida: `pre-addresses.txt` (4 en rojo).
- `addresses_after.txt` (la prueba sola, en el repositorio: 4 en verde); `gate-after.txt` y, un nivel arriba,
  `f3close-gate-before.txt` (las dos corridas de la compuerta); `plan_msg.txt` y `real_msg.txt` (el mensaje).

### Qué no pude comprobar
- Cómo se ve el pie, ni nada de esta fase: ningún agente ve una pantalla.
- El defecto y su arreglo en un navegador (Chrome, cliente de depuración y compilado).
- `flutter build web`.
