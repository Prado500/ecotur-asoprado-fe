# Handoff — FE-29, fase E2: retocar la portada y el catálogo para que cada paquete destaque

**Estado:** completada · **Commit:** `9e76304` · **Fecha:** 2026-12-26 · **Parada visual: sí** (David vuelve a mirar
la portada y el catálogo antes de la fase F)

## Arranque
- `git status --short` sin salida; `HEAD` en `3629b8e`; `current_target` en `Fase_E2`.
- `git fetch origin` terminó bien (código 0). `origin/develop` y el `merge-base` con `HEAD` son `5eaae73`, igual
  que `Base develop` en `verificacion.md`.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código de salida 0): formato 0, análisis 0, 130 pruebas.
  Es la línea base que dejó la fase E.
- Leídos: `AGENTS.md`; el plan (resumen, decisiones bloqueadas, criterios, "Regla de alcance", fases E y E2,
  "Verificación final", "Revisión visual", "Residuales", "Referencias" y "Enmiendas aprobadas" entera: la que
  nombra esta fase es la 5, que confirma las lecturas (a) a (d)); `progress.json`; el punto 6 de la primera adenda
  de `verificacion.md` y el punto 11 de la segunda; `handoff-E.md`; el bloque "Auditoría Fase E" de `gaps.md`; y
  las skills `design-system` y `flutter-test-sanitizer`.

## Qué se leyó para las API
- **`AnimationController.repeat(count:)`**: Context7 (`/websites/api_flutter_dev`; avisa de que no sabe si su
  página es la de la 3.38.9) y el SDK local, Flutter 3.38.9:
  `packages/flutter/lib/src/animation/animation_controller.dart:717-745` (`repeat`), `:945-959` (`_tick`: cuando
  la simulación termina, detiene el controlador y avisa a quien escucha) y `:1009-1065` (`_RepeatingSimulation`:
  con `count`, termina al cumplir `count` periodos). El valor en que queda no es fijo (es la fracción del
  periodo en el cuadro en que se detecta el final): por eso el bloque se pinta quieto cuando el controlador no
  está animando, y no según su valor.
- **`MediaQuery.disableAnimationsOf` en web**: leído en el SDK local,
  `bin/cache/flutter_web_sdk/lib/_engine/engine/platform_dispatcher.dart:66-72`. Ver el primer residual.

## Archivos tocados (8) frente a los que prevé el plan (8 previstos, hasta 12)
`git show --stat 9e76304`:
```
 lib/screens/catalog_screen.dart       | 184 +++++++++------
 lib/theme/app_colors.dart             |  38 +++-
 lib/widgets/catalog/tourist_card.dart | 409 +++++++++++++++++++++++++---------
 lib/widgets/common/app_photo.dart     |  62 ++++--
 lib/widgets/common/app_skeleton.dart  | 104 ++++++++-
 lib/widgets/common/app_top_bar.dart   |  17 +-
 test/app_photo_test.dart              |  38 ++++
 test/app_skeleton_test.dart           |  75 +++++++
 8 files changed, 712 insertions(+), 215 deletions(-)
```
Son los ocho que la fase nombra, uno a uno, y ninguno más: no hizo falta ninguno de los cuatro opcionales (otros
dos de `lib/theme/`, `catalog_viewmodel.dart` y su prueba) ni ningún widget nuevo en archivo propio.
`CatalogViewModel` no cambia. `pubspec.yaml` y `pubspec.lock` no cambian.

## Qué se hizo, mínimo a mínimo
1. **Catálogo en composición editorial.** `TouristCard` gana `isLead`. `CatalogScreen` pinta el primero de
   `CatalogViewModel.visibleServices` (el orden de la API, con la categoría aplicada) en una fila propia, a todo
   el ancho del contenido, y los demás en filas de dos desde 600 px y de uno en teléfono. Toda tarjeta lleva
   foto, categoría, nombre entero (sin `maxLines`), descripción, `formatCop(basePrice)`, "Para N personas" y
   "Ver detalles"; "Próximamente" sigue saliendo solo de `isComingSoon`. La descripción es `service.description`
   sin tocar, con `maxLines` 2 en la primera y 1 en las demás y `TextOverflow.ellipsis`; si está vacía o solo
   tiene espacios, no se pinta. Los estados vacío y de error no cambian.
2. **La foto de la portada respira.** `AppColors.photoScrim` se borró del tema y de la portada; la portada deja
   de usar `photoVeil` (que conserva su valor para el inicio de sesión y el carrusel). En su lugar,
   `AppColors.coverVeil`, un degradado de `forest` de abajo hacia arriba que se pinta solo detrás del texto.
   Medido otra vez: tabla más abajo.
3. **Marcador animado y "sin foto" propio.** `AppSkeleton` lleva un brillo que lo cruza de izquierda a derecha
   y se detiene solo; con `MediaQuery.disableAnimationsOf` no se mueve. `AppPhoto` distingue tres casos:
   descargando (el marcador), llegó (la foto) y sin dirección o descarga fallida (un panel propio,
   `Key('photo_missing')`). El estado de carga del catálogo toma la forma nueva: uno ancho y una fila de los
   demás.
