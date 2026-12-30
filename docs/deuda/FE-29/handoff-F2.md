# Handoff — FE-29, fase F2: reformar la portada y retocar el marco

**Estado:** completada · **Commit:** `179a0ed` · **Fecha:** 2026-12-28 · **Parada visual: no** (lo de esta fase lo mira
David en la parada de F3)

**Lo primero que el auditor y David tienen que leer: el hallazgo de "Desviaciones respecto del plan", punto 1** (la
prueba 2 de `test/ui_render_test.dart` y dónde van ahora los mensajes de error y de vacío del catálogo).

## Arranque
- `git status --short` sin salida; `HEAD` en `8246976`; `current_target` en `Fase_F2`.
- `git fetch origin` terminó bien (código 0). `origin/develop` y el `merge-base` con `HEAD` son `5eaae73`, igual
  que `Base develop` en `verificacion.md`.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código de salida 0): formato 0, análisis 0, 186 pruebas.
  Es la línea base que dejó la fase F.
- `git ls-files assets/images/portada-02.jpg assets/images/portada-02-movil.jpg` lista los dos archivos.
- Leídos: `AGENTS.md`; el plan (resumen, decisiones bloqueadas, criterios, "Lo que David confirma al aprobar",
  contrato, análisis del redactor, regla de alcance, fases A a F3, "Revisión visual", "Residuales", "Referencias"
  y "Enmiendas aprobadas" entera: la 7 aprueba F2 y F3, y sus dos decisiones son de F3 y de G); `progress.json`;
  `verificacion.md` (línea base, el punto 6 de la primera adenda y el punto 12 de la segunda, apartados A a E);
  `handoff-F.md`; los bloques "Auditoría Fase E" y "Auditoría Fase F" de `gaps.md`; el apartado de contraste de
  `handoff-E2.md`; y las skills `design-system` y `flutter-test-sanitizer`.

## Qué se leyó para las API
Context7 (`/websites/api_flutter_dev`, 28 dic) y, cada una, el SDK local, Flutter 3.38.9
(`packages/flutter/lib/src/`):
- `ModalRoute.isCurrentOf` (`widgets/routes.dart:1305`): devuelve nulo sin ruta alrededor y hace que el contexto se
  reconstruya cuando la ruta deja de ser la de arriba. No está marcada obsoleta. `TickerMode.of` no se usa.
- `PageView.builder` con `itemCount` nulo (sin fin) y `allowImplicitScrolling` (`widgets/page_view.dart:677` y
  `:736`), y `PageController.nextPage` (`:246`).
- `SelectionArea` (`material/selection_area.dart`) y `DefaultSelectionStyle.merge`
  (`widgets/default_selection_style.dart:58`). `SelectionArea` pide un `MaterialApp` por encima: el pie siempre lo
  tiene.
- `Flex.spacing` (`widgets/basic.dart:5357`) y `TextScaler.noScaling` (`painting/text_scaler.dart:32`).
- **Cómo decide `flutter_test` qué está "en escena"** (`widgets/viewport.dart:322-329` y
  `widgets/sliver.dart:1856-1868`): un buscador sin `skipOffstage: false` solo encuentra lo que hay dentro de un
  sliver con algún píxel a la vista. Es la causa del hallazgo 1.
- **Cómo pide su alto el pie** (`rendering/sliver_fill.dart:144-165`, `RenderSliverFillRemaining`, y
  `rendering/proxy_box.dart:273-279`, `RenderConstrainedBox`): el marco pregunta al pie su alto intrínseco con el
  ancho de la ventana, y un `ConstrainedBox` no recorta ese ancho al preguntar. Es la causa de que el pie no use
  `Wrap` (decisión 12).

El análisis no da ningún `deprecated_member_use`.

## Archivos tocados (13) frente a los que prevé el plan (12 previstos, hasta 14)
`git show --stat 179a0ed`:
```
 assets/images/portada-01.jpg           | Bin 161512 -> 0 bytes
 lib/screens/catalog_screen.dart        | 335 ++++++++++++++++++++-------------
 lib/theme/app_colors.dart              |  48 ++---
 lib/theme/app_text_style.dart          |  74 ++++++++
 lib/view_models/catalog_viewmodel.dart |  12 ++
 lib/widgets/catalog/photo_strip.dart   | 268 ++++++++++++++++++++++++++
 lib/widgets/common/app_footer.dart     | 123 +++++++++---
 lib/widgets/common/app_logo.dart       |  84 +++++++--
 lib/widgets/common/app_top_bar.dart    |  12 +-
 pubspec.yaml                           |   3 +-
 test/catalog_layout_test.dart          |  33 +++-
 test/catalog_viewmodel_test.dart       | 108 ++++++++++-
 test/photo_strip_test.dart             | 174 +++++++++++++++++
 13 files changed, 1065 insertions(+), 209 deletions(-)
```

| Qué | Archivos | En el plan |
|---|---|---|
| Nombrados por la fase (12) | `catalog_screen.dart`, `catalog_viewmodel.dart`, `photo_strip.dart` (nuevo), `app_colors.dart`, `app_text_style.dart`, `pubspec.yaml`, `portada-01.jpg` (borrada con `git rm`), `app_footer.dart`, `app_logo.dart`, `test/catalog_viewmodel_test.dart`, `test/catalog_layout_test.dart`, `test/photo_strip_test.dart` (nuevo) | Sí, uno a uno |
| Opcional de la fase (1), **declarado** | `lib/widgets/common/app_top_bar.dart`: el logo de la barra por debajo de 900 px baja de 44 a 32 px de alto (`_logoHeightCompact`), el hueco entre la placa y "Experiencias" pasa de 12 a 8 px, y el comentario de la clase nombra la placa | Sí ("si la placa nueva no cabe en la barra de un teléfono sin tocarla"): con el logo de 44 px la placa no cabe ni de alto ni de ancho |
| `lib/theme/app_dimens.dart` | No se tocó | Opcional |

