# Handoff — FE-29, fase F4: el logo en una pieza y el marco ordenado

**Estado: COMPLETA.** Commit de la fase: `c689e0d` (`feat(ui): make the logo one piece and tidy the frame`).
Fecha: 2026-12-28. Rama `item/fe-29`. **Parada visual: sí** (plan, fase F4): falta `/auditar FE-29 F4` y que David
mire el logo, la barra, el pie, la separación y "Más información" antes de la fase G.
**Ningún agente vio estas pantallas en un navegador.** Lo que este documento da son medidas del motor de pruebas,
con las fuentes y el logo del repositorio.

## Arranque
- `git status --short`: sin salida. `HEAD` en `2cdffa0`; `current_target` en `Fase_F4`, pendiente.
- `git fetch origin` terminó bien (código 0). `git rev-parse --short origin/develop` y el `merge-base` con `HEAD`
  dan `5eaae73`, igual que `Base develop` en `verificacion.md:330`.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código de salida 0): formato 0, análisis 0, 229 pruebas.
  Es la línea base que declara el cierre de `handoff-F3.md`; no es peor que la de la verificación (formato 0,
  análisis 0). Tras correrla, `git status` no marcó ninguno de los archivos generados.
- **Leído:** `AGENTS.md`; `verificacion.md` entera, con sus dos adendas (el punto 12 G, renglón a renglón);
  `progress.json`; del plan, el resumen, las decisiones bloqueadas, los criterios, "Lo que David confirma al
  aprobar" (puntos 1 a 24), el contrato, el análisis del redactor, la regla de alcance, **la fase F4 entera,** la
  "Verificación final", la "Revisión visual", los "Residuales", las "Referencias" y las "Enmiendas aprobadas"
  (la 9 es la de esta fase); de `handoff-F2.md`, desde "El velo de la franja" hasta el final; de `handoff-F3.md`,
  el "Cierre de la fase"; los bloques "Auditoría Fase F2" y los dos "Auditoría Fase F3" de `gaps.md` (sus
  hallazgos; no sus tablas de revisión visual); el ADR-0009; y las skills `design-system` y
  `flutter-test-sanitizer`.
- **No leído entero:** las fases A a F3 y G a L del plan. De G y de H leí solo lo que nombran del pie, del enlace
  y del logo (el mínimo 8 de G y el 7 de H), para no estorbarles. Los ADR 0001 a 0008 no los releí: esta fase no
  toca lo que deciden.

## Qué se leyó para las API
- `Baseline` (`widgets/basic.dart`; `RenderBaseline`, `rendering/shifted_box.dart:1490-1565`, SDK local 3.38.9) y
  Context7 (`/websites/api_flutter_dev`, que avisa de que no sabe si su página es la de la 3.38.9): sienta la
  línea base del hijo a una distancia dada del borde superior de su caja. Es lo que cita el plan en "Referencias".
- `RenderSliverFillRemaining.performLayout` (`rendering/sliver_fill.dart:150-166`, SDK local): pide
  `getMaxIntrinsicHeight` con el ancho del visor y pinta con ese alto. Es la causa que el plan da del desborde.
- `AlertDialog` y `Dialog` (`material/dialog.dart:274`, SDK local): sin `constraints`, un diálogo solo tiene
  ancho mínimo (280 px); de ahí la desviación 1.
- `showDialog`, `Row.spacing`, `Column.spacing`, `Wrap` y `FittedBox` ya se usaban en `lib/` o son del núcleo;
  no se consultaron aparte. Ningún paquete nuevo.

## Archivos tocados (9) frente a los que prevé el plan (9 previstos, hasta 11)
`git show --stat c689e0d`:
```
 lib/screens/catalog_screen.dart        |  20 +++-
 lib/screens/details_screen.dart        |  42 ++++++-
 lib/theme/app_colors.dart              |   9 ++
 lib/theme/app_text_style.dart          |  20 ++--
 lib/widgets/auth/consent_checkbox.dart |  39 +------
 lib/widgets/common/app_footer.dart     | 199 ++++++++++++++++++++++-----------
 lib/widgets/common/app_link.dart       |  48 ++++++++
 lib/widgets/common/app_logo.dart       | 111 +++++++++++-------
 lib/widgets/common/app_top_bar.dart    |  24 ++--
 9 files changed, 339 insertions(+), 173 deletions(-)
```
Son los nueve que la fase nombra, uno a uno. Los dos opcionales no se tocaron: `lib/theme/app_dimens.dart` (el
alto del logo queda en una constante de la barra y otra del pie) ni `lib/widgets/catalog/photo_strip.dart` (la
banda se pinta en la pantalla). Ninguno de `test/`. `pubspec.yaml`, `pubspec.lock` y `assets/` no cambian.