4. **Frase de la portada:** la constante `_CoverHero._sentence`, en un renglón del código, letra a letra.
5. **Cuenta en teléfono sin sesión:** `Icons.person_outlined` en lugar de `Icons.login_outlined`; sigue yendo a
   `/ingresar` y su nombre (texto de ayuda y lector de pantalla) sigue siendo "Iniciar sesión". Desde 900 px no
   cambia nada.

## Decisiones de composición, y por qué
**El catálogo**
1. **El primero en escritorio (desde 900 px): la foto al lado del texto.** La foto ocupa tres quintos del ancho
   de la tarjeta, en 3:2, y el texto los otros dos, centrado en vertical: categoría, nombre en `h2`, dos
   renglones de descripción en `body`, precio y personas, y "Ver detalles". Es la forma de la noticia que abre
   una página. La foto fija el alto de la tarjeta; si el texto pide más (un nombre muy largo en una ventana
   estrecha), la tarjeta crece y la foto se estira con ella, sin cortar el texto (medido a 900 px con un nombre
   de 104 letras: la tarjeta pasa de 340,8 a 344 px, sin desborde).
2. **El primero en teléfono (menos de 600 px): la misma tarjeta que las demás, un punto más grande.** Foto
   encima en 4:3 (más alta que el 3:2 de las otras: a 375 px, 343 × 257 frente a 343 × 229), nombre en `h2` en
   lugar de `h3` y dos renglones de descripción en `body` en lugar de uno en `bodySmall`. No lleva ningún rótulo:
   va primero porque la API lo da primero.
3. **Entre 600 y 899 px:** el primero va a todo el ancho con la foto encima en 16:9 (a 768 px, 720 × 405) y el
   texto debajo, con dos renglones de descripción; los demás, de a dos por fila, como ya iban a ese ancho en la
   fase E. La foto al lado del texto se reserva para 900 px o más: a 600 px la columna del texto
   se quedaría en 221 px.
4. **Las demás tarjetas no cambian de forma:** foto 3:2 encima, categoría, nombre en `h3`, un renglón de
   descripción en `bodySmall` y `inkMuted`, y abajo el precio, las personas y "Ver detalles", alineados entre
   las dos de una fila. Al pasar de tres a dos por fila, la foto crece sola.
5. **Una fila que no se llena deja su hueco** (ya era así en E): con seis paquetes van uno ancho, dos, dos y
   uno; la última tarjeta queda a media anchura, a la izquierda. El plan dice "los demás van de a dos por fila":
   no la ensanché.
6. **La tarjeta ancha y la normal son el mismo widget** (`TouristCard`, `tourist_card.dart`), y abren el detalle
   en un solo sitio (`_openDetails`), como pide el límite para la fase F.

**La portada**
7. **Qué degradado.** `AppColors.coverVeil`: `forest`, de abajo hacia arriba (como dice la skill; no hay nada
   que declarar sobre la dirección). Tiene dos tramos. En los tres cuartos de abajo, una sola opacidad, 67 %
   (`0xAB`): ahí descansa el texto. En el cuarto de arriba se desvanece hasta transparente, despacio en los dos
   extremos (pasa por 57 %, 34 % y 10 %) para que no se vea un borde.
8. **Alcance: el velo mide lo que mide el texto.** No se pinta sobre la portada entera, sino detrás del bloque
   de texto, de borde a borde de la ventana, y un tercio más alto que el bloque: el texto llena justo el tramo
   de opacidad completa y el tramo que se desvanece queda por encima del título. La relación está en el tema
   (`AppColors.coverVeilTextFraction`, 0,75) y la pantalla la usa para dar el alto; con una letra del sistema más
   grande, el velo crece con el texto y el texto sigue entero dentro del tramo opaco. Lo que queda por encima
   del velo es foto sin nada delante: columna "sin velo arriba" de la tabla.
9. **Opacidad: 67 %, y por qué no menos.** Con 67 % el texto blanco da 4,79:1 incluso sobre una foto blanca: la
   medida ya no depende de esta foto, y cambiarla no obliga a retocar el velo. Sobre `portada-01.jpg` bastaría
   menos: con 62 % (`0x9F`) el mínimo medido es 4,89:1, pero sobre una foto blanca se quedaría en 4,17:1. Es un
   solo valor; si David quiere más foto detrás del texto, es esa cifra.
10. **Dónde descansa el texto:** donde estaba, abajo a la izquierda, con los mismos huecos entre título, frase
    y botón. Cambian dos cosas: 16 px de velo opaco por encima del título (antes, 32 px de margen), y que la
    frase nueva cabe en un renglón desde 600 px y en dos en teléfono (la anterior pedía dos, y
    tres o cuatro en teléfono).
11. **La portada es algo más alta: el 66 % del alto de la ventana en lugar del 60 %** (mismos topes, 360 y
    560 px). Con el texto y su velo abajo, lo que se gana es foto sin velo arriba: a 375 × 667 quedan 94 px
    limpios; con el 60 % serían 53 (calculado, no medido). El catálogo sigue asomando en la primera vista en los 16 tamaños medidos (el caso
    más justo, 1280 × 600: el título "Experiencias" va de 532 a 560 px de 600). **El plan no lo pedía: lo
    declaro abajo.**