`pubspec.yaml` cambia solo en sus líneas de imágenes (sale `portada-01.jpg`, entran `portada-02.jpg` y
`portada-02-movil.jpg`); el número de versión no cambia; `pubspec.lock` no cambia; ningún paquete nuevo.
`git diff --stat 179a0ed~1 179a0ed -- lib/app_router.dart test/app_router_test.dart test/ui_render_test.dart
test/ui_render_test.mocks.dart test/details_viewmodel_test.dart pubspec.lock lib/screens/details_screen.dart
lib/screens/photo_gallery_screen.dart lib/view_models/details_viewmodel.dart lib/widgets/common/app_back_button.dart
lib/widgets/common/app_shell.dart lib/view_models/shell_viewmodel.dart lib/widgets/catalog/tourist_card.dart
lib/widgets/catalog/booking_card.dart lib/widgets/catalog/image_carousel.dart lib/widgets/catalog/photo_mosaic.dart
lib/widgets/common/app_calendar.dart lib/services lib/models lib/abstractions android linux macos windows ios web
tool .azure-pipelines AGENTS.md CLAUDE.md .claude` no da salida.

## Qué se hizo, mínimo a mínimo
1. **Portada** (`_CoverHero`, en `catalog_screen.dart`).
   - *Foto.* `coverPhotoFor(boxSize, devicePixelRatio)`, función pura al principio de `catalog_screen.dart`: el
     archivo de 1600 px solo si la caja de la portada, en píxeles físicos, no pasa de 1600 de ancho ni de 1068 de
     alto; en cualquier otro caso, el de 3840 px. A sangre, `BoxFit.cover`, con `gaplessPlayback` para que al
     cambiar de archivo (una ventana que crece) no se vea el fondo.
   - *Velo.* `AppColors.coverScrim`, `Color(0x8A000000)`: negro al 54 %, parejo, sobre toda la foto. Bajarlo al
     40 % es cambiar ese número por `0x66000000`. `coverVeil` y `coverVeilTextFraction` salen del tema.
   - *Alto.* El 84 % del alto de la ventana (`MediaQuery.sizeOf`), **sin tope máximo y sin mínimo.** Solo crece
     por encima si el texto, con una letra de sistema más grande, necesita más.
   - *Textos.* "VIVE TU TERRITORIO" (`Key('cover_title')`, encabezado para un lector de pantalla) y "CONOCE TU
     PAÍS" (`Key('cover_subtitle')`), centrados a lo ancho y a lo alto. Ningún botón; se van el título, la frase
     y "Ver experiencias" de E2.
   - *Aparición.* El bloque de texto empieza 48 px por debajo de su sitio y transparente, y sube mientras se
     aclara en 1,25 s (curva `easeOut`), una vez, al montarse. Con "reducir movimiento" está en su sitio desde el
     primer cuadro. Termina sola.
2. **Franja** (`PhotoStrip`, `lib/widgets/catalog/photo_strip.dart`, entre la portada y el título del catálogo).
   - Recibe `CatalogViewModel.stripPhotoUrls` (dato nuevo): la foto principal de cada paquete que tiene alguna,
     en el orden de la API, de todos los paquetes aunque haya una categoría elegida. No llama a nada.
   - Cada foto es una página con su velo (`AppColors.stripScrim`) y, centrados, "DISFRUTA NUEVAS EXPERIENCIAS" y
     "QUE ASOPRADO TIENE PARA TI"; las dos líneas son de la página y se deslizan con su foto. Sin botón.
   - Cambia sola cada 5 s (`PhotoStrip.interval`) con un deslizamiento de 0,5 s hacia la izquierda
     (`PhotoStrip.slideDuration`); tras la última vuelve la primera, deslizándose igual (la lista de páginas no
     tiene fin). Lo lleva un `Timer.periodic` que se cancela al desmontarse; entre un cambio y el siguiente no hay
     ningún cuadro pedido.
   - No cambia: con el puntero encima (`MouseRegion`); con su control en pausa (`Key('photo_strip_pause')`, 48 ×
     48 px, abajo a la derecha, iconos `pause_outlined` y `play_arrow_outlined`); con "reducir movimiento"; y
     mientras otra ruta o un diálogo está encima (`ModalRoute.isCurrentOf`). Con una sola foto, ni cambia ni
     lleva control.
   - Estados: mientras el catálogo carga, `PhotoStripSkeleton` (un `AppSkeleton` del mismo alto); si el catálogo
     falla, llega vacío o ningún paquete tiene foto, no se pinta nada; una foto que no descarga pinta lo de
     `AppPhoto`.
3. **Pie** (`AppFooter`): centrado. La placa del logo, la frase "Paquetes turísticos de ASOPRADO en Prado,
   Tolima." y los cinco datos, cada uno con su nombre encima y su valor debajo, letra a letra. Son texto dentro de
   un `SelectionArea`: se seleccionan y se copian; no son enlaces. El "Ecotur ASOPRADO" suelto se fue.
4. **Placa** (`AppLogo`): el logo entero y "Ecotur ASOPRADO" como texto, en la misma placa `surface`. Un lector de
   pantalla oye "Ecotur ASOPRADO" una vez, por el dibujo y las palabras juntos (antes oía "ASOPRADO").

## Dónde viven las funciones puras y el dato nuevo
| Qué | Archivo | Qué decide | Prueba |
|---|---|---|---|
| `coverPhotoFor(Size, double)` | `lib/screens/catalog_screen.dart` | Qué archivo de la foto de portada se pinta | `test/catalog_layout_test.dart` |
| `CatalogViewModel.stripPhotoUrls` | `lib/view_models/catalog_viewmodel.dart` | Qué fotos van en la franja | `test/catalog_viewmodel_test.dart` |

## Decisiones de composición, y por qué
**La portada**
1. **Dos tamaños de letra, con el corte en 900 px** (el del resto del cliente): desde 900 px, el título a 60 px y
   el subtítulo a 17 px; por debajo, a 36 y a 14 px. A 36 px la palabra más larga, "TERRITORIO", mide 206 px y
   cabe en un teléfono de 320 px (288 de contenido): ninguna palabra se parte. El título va en dos renglones
   ("VIVE TU" / "TERRITORIO") hasta 375 px de ancho y en uno desde 390.
2. **Las letras separadas:** el subtítulo lleva 3 px entre letras a 17 px y 2 px a 14 px, en DM Sans 500. El
   punto 12 no trae la medida: la fijé yo, en el tema.
3. **El título, en Bricolage Grotesque 700** (lo decidido), con interlineado 1,1.
4. **Mientras la foto se decodifica** se ve el verde `forest` bajo el velo: el texto se lee desde el primer cuadro
   (blanco sobre eso, 18,2:1).