| Archivo | Qué cambia |
|---|---|
| `app_logo.dart` | El logo es una pieza: el archivo de ASOPRADO y la palabra "Ecotur" como texto, encima, en su hueco. Se van las palabras de al lado y de debajo, sus tres separaciones y la consulta del ancho |
| `app_top_bar.dart` | Una sola barra: `_height = 88` y `_logoHeight = 64` a todos los anchos. Se van `_heightCompact` y `_logoHeightCompact` |
| `app_footer.dart` | Rehecho: de izquierda a derecha desde 900 px, apilado por debajo; sin rótulos de más; sin `AppContent`; `AppFooter.contactEmail`, pública |
| `app_link.dart` (nuevo) | `AppLink`: el enlace subrayado que era `_InlineLink`, con su mismo `build`, renglón a renglón |
| `consent_checkbox.dart` | Usa `AppLink`; se va `_InlineLink`. Su cadena no cambia |
| `catalog_screen.dart` | La banda de 48 px sobre la franja y sobre su marcador de carga |
| `details_screen.dart` | El enlace "Más información" al final de "Qué incluye" y su diálogo |
| `app_colors.dart` | Entra `logoWord` |
| `app_text_style.dart` | Entra `logoWord`; sale `brandCompact` |

## Qué se hizo, mínimo a mínimo
1. **El logo, una sola pieza.** `AppLogo` compone la pieza al tamaño en el que la palabra tiene el tamaño de
   letra del tema (150 px) y la escala entera, con `FittedBox`, al `height` que recibe. La palabra va en un
   `Stack` sobre el archivo, sentada en su línea base con `Baseline`. Las tres fracciones son constantes con
   nombre en `app_logo.dart`: `_wordRightFraction` (0,961), `_wordBaselineFraction` (0,556) y `_wordSizeFraction`
   (0,286). En `lib/widgets/` no hay ningún tamaño de letra: el 150 está en `AppTextStyles.logoWord`. La palabra
   no crece con la letra del sistema (`TextScaler.noScaling`). La placa `surface`, con su relleno de 4 px, se
   queda. Un lector de pantalla recibe un solo nodo, "Ecotur ASOPRADO", marcado como imagen (medido, L6).
2. **La barra.** 88 px de alto y logo de 64 a todos los anchos (propuesta (t), Enmienda 9).
3. **El pie.** Desde 900 px, una fila: la placa con el logo a 64 px; el contacto sin rótulos (los dos celulares
   en un renglón, la dirección, el correo); y "Atención" con el horario y "Quejas y reclamos" con su correo.
   Debajo, centrada y en la letra pequeña (`label`, 13 px), la frase. Por debajo de 900 px, los mismos bloques
   apilados en ese orden. Los cinco datos, letra a letra; texto corriente, sin enlaces ni región de selección.
   **No desborda con la letra al doble:** el pie ya no usa `AppContent`; lleva su contenido a su ancho con un
   `Padding` cuyo relleno lateral sale del ancho de la ventana (`max(margen, (ancho − 1120) / 2)`), que es la
   forma que el plan trae "leída en el SDK y sin ensayar". `app_shell.dart` y `app_content.dart`, sin tocar.
4. **48 px entre la portada y la franja.** `Padding` con `AppSpacing.section` arriba, alrededor de la franja y
   de su marcador de carga; sin franja no hay banda (propuesta (w)). El tema no gana ningún valor.
5. **"Más información".** `AppLink` con `Key('details_more_info')`, último hijo del `Wrap` de "Qué incluye".
   Abre un `AlertDialog` del tema: título "Más información", la frase del plan con el correo leído de
   `AppFooter.contactEmail`, y `AppButton.secondary` "Cerrar". No llama a nada. Sin bloque no hay enlace.

## Decisiones de composición, y por qué
1. **El pie en teléfono va centrado** (propuesta (v): "cómo se alinean lo compone el ejecutor y lo declara"). La
   placa, las tres líneas de contacto, los dos datos con su palabra encima y la frase comparten el eje. La otra
   forma, todo a la izquierda con la frase centrada debajo, mezcla dos alineaciones en una columna estrecha.
   Entre 600 y 899 px el pie es el de teléfono.
2. **En escritorio los tres bloques se reparten el ancho** (`MainAxisAlignment.spaceBetween`): la placa al borde
   izquierdo del contenido, "Atención" y "Quejas y reclamos" acabando en el derecho, y el contacto entre los dos,
   con el mismo hueco a cada lado (256,6 px a 1280). Van alineados por arriba. El texto de cada columna empieza
   en su borde izquierdo.
3. **La frase del pie baja de 14 a 13 px** (`bodySmall` → `label`), porque el punto 12 G.3 la pide "pequeña".
   Sigue en `onForestMuted`.