**El marcador de carga**
12. **Cuántas veces pasa el brillo y cuánto dura:** 4 pasadas de 1,5 s cada una, 6 s en total
    (`_shinePasses` y `_shineDuration` en `app_skeleton.dart`). Después el bloque se queda quieto, igual que el
    de antes. El tope lo pone `AnimationController.repeat(count: _shinePasses)`; no hay `Timer`,
    `Future.delayed` ni nada que pregunte si corre en una prueba.
13. **Cómo es el brillo:** una franja vertical más clara (`AppColors.skeletonShine`, a medio camino entre
    `skeleton` y blanco) que ocupa medio bloque, entra por la izquierda y sale por la derecha, con arranque y
    llegada suaves. Cada bloque lleva el suyo y lo cruza en el mismo tiempo: los que se montan a la vez van
    acompasados, y en un bloque estrecho la franja es más estrecha.
14. **Con "reducir movimiento"** el brillo no arranca; si se activa a mitad, el bloque se queda quieto y no
    vuelve a moverse. Ver el primer residual: en Chrome esa petición no llega a Flutter.

**"Sin foto"**
15. **El aspecto:** un panel `forest` (el verde del pie) con un icono de paisaje en el centro
    (`Icons.landscape_outlined`, 48 px, en `onForestMuted`: 9,6:1, par ya medido en la skill). Oscuro frente al
    gris claro del marcador: no se confunden. No se mueve, no lleva texto y un lector de pantalla no lo anuncia.
    Sin texto a propósito: el cliente no distingue un paquete sin fotos de una foto que no descargó, y "Sin
    foto" sería falso en el segundo caso. En una caja más pequeña que el icono (la miniatura del formulario de
    paquete) el icono se encoge.
16. **Vale donde ya se usa `AppPhoto`** (tarjeta, carrusel del detalle de hoy, formulario de paquete), sin tocar
    esos archivos.

**Pruebas**
17. **Las cinco pruebas nuevas montan el componente bajo `Theme(data: buildAppTheme())`, sin `MaterialApp`.**
    Medido: una `MaterialApp` recién montada pide un cuadro más por su cuenta, y con ella
    `tester.binding.hasScheduledFrame` daba `true` también con un panel quieto. Sin ella, un cuadro pendiente es
    del componente, que es lo que el plan pide afirmar. `app_photo_test.dart` toma ese ayudante de
    `app_skeleton_test.dart` con `show`, como ya hace `shell_viewmodel_test.dart` con `tokenWith`.

## Contraste del texto de la portada (mínimo 2)
Método, el de la auditoría de E (`gaps.md`, quinto hallazgo): `portada-01.jpg` (1600 × 1067) recortada como
`BoxFit.cover`, los rectángulos reales del título y de la frase nueva con las fuentes del repositorio, el velo
compuesto con sus paradas, y **el píxel más claro que queda bajo el texto**. 16 tamaños de ventana. Dos
remuestreos de la foto, bicúbico (el de la auditoría) y Lanczos (el del ejecutor de E): cada celda trae los dos.

| Ventana | Alto de la portada | Foto sin velo, arriba | Tramo que se desvanece | Título, sin ningún velo (Lanczos) | **Título** (bicúbico / Lanczos) | **Frase** (bicúbico / Lanczos) |
|---|---|---|---|---|---|---|
| 320 × 568 | 374,9 | 28,2 px (8 %) | 86,7 px | 1,29:1 | **5,54 / 5,54** | **7,28 / 7,05** |
| 360 × 640 | 422,4 | 75,7 px (18 %) | 86,7 px | 9,67:1 | **12,30 / 12,26** | **7,15 / 6,93** |
| 375 × 667 | 440,2 | 93,6 px (21 %) | 86,7 px | 10,73:1 | **12,67 / 12,67** | **7,07 / 6,93** |
| 375 × 812 | 535,9 | 189,3 px (35 %) | 86,7 px | 1,94:1 | **7,01 / 6,75** | **12,92 / 12,79** |
| 390 × 844 | 557,0 | 210,4 px (38 %) | 86,7 px | 1,94:1 | **6,99 / 6,75** | **12,36 / 12,19** |
| 414 × 896 | 560,0 | 213,3 px (38 %) | 86,7 px | 1,92:1 | **7,03 / 6,72** | **12,30 / 12,18** |
| 600 × 900 | 560,0 | 298,7 px (53 %) | 65,3 px | 14,93:1 | **14,05 / 14,05** | **12,30 / 12,18** |
| 768 × 1024 | 560,0 | 298,7 px (53 %) | 65,3 px | 12,93:1 | **13,47 / 13,40** | **12,30 / 12,18** |
| 899 × 700 | 462,0 | 200,7 px (43 %) | 65,3 px | 2,54:1 | **7,66 / 7,65** | **14,16 / 14,11** |
| 900 × 700 | 462,0 | 164,7 px (36 %) | 74,3 px | 2,56:1 | **7,69 / 7,65** | **14,11 / 14,11** |
| 1024 × 768 | 506,9 | 209,5 px (41 %) | 74,3 px | 2,01:1 | **7,07 / 6,87** | **14,12 / 14,12** |
| 1280 × 600 | 396,0 | 98,7 px (25 %) | 74,3 px | 11,91:1 | **13,11 / 13,06** | **13,63 / 13,63** |
| 1280 × 800 | 528,0 | 230,7 px (44 %) | 74,3 px | 13,27:1 | **13,53 / 13,47** | **7,11 / 7,05** |
| 1366 × 768 | 506,9 | 209,5 px (41 %) | 74,3 px | 12,89:1 | **13,40 / 13,40** | **7,15 / 7,11** |
| 1440 × 900 | 560,0 | 262,7 px (47 %) | 74,3 px | 13,42:1 | **13,54 / 13,54** | **7,04 / 6,91** |
| 1920 × 1080 | 560,0 | 262,7 px (47 %) | 74,3 px | 12,73:1 | **13,34 / 13,34** | **14,19 / 14,19** |