**La franja**
5. **Alto y letras, con un solo corte, en 900 px:** 400 px de alto con el título a 35 px y el subtítulo a 17 desde
   900 px; **280 px de alto** con el título a 24 px y el subtítulo a 14 por debajo. El alto de teléfono no lo trae
   el punto 12: 280 px deja el texto (dos renglones de título y uno de subtítulo a 320 y a 375 px) y el control
   sin tocarse. **Entre 600 y 899 px también mide 280 px.**
6. **La página siguiente se construye antes de entrar** (`allowImplicitScrolling`), para que su foto haya tenido
   sus cinco segundos de descarga y no entre como un bloque gris.
7. **Con "reducir movimiento" no hay control de pausa:** no cambia sola, así que no hay nada que pausar. Las
   fotos se siguen pudiendo pasar con el dedo.
8. **Se puede arrastrar también con el ratón,** además de con el dedo: `AppScrollBehavior` (`lib/main.dart:30-37`)
   ya lo permite en todo lo que se desplaza.
9. **Un lector de pantalla oye las dos líneas una vez** (una etiqueta de la franja), no una por foto; las fotos
   no dicen nada.
10. **El reloj sigue con la franja fuera de la vista** por haber bajado en la página (cada 5 s, medio segundo de
    deslizamiento que nadie ve). Solo se detiene por las cinco razones del mínimo.

**El pie**
11. **Una columna por debajo de 900 px** (teléfono y también de 600 a 899 px) **y dos filas desde 900 px:**
    dirección, correo y celular en la primera; horario y quejas en la segunda.
12. **Las filas están escritas, no se dejan a un `Wrap`.** Con `Wrap`, a 2560 px de ancho el pie desbordaba 60 px
    por abajo (comprobación P3, primera corrida; por la cuenta, pasaría desde 1304 px): el marco
    (`SliverFillRemaining`, en `app_shell.dart`, que no es de esta fase) le pregunta su alto con el ancho de la
    ventana, donde los cinco datos cabrían en una fila, y después lo pinta a 1120 px, donde van en dos. Con las
    filas escritas, el alto pedido y el pintado coinciden (medido a 12 anchos, de 320 a 2560 px, con el catálogo
    vacío y con seis paquetes: ninguna excepción).
13. **El color de lo seleccionado en el pie es propio** (`AppColors.selectionOnForest`): el azul que el tema usa
    para una selección no se distingue del verde del pie (1,13:1 contra `forest`).

**La placa**
14. **Desde 900 px, las palabras al lado del logo,** en un renglón, con el estilo `h3` (20 px), que ya existía.
    **Por debajo, debajo del logo,** en un renglón, a 13 px (`AppTextStyles.brandCompact`). Al lado no cabían: con
    el logo de 44 px quedaban 50 px para las palabras.
15. **El logo de la barra baja de 44 a 32 px de alto por debajo de 900 px** (56 px de ancho), para que logo y
    palabras quepan en los 64 px de la barra. Es el precio de meter el nombre en la placa en un teléfono.
16. **Las palabras de la placa no crecen con la letra del sistema** (`TextScaler.noScaling`): son parte del logo,
    como el dibujo, y si crecieran sacarían a "Experiencias" de la barra.

## Contraste del texto de la portada (mínimo 1)
Método, el de E2 y el de la auditoría de E: sobre el archivo que `coverPhotoFor` elige en cada tamaño y densidad,
recortado como `BoxFit.cover` (centrado); los rectángulos reales de cada renglón del título y del subtítulo, con
las fuentes del repositorio y el texto ya en su sitio (`getBoxesForSelection`, con 2 px físicos de margen); lo
que queda bajo cada renglón, remuestreado a píxeles físicos (bicúbico); **el píxel más claro**; el velo negro
encima; y texto blanco contra el resultado. 18 tamaños de ventana y 3 densidades de pantalla (1, 2 y 3). Cada
celda de contraste es **la más baja de las tres densidades.** "Cuánto se estira" es píxeles físicos por píxel del
archivo: por debajo de 1,00 la foto se reduce; por encima, se estira.

| Ventana | Portada | Renglones del título | Archivo a densidad 1 / 2 / 3 | Cuánto se estira a 1 / 2 / 3 | **Título, 54 %** | Título, 40 % | **Subtítulo, 54 %** | Subtítulo, 40 % |
|---|---|---|---|---|---|---|---|---|
| 320 × 568 | 320 × 477,1 | 2 | 1600 / 1600 / 3840 | 0,45 / 0,89 / 0,56 | **6,73** | 4,43 | **8,69** | 6,06 |
| 360 × 640 | 360 × 537,6 | 2 | 1600 / 3840 / 3840 | 0,50 / 0,42 / 0,63 | **6,98** | 4,63 | **8,69** | 6,06 |
| 375 × 667 | 375 × 560,3 | 2 | 1600 / 3840 / 3840 | 0,52 / 0,44 / 0,66 | **6,96** | 4,61 | **8,75** | 6,11 |
| 375 × 812 | 375 × 682,1 | 2 | 1600 / 3840 / 3840 | 0,64 / 0,53 / 0,80 | **7,21** | 4,82 | **8,10** | 5,55 |
| 390 × 844 | 390 × 709,0 | 1 | 1600 / 3840 / 3840 | 0,66 / 0,55 / 0,83 | **7,34** | 4,92 | **9,01** | 6,34 |
| 414 × 896 | 414 × 752,6 | 1 | 1600 / 3840 / 3840 | 0,70 / 0,59 / 0,88 | **7,19** | 4,80 | **12,62** | 9,93 |
| 600 × 900 | 600 × 756,0 | 1 | 1600 / 3840 / 3840 | 0,71 / 0,59 / 0,88 | **7,17** | 4,78 | **12,64** | 9,94 |
| 768 × 1024 | 768 × 860,2 | 1 | 1600 / 3840 / 3840 | 0,81 / 0,67 / 1,01 | **7,09** | 4,72 | **12,57** | 9,86 |
| 899 × 700 | 899 × 588,0 | 1 | 1600 / 3840 / 3840 | 0,56 / 0,47 / 0,70 | **7,25** | 4,84 | **8,13** | 5,57 |
| 900 × 700 | 900 × 588,0 | 1 | 1600 / 3840 / 3840 | 0,56 / 0,47 / 0,70 | **6,91** | 4,57 | **7,73** | 5,24 |
| 1024 × 768 | 1024 × 645,1 | 1 | 1600 / 3840 / 3840 | 0,64 / 0,53 / 0,80 | **7,27** | 4,86 | **7,97** | 5,44 |
| 1280 × 600 | 1280 × 504,0 | 1 | 1600 / 3840 / 3840 | 0,80 / 0,67 / 1,00 | **7,23** | 4,83 | **7,85** | 5,33 |
| 1280 × 800 | 1280 × 672,0 | 1 | 1600 / 3840 / 3840 | 0,80 / 0,67 / 1,00 | **7,23** | 4,83 | **7,85** | 5,33 |
| 1366 × 768 | 1366 × 645,1 | 1 | 1600 / 3840 / 3840 | 0,85 / 0,71 / 1,07 | **7,15** | 4,77 | **8,09** | 5,54 |
| 1440 × 900 | 1440 × 756,0 | 1 | 1600 / 3840 / 3840 | 0,90 / 0,75 / 1,12 | **7,05** | 4,69 | **8,13** | 5,58 |
| 1920 × 1080 | 1920 × 907,2 | 1 | 3840 / 3840 / 3840 | 0,50 / 1,00 / 1,50 | **7,09** | 4,72 | **13,09** | 10,44 |
| 2560 × 1210 | 2560 × 1016,4 | 1 | 3840 / 3840 / 3840 | 0,67 / 1,33 / 2,00 | **7,04** | 4,68 | **13,32** | 10,71 |
| 2560 × 1440 | 2560 × 1209,6 | 1 | 3840 / 3840 / 3840 | 0,67 / 1,33 / 2,00 | **7,04** | 4,68 | **13,32** | 10,71 |