4. **Entre el contacto y los datos rotulados no hay línea ni recuadro:** solo espacio (20 px en teléfono).
5. **El enlace y las etiquetas de su renglón van centrados entre sí** (`WrapCrossAlignment.center`). El enlace
   mide 48 px de alto, para tocarlo; una etiqueta, 37. El renglón que lleva el enlace es por eso 11 px más alto
   que los otros, y sus etiquetas quedan 5,5 px más abajo de lo que irían solas. La otra forma, alinear por
   arriba, deja el texto del enlace 5,5 px por debajo del de la etiqueta de al lado.
6. **El tamaño al que se compone la pieza sale de la letra del tema:** alto = 150 / 0,286 = 524,5 px, y no los
   525 del archivo. Así las tres fracciones del plan viven en `app_logo.dart` y el tamaño de letra, en el tema.
   Como la pieza se escala entera, ese medio píxel no llega a la pantalla (tabla de abajo).
7. **El alto del logo son dos constantes iguales,** una en la barra y otra en el pie (`_logoHeight = 64`), y no
   un valor de `app_dimens.dart`: son dos decisiones (propuestas (t) y (u)) que David puede cambiar por separado.

## El logo, medido junto a la maqueta
Motor de pruebas, fuentes y archivo del repositorio (L1 y `logo_ink.py`, con Pillow sobre la imagen pintada).
"Caja" es la del texto; "tinta" son los píxeles que no son blancos en el hueco, que en el archivo está en blanco.

| Qué | Maqueta (punto 12 G.1) | Caja del texto | Tinta, con el logo a 525 px |
|---|---|---|---|
| Borde izquierdo | 43,2 % | 43,11 % | 44,13 % |
| Borde derecho | 96,1 % | 96,10 % | 95,87 % |
| Línea base | 55,6 % | 55,60 % | 56,00 % (el pie de las letras redondas) |
| Tamaño de letra | 28,6 % del alto | 28,60 % | — |
| Alto de la "E" | 98 px de 525 | — | 99 px de 525 |

- Las mismas cifras de la caja con el logo a 525, a 64 y a 40 px, y con la letra del sistema al doble: la
  palabra sigue al logo y no a la letra.
- **La "E" con el logo de la barra y con el del pie (los dos a 64 px): 12 px** (medida sobre la imagen a 64 px;
  por la escala, 99 × 64 / 525 = 12,1). El tamaño de letra ahí es 18,30 px. La placa mide 120,15 × 72 px.
- El azul de "ASOPRADO" acaba en la columna 880 del archivo, el 95,76 %; la tinta de la palabra, en el 95,87 %:
  1 px del archivo, 0,1 px con el logo a 64. "SOPRADO" empieza en la fila 311 (59,24 %), 17 px bajo la tinta.
- El color más repetido de la tinta en la imagen pintada es `#009614`, el del tema.
- **No sé si la maqueta midió la caja o la tinta:** doy las dos. Imágenes del motor de pruebas, por si sirven
  para comparar con la maqueta: `shots\logo-525.png`, `logo-64.png` y `logo-40.png` (carpeta de abajo).

## La barra (L2, con seis paquetes y sin sesión)
| Ancho | Placa | Barra | Botón "Experiencias" | Rótulo (pide 88,2 px) | Cuenta |
|---|---|---|---|---|---|
| 320 px | 120,2 × 72 | 88 | 103,8 × 48 | **55,8 px: cortado, con puntos suspensivos; no desborda** | 48 × 48 |
| 360 px | 120,2 × 72 | 88 | 136,2 × 48 | 88,2: entero | 48 × 48 |
| 375 px | 120,2 × 72 | 88 | 136,2 × 48 | 88,2: **entero** | 48 × 48 |
| 600 y 899 px | 120,2 × 72 | 88 | 136,2 × 48 | Entero | 48 × 48 |
| 900 y 1280 px | 120,2 × 72 | 88 | 136,2 × 48 | Entero | 150,8 × 48 ("Iniciar sesión") |

Ninguna excepción en los siete anchos. Antes de la fase la placa medía 123,3 × 60 px por debajo de 900 px y
321,3 × 72 desde 900, y a 320 px al rótulo le quedaban 52,7 px (`handoff-F2.md`).
**Con la letra del sistema al doble** (el plan no lo pide): la placa no cambia; el rótulo pide 176,4 px y sale
cortado a 320 (55,8), a 360 (95,8) y a 375 px (110,8), entero desde 600; ninguna excepción.

## El pie (L3: alto pedido, alto pintado y desborde)
"Pedido" es lo que el marco le pregunta (`getMaxIntrinsicHeight` con el ancho del visor); "pintado", lo que mide
dentro del marco; "necesita", lo que mide el mismo pie suelto, con todo el alto que quiera. **En las 72
combinaciones los tres coinciden y no hay ninguna excepción de desborde** (12 anchos; letra a 1,0, 1,5 y 2,0;
bajo una página más alta que la ventana y bajo una vacía; ventana de 800 px de alto).