- **Mínimos: título 5,54:1 (320 × 568) y frase 6,91:1 (1440 × 900, Lanczos; 7,04:1 con bicúbico).** Las 32
  celdas pasan de 4,5:1. Suelo del velo sobre una foto blanca: 4,79:1.
- **Qué parte de la foto queda sin velo:** todo lo que está por encima del bloque del velo, de borde a borde. En
  teléfono, entre el 8 % (320 × 568) y el 38 % del alto de la portada; a 375 × 667, el 21 %; entre 600 y 899 px,
  del 43 % al 53 %; en escritorio, del 25 % (1280 × 600) al 47 %. Debajo viene el tramo que se desvanece (65 a
  87 px) y, bajo el texto, el 67 % parejo. En un teléfono bajo el texto llena casi toda la portada y no hay de
  dónde sacar más foto limpia sin mover el texto fuera de ella.
- En todos los tamaños el título entero y la frase entera caen dentro del tramo de opacidad completa (columna
  "veil alpha under text" de la salida del guion: 0,671 en las 32).
- **Dónde está el guion** (fuera del repositorio; carpeta temporal, que se puede perder):
  `C:\Users\dalde\AppData\Local\Temp\claude\s\420740728660\scratchpad\fe29-E2-probe\contrast_e2.py`, con
  `rects.json` (las posiciones, que escribe `e2_probe_test.dart`, caso P1) y sus dos salidas,
  `contrast-bicubic.txt` y `contrast-lanczos.txt`. Se corre así:
  `python contrast_e2.py <repo>\assets\images\portada-01.jpg rects.json bicubic` (o `lanczos`).

## Medida de la foto de una tarjeta a 1280 px
Con las fuentes del repositorio (`e2_probe_test.dart`, caso P2), a 1280 px de ancho:
- **Tarjeta normal: foto de 548 × 365,3 px** (antes de esta fase, unos 357 × 238). La tarjeta mide 548 de ancho;
  dos por fila con 24 px entre ellas, de 80 a 1200 px (1120 de contenido).
- **Primera tarjeta: 1120 × 448 px, con la foto de 672 × 448.**
- A otros anchos, la foto de una tarjeta normal y la del primero: 320 px, 288 × 192 y 288 × 216; 375 px,
  343 × 228,7 y 343 × 257,3; 600 px, 264 × 176 y 552 × 310,5; 768 px, 348 × 232 y 720 × 405; 899 px,
  413,5 × 275,7 y 851 × 478,7; 900 px, 414 × 276 y 511,2 × 340,8; 1024 px, 476 × 317,3 y 585,6 × 390,4;
  1920 px, igual que a 1280.

## Desviaciones de forma
1. **De los criterios (2), (3) y (5): ninguna.** El icono de persona en teléfono sin sesión ya no es una
   desviación: es el mínimo 5 de esta fase, que cierra la desviación 1 de E. La desviación 2 de E
   ("Experiencias" fuera de la portada) sigue como estaba; esta fase no la toca.
2. **Fuera de esos tres criterios, cambia algo que David ya había visto y que el plan no nombra: la portada pasa
   del 60 % al 66 % del alto de la ventana** (decisión 11). Lo hice para dejar más foto sin velo; el límite "la
   portada sigue dejando asomar el inicio del catálogo" se cumple en los 16 tamaños. Si no gusta, es una
   constante (`_CoverHero._heightFactor`).
3. **Lo que la fase añade fuera de lo que el plan nombra, para que conste:** `AppSkeleton` gana un parámetro
   opcional, `borderRadius` (lo usa `AppPhoto` para que el marcador llegue a las esquinas de la foto); el tema
   gana cuatro valores en `app_colors.dart` (`skeletonShine`, `coverVeil`, `coverVeilTextFraction` y
   `photoMissing`) y pierde `photoScrim`; y el brillo arma su `LinearGradient` dentro de `app_skeleton.dart`,
   porque se mueve en cada cuadro (sus dos colores salen del tema; el criterio de la fase para
   `lib/widgets/common/` no lo cuenta).