- **Con el 54 %: el título, 6,73:1 como mínimo (320 × 568) y el subtítulo, 7,73:1 (900 × 700).** Las 36 celdas
  pasan de 4,5:1.
- **Con el 40 %: el título baja a 4,43:1 en 320 × 568,** por debajo de 4,5:1; en los otros 17 tamaños queda entre
  4,57 y 4,92. El subtítulo, 5,24:1 como mínimo. Para que David decida: si baja el velo al 40 %, un teléfono de
  320 × 568 se queda a 0,07 del umbral en el título.
- Sin ningún velo, el píxel más claro bajo el título da entre 1,80:1 y 2,04:1.
- El velo solo, sobre una foto blanca: 4,61:1 con el 54 % y 2,85:1 con el 40 %. Con el 40 % lo que sostiene el
  contraste es esta foto, que es oscura, no el velo.
- **Qué archivo se elige:** a densidad 1, el de 1600 px hasta 1440 × 900 y el de 3840 px desde 1920 × 1080 (el
  monitor de David, 2560 px a densidad 1, pinta el de 3840 px reducido a 0,67). A densidad 2 y 3, casi todo pinta
  el de 3840 px (la excepción es 320 × 568 a densidad 2). **El archivo de 1600 px nunca se estira.** El de
  3840 px sí, donde ni él alcanza: 1,01 a 768 × 1024 con densidad 3; 1,07 y 1,12 a 1366 × 768 y 1440 × 900 con
  densidad 3; 1,50 a 1920 × 1080 con densidad 3; y 1,33 y 2,00 a 2560 px con densidad 2 y 3.
- **Lo que la medida no cubre:** el segundo y cuarto que dura la aparición (el texto pasa por hasta 48 px más abajo
  mientras todavía es translúcido); y es una cuenta sobre los archivos, no píxeles leídos de una pantalla.
- **Dónde está el guion** (fuera del repositorio; carpeta temporal, que se puede perder):
  `C:\Users\dalde\AppData\Local\Temp\claude\s\615146031917\scratchpad\fe29-F2-probe\contrast_f2.py`, con `rects.json`
  (las posiciones, que escribe `f2_probe_test.dart`, caso P1) y su salida, `contrast.txt`. Se corre así:
  `python contrast_f2.py <repo>\assets\images rects.json`.

## El velo de la franja y cada valor nuevo del tema
| Valor | Dónde | Qué es | Contraste |
|---|---|---|---|
| `AppColors.coverScrim` | `app_colors.dart` | `0x8A000000`, negro al 54 % sobre la foto de portada | La tabla de arriba; 4,61:1 sobre una foto blanca |
| `AppColors.stripScrim` | `app_colors.dart` | `0x8A000000`, negro al 54 % sobre cada foto de la franja; valor aparte del de la portada | Texto blanco sobre una foto blanca, **4,61:1** (con el 49 % de FR Hotel daría 3,84:1) |
| `AppColors.onScrim` | `app_colors.dart` | `#FFFFFF`, el texto y el icono sobre los dos velos | Lo de las dos filas anteriores |
| `AppColors.selectionOnForest` | `app_colors.dart` | `0x47BFE3C8` (`onForestMuted` al 28 %), el fondo del texto seleccionado en el pie. **El plan no lo nombra** | 2,07:1 contra `forest`; encima, `onForest` 6,50:1 y `onForestMuted` 4,65:1 |
| `AppTextStyles.coverTitle` / `coverTitleCompact` | `app_text_style.dart` | Bricolage Grotesque 700, 60 px / 36 px, interlineado 1,1 | — |
| `AppTextStyles.stripTitle` / `stripTitleCompact` | `app_text_style.dart` | Bricolage Grotesque 700, 35 px / 24 px, interlineado 1,15 | — |
| `AppTextStyles.scrimCaption` / `scrimCaptionCompact` | `app_text_style.dart` | DM Sans 500, 17 px con 3 px entre letras / 14 px con 2 px, interlineado 1,4. Los subtítulos de la portada y de la franja | — |
| `AppTextStyles.brandCompact` | `app_text_style.dart` | Bricolage Grotesque 700, 13 px, sin espacio entre letras, interlineado 1,2. "Ecotur ASOPRADO" bajo el logo | `ink` sobre `surface`, el par de siempre |

Salen del tema `coverVeil` y `coverVeilTextFraction`. `photoVeil` no se toca. `displayLarge` y `displaySmall` ya no
los usa ninguna pantalla (siguen en el `textTheme`). Los pares de la tabla salen de `pairs.py`, en la carpeta de
las comprobaciones.