| Ancho | Letra 1,0 | Letra 1,5 | Letra 2,0 | Desborde |
|---|---|---|---|---|
| 320 px | 413 | 596 | 847 | 0 |
| 360 px | 413 | 565 | 847 | 0 |
| 375 px | **394** | 565 | 805 | 0 |
| 414 px | 394 | 565 | 724 | 0 |
| 600 px | 394 | 474 | 640 | 0 |
| 899 px | 394 | 474 | 559 | 0 |
| 900 px | 207 | 319 | 395 | 0 |
| 1024 px | 207 | 319 | 393 | 0 |
| 1280 px | **207** | 257 | 393 | 0 |
| 1366 px | 207 | 257 | 393 | 0 |
| 1920 px | 207 | 257 | 393 | 0 |
| 2560 px | 207 | 257 | 393 | 0 |

- **Alto con la letra normal: 394 px a 375 px de ancho y 207 a 1280** (antes, 494 y 273).
- Bajo una página vacía el pie se pinta con su alto, pegado al borde inferior de la ventana; donde no cabe en lo
  que queda bajo la barra (712 px), que es de 320 a 414 px con la letra al doble, la página se desplaza.
- **La misma comprobación, sobre una copia del commit anterior** (`2cdffa0`, con `git archive`, fuera del
  repositorio): con la letra al doble, a 1280 px pedía 418 y necesitaba 460, "A RenderFlex overflowed by 42
  pixels on the bottom" (los 42 px de la auditoría de F2); a 1366, 1920 y 2560 px pedía 376 y necesitaba 460,
  **84 px.** Con la letra a 1,0 y a 1,5, ninguno. La comprobación ve el fallo que la fase quita.
- **Los correos:** con la letra normal, cada uno en un renglón en los 12 anchos; a 320 px el de quejas va de 16,8
  a 303,2 (caben 288 px; pide 286,4). Con la letra a 1,5 o al doble se parte en dos renglones donde no cabe;
  nunca pasa del margen de la página.
- **Dónde queda cada bloque** (L3b, letra normal; "y" desde el borde superior del pie):
  - *A 375 px* (pie de 394): la placa, centrada, de 127,4 a 247,6, y = 32; los celulares en y = 128, la dirección
    en 153 y el correo en 178; "Atención" en 219 y su horario en 238; "Quejas y reclamos" en 271 y su correo en
    290; la frase en 343, en un renglón (a 320 px, en dos). Todos con el centro en el de la ventana.
  - *A 1280 px* (pie de 207): la placa de 80 a 200,2; el contacto desde 456,8 (y = 32, 57 y 82); "Atención" y
    "Quejas y reclamos" desde 913,7 hasta 1200 (y = 32 y 84; sus valores, 51 y 103); la frase, centrada, y = 156.
  - *A 2560 px:* lo mismo, de 720 a 1840: dentro de 1120 px.
  - *A 900 px:* la placa de 24 a 144,2; el contacto desde 266,8; los rotulados de 589,7 a 876.

## La portada y la franja (L4, con seis paquetes)
| Ventana | Barra | Portada | Franja | Título del catálogo |
|---|---|---|---|---|
| 1280 × 800 | 0 a 88 | 88 a 760 | **808** a 1208 | **1256** (1,57 ventanas; antes 1208) |
| 375 × 667 | 0 a 88 | 88 a 648,3 | **696,3** a 976,3 | **1024,3** (1,54 ventanas; antes 952) |

- Mientras carga el catálogo, el marcador de la franja ocupa el mismo sitio (808 a 1208 y 696,3 a 976,3) y el
  título no se mueve cuando llegan las fotos.
- Con el catálogo vacío o con error no hay franja ni banda: el título queda en 808 (a 1280 × 800) y en 696,3 (a
  375 × 667), los 48 px que el catálogo ya traía sobre su título.
- A 1280 × 800 la franja ya no asoma en la primera vista: asoman 40 px de la banda (de 760 a 800). A 375 × 667
  asoman 18,7 px de la banda.

## El margen de la prueba 2 de `test/ui_render_test.dart` (L4b)
**No se editó, y pasa.** A 800 × 600 la barra mide 88 px y la portada va del 88 al 592: la caja del catálogo
empieza en el píxel **592** y asoman **8 px** (el título está en el 640 y `AppEmptyState` en el 692, bajo el
borde). `find.byType(AppEmptyState)` encuentra 1. Es la cuenta del plan. La Enmienda 9, punto 2, deja la ventana
más alta para la fase H; como la prueba sigue pasando, F4 no la toca.

## "Más información" (L5)
| Ancho | Enlace | Dónde | Diálogo | Texto del diálogo |
|---|---|---|---|---|
| 320 px | 117,4 × 48 | En el renglón de la última etiqueta, a su derecha | 240 × 279 | 5 renglones |
| 375 px | 117,4 × 48 | Lo mismo | 295 × 255 | 4 renglones |
| 1280 px | 117,4 × 48 | Lo mismo | 528 × 207 | 2 renglones |