## Textos nuevos o cambiados que lee la persona (para confirmar)
| Dónde | Texto |
|---|---|
| Portada, frase | "Conoce los paquetes turísticos de ASOPRADO y elige tu experiencia." *(sustituye a "Ecotur ASOPRADO reúne los paquetes turísticos de ASOPRADO. Elige una experiencia y conoce sus detalles.")* |
| Tarjeta | la descripción del paquete, tal como la da la API: dos renglones en la primera tarjeta y uno en las demás, con puntos suspensivos si no cabe *(vuelve a la tarjeta: la fase E la había quitado)* |

No hay ninguna otra cadena nueva. No cambian: "Prado, Tolima, te espera", "Ver experiencias", "Experiencias",
"Todas", "Próximamente", "Para N personas", "Ver detalles", "Iniciar sesión" (ahora nombre del icono de persona
en teléfono), "Mi cuenta" ni "Cargando" (solo para el lector de pantalla). "Sin foto" no lleva texto.

## Criterio de aceptación de la fase (salida real, sobre `9e76304`)
```
comprobación de interfaz, sobre lib/screens/catalog_screen.dart y lib/widgets/catalog/tourist_card.dart
  (1) colores, tamaños, radios, botones, sombras, degradados...   -> 0 líneas
  (2) EdgeInsets y SizedBox con números                           -> 0 líneas
  (3) iconos que no son _outlined                                 -> 0 líneas
grep -nE 'Color\(0x|\bColors\.|fontSize:|fontFamily:|circular\(|FontWeight\.|broken_image' \
     lib/widgets/common/app_skeleton.dart lib/widgets/common/app_photo.dart \
     lib/widgets/common/app_top_bar.dart | grep -v 'Colors\.transparent'            -> 0 líneas
grep -rn 'photoScrim' lib | wc -l                                                   -> 0
grep -rn 'login_outlined' lib | wc -l                                               -> 0
grep -c 'Iniciar sesión' lib/widgets/common/app_top_bar.dart                        -> 1
grep -c 'Conoce los paquetes turísticos de ASOPRADO y elige tu experiencia\.' \
     lib/screens/catalog_screen.dart                                                -> 1
grep -rn 'reúne los paquetes' lib | wc -l                                           -> 0
grep -rn "Key('photo_missing')" lib | wc -l                                         -> 1
grep -rnE 'FLUTTER_TEST|Platform\.environment' lib | wc -l                          -> 0
grep -nE 'Timer\(|Timer\.periodic\(|Future\.delayed\(' lib/widgets/common/app_skeleton.dart  -> 0 líneas
grep -rn 'MaterialPageRoute(' lib | wc -l                                           -> 6
grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l                          -> 14
git diff --stat 9e76304~1 9e76304 -- test/ui_render_test.dart pubspec.yaml pubspec.lock \
     lib/app_router.dart lib/screens/details_screen.dart lib/screens/auth_screen.dart \
     lib/widgets/catalog/image_carousel.dart lib/widgets/common/app_shell.dart \
     lib/widgets/common/app_footer.dart lib/view_models/shell_viewmodel.dart        -> sin salida
grep -c 'formatCop' lib/widgets/catalog/tourist_card.dart                           -> 1
grep -rnE 'import .*(screens|widgets)/|BuildContext|Navigator\.|go_router' lib/view_models | wc -l  -> 0
grep -rnE 'package:http/|abstractions/' lib/screens lib/widgets lib/view_models | wc -l             -> 0
grep -c '^version: 0.2.0+1' pubspec.yaml                                            -> 1
```
La comprobación de interfaz completa sobre los tres archivos de `lib/widgets/common/` (el plan no la pide ahí) da
tres líneas: `app_skeleton.dart:90` (`LinearGradient(`, el brillo) y `app_top_bar.dart:277` y `:279` (el
`TextButton` de la fase E, que no toqué). El mensaje del commit es el del plan, letra a letra, más la línea
`Co-Authored-By` (`diff` entre `plan.md:764-783` y `git log -1 --format=%B 9e76304`: solo esa línea).

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (135 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Corrida dos veces, antes del commit y otra vez sobre `9e76304` con el árbol limpio: la misma salida. Sobre los
ocho archivos tocados: `dart format --output=none --set-exit-if-changed` da "Formatted 8 files (0 changed)",
código 0; `flutter analyze` da "No issues found!", código 0. Además, `flutter build web --no-web-resources-cdn`
termina bien ("✓ Built build\web"); el criterio no lo pide.

## Pruebas (130 de antes y 5 nuevas; ninguna borrada ni editada)
- **`test/app_skeleton_test.dart` (3, nuevo):** (1) recién montado se está moviendo, y 100 ms después sigue;
  (2) con `MediaQueryData(disableAnimations: true)`, tras el primer cuadro no queda ninguno pedido y el bloque
  mide lo suyo; (3) `pumpAndSettle()` vuelve tras más de un cuadro, no queda ninguno pedido y el marcador sigue
  en pantalla. "Se mueve" y "está quieto" se afirman con `tester.binding.hasScheduledFrame`.
- **`test/app_photo_test.dart` (2, nuevo):** (4) sin dirección pinta `Key('photo_missing')`, ningún
  `AppSkeleton`, y no queda ningún cuadro pedido; (5) con una dirección cuya descarga falla, una vez que falló
  pinta `Key('photo_missing')` y ningún `AppSkeleton`.
- **`test/ui_render_test.dart` no se editó** y sus nueve pruebas, con sus nueve `pumpAndSettle`, pasan.
- **Comprobado que las nuevas pueden fallar** (tres cambios hechos a mano y deshechos; los archivos quedaron
  idénticos, `diff` sin salida): con `repeat()` sin `count`, la (3) falla con "pumpAndSettle timed out"; ignorando
  "reducir movimiento", falla la (2); si una descarga fallida pinta el marcador, falla la (5).
- `flutter-test-sanitizer`, como checklist: no hay nada que doblar (1); el componente probado es el real (2);
  por cada caso que se mueve, el que no y el que termina, y por la foto, el borde (sin dirección) y el fallo
  (4); con el tema real (5); se busca por `Key` y por tipo, ningún texto (6); `pump(100 ms)` y `pumpAndSettle`
  con intención (7); un ayudante, una vez (8); nombres que dicen el caso (9); ninguna prueba que no pueda
  fallar (10). No reescribí ninguna prueba existente.

## Comprobaciones añadidas (no quedan en el repositorio)
Carpeta temporal, que se puede perder:
`C:\Users\dalde\AppData\Local\Temp\claude\s\420740728660\scratchpad\fe29-E2-probe\`. `e2_probe_test.dart` monta
`EcoturApp` entera con dobles y las fuentes del repositorio; se corre desde el repositorio con `flutter test
<ruta>`, sin copiar nada dentro. Todos sus casos en verde y sin ninguna excepción de desborde:
- **P1,** las posiciones del texto y del velo en 16 tamaños de ventana (de ahí sale `rects.json`).
- **P2,** el catálogo con seis paquetes a 320, 375, 599, 600, 768, 899, 900, 1024, 1280 y 1920 px: el primero
  solo en su fila; los demás, uno por fila hasta 599 px y dos desde 600; ningún nombre cortado (uno de 104
  letras ocupa de 2 a 6 renglones); la descripción, 48 px (dos renglones) en el primero y 21 px (uno) en los
  demás, cortada cuando no cabe; sin descripción no se pinta; "Próximamente" solo en el paquete cuyo doble
  responde `[]`.
- **P3,** con la categoría "Recreacional" el primero es el primero de esa (`#2`, luego `#4` y `#6`); con un solo
  paquete solo va el ancho; con dos, el ancho y uno. Cargando: a 375 px, el marcador ancho (343 × 373) y uno
  normal; a 1280 px, el ancho (1120 × 448, lo mismo que mide la tarjeta) y dos de 548 px. Se mueve al montarse,
  `pumpAndSettle` vuelve tras 60 cuadros de 100 ms (6 s) y los marcadores siguen ahí, quietos.
- **P4,** la barra sin sesión a 320, 375 y 899 px: un botón de icono de 48 × 48 con el icono de persona, texto
  de ayuda y nombre semántico "Iniciar sesión", y al tocarlo se llega a `/ingresar`; a 900 y 1280 px, la palabra
  "Iniciar sesión" y ningún icono de persona. Con sesión de turista a 375 px, el mismo icono se llama "Mi
  cuenta" y abre "Mi perfil" y "Cerrar sesión".
- **P5,** bordes de la primera tarjeta a 320, 375, 600, 900, 1024 y 1280 px: nombre de 104 letras, descripción
  con párrafos, sin descripción, y sin categoría ni personas ni precio.
- **Imágenes del motor de pruebas, con las fuentes reales y la foto de la portada** (`shots\`, 23 archivos: la
  portada y el catálogo a 375 × 667, 375 × 812, 768 × 1024 y 1280 × 800; la carga a medio brillo y en reposo).
  **No son lo que se ve en un navegador:** es otro motor y las fotos de red no cargan, así que todas las
  tarjetas salen con el panel "sin foto". Sirvieron para ver que el velo deja el cielo de la foto limpio y para
  igualar el marcador ancho a la tarjeta ancha. **Ningún agente vio una tarjeta con su foto real.**

## Qué mirar a mano (parada visual)
Ningún agente vio estas pantallas en el navegador de David. Con el cliente y el backend locales (cliente en el
puerto 3000), en Chrome, a **375 px** y a **1280 px**. Lo demás sigue como en la parada de E (el detalle, el
inicio de sesión, el perfil y la administración siguen viejos: no se juzgan aquí). En todo: ningún desborde,
nada pasa de 1120 px, un solo botón naranja, ningún control que no lleve a algo, y el único texto cortado es la
descripción de una tarjeta.

| Pantalla | Estado | Teléfono (375 px) | Escritorio (1280 px) |
|---|---|---|---|
| Portada | Primera vista, ventana alta (375 × 812; 1280 × 800) | La foto se ve: el cielo del atardecer, limpio, ocupa el tercio de arriba; debajo se va oscureciendo sin que se note un borde, y el título (dos renglones), la frase nueva (dos renglones) y el botón naranja se leen sobre el verde. Debajo asoma "Experiencias" | Foto de borde a borde; algo menos de la mitad de arriba, limpia (unos 230 px de 528); el título en un renglón, la frase en uno y el botón, sobre la franja verde de abajo. **¿Respira lo suficiente? ¿El verde bajo el texto sigue pareciendo oscuro?** (es un valor: decisión 9) |
| Portada | Ventana baja (375 × 667; 1280 × 600) | El título sube por la foto y queda menos cielo limpio (unos 94 px); el texto se lee igual; "Experiencias" sigue asomando | A 1280 × 600 quedan unos 99 px de foto limpia y "Experiencias" asoma justo al borde inferior |
| Portada | El paso de la foto al velo | **¿Se ve una raya o un escalón donde empieza el verde?** No debería: mira justo encima del título | Lo mismo, a lo ancho de toda la foto |
| Portada | Altura | La portada es algo más alta que en la parada de E (66 % de la ventana en lugar de 60 %). **¿Te vale?** (desviación 2) | Lo mismo |
| Portada | La frase | "Conoce los paquetes turísticos de ASOPRADO y elige tu experiencia.", letra a letra | Lo mismo |
| Portada | "Ver experiencias" | Baja al catálogo, como antes | Lo mismo |
| Catálogo | Con datos (ids 83 a 88) | Una tarjeta por fila. **La primera,** con la foto más alta que las demás, el nombre más grande y dos renglones de descripción; las otras, con un renglón. En todas: foto, categoría, el nombre entero, precio con punto de miles, "Para N personas" y "Ver detalles" | **La primera, ancha (1120 px):** la foto grande a la izquierda (672 × 448) y a la derecha, centrados, la categoría, el nombre, dos renglones de descripción, el precio, las personas y "Ver detalles". **Las demás, de a dos por fila,** con la foto de 548 × 365 (antes 357 × 238) y un renglón de descripción; las dos de una fila miden lo mismo y el precio queda alineado abajo |
| Catálogo | La última fila | — | Con seis paquetes queda una sola tarjeta en la última fila, a media anchura y a la izquierda, con el hueco a la derecha. **¿Te vale, o prefieres que la última vaya ancha?** (decisión 5; lo segundo es cambiar el plan) |
| Catálogo | Una descripción larga | Termina en puntos suspensivos; el corte puede caer en mitad de una palabra | Lo mismo |
| Catálogo | Una categoría elegida | La primera tarjeta (la grande) es el primer paquete de esa categoría | Lo mismo: la ancha es la primera de esa categoría, y las otras se reparten de a dos |
| Catálogo | Una categoría con un solo paquete | Solo la tarjeta grande | Solo la tarjeta ancha |
| Catálogo | "Próximamente" | Solo en un paquete sin fechas; la etiqueta blanca va sobre la foto, arriba a la izquierda, también en la primera tarjeta | Lo mismo |
| Catálogo | Bajo el puntero | — | La tarjeta crece un 3 %, como antes; **en la ancha son unos 34 px: mira si se ve bien** (`AppCard`, que no es de esta fase) |
| Catálogo | Un nombre largo | Entero, en los renglones que pida | En la tarjeta ancha el texto baja y la foto se estira con la tarjeta |
| Marcador de carga | Red lenta (DevTools, "Slow 4G"), recargar | Un bloque grande con cuatro líneas (el primero) y debajo otro con tres; un brillo claro los cruza de izquierda a derecha, cada 1,5 s | Un bloque ancho a la izquierda con cuatro líneas a su derecha, y debajo dos bloques lado a lado; el mismo brillo |
| Marcador de carga | Una carga muy larga (DevTools, "Offline" justo al recargar, o red muy lenta) | A los 6 s (cuatro pasadas) el brillo se detiene y los bloques se quedan, grises y quietos | Lo mismo |
| Marcador de carga | Las fotos, al llegar el catálogo | Cada foto muestra su propio bloque con brillo mientras descarga, y luego la foto | Lo mismo |
| Marcador de carga | "Reducir movimiento" | **En Chrome no se puede comprobar: el brillo se mueve igual** (primer residual). En Android esa preferencia sí llega a Flutter y el bloque debe salir quieto desde el principio (no lo probé en un teléfono) | Lo mismo que en teléfono: en Chrome se mueve |
| Marcador de carga | Otras pantallas | El mismo brillo llega, sin tocar sus archivos, al panel de administración, al tablero, a la auditoría, al formulario de usuario y al registro: si lo ves ahí, es esperado | Lo mismo |
| Sin foto | Un paquete sin fotos (los de prueba anteriores) | Donde iría la foto, un panel verde oscuro con un icono de paisaje claro en el centro; no se mueve; no es el bloque gris ni un icono de imagen rota. **¿Te gusta ese aspecto, o lo ves pesado?** | Lo mismo; si el paquete sin fotos es el primero, el panel mide 672 × 448 |
| Sin foto | Una foto que no descarga (cargar el catálogo y, antes de que lleguen las fotos, cortar la red; o bloquear la dirección de las fotos en DevTools) | El mismo panel verde | Lo mismo |
| Sin foto | Donde más se usa | El detalle de hoy de un paquete sin fotos muestra ese panel arriba; en el formulario de paquete, una miniatura que no carga lo muestra en pequeño | Lo mismo |
| Cuenta | Sin sesión | El icono de persona (ya no el de entrar); al tocarlo se abre el inicio de sesión, sin menú; si mantienes el dedo o pasas el puntero, dice "Iniciar sesión" | Sin cambios: el botón "Iniciar sesión" |
| Cuenta | Con sesión de turista | El mismo icono abre el menú ("Mi perfil", "Cerrar sesión") | Sin cambios: "Mi cuenta" |

Fuera de los dos anchos del plan, por si David quiere mirarlo: **entre 600 y 899 px** la primera tarjeta va a
todo el ancho con la foto encima (16:9) y las demás de a dos; a 600 px esas dos son estrechas (264 px, foto de
264 × 176); **a 599 px** todas van de a una y sus fotos son grandes (567 × 378). A **320 × 568** el texto llena
casi toda la portada y solo quedan 28 px de foto limpia.

## Residuales y dudas
- **En Chrome, "reducir movimiento" no detiene el brillo (ni hace instantánea la bajada al catálogo de la fase
  E).** El código hace lo que dicta el plan (`MediaQuery.disableAnimationsOf`) y la prueba (2) lo cubre. Pero
  el motor web de Flutter 3.38.9 no lee esa preferencia del navegador: solo calcula el alto contraste
  (`bin/cache/flutter_web_sdk/lib/_engine/engine/platform_dispatcher.dart:66-72`; en todo
  `flutter_web_sdk/lib/_engine` no aparece `prefers-reduced-motion`). En web, `disableAnimations` vale siempre
  `false`; en Android sí llega (leído, no probado en un teléfono). La fila "con 'reducir movimiento' activado en el sistema, quieto desde el
  principio" de la revisión visual del plan no se puede cumplir en Chrome con este código. Arreglarlo pide leer
  `prefers-reduced-motion` desde Dart (interoperar con el navegador, fuera de los archivos y de los paquetes de
  esta fase) o una versión de Flutter que lo haga. La pantalla de carga de `web/index.html` (fase A) sí lo
  respeta, porque lo pregunta en CSS. Destino: decisión de David; fila nueva en el backlog.
- **Una descripción que empieza con un párrafo corto seguido de una línea en blanco** se ve, en la primera
  tarjeta, como ese párrafo y un renglón vacío, sin puntos suspensivos (visto en la imagen
  `shots\lead_paragraphs_1280.png`). Es el texto de la API tal como llega, como dicta el mínimo 1. Si la sesión
  Mentor reescribe las descripciones por párrafos (fase F), conviene que el primero llene dos renglones, o
  decidir que la tarjeta pinte los saltos de línea como espacios (una línea en `tourist_card.dart`, y un cambio
  al mínimo).
- **El corte de la descripción cae donde cabe la última letra,** no al final de una palabra: es como corta
  Flutter con puntos suspensivos.
- **La skill `design-system` queda vieja** (Residual 12 del plan, de David): dice que una tarjeta sin foto
  muestra su marcador de carga; su regla 10 no admite el brillo; y su tabla de colores no lista `skeletonShine`
  (`#EEF1EE`), `coverVeil` (`forest` al 67 %, que se desvanece), `coverVeilTextFraction` ni `photoMissing`
  (`forest`). `photoScrim`, que la auditoría de E proponía añadir a la skill, ya no existe.
- **El brillo corre una vez por bloque:** si "reducir movimiento" se activa a mitad y se desactiva después, el
  bloque no vuelve a moverse. Y un bloque que se monta más tarde (la foto de una tarjeta al llegar el catálogo)
  empieza sus cuatro pasadas entonces.
- **Cada bloque lleva su propio controlador de animación:** con el catálogo cargando son 9 en teléfono y 13 en
  escritorio, cada uno dentro de un `RepaintBoundary`. No medí el coste en un teléfono real.
- **El catálogo con fotos reales no lo vio ningún agente** (ni en un navegador ni en el motor de pruebas).
- **Siguen como en E:** "Para N personas" es una función privada de la tarjeta (conviene subirla a
  `labels.dart` en F); la tarjeta que se pulsa no se anuncia como botón (`AppCard`); "Experiencias" sale cortada
  a 320 px; en un teléfono apaisado la portada ocupa toda la primera vista.
- **Para el ejecutor de F:** la tarjeta navega solo en `TouristCard._openDetails`; el carrusel del detalle de
  hoy pinta el panel "sin foto" cuando no hay imágenes, y `AppSkeleton(borderRadius: BorderRadius.zero)` es la
  forma de poner un marcador dentro de una caja cuya forma decide otro.
- **Línea base para la fase F:** formato 0, análisis 0, 135 pruebas.