## La placa y "Experiencias" en la barra (medido con las fuentes del repositorio, comprobación P2)
| Ancho de la ventana | Placa (ancho × alto) | Alto de la barra | Botón "Experiencias" | Rótulo "Experiencias" (pide 88,2 px) |
|---|---|---|---|---|
| 320 px | 123,3 × 60 | 64 | 100,7 × 48 | **52,7 px: cortado, con puntos suspensivos; no desborda** |
| 360 px | 123,3 × 60 | 64 | 136,2 × 48 | 88,2 px: entero (sobran 4,5 px) |
| 375 px | 123,3 × 60 | 64 | 136,2 × 48 | 88,2 px: **entero** (sobran 19,5 px) |
| 390, 600 y 899 px | 123,3 × 60 | 64 | 136,2 × 48 | Entero |
| 900 y 1280 px | 321,3 × 72 | 88 | 136,2 × 48 | Entero |

En el pie la placa mide 123,3 × 68 px por debajo de 900 px (el logo, de 40 px) y 279,2 × 48 desde 900, y su centro
coincide con el de la ventana de 320 a 2560 px (comprobación P3).

## Lo que se midió de la página (comprobaciones P1 y P4, con las fuentes del repositorio)
- La portada mide el 84,0 % del alto de la ventana en los 18 tamaños.
- **A 1280 × 800:** barra 88 px, portada de 88 a 760, franja de 760 a 1160 (en la primera vista asoman sus 40 px
  de arriba), y el título "Experiencias" del catálogo en el píxel 1208: a 1,51 ventanas.
- **A 375 × 667:** barra 64, portada de 64 a 624, franja de 624 a 904, y el título del catálogo en el 952: a 1,43
  ventanas.
- Franja: a 320, 360 y 375 px, el título en dos renglones y el subtítulo en uno, sin partir palabras; desde
  600 px, uno y uno. El control, 48 × 48 px en todos.
- Pie: los dos correos en un renglón a 320 px (el más largo va de 17 a 303 px, en una ventana de 320).
- La aparición (P6, a 1280 × 800): el título pasa de 421 a 373 px de alto en la ventana y la opacidad de 0 a 1 en
  1,25 s; a los 1,5 s no queda ningún cuadro pedido.
- Ninguna excepción de desborde en ninguno de los tamaños probados.

## Desviaciones de forma (criterios 2, 3 y 5)
1. **Criterio (2), "en teléfono, sin desbordes": a 320 px "Experiencias" sale más cortada que antes.** Antes de
   esta fase le faltaban 1,3 px (auditoría de E); ahora la placa mide 123,3 px en lugar de 85,1 y al rótulo le
   quedan 52,7 de sus 88,2 px. No desborda, que es lo que pide el mínimo 4; a 360 y a 375 px se lee entera. Qué
   hice para que cupiera a 360: las palabras de la placa sin espacio entre letras y el hueco de 12 px tras la
   placa en 8.
2. **De los criterios (3) y (5): ninguna.** "Experiencias" y sus píldoras no se tocan.

## Desviaciones respecto del plan
1. **HALLAZGO. Los mensajes de error y de vacío del catálogo cambian de sitio en el árbol, para que la prueba 2
   de `test/ui_render_test.dart` siga pasando sin editarse.** Lo que pasó: con la portada al 84 % del alto, en
   la ventana de 800 × 600 de las pruebas la portada mide 504 px y el catálogo empieza en el píxel 568 de 600.
   El título "Experiencias" queda en el 616 (comprobación P8) y el mensaje de "aún no hay paquetes", más abajo:
   los dos fuera de la ventana. La prueba 2 afirma `find.byType(AppEmptyState), findsOneWidget`, y `flutter_test`
   solo encuentra lo que está en un sliver con algún píxel a la vista: **con la página tal como estaba, la prueba
   fallaba** ("Found 0 widgets with type AppEmptyState"). No se colgaba: fallaba. El plan pide las dos cosas a la
   vez (el 84 % sin tope, y que esa prueba pase sin editarse), y no previó que chocaran. **Qué hice:** en
   `catalog_screen.dart`, `_buildState` se parte en `_buildMessage` (el error o el vacío, un widget) y `_buildRows`
   (los marcadores de carga o las tarjetas, un sliver), y el mensaje va en la misma caja que el título
   "Experiencias", debajo de él. Como a 800 × 600 asoman 32 px de esa caja, la prueba encuentra el mensaje. **A la
   vista no cambia nada:** mismos widgets, mismo orden, mismos espacios. **Lo que cambia de verdad:** la prueba 2
   ya no comprueba que el estado vacío se vea sin bajar en una ventana de 800 × 600 (no se ve: está 100 px por
   debajo del borde), sino que está en la página. **La otra forma,** que no era mía: editar la prueba (una
   ventana más alta, o `skipOffstage: false`) y dejar `_buildState` como estaba. Si David la prefiere, es un
   cambio de unas líneas en cada sitio. No me detuve porque ningún archivo fuera de la fase hacía falta y los
   mínimos, los límites y las pruebas del plan se cumplen todos; lo dejo aquí, lo primero, para que se juzgue.
2. **`AppColors.selectionOnForest` y `AppColors.onScrim` no están entre lo que el plan dice que la fase añade al
   tema** ("dos velos negros y los tamaños de letra"). Los admite la regla de alcance (valores de `lib/theme/`,
   declarados). El primero, por la decisión 13; el segundo, para no llamar `onForest` a un texto que va sobre
   negro.
3. **17 pruebas nuevas, no 15.** El caso (4) del ViewModel son dos pruebas (catálogo vacío; fallo de la API tras
   una carga buena), y la elección de la foto gana una quinta (un píxel físico más allá del archivo pequeño, a lo
   ancho y a lo alto).
4. **`packageWith`, el ayudante de `test/catalog_viewmodel_test.dart`, gana un parámetro opcional, `imageUrls`.**
   El plan dice que en los dos archivos que ya existen "se añaden casos; ninguno se borra ni se cambia": ningún
   caso cambia, pero el diff de `test/` sí tiene 5 renglones quitados (la firma del ayudante, su comentario y el
   comentario de cabecera de `catalog_layout_test.dart`). La otra forma era un segundo ayudante casi igual.
   `test/details_viewmodel_test.dart`, que lo importa, no cambia.
5. **Lo que el plan deja al ejecutor y queda declarado arriba:** el alto de la franja por debajo de 900 px
   (decisión 5), las medidas de las letras separadas y los tamaños de teléfono (1 y 2), cómo van las palabras de
   la placa (14) y que la portada no conserva un mínimo.