- Con cinco etiquetas de prueba ("Transporte en lancha", "Guía local", "Refrigerio", "Chaleco salvavidas" y
  "Seguro de viaje"). El centro del texto del enlace y el de la última etiqueta están a la misma altura.
- Semántica del enlace: `isLink` verdadero, nombre "Más información".
- El diálogo se abre con un toque y **se cierra con "Cerrar", con Escape y con un toque fuera** (los tres, en
  los tres anchos; ninguna excepción). Lleva un `OutlinedButton` y ningún `FilledButton`: no hay naranja.
- Un paquete sin párrafo `Incluye:`: ni bloque ni enlace (0 y 0).
- El enlace de la casilla de datos del registro, ya como `AppLink` (L6): 48 px de alto, 14 px, negrita,
  `info`, subrayado en `info`, y recibe el toque. `git diff` de `consent_checkbox.dart` y `app_link.dart`: el
  `build` del enlace es el mismo, renglón a renglón.

## Cada valor nuevo del tema, con su contraste
| Valor | Dónde | Qué es | Contraste |
|---|---|---|---|
| `AppColors.logoWord` | `app_colors.dart` | `#009614`, el verde de la maqueta. La palabra "Ecotur" del logo y nada más | Sobre `surface` (`#FFFFFF`), **3,91:1**: por debajo del 4,5:1 de la skill. Lo eligió David (punto 12 G.1); Residual 31 del plan |
| `AppTextStyles.logoWord` | `app_text_style.dart` | Bricolage Grotesque 800, 150 px, interlineado 1, sin espacio entre letras. Nunca se pinta a 150 px: la pieza se escala | — |

Sale `AppTextStyles.brandCompact`. Pares que el pie y el enlace ya usaban, recalculados: `onForest` sobre
`forest`, 13,46:1; `onForestMuted` sobre `forest`, 9,64:1; `info` sobre `canvas`, 8,66:1.

## Desviaciones de forma (criterios 2, 3 y 5)
1. **Criterio (2), "en teléfono, sin desbordes": a 320 px "Experiencias" sigue cortada** ("Exper…"): 55,8 de
   88,2 px (antes, 52,7). No desborda. Es el Residual 33 del plan; a 360 y a 375 px se lee entera.
2. **De los criterios (3) y (5): ninguna.**

## Desviaciones respecto del plan
1. **El texto del diálogo tiene un ancho máximo: `AppSizes.formMaxWidth`, 480 px.** El plan dice "usa el
   diálogo del tema y `AppButton`", y eso usa. Pero un `AlertDialog` es tan ancho como pida su texto: medido sin
   el tope, a 1280 px el diálogo medía 803,4 × 183 px, con la frase en un solo renglón. Con el tope mide
   528 × 207. Es un valor que el tema ya tenía; no se escribe ningún número. Si David prefiere el diálogo sin
   tope, son tres renglones de `details_screen.dart`.
2. **La pieza del logo no se compone a 920 × 525 px exactos** sino a 919,1 × 524,5 (decisión 6). El plan lo
   admite ("si el ejecutor lo resuelve de otra, lo declara").
3. **La frase del pie cambia de estilo,** de `bodySmall` a `label` (decisión 3). El plan dice "pequeña"; no dice
   cuál.
4. **No leí el plan entero** (arriba, "No leído entero"). Mi protocolo dice "`plan.md` completo".
5. **Lo que el plan deja al ejecutor y queda declarado arriba:** el pie en teléfono, centrado (decisión 1); el
   reparto de los tres bloques en escritorio (2); y cómo se alinea el enlace con las etiquetas (5).

## Textos nuevos o cambiados que lee la persona (para confirmar)
| Dónde | Texto |
|---|---|
| Logo, dentro del dibujo | "Ecotur" |
| Pie, palabra sobre el horario | "Atención" |
| Detalle, enlace tras la última etiqueta de "Qué incluye" | "Más información" |
| Diálogo, título | "Más información" |
| Diálogo, texto | "¿Quieres saber más sobre este paquete? Escríbenos a asoprado2008@yahoo.es y te responderemos." |
| Diálogo, botón | "Cerrar" |

**Dejan de verse:** "Ecotur ASOPRADO" al lado y debajo del logo (sigue siendo el nombre de la placa para un
lector de pantalla), y los rótulos "Dirección", "Correo electrónico", "Celular" y "Horario de atención" del pie.
"Quejas y reclamos", los cinco datos y la frase "Paquetes turísticos de ASOPRADO en Prado, Tolima." no cambian
de letra.