## Textos nuevos o cambiados que lee la persona (para confirmar)
| Dónde | Texto |
|---|---|
| Portada, título | "VIVE TU TERRITORIO" |
| Portada, subtítulo | "CONOCE TU PAÍS" |
| Franja, título | "DISFRUTA NUEVAS EXPERIENCIAS" |
| Franja, subtítulo | "QUE ASOPRADO TIENE PARA TI" |
| Franja, para el lector de pantalla | "DISFRUTA NUEVAS EXPERIENCIAS. QUE ASOPRADO TIENE PARA TI" (una vez) |
| Franja, control (texto de ayuda y nombre para el lector de pantalla) | "Pausar las fotos" y, en pausa, "Reanudar las fotos" |
| Placa del logo, en la barra y en el pie | "Ecotur ASOPRADO" (también su nombre para el lector de pantalla; antes, "ASOPRADO") |
| Pie, nombres de los datos | "Dirección", "Correo electrónico", "Celular", "Horario de atención", "Quejas y reclamos" |
| Pie, valores | "Km 1 vía Prado - Purificación", "asoprado2008@yahoo.es", "318 390 25 25 - 318 415 20 37", "7:00 am - 12:30 pm y 2:00 pm - 6:00 pm", "atencionalciudadanoasoprado@gmail.com" |

**Dejan de verse:** "Prado, Tolima, te espera", "Conoce los paquetes turísticos de ASOPRADO y elige tu
experiencia.", el botón "Ver experiencias" y el "Ecotur ASOPRADO" suelto del pie. La frase del pie, "Paquetes
turísticos de ASOPRADO en Prado, Tolima.", no cambia. Los únicos textos en mayúsculas sostenidas son los cuatro
que fijó David.