## Criterio de aceptación de la fase (salida real, sobre `c689e0d`)
```
comprobación de interfaz, sobre lib/screens/catalog_screen.dart y lib/screens/details_screen.dart
  (1) colores, tamaños, radios, botones, sombras, degradados...   -> 0 líneas
  (2) EdgeInsets y SizedBox con números                           -> 0 líneas
  (3) iconos que no son _outlined                                 -> 0 líneas
grep -nE 'Color\(0x|\bColors\.|fontSize:|fontFamily:|circular\(|FontWeight\.|broken_image' \
     app_logo.dart app_top_bar.dart app_footer.dart app_link.dart consent_checkbox.dart \
     | grep -v 'Colors\.transparent'                                                     -> 0 líneas
grep -cE "['\"]Ecotur['\"]" lib/widgets/common/app_logo.dart                             -> 2
grep -c 'Ecotur ASOPRADO' lib/widgets/common/app_logo.dart                               -> 2
grep -c 'TextScaler.noScaling' lib/widgets/common/app_logo.dart                          -> 1
grep -rn 'brandCompact' lib | wc -l                                                      -> 0   (antes, 2)
git diff --stat c689e0d~1 c689e0d -- assets pubspec.yaml pubspec.lock                    -> sin salida
grep -c '_logoHeightCompact = 32' lib/widgets/common/app_top_bar.dart                    -> 0   (antes, 1)
grep -cE "['\"](Dirección|Correo electrónico|Celular|Horario de atención)['\"]" app_footer.dart -> 0 (antes, 4)
grep -cE "['\"]Atención['\"]" lib/widgets/common/app_footer.dart                         -> 1   (antes, 0)
grep -c 'Quejas y reclamos' lib/widgets/common/app_footer.dart                           -> 1
grep -c 'asoprado2008@yahoo.es' lib/widgets/common/app_footer.dart                       -> 1
grep -c 'atencionalciudadanoasoprado@gmail.com' lib/widgets/common/app_footer.dart       -> 1
grep -c '318 390 25 25 - 318 415 20 37' lib/widgets/common/app_footer.dart               -> 1
grep -c 'Km 1 vía Prado - Purificación' lib/widgets/common/app_footer.dart               -> 1
grep -c '7:00 am - 12:30 pm y 2:00 pm - 6:00 pm' lib/widgets/common/app_footer.dart      -> 1
grep -c 'Paquetes turísticos de ASOPRADO en Prado, Tolima\.' app_footer.dart             -> 1
grep -rn 'SelectionArea' lib | wc -l                                                     -> 0
grep -c 'LayoutBuilder' lib/widgets/common/app_footer.dart                               -> 0
grep -c 'Más información' lib/screens/details_screen.dart                                -> 2   (antes, 0)
grep -c 'Quieres saber más' lib/screens/details_screen.dart                              -> 1   (antes, 0)
grep -c 'te responderemos' lib/screens/details_screen.dart                               -> 1   (antes, 0)
grep -rn "Key('details_more_info')" lib | wc -l                                          -> 1   (antes, 0)
grep -rn 'asoprado2008@yahoo.es' lib | wc -l                                             -> 1   (escrito una vez)
git ls-files lib/widgets/common/app_link.dart | wc -l                                    -> 1   (antes, 0)
grep -rn '_InlineLink' lib | wc -l                                                       -> 0   (antes, 3)
grep -rn 'TextDecoration.underline' lib | wc -l                                          -> 1
git diff c689e0d~1 c689e0d -- lib/widgets/auth | grep -cE '^[+-].*Acepto la política de privacidad' -> 0
grep -rnE 'mailto:|tel:|url_launcher' lib | wc -l                                        -> 0
grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l                               -> 34
git diff --stat c689e0d~1 c689e0d -- <la lista del criterio: test, app_shell, app_content,
     view_models, services, models, abstractions, app_router, main, auth_screen, las dos pantallas
     de fotos, photo_viewer, tourist_card, booking_card, app_calendar, pubspec y assets>  -> sin salida
grep -rnE 'import .*(screens|widgets)/|BuildContext|Navigator\.|go_router' lib/view_models | wc -l -> 0
grep -rnE 'package:http/|abstractions/' lib/screens lib/widgets lib/view_models | wc -l  -> 0
grep -c '^version: 0.2.0+1' pubspec.yaml                                                 -> 1
```
El mensaje del commit es el del plan, letra a letra, más la línea `Co-Authored-By` (`diff` entre
`plan.md:1940-1959`, sin su sangría, y `git log -1 --format=%B c689e0d`: solo esa línea). `git show --check
c689e0d`: sin avisos. Los archivos se añadieron uno a uno.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (229 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Corrida sobre el árbol que es `c689e0d`, justo antes del commit; antes de tocar nada dio lo mismo. Sobre los 9
archivos tocados: `dart format --output=none --set-exit-if-changed` da "Formatted 9 files (0 changed)", código 0;
`flutter analyze` da "No issues found!", código 0. `flutter build web` no se corrió.

## Pruebas
**Ninguna nueva y ninguna editada,** como dicta la fase (propuesta (z)): las 229 pasan sin tocar una ni una
espera, y siguen siendo 34 `testWidgets`. `git diff --stat c689e0d~1 c689e0d -- test`: sin salida.
`flutter-test-sanitizer`, como checklist: no hay prueba nueva sobre la que aplicarla, y no reescribí ninguna.
**Lo que ninguna prueba del repositorio guarda** (lo acepta la propuesta (z)): dónde cae la palabra del logo, que
el pie no desborda con la letra al doble, la banda de 48 px y el diálogo. Lo demuestran las comprobaciones de
abajo, que el auditor puede repetir.

## Comprobaciones añadidas (no quedan en el repositorio)
Carpeta temporal, que se puede perder:
`C:\Users\dalde\AppData\Local\Temp\claude\s\868614201385\scratchpad\fe29-F4-probe\`. Se corren desde la raíz del
repositorio con `flutter test <ruta>`, sin copiar nada dentro; usan los dobles de `test/ui_render_test.mocks.dart`
y las fuentes del repositorio. Todas en verde sobre `c689e0d`.
- **`logo_probe_test.dart`** (L1; con `--update-goldens`, para que escriba las imágenes) y **`logo_ink.py`**
  (Pillow): la caja y la tinta de la palabra. Salidas: `run-logo.txt` y `logo_ink.txt`.
- **`frame_probe_test.dart`:** L2, la barra a 7 anchos y con la letra a 1,0 y a 2,0; L3 y L3b, el pie; L4, la
  portada en cuatro estados; L4b, el margen de la prueba 2; L5, el enlace y el diálogo. Salida: `run-frame.txt`.
- **`foot_probe_test.dart`:** L3 sola, que no necesita dobles, para correrla también sobre el commit anterior.
  Salidas: `run-foot-after.txt` y `run-foot-before.txt` (esta, sobre `pre\`: copia de `2cdffa0` con `git
  archive`, y un `.env` de relleno que solo dice `API_URL=http://localhost:8000`; el del repositorio no se leyó
  ni se copió).