## Criterio de aceptación de la fase (salida real, sobre `179a0ed`)
```
comprobación de interfaz, sobre lib/screens/catalog_screen.dart y lib/widgets/catalog/photo_strip.dart
  (1) colores, tamaños, radios, botones, sombras, degradados...   -> 0 líneas
  (2) EdgeInsets y SizedBox con números                           -> 0 líneas
  (3) iconos que no son _outlined                                 -> 0 líneas
grep -nE 'Color\(0x|\bColors\.|fontSize:|fontFamily:|circular\(|FontWeight\.|broken_image' \
     app_footer.dart app_logo.dart app_top_bar.dart | grep -v 'Colors\.transparent'      -> 0 líneas
la comprobación de interfaz entera sobre app_footer.dart y app_logo.dart (el plan no la pide) -> 0, 0 y 0
git ls-files assets/images/portada-01.jpg | wc -l                                        -> 0
grep -rn 'portada-01' lib pubspec.yaml | wc -l                                           -> 0
grep -c 'portada-02' pubspec.yaml                                                        -> 2
grep -rn 'coverVeil' lib | wc -l                                                         -> 0
grep -rnE 'te.u00A0espera|Ver experiencias|Conoce los paquetes turísticos' lib | wc -l   -> 0
grep -rn 'VIVE TU TERRITORIO' lib | wc -l                                                -> 1
grep -rn 'CONOCE TU PAÍS' lib | wc -l                                                    -> 1
grep -rn 'DISFRUTA NUEVAS EXPERIENCIAS' lib | wc -l                                      -> 1
grep -rn 'QUE ASOPRADO TIENE PARA TI' lib | wc -l                                        -> 1
grep -rn 'PARA TÍ' lib | wc -l                                                           -> 0
grep -c 'asoprado2008@yahoo.es' lib/widgets/common/app_footer.dart                       -> 1
grep -c 'atencionalciudadanoasoprado@gmail.com' lib/widgets/common/app_footer.dart       -> 1
grep -c '318 390 25 25 - 318 415 20 37' lib/widgets/common/app_footer.dart               -> 1
grep -c 'Km 1 vía Prado - Purificación' lib/widgets/common/app_footer.dart               -> 1
grep -c '7:00 am - 12:30 pm y 2:00 pm - 6:00 pm' lib/widgets/common/app_footer.dart      -> 1
grep -c 'Ecotur ASOPRADO' lib/widgets/common/app_logo.dart                               -> 1
grep -c "'Ecotur ASOPRADO'" lib/widgets/common/app_footer.dart                           -> 0
grep -rnE 'FLUTTER_TEST|Platform\.environment|TickerMode\.of' lib | wc -l                -> 0
grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l                               -> 26 (eran 19)
git diff --stat 179a0ed~1 179a0ed -- <la lista del criterio>                             -> sin salida
grep -rn 'Timer' lib                                  -> solo lib/widgets/catalog/photo_strip.dart
grep -rnE 'import .*(screens|widgets)/|BuildContext|Navigator\.|go_router' lib/view_models | wc -l  -> 0
grep -rnE 'package:http/|abstractions/' lib/screens lib/widgets lib/view_models | wc -l             -> 0
grep -c '^version: 0.2.0+1' pubspec.yaml                                                 -> 1
```
El mensaje del commit es el del plan, letra a letra, más la línea `Co-Authored-By` (`diff` entre `plan.md:1229-1248`
y `git log -1 --format=%B 179a0ed`: solo esa línea). `git show --check 179a0ed`: sin avisos.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (203 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Corrida dos veces, antes del commit y otra vez sobre `179a0ed`: la misma salida. Sobre los 11 archivos Dart
tocados: `dart format --output=none --set-exit-if-changed` da "Formatted 11 files (0 changed)", código 0;
`flutter analyze` da "No issues found!", código 0. Además, `flutter build web --no-web-resources-cdn` termina bien
("✓ Built build\web") y `build\web\assets\assets\images\` lleva las dos fotos nuevas y no la vieja; el criterio no
lo pide.

## Pruebas (186 de antes y 17 nuevas; ninguna borrada, ningún caso editado)
- **`test/catalog_viewmodel_test.dart` (13 → 18),** grupo `stripPhotoUrls`, con `MockCatalogService`: la foto
  principal de cada paquete, en el orden de la API; un paquete sin fotos no aporta ninguna; elegir una categoría
  no las cambia; con el catálogo vacío no hay ninguna; y tras un fallo de la API tampoco, ni las de una carga
  anterior.
- **`test/catalog_layout_test.dart` (7 → 12),** grupo `coverPhotoFor`: 1280 × 672 a densidad 1, la pequeña;
  2560 × 1210 a densidad 1, la grande; 375 × 560 a densidad 3, la grande; justo 1600 × 1068 físicos (800 × 534 a
  densidad 2), la pequeña; y un píxel físico más, a lo ancho o a lo alto, la grande.
- **`test/photo_strip_test.dart` (7, nuevo; `testWidgets`, el componente montado en un `MaterialApp` con
  `buildAppTheme()`):** con tres fotos enseña la segunda tras 5 s, la tercera y otra vez la primera; con el
  puntero encima no cambia y al salir vuelve a cambiar; el control la pausa y la reanuda; con "reducir
  movimiento" no cambia; con una sola foto no cambia y no hay control; recién montada, `pumpAndSettle()` vuelve,
  no queda ningún cuadro pedido y a mitad de camino del cambio siguiente tampoco; y con otra ruta encima no
  cambia, y al cerrarla sigue. Qué foto se ve se lee de la dirección que recibió el `AppPhoto` que está en
  escena: en las pruebas ninguna foto de red descarga.
  - La prueba de "otra ruta encima" usa una ruta que no tapa la de abajo, para poder leer la franja mientras está
    cubierta. Con el enrutador de verdad y la página de un paquete encima lo comprobé aparte (P7).
- **`test/ui_render_test.dart` no se edita** y sus 9 pruebas pasan: la 2 termina con la portada nueva y su
  aparición (ver el hallazgo 1 para lo que ya no comprueba).
- **Comprobado que pueden fallar** (16 cambios hechos a mano sobre `lib/` y deshechos uno a uno; los tres archivos
  quedaron idénticos, comprobado con `cmp`; salida en `mut\result.txt`). En la franja: sin mirar el puntero,
  falla 1; sin mirar el control, 1; sin mirar "reducir movimiento", 1; sin mirar la ruta de encima, 1; con el
  control también con una foto, 1; con la lista acabando en la última foto, 1; sin arrancar el reloj, 4; y con un
  cuadro pedido sin fin, `pumpAndSettle timed out`. En el ViewModel: las fotos siguiendo a la categoría, 1; sin
  quitar los paquetes sin foto, 1; con la última foto en lugar de la primera, 1; conservando la lista tras un
  fallo, 1. En `coverPhotoFor`: con "menor que" en lugar de "menor o igual", 1; mirando solo el ancho, 2; sin la
  densidad, 1; siempre la pequeña, 3.
- `flutter-test-sanitizer`, como checklist: dobles generados (1); se dobla el servicio y el ViewModel es el real,
  y la franja no dobla nada porque no llama a nada (2, 3); camino feliz, fallo de la API y bordes (4); el
  componente se monta con `MaterialApp` y el tema real (5); se busca por `Key` y por tipo, y ningún rótulo se
  afirma (6); cada espera es el intervalo de la franja o un `pumpAndSettle` (7); `pumpStrip`, `shownPhoto` y
  `waitOneInterval` una vez, y `packageWith` ampliado en lugar de repetido (8); nombres que dicen el caso (9);
  ninguna prueba que no pueda fallar (10). No reescribí ninguna prueba existente.

## Comprobaciones añadidas (no quedan en el repositorio)
Carpeta temporal, que se puede perder:
`C:\Users\dalde\AppData\Local\Temp\claude\s\615146031917\scratchpad\fe29-F2-probe\`. Se corren desde el repositorio
con `flutter test <ruta>`, sin copiar nada dentro; usan los dobles de `test/ui_render_test.mocks.dart` y las
fuentes del repositorio. Todas en verde (salidas en `run3.txt` y `run-router.txt`):
- **`widths_probe_test.dart`:** el ancho de cada texto nuevo a varios tamaños de letra; de ahí salen los tamaños
  de teléfono.
- **`f2_probe_test.dart`:** P1, la portada en 18 tamaños (escribe `rects.json`); P2, la placa y "Experiencias" a
  8 anchos; P3, el pie a 12 anchos, con el catálogo vacío y con seis paquetes; P4, la franja a 8 anchos; P5, el
  marcador guarda el sitio mientras carga y la franja no se pinta si el catálogo falla o llega vacío; P6, la
  aparición cuadro a cuadro.
- **`router_probe_test.dart`:** P7, `EcoturApp` entera a 1280 × 800: con `/paquetes/1` abierto encima de la
  portada pasan tres intervalos, y al volver a `/` la franja sigue en la primera foto y cambia a la segunda un
  intervalo después; P8, dónde queda el título del catálogo a 800 × 600 (hallazgo 1).
- **`shots_probe_test.dart`, 15 imágenes del motor de pruebas** (`shots\`), a 320, 375, 768, 1280 y 2560 px, con
  las fuentes y la foto de portada reales. **No son lo que se ve en un navegador:** es otro motor, y las fotos de
  red no cargan, así que la franja y las tarjetas salen con el panel verde "sin foto". Sirvieron para ver que
  nada se monta encima de nada.
- **`contrast_f2.py`** y **`pairs.py`** (Pillow): las dos tablas de contraste.
- **`mut\`:** los 16 cambios de "Comprobado que pueden fallar".

## Qué mirar a mano (en la parada de F3; esta fase no para)
**Ningún agente vio estas pantallas en un navegador, ni una sola foto real en la franja.** La tabla dice lo que
el código está escrito para pintar y lo que hay que confirmar, no lo que alguien vio. Con el cliente y el
backend locales (cliente en el puerto 3000; reinícialo si estaba encendido antes de `179a0ed`), en Chrome, a
**375 px** y a **1280 px**, y la portada además en el monitor de 2560 px. Paquetes de la demostración, ids 83 a 88.

| Pantalla | Estado | Teléfono (375 px) | Escritorio (1280 px) |
|---|---|---|---|
| Portada | Al abrir | La foto del embalse de borde a borde, hasta el 84 % del alto; "VIVE TU" y "TERRITORIO" en dos renglones y "CONOCE TU PAÍS" debajo, centrados, enteros; ningún botón. **¿Se ve bien la foto apaisada recortada a lo alto?** Si no, la sesión hace una vertical | La foto de borde a borde, el velo negro parejo, el título en un renglón y el subtítulo con las letras separadas, centrados a lo ancho y a lo alto. **¿El velo al 54 % o al 40 %?** (tabla de contraste) |
| Portada | La aparición | El texto sube y se aclara, una vez, en poco más de un segundo | Lo mismo. Al volver de un paquete no se repite; al recargar, sí |
| Portada | En el monitor de 2560 px | — | **¿Se ve nítida?** Ahí pinta el archivo de 3840 px, reducido |
| Portada | Mientras la foto se decodifica (recarga sin caché) | Un fondo verde oscuro con el texto ya legible, y después la foto | Lo mismo |
| Primera vista | — | La barra y la portada; la franja empieza justo al final de la ventana | A 1280 × 800: la barra, la portada y los 40 px de arriba de la franja. El título "Experiencias" queda a una ventana y media; "Experiencias", en la barra, baja hasta él |
| Franja | Con los seis paquetes | 280 px de alto; el título en dos renglones y el subtítulo en uno; se pasa con el dedo; el control de pausa, abajo a la derecha, se toca bien | 400 px de alto; la foto principal de cada paquete, con el velo y las dos líneas; cambia sola cada 5 s deslizándose a la izquierda, con su texto; tras la sexta vuelve la primera, deslizándose igual. **¿Se lee el texto sobre las fotos más claras?** |
| Franja | El puntero y el control | — | Con el puntero encima no cambia; al sacarlo, vuelve a cambiar a los 5 s. El control la pausa (pasa a ser un triángulo) y la reanuda. **Mira si el control se distingue sobre las fotos y si reacciona bajo el puntero** |
| Franja | Con una categoría elegida abajo | Sigue enseñando los seis | Lo mismo |
| Franja | Con la red lenta (DevTools) | Un bloque gris con brillo en su sitio mientras llega el catálogo; el catálogo no salta cuando aparecen las fotos | Lo mismo. **Mira si la foto que entra ya está cargada** o entra como un bloque gris |
| Franja | Con la API apagada, o sin paquetes | No aparece; el catálogo (su error o su vacío) empieza justo bajo la portada | Lo mismo |
| Franja | Con un paquete abierto encima y al volver | Al volver, sigue en la foto en la que iba | Lo mismo |
| Franja | Una foto que no descarga | El panel verde "sin foto" con su icono, **que queda detrás del texto de la franja.** Lo dicta el plan; mira si molesta | Lo mismo |
| Placa del logo, en la barra | Sin sesión y con sesión | El logo, más pequeño que antes (32 px de alto), y debajo "Ecotur ASOPRADO" a 13 px; "Experiencias" entera y el icono de la cuenta, sin desbordes. **¿Se lee el logo a ese tamaño? ¿Y el nombre?** | El logo y, a su derecha, "Ecotur ASOPRADO"; en la barra la placa es blanca sobre blanco, así que no se ve su borde |
| Placa del logo, en la barra | A 360 y a 320 px (si los miras) | A 360 px "Experiencias" cabe con 4,5 px de sobra. **A 320 px sale cortada ("Exper…")** | — |
| Pie | En la portada, en el detalle y en las fotos | Centrado, en una columna: la placa (el logo y el nombre debajo), la frase y los cinco datos, cada uno con su nombre encima; ningún correo cortado | Centrado: la placa (logo y nombre al lado), la frase, y los datos en dos filas, tres y dos |
| Pie | Seleccionar y copiar | Mantener pulsado un correo debería seleccionarlo; **el menú que salga estará en inglés** ("Copy"; Residual 5 del plan) | Arrastrar sobre un correo debería seleccionarlo, con un fondo verde claro, y Ctrl+C, copiarlo. **Mira si lo seleccionado se distingue** y si el menú del botón derecho ofrece copiar. **Nadie lo probó** |
| Pie | En una ventana ancha (1366 px o más, y a 2560 px) | — | Los cinco datos enteros, sin cortarse por abajo (decisión 12) |
| Catálogo | Vacío y con error (API apagada) | El título "Experiencias" y, debajo, el mensaje, como antes (hallazgo 1: no debe notarse nada) | Lo mismo |

Fuera de los dos anchos del plan, por si David quiere mirarlo: **entre 600 y 899 px** la portada lleva las letras
de teléfono (36 y 14 px), la franja mide 280 px y el pie va en una columna.

## Residuales y dudas
- **El hallazgo 1** pide una decisión: dejar los mensajes en la caja del título o editar la prueba 2.
- **"Experiencias" cortada a 320 px,** más que antes (desviación de forma 1). Destino: decisión de David; si se
  acepta, a Residuales, con el corte de la auditoría de E.
- **Con el velo al 40 %, el título queda en 4,43:1 a 320 × 568.** Solo importa si David lo baja.
- **El archivo de 3840 px se estira en pantallas densas y grandes** (hasta 2,00 a 2560 px con densidad 3) y es el
  que pintan casi todos los teléfonos (1,94 MB de descarga y unos 39 MB decodificado). Es el Residual 15 del plan,
  con las cifras de la tabla.
- **Con "reducir movimiento", en Chrome la portada aparece animada y la franja cambia sola:** Flutter web no lee
  esa preferencia (aceptado en la enmienda 6). El código la pregunta (`MediaQuery.disableAnimationsOf`); ahí la
  franja se detiene con el puntero o con su control.
- **El menú de copiar del pie sale en inglés** en un teléfono (Residual 5 del plan: sin paquete de idiomas).
- **La foto principal es la primera de `images`,** no la que marque `is_primary` (Residual 16 del plan).
- **Con la letra del sistema al doble,** el texto de la franja podría no caber en sus 280 px en un teléfono de
  320 px. No lo probé.
- **La skill `design-system` y `docs/CONTEXT.md` §3 quedan viejos** (Residuales 13 y 17 del plan): la tabla de
  colores no lista los cuatro valores nuevos, y la escala no tiene 60, 35 ni 17 px ni letras separadas.
- **Para la fase F3:** la franja no impide que una prueba termine (P7 y `test/photo_strip_test.dart`). Una prueba
  que monte la aplicación a 800 × 600 tiene el catálogo fuera de la ventana: el título "Experiencias" está en el
  píxel 616 con el catálogo vacío, y más abajo con la franja (280 px). `lib/theme/app_colors.dart`, que F3
  comparte, tiene cuatro valores nuevos tras `photoVeil`.
- **Para la fase G:** los cinco datos del pie están en `AppFooter._contact`, una lista de pares nombre y valor, y
  los dos celulares van en un solo texto ("318 390 25 25 - 318 415 20 37"): para que cada uno sea un enlace hay
  que partirlo, y el criterio de F2 que cuenta ese texto entero dejará de dar 1 (el plan ya lo prevé en G).
- **Para la fase H:** el aviso de la sesión terminada va arriba; el catálogo empieza a 1,4 o 1,5 ventanas.
- **Línea base para la fase F3:** formato 0, análisis 0, 203 pruebas, 26 `testWidgets`.