- **`semantics_probe_test.dart`** (L6): el nombre de la placa y el enlace de la casilla. Salida:
  `run-semantics.txt`.
- **`shots_probe_test.dart`, 20 imágenes del motor de pruebas** (`shots\`), a 320 × 568, 375 × 667, 1280 × 800
  y 2560 × 1210: la portada, la banda, el pie, "Qué incluye" y el diálogo. **No son lo que se ve en un
  navegador:** es otro motor y las fotos de red no cargan. Sirvieron para ver que nada se monta encima de nada.
- **`criteria.sh`** y `criteria.txt`: el criterio de arriba. `gate-before.txt` y `gate-after.txt`, un nivel
  arriba: las dos corridas de la compuerta.

## Qué mirar a mano (parada visual de F4)
**Ningún agente vio estas pantallas en un navegador.** La tabla dice lo que el código está escrito para pintar
y lo que hay que confirmar, no lo que alguien vio. Con el cliente y el backend locales (reinicia el cliente si
estaba encendido antes de `c689e0d`), en Chrome, a **375 px** y a **1280 px**, y la barra y el pie además en el
monitor de 2560 px. Los seis paquetes de la demostración (ids 83 a 88), con su párrafo `Incluye:`.

| Pantalla | Estado | Teléfono (375 px) | Escritorio (1280 px) |
|---|---|---|---|
| Logo, en la barra y en el pie | Sin sesión y con sesión | Una pieza en la placa blanca: el logo de ASOPRADO entero y "Ecotur" dentro, en verde, sobre "SOPRADO". Ya no hay palabras debajo. **¿Se lee "Ecotur" con la "E" a 12 px?** | Lo mismo; ya no hay palabras a su derecha. **¿Cae la palabra como en la maqueta (la forma A)?** Compárala con la tabla "El logo, medido junto a la maqueta". **¿Se ve el dibujo tan nítido como antes?** Ahora se pinta dentro de una pieza escalada |
| Logo | Con la letra del sistema agrandada | La palabra no crece ni se sale del logo | Lo mismo |
| Barra | Sin sesión | 88 px de alto (eran 64), logo a 64 px; "Experiencias" entera y el icono de la cuenta, sin desbordes. **¿Te vale ese alto en el teléfono?** | Como estaba: 88 px |
| Barra | A 360 y a 320 px (si los miras) | A 360 px "Experiencias" entera; **a 320 px, cortada ("Exper…")**, como antes | — |
| Pie | En la portada, en el detalle y en las fotos | Apilado y centrado: la placa; los dos celulares en un renglón, la dirección y el correo, sin rótulos; "Atención" con el horario y "Quejas y reclamos" con su correo; la frase, pequeña. Ningún correo cortado. **¿Centrado, o lo prefieres a la izquierda?** | De izquierda a derecha: la placa; el contacto sin rótulos; "Atención" y "Quejas y reclamos", que acaban en el borde derecho del contenido; debajo, pequeña y centrada, la frase. **¿Te vale el reparto, con el contacto en medio?** |
| Pie | En el monitor de 2560 px | — | Dentro de 1120 px: de 720 a 1840 |
| Pie | Los datos | Los cinco, letra a letra; no se seleccionan ni son enlaces (lo serán en G) | Lo mismo |
| Pie | Con la letra del sistema al doble | No se corta por abajo; un correo puede ir en dos renglones | No se corta por abajo (antes se salía 42 px a 1280 y 84 a 2560) |
| Separación | Con los seis paquetes | Una banda de 48 px del color de la página entre la portada y la franja | Lo mismo. **A 1280 × 800 la franja ya no asoma en la primera vista:** asoman 40 px de la banda. **¿48 px, o pruebas otro número?** |
| Separación | Con la red lenta; con la API apagada | La banda también sobre el bloque de carga; sin franja no hay banda y el catálogo empieza donde antes | Lo mismo |
| Más información | Un paquete con "Qué incluye" | Tras la última etiqueta, el enlace subrayado; si no cabe en el renglón, pasa al siguiente; se toca bien. **Mira el renglón del enlace:** es 11 px más alto que los otros (decisión 5) | Lo mismo, a la derecha de la última etiqueta |
| Más información | El diálogo | Título, la frase con el correo y "Cerrar"; se cierra con el botón y tocando fuera | 528 px de ancho, la frase en dos renglones (desviación 1); se cierra también con Escape. El correo todavía no es un enlace |
| Más información | Un paquete sin "Qué incluye" | Ni bloque ni enlace | Lo mismo |
| Registro | La casilla de datos | El enlace de su frase, como antes | Lo mismo |
| Lo demás | — | La portada, la franja, el catálogo y el detalle, como antes; todo empieza 24 px más abajo por la barra | Como antes |

Fuera de los dos anchos del plan: **entre 600 y 899 px** el pie es el de teléfono, apilado y centrado.

## Residuales y dudas
- **El verde de "Ecotur" da 3,91:1 sobre blanco** (Residual 31 del plan): lo decidió David; medido con el valor
  que quedó en el tema.
- **La skill `design-system` queda más vieja** (Residual 31): no lista `logoWord`, y su escala no tiene 150 px.
  Ningún agente edita `.claude/`.
- **El contacto del pie no dice qué es a un lector de pantalla:** sin rótulos, oye los dos números, la dirección
  y el correo, sin más. Es lo que pide el punto 12 G.3 para la vista; no añadí nombres ocultos, porque serían
  textos que el plan no trae. En G el correo y los celulares pasan a ser enlaces. Decide David si hace falta algo.
- **La prueba 2 de `test/ui_render_test.dart` pasa por 8 px** (Residual 32). Cualquier cosa que suba el catálogo
  menos de eso, o lo baje, la rompe: la fase H le da una ventana más alta (Enmienda 9, punto 2).
- **"Experiencias" cortada a 320 px** (Residual 33), y con la letra del sistema al doble también a 360 y a
  375 px. Sin desbordes.
- **El renglón del enlace, 11 px más alto** (decisión 5), y **el diálogo con ancho máximo** (desviación 1): los
  dos se juzgan en la parada.
- **`progress.json` deja `current_target` en `Fase_G`,** como manda mi protocolo. No dice que G pueda empezar:
  faltan la auditoría y la parada visual de F4.
- **`docs/CONTEXT.md`** puede seguir diciendo que esta fase está por escribir o por ejecutar (Residual 35): no es
  mío.
- **Para la fase G:** cada dato del pie es una constante con nombre en `app_footer.dart`; los dos celulares
  siguen en una sola cadena (`_phones`), que G parte en dos enlaces. El diálogo vive en `_Includes`, dentro del
  marco, y lee `AppFooter.contactEmail`. `AppLink` pinta en `info`: sobre el verde del pie G tendrá que darle
  otro color.
- **Para la fase H:** `AppLogo(height: …)` es la pieza entera; no necesita nada más para ir en el diálogo.
- **Línea base para lo que siga:** formato 0, análisis 0, 229 pruebas, 34 `testWidgets`.

## Qué no pude comprobar
- Cómo se ve nada de esto: ningún agente ve una pantalla. Las imágenes de `shots\` son del motor de pruebas.
- Dónde cae la palabra del logo en Chrome y en Android: la medí en el motor de pruebas, con la misma fuente.
- Si la maqueta de la sesión Mentor midió la caja del texto o su tinta: no la tengo.
- El diálogo con un lector de pantalla, y el foco del teclado al abrirlo y al cerrarlo.
- El pie con márgenes laterales del sistema (un teléfono apaisado con muesca).
- `flutter build web`.
