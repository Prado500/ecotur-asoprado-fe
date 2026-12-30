# Handoff — FE-29, fase E: el marco común y la portada con el catálogo

**Estado:** completada · **Commit:** `cada1d9` · **Fecha:** 2026-12-26 · **Parada visual: sí** (David mira antes de la fase F)

## Arranque
- `git status --short` daba solo `?? docs/deuda/FE-29/gaps.md` (las auditorías de A a D, sin commitear; no es de
  esta fase: no se editó ni entró en ningún commit). `HEAD` en `f7995e5`, `current_target` en `Fase_E`.
- `git fetch origin` terminó bien (código 0). `origin/develop` y el `merge-base` con `HEAD` son `5eaae73`, igual
  que `Base develop` en `verificacion.md`.
- Precondición de la fase: `git ls-files assets/images/portada-01.jpg` la encuentra.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código de salida 0): formato 0, análisis 0, 107 pruebas.
  Es la línea base que dejó la fase D.
- Leídos: `AGENTS.md`, el plan entero con "Enmiendas aprobadas" (E1 a E4 nombran la fase L y datos de BE-97;
  ninguna nombra la fase E), `progress.json`, el "Encargo de diseño" de la primera adenda de `verificacion.md`
  (punto 6) y la segunda adenda entera, ADR-0004 y ADR-0005, `gaps.md` (bloque "Auditoría Fase D"),
  `handoff-D.md` y las skills `design-system` y `flutter-test-sanitizer`.

## Qué se leyó para las API
- **`go_router` 17.5.0**, en el paquete instalado (`%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\go_router-17.5.0`):
  `lib/src/router.dart:607-625` (`_effectiveInitialLocation`: `initialLocation` solo cuenta cuando la dirección
  con la que la plataforma abre es `/`) y `doc/configuration.md:258-269`. Context7 no se consultó: solo sirve la
  documentación de la 18.
- **Menús de Material** (`MenuAnchor`, `MenuItemButton`, `MenuStyle`, `MenuThemeData`, `MenuButtonThemeData`):
  leídos en el SDK local, Flutter 3.38.9 (`packages/flutter/lib/src/material/menu_anchor.dart:154-180`, `:616-638`
  y `:804-832`; `menu_style.dart:107-121`; `menu_theme.dart:40`; `menu_button_theme.dart:51`). El análisis no da
  ningún `deprecated_member_use`.

## Archivos tocados (19) frente a los que prevé el plan
`git show --stat cada1d9`:
```
 lib/app_router.dart                           |  28 ++-
 lib/screens/auth_screen.dart                  |   9 +-
 lib/screens/catalog_screen.dart               | 334 ++++++++++++++++++--------
 lib/theme/app_colors.dart                     |   7 +
 lib/theme/app_theme.dart                      |  30 +++
 lib/view_models/catalog_viewmodel.dart        | 118 +++++++--
 lib/view_models/shell_viewmodel.dart          |  37 +++
 lib/widgets/catalog/tourist_card.dart         | 213 ++++++++++++----
 lib/widgets/common/app_footer.dart            |  61 +++++
 lib/widgets/common/app_logo.dart              |  48 ++++
 lib/widgets/common/app_pill_selector.dart     | 120 +++++++++
 lib/widgets/common/app_shell.dart             | 115 +++++++++
 lib/widgets/common/app_top_bar.dart           | 319 ++++++++++++++++++++++++
 lib/widgets/common/custom_bottom_nav_bar.dart |  45 ----
 pubspec.yaml                                  |   1 +
 test/app_router_test.dart                     |  34 ++-
 test/catalog_viewmodel_test.dart              | 269 +++++++++++++++++++++
 test/shell_viewmodel_test.dart                |  79 ++++++
 test/ui_render_test.dart                      |  20 +-
 19 files changed, 1652 insertions(+), 235 deletions(-)
```

| Qué | Archivos | En el plan |
|---|---|---|
| Nombrados por la fase (15) | `app_shell.dart`, `app_top_bar.dart`, `app_footer.dart`, `shell_viewmodel.dart`, `catalog_screen.dart`, `catalog_viewmodel.dart`, `tourist_card.dart`, `custom_bottom_nav_bar.dart` (borrado con `git rm`, decisión 11), `app_router.dart`, `auth_screen.dart`, `pubspec.yaml`, `test/catalog_viewmodel_test.dart`, `test/shell_viewmodel_test.dart`, `test/app_router_test.dart`, `test/ui_render_test.dart` | Sí, uno a uno |
| `lib/theme/` "lo que falte" (2) | `app_colors.dart` (`photoScrim`), `app_theme.dart` (`menuTheme` y `menuButtonTheme`) | Sí ("hasta sus tres archivos") |
| Widgets nuevos (2), **declarados** | `lib/widgets/common/app_logo.dart` y `lib/widgets/common/app_pill_selector.dart` | La fase los admite ("Widgets nuevos: en `lib/widgets/common/`"); no los nombra |

19 archivos, dentro de los 25. No cambian `pubspec.lock`, los archivos generados de complementos, `web/`, `tool/`,
`android/` ni el número de versión (`git diff --stat cada1d9~1 cada1d9 -- android linux macos windows ios web
pubspec.lock tool .azure-pipelines AGENTS.md CLAUDE.md .claude` no da salida). `test/ui_render_test.mocks.dart`
no se regeneró: ningún servicio doblado cambió de forma. `availability_label.dart` y `details_screen.dart` no se
tocaron.

## Qué se hizo, mínimo a mínimo
1. **Marco.** `AppShell` (`lib/widgets/common/app_shell.dart`) es un `Scaffold` con la barra arriba, fija, y un
   solo `CustomScrollView` debajo: recibe la página como `slivers` y pone el pie al final. `AppTopBar` pinta el
   logotipo (`AppLogo`: la imagen entera sobre una placa `surface`), "Experiencias" y la cuenta. Lo que la
   cuenta ofrece y "Cerrar sesión" pasan por `ShellViewModel`, que recibe la sesión por constructor y la
   escucha; el widget no llama a ningún servicio. Navega con `context.go` y las constantes de `AppRoutes`. Ancho
   máximo, 1120 px (`AppContent`). Pie (`AppFooter`) en `forest`, sin teléfono, correo ni dirección.
2. **`/` es la portada para todos.** `AppRoutes.redirect` ya no cambia `/`. `AppRoutes.initialLocation(role)`
   da `/admin` con `admin` o `superadmin` y `/` con cualquier otro rol; el enrutador lo usa al arrancar y
   `auth_screen.dart` al iniciar sesión (antes repetía la regla de los dos roles).
3. **Portada.** `portada-01.jpg` (declarada en `pubspec.yaml`) de borde a borde, bajo `AppColors.photoVeil` y
   un velo parejo nuevo, `AppColors.photoScrim`; encima, un título, una frase y el botón naranja que baja al
   catálogo. Alto: el 60 % de la ventana, entre 360 y 560 px (constantes con nombre en `_CoverHero`).
4. **Tarjeta.** Foto 3:2, categoría, nombre sin `maxLines`, `formatCop(basePrice)` y "Para N personas"
   (`partySize`). "Próximamente" es una etiqueta sobre la foto y solo sale si `CatalogViewModel.isComingSoon`
   es cierto. Ya no lee `isAvailable` ni usa `AvailabilityLabel`. Sigue abriendo el detalle de hoy con
   `Navigator.push`.
5. **"Experiencias".** `CatalogViewModel.categories` sale de los paquetes de `GET /servicios/` (cada categoría
   una vez, en el orden en que llegan); `selectCategory` deja solo los suyos y `selectCategory(null)` los
   devuelve todos. Se pinta en dos sitios (ver "Decisiones de composición", punto 4).
6. **Estados.** Cargando: dos filas de `TouristCardSkeleton` (foto y dos líneas, con `AppSkeleton`), anunciadas
   una sola vez a un lector de pantalla. Vacío: `AppEmptyState`, con un texto para el catálogo vacío y otro para
   una categoría sin paquetes. Error: `AppErrorState` con reintento. Con datos: una tarjeta por fila por debajo
   de 600 px, dos de 600 a 899 y tres desde 900.
7. **Disponibilidad.** `CatalogViewModel.loadCatalog` pinta la lista y después pide
   `fetchAvailability(id, hoy, hoy + 365)` de cada paquete, en paralelo (`availabilityHorizonDays = 365`). Una
   respuesta `[]` marca el paquete; una con fechas, no; una que falla no afirma nada. El ViewModel no avisa a
   nadie después de `dispose`.

## Decisiones de composición, y por qué
1. **La barra es `surface`, fija arriba, y la misma a todos los anchos:** logotipo a la izquierda,
   "Experiencias" y la cuenta a la derecha, siempre en ese orden. Así el logotipo (un JPEG de fondo blanco) no
   enseña su caja, y en teléfono no hace falta barra inferior ni menú de tres rayas: los tres caben en una
   línea. Alto 88 px desde 900 (logotipo de 64) y 64 px por debajo (logotipo de 44).
2. **La cuenta, según el ancho.** Desde 900 px: sin sesión, el botón secundario "Iniciar sesión"; con sesión,
   "Mi cuenta" con una flecha, que abre un menú. Por debajo de 900 px es un icono de 48 px: sin sesión, el de
   entrar (`login_outlined`, con "Iniciar sesión" como nombre para el lector de pantalla), que lleva directo a
   `/ingresar`; con sesión, el de persona, que abre el mismo menú. Razón: "Experiencias" e "Iniciar sesión"
   escritos, junto al logotipo, no dejan margen a 375 px (por mi cuenta, estimada con el ancho medio de la
   letra y no medida, sobrarían menos de 15 px de 343). **Es la desviación 1 de más abajo.**
3. **El menú de la cuenta:** "Panel de administración" (solo con `admin` o `superadmin`), "Mi perfil" y
   "Cerrar sesión". Cerrar sesión lleva a `/`, que es la página que cualquiera puede ver. Con esto un
   administrador que está en la portada tiene cómo volver a su panel (segundo hallazgo de la auditoría de D).
4. **"Experiencias" está dos veces en la portada, con dos papeles.** En la barra es navegación: despliega
   "Todas las experiencias" y las categorías, y al elegir filtra y baja al catálogo. Sobre las tarjetas es el
   estado del filtro: una fila de píldoras ("Todas" y las categorías) donde la elegida va rellena y con una
   marca. Las píldoras son las que dejan ver qué categoría está puesta y volver a todas sin abrir un menú.
5. **Donde el marco no tiene la lista** (decisión que el mínimo 5 deja al ejecutor): en una página que no carga
   el catálogo, "Experiencias" es un enlace a `/`; y en la portada, mientras el catálogo carga, falla o está
   vacío, baja al catálogo sin desplegar nada. No se hace otra petición para llenar el menú. Hoy solo la
   portada usa `AppShell`, así que el primer caso se verá desde F. **Es la desviación 2.**
6. **La tarjeta entera es el control** (`AppCard` con `onTap`): "Ver detalles" pasa de botón a una línea con
   flecha, para que el teclado pare una vez por paquete y no dos. Se quitó la descripción: el encargo pide foto,
   nombre, dos datos y el camino al detalle. La categoría pasa de etiqueta sobre la foto a una línea encima del
   nombre, y sobre la foto queda solo "Próximamente".
7. **El nombre entero:** la tarjeta crece con él; las de una misma fila toman la altura de la más alta y el
   precio y "Ver detalles" quedan abajo, alineados.
8. **El precio y las personas van separados** ("$85.000" y "Para 4 personas"): el contrato no dice si
   `base_price` es por persona o por el paquete, así que el texto no afirma ninguna de las dos. Con
   `partySize` menor que 1 (el valor que el modelo pone si el campo falta) la línea de personas no se pinta.
9. **El velo de la portada son dos capas del tema.** `photoVeil` (el que había, de abajo hacia arriba) y, debajo,
   `photoScrim`, `forest` al 50 %, parejo. Medido sobre `portada-01.jpg` con el recorte de `BoxFit.cover` y las
   posiciones reales del título y de la frase en 14 tamaños de ventana (de 320 × 568 a 1920 × 1080): solo con
   `photoVeil`, el título queda en 1,9:1 en teléfonos bajos (320 × 568, 360 × 640 y 375 × 667), donde sube hasta
   el cielo claro de la foto; con las dos capas, el mínimo es 4,7:1 en el título y 8,9:1 en la frase. Con el
   velo parejo al 35 % el mínimo del título es 3,5:1, y al 25 %, 2,9:1. Se eligió el 50 % para pasar de 4,5:1
   en todo el texto; el precio es que la foto se oscurece más. Es un solo valor (`AppColors.photoScrim`).
10. **Un solo naranja:** "Ver experiencias", en la portada. "Iniciar sesión" es secundario.
11. **El pie va al fondo de la ventana cuando la página es corta** (catálogo vacío o con error) y después de la
    última fila cuando es larga (`SliverFillRemaining` sin cuerpo desplazable).
12. **Movimiento:** bajar al catálogo dura 300 ms, para que se vea que la página bajó y no cambió; con
    "reducir movimiento" activado en el sistema, salta sin animación. Las tarjetas crecen un 3 % bajo el
    puntero: es lo que `AppCard` ya hacía con cualquier tarjeta que se puede pulsar.
13. **El menú flota y lleva sombra,** la única que añade la fase: sale del tema (`menuTheme`, elevación 3,
    borde `line`, radio de 12 como los diálogos).
14. **`AppShell` acepta `bottomBar`,** que esta fase no usa: la fase F pide una barra inferior con el precio y
    el botón en teléfono y su lista de archivos no incluye `app_shell.dart`. Es un parámetro opcional que se
    pasa al `Scaffold`.
15. **El título de la portada no deja "espera" sola en un renglón:** "te" y "espera" van unidos por un espacio
    de no separación. En escritorio el título cabe en una línea (tope de 800 px); la frase se queda en 640 px.

## Desviaciones de forma
1. **Criterio (2) y mínimo 1 — en teléfono, sin sesión, "Iniciar sesión" no está escrito: es un icono.** El
   mínimo dice 'sin ella, "Iniciar sesión" (abre `/ingresar`)'. Por debajo de 900 px se pinta un icono de 48 px
   que abre `/ingresar`; las palabras "Iniciar sesión" las lleva como nombre accesible y como texto de ayuda al
   pasar el puntero. Por qué: los dos rótulos escritos no dejan margen a 375 px junto al logotipo (estimado, no
   medido), y la alternativa era un menú de tres rayas o una barra inferior. El resto del criterio (2) se cumple: en escritorio, barra arriba
   con logotipo, "Experiencias" y la cuenta, sin barra inferior ni tres rayas; en teléfono, zonas de toque de
   48 px (medidas: "Experiencias" 48 de alto, el icono 48 × 48, el logotipo 85 × 52, cada píldora 48 de alto);
   "Mapa" no aparece.
2. **Criterio (3) — "Experiencias" no lista las categorías en todas partes.** Las lista y filtra en la portada,
   cuando el catálogo está cargado. Fuera de la portada llevará a `/`, y con el catálogo cargando, vacío o con
   error baja al catálogo sin desplegar nada (decisión 5). Por qué: no hay ruta de categorías, y llenar el menú
   en cada página costaría pedir el catálogo entero en cada una.
3. **Criterio (5):** no toca esta fase.

## Textos nuevos que lee la persona (para confirmar)
| Dónde | Texto |
|---|---|
| Barra | "Experiencias" |
| Barra, menú de "Experiencias" | "Todas las experiencias" y el rótulo de cada categoría, de `labels.dart` (no cambian: "Agroturismo", "Recreacional", "Metalmecánico", "Otro") |
| Barra, sin sesión | "Iniciar sesión" (botón en escritorio; nombre del icono en teléfono) |
| Barra, con sesión | "Mi cuenta" (rótulo en escritorio; nombre del icono en teléfono) |
| Barra, menú de la cuenta | "Panel de administración", "Mi perfil", "Cerrar sesión" |
| Barra, logotipo | "Inicio" (texto de ayuda) y "ASOPRADO" (nombre de la imagen para el lector de pantalla) |
| Portada, título | "Prado, Tolima, te espera" |
| Portada, frase | "Ecotur ASOPRADO reúne los paquetes turísticos de ASOPRADO. Elige una experiencia y conoce sus detalles." |
| Portada, botón | "Ver experiencias" |
| Catálogo, título | "Experiencias" (sustituye a "Servicios turísticos") |
| Catálogo, píldoras | "Todas" y el rótulo de cada categoría |
| Catálogo, vacío | "Aún no hay paquetes disponibles." *(ya estaba)* |
| Catálogo, categoría sin paquetes | "No hay paquetes en esta categoría." |
| Tarjeta | "Próximamente" *(la palabra ya estaba; ahora es una etiqueta sobre la foto y sale de la disponibilidad)* |
| Tarjeta | el precio como lo da `formatCop`: "$85.000" |
| Tarjeta | "Para 1 persona" y "Para N personas" |
| Tarjeta | "Ver detalles" *(ya estaba; ahora es una línea con flecha, no un botón)* |
| Tarjetas mientras cargan | "Cargando" (solo para el lector de pantalla; ya se usaba) |
| Pie | "Ecotur ASOPRADO" |
| Pie | "Paquetes turísticos de ASOPRADO en Prado, Tolima." *(la misma frase que la descripción de `web/index.html`)* |

**Dejan de verse:** "ECOTUR ASOPRADO" (barra), "Catálogo público" (título del catálogo para un administrador;
el botón del tablero que lo abre no cambia), el icono de menú con su ayuda "Menú", "Servicios turísticos",
"Elige una experiencia en Prado, Tolima, y mira sus detalles.", "Catálogo", "Reservas", "Mapa" y "Perfil" (barra
inferior), "Disponible" (tarjeta) y la descripción del paquete en la tarjeta. El mensaje de error sigue siendo
el del servicio ("No pudimos cargar los paquetes.") y "Reintentar", el del componente.

## Criterio de aceptación de la fase (salida real, sobre `cada1d9`)
```
comprobación de interfaz, sobre lib/screens/catalog_screen.dart y lib/widgets/catalog/tourist_card.dart
  (1) colores, tamaños, radios, botones de Material...      -> 0 líneas
  (2) EdgeInsets y SizedBox con números                     -> 0 líneas
  (3) iconos que no son _outlined                           -> 0 líneas
la misma, sobre los cinco widgets nuevos de lib/widgets/common/ (el plan no los cuenta)
  (1) -> 2 líneas, las dos en app_top_bar.dart:270 y :272: TextButton( y
         TextButton.styleFrom(foregroundColor: AppColors.ink)
  (2) -> 0 líneas        (3) -> 0 líneas
grep -rnE 'Mapa|map_outlined' lib test | wc -l                                  -> 0
grep -rn 'CustomBottomNavBar' lib test | wc -l                                  -> 0
grep -rnE 'isAvailable|AvailabilityLabel' lib/screens/catalog_screen.dart \
     lib/widgets/catalog/tourist_card.dart | wc -l                              -> 0
grep -c 'formatCop' lib/widgets/catalog/tourist_card.dart                       -> 1
grep -rl 'asoprado_logo' lib/widgets/common                                     -> lib/widgets/common/app_logo.dart
grep -rnE 'import .*(screens|widgets)/|BuildContext|Navigator\.|go_router' lib/view_models | wc -l  -> 0
grep -rnE 'package:http/|abstractions/' lib/screens lib/widgets lib/view_models | wc -l             -> 0
grep -rn 'MaterialPageRoute(' lib | wc -l                                       -> 6 (los mismos de D)
grep -c '^version: 0.2.0+1' pubspec.yaml                                        -> 1
```
El mensaje del commit es el del plan, letra a letra, más la línea `Co-Authored-By`.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (130 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Corrida dos veces, antes del commit y otra vez sobre `cada1d9` con el árbol limpio: la misma salida. Sobre los
17 archivos Dart tocados que existen: `dart format --output=none --set-exit-if-changed` da "Formatted 17 files
(0 changed)", código 0; `flutter analyze` da "No issues found!", código 0. Además, `flutter build web
--no-web-resources-cdn` termina bien ("✓ Built build\web") y `build/web/assets/assets/images/portada-01.jpg`
existe; el criterio no lo pide.

## Pruebas (107 de antes y 23 nuevas; ninguna borrada)
- **`test/catalog_viewmodel_test.dart` (13, nuevo),** con `MockCatalogService` (el doble generado de
  `ui_render_test.mocks.dart`): carga correcta; lista vacía (sin categorías y sin pedir disponibilidad); fallo
  de la API (mensaje, deja de cargar); el reintento trae los paquetes y borra el mensaje; las categorías son
  solo las que tienen paquetes, cada una una vez; elegir una filtra y quitarla devuelve todos; una categoría
  elegida que ya no tiene paquetes no muestra nada; la disponibilidad se pide por paquete, de hoy a hoy más
  365; `[]` marca "Próximamente"; con fechas, no; si esa petición falla no se afirma nada y la lista se queda;
  la lista se pinta antes de que la disponibilidad responda; volver a cargar olvida lo marcado.
- **`test/shell_viewmodel_test.dart` (6, nuevo),** sobre la `SessionService` real y
  `SharedPreferences.setMockInitialValues` (un doble de mockito no avisa a quien lo escucha, ADR-0004): sin
  sesión, con turista, con administrador y con superadministrador dice qué ofrecer; avisa cuando alguien
  inicia sesión; cerrar sesión la destruye (también en el almacenamiento) y avisa.
- **`test/app_router_test.dart` (16 → 20):** las cuatro pruebas de `/` afirman ahora que no cambia para nadie
  (tres cambiaron de nombre y de resultado: sin sesión, administrador y superadministrador; ninguna se borró), y
  cuatro nuevas de `AppRoutes.initialLocation`: `/admin` con administrador y con superadministrador, `/` con
  turista y con el rol de una sesión que nadie abrió.
- **`test/ui_render_test.dart`, prueba 2:** ya no exige `CustomBottomNavBar`; monta la portada sin sesión (una
  `SessionService` real sobre almacenamiento vacío) y comprueba `AppShell`, `catalog_title`, `AppEmptyState` y
  que `fetchServices` se llamó una vez.

*No están en la lista del plan:* la categoría elegida que se queda sin paquetes (es el estado vacío que pide el
mínimo 6), que la disponibilidad se pide con ese rango, que la lista no espera, que recargar olvida lo marcado,
el superadministrador en `ShellViewModel` y que este avisa al iniciar sesión.

`flutter-test-sanitizer`, como checklist: dobles generados, ninguno a mano (1); se dobla el servicio y los
ViewModels son los reales (2, 3); por cada camino feliz, un fallo y un borde (4); la prueba de pantalla monta
el tema real (5); se busca por `Key` y por tipo, y el único texto afirmado es el mensaje que lanza el doble del
servicio (6); sin esperas a ciegas: la prueba de "la lista no espera" aguarda al aviso del ViewModel (7);
`packageWith`, `catalogHas` y `tokenWith` (importado de `session_service_test.dart`) evitan repetir la
preparación (8); nombres que dicen el caso (9); ninguna prueba que no pueda fallar (10).

**Ninguna prueba del repositorio monta el enrutador.** El plan de E no lo pide y no se añadió (quinto hallazgo
de la auditoría de D: llega en G y en H).

## Comprobaciones añadidas (no quedan en el repositorio)
Carpeta temporal, que se puede perder:
`C:\Users\dalde\AppData\Local\Temp\claude\s\420740728660\scratchpad\fe29-E-probe\`.

1. **La aplicación entera montada** (`e_probe_test.dart`: `EcoturApp` con dobles y una `SessionService` real),
   18 casos, 18 en verde, a 320, 375, 800, 1280 y 1920 px. En `flutter test` un desborde es una excepción y
   cada letra es un cuadrado, más ancho que la letra real: ningún caso lanzó. Lo observado:
   - sin sesión, `/` abre la portada con `AppShell` y sin `AuthScreen`; ninguna barra inferior, cajón ni icono
     de menú; las tarjetas van de 16 a 359 px a 375 y de 80 a 1200 px a 1280 (1120 de ancho);
   - "Iniciar sesión" (botón a 1280, icono a 375) lleva a `/ingresar`;
   - "Experiencias" despliega "Todas las experiencias" y solo las categorías que tienen paquetes; elegir una
     deja sus tarjetas y baja al catálogo; "Todas" las devuelve;
   - "Ver experiencias" deja el título del catálogo arriba de la zona que se desplaza;
   - con turista: "Mi cuenta" ofrece "Mi perfil" y "Cerrar sesión", sin "Panel de administración"; el perfil se
     abre en `/perfil` y su flecha vuelve; cerrar sesión deja en `/`, sin sesión y con "Iniciar sesión";
   - con administrador: arranca en `/admin`; pedir `/` abre la portada (ya no redirige); "Panel de
     administración" vuelve a `/admin`;
   - "Catálogo público" desde el tablero apila la portada y "Panel de administración" la quita y deja el panel;
   - cargando se pintan los marcadores; un fallo pinta `AppErrorState` con el mensaje, y "Reintentar" trae las
     tarjetas; con el catálogo vacío el pie termina en el borde inferior de la ventana;
   - iniciar sesión deja al turista en `/` y al administrador en `/admin`;
   - sin sesión, `/no-existe`, `/perfil` y `/admin/usuarios` terminan en `/`, con la portada;
   - "Próximamente" salió en la tarjeta cuyo doble responde `[]` y no en la que falla; una tarjeta abre el
     detalle de hoy.
2. **Imágenes del motor de pruebas, con las fuentes reales** (`e_shots_test.dart`, 18 imágenes en `shots\`:
   la portada arriba, en el catálogo y al final a 375, 768 y 1280; los dos menús; una categoría; error y
   vacío). **No son lo que se ve en un navegador:** las fotos de red no cargan (queda el marcador gris) y es
   otro motor. Sirvieron para corregir dos cosas antes del commit (el corte del título y el tamaño del
   logotipo) y para tomar las posiciones del texto con las que se midió el contraste.
3. **El contraste del texto de la portada** (`contrast.py`, con Pillow, sobre `portada-01.jpg`): los números de
   la decisión 9.
4. **Chrome sin ventana sobre `build/web`** servido en un puerto local (dos procesos propios, ya detenidos):
   una captura a 1280 × 800 y otra en un marco de 375 × 812 (`web\web_1280.png` y `web\web_375_frame_crop.png`).
   El motor arrancó y pintó la barra, la portada y el estado de error. **Desde ese origen la petición del
   catálogo falló** y salió "No pudimos cargar los paquetes." con "Reintentar": no averigüé por qué (no leo
   `.env` ni la configuración del backend). **El catálogo con datos reales no se vio en Chrome.**

## Qué mirar a mano (parada visual)
Ningún agente vio estas pantallas en el navegador de David. Con el cliente y el backend locales, en Chrome, a
**375 px** y a **1280 px**. Lo demás sigue viejo (inicio de sesión, perfil, detalle, administración): no se juzga
aquí. En todo: ningún desborde, nada pasa de 1120 px, un solo botón naranja, ningún texto cortado y ningún
control que no lleve a algo.

| Pantalla | Estado | Teléfono (375 px) | Escritorio (1280 px) |
|---|---|---|---|
| **Pantalla de carga (fase A)** | Recarga sin caché (DevTools abierto, "Disable cache", y recargar) | — | Fondo claro, icono e indicador en lugar de la página en blanco; se retira sola al pintar la portada, sin que quede nada del bloque ni dé un salto. Con "reducir movimiento" activado, el indicador quieto. El icono, a 96 px con las esquinas de 6 px |
| Marco | Sin sesión | Logotipo entero, "Experiencias" y el icono de entrar, en una línea; sin "Mapa", sin barra inferior, sin tres rayas; cada uno se toca bien (48 px). El icono lleva al inicio de sesión. **¿Se entiende el icono sin la palabra?** (desviación 1) | Barra arriba: logotipo a la izquierda (¿se ve su caja blanca sobre la barra?, ¿tiene buen tamaño?), "Experiencias" y el botón "Iniciar sesión" a la derecha |
| Marco | Sesión de turista | El icono de persona abre "Mi perfil" y "Cerrar sesión"; el menú no se sale de la ventana | "Mi cuenta" abre ese menú. "Mi perfil" abre el perfil de hoy (`#/perfil`) y su flecha vuelve. "Cerrar sesión" deja en la portada, con "Iniciar sesión" otra vez |
| Marco | Sesión de administrador | El menú añade "Panel de administración", que lleva al panel | Lo mismo. Al iniciar sesión se llega al panel (`#/admin`); desde el tablero de paquetes, "Catálogo público" abre la portada y "Panel de administración" vuelve |
| Marco | El logotipo | Lleva a la portada | Lo mismo; al pasar el puntero dice "Inicio" |
| Marco | El pie | Al final de la página: logotipo en su placa blanca sobre el verde y dos líneas; sin teléfono, correo ni dirección | Lo mismo, dentro de 1120 px; con el catálogo vacío o con error, pegado al borde inferior |
| Portada | Primera vista | Se entiende qué es y se llega a los paquetes: el título en dos renglones ("Prado, Tolima," y "te espera"), la frase, el botón naranja, y debajo asoma "Experiencias". **El texto se lee sobre la foto** | Foto de borde a borde, título en una línea, texto legible. **¿La foto queda demasiado oscura?** (decisión 9: es un valor) |
| Portada | "Ver experiencias" | Baja al catálogo con un movimiento corto | Lo mismo |
| Catálogo | Carga (red lenta en DevTools) | Marcadores con la forma de una tarjeta, una por fila | Tres por fila |
| Catálogo | Con la API apagada | El mensaje y "Reintentar" bajo "Experiencias"; al encender la API, "Reintentar" trae las tarjetas | Lo mismo; "Experiencias" en la barra no despliega nada y baja al catálogo |
| Catálogo | Con datos (ids 83 a 88) | Una tarjeta por fila; foto, categoría, **el nombre entero**, el precio con punto de miles y "Para N personas"; toda la tarjeta abre el detalle de hoy | Tres por fila dentro de 1120 px; las de una fila, de la misma altura, con el precio y "Ver detalles" alineados abajo; la tarjeta crece un poco bajo el puntero |
| Catálogo | Una categoría | Las píldoras "Todas", "Agroturismo" y "Recreacional" (solo las que tienen paquetes); la elegida, azul y con marca; quedan solo sus paquetes; "Todas" los devuelve. Si no caben, pasan a otro renglón | Lo mismo, y además desde "Experiencias" en la barra: elegir una filtra y baja al catálogo |
| Catálogo | "Próximamente" | Solo en un paquete sin ninguna fecha reservable (uno "En fechas" con las franjas ya pasadas); llega un instante después que la tarjeta. Ninguna tarjeta dice "Disponible" | Lo mismo |
| Catálogo | Paquete sin foto (los de prueba anteriores) | El marcador gris en el sitio de la foto, sin icono de imagen rota | Lo mismo |
| Catálogo | Un nombre largo | El nombre entero, en los renglones que necesite | Lo mismo; las otras tarjetas de la fila se estiran |
| Dirección | — | — | Recargar en `#/` sin sesión o con turista se queda en la portada; con administrador abre el panel (lo dice el plan). `#/no-existe` abre la portada. `#/perfil` y `#/admin` sin sesión abren la portada, ya no el inicio de sesión |

## Residuales y dudas
- **El catálogo con datos no se vio en un navegador** (comprobación añadida 4). Lo comprobado son las 130
  pruebas, la prueba temporal de 18 casos, las imágenes del motor de pruebas y dos capturas de Chrome sin datos.
- **Cerrar sesión lleva a dos sitios distintos hasta la fase I:** desde el marco, a `/`; desde el perfil de hoy
  (`profile_screen.dart`, que no es de esta fase), a `/ingresar`. Tras verificar el correo también se va a
  `/ingresar`.
- **Recargar en `#/` con sesión de administrador abre el panel,** también si había llegado a la portada a
  propósito: es lo que el plan pide de `initialLocation` (mínimo 2).
- **"Catálogo público" desde el tablero sigue apilando la portada sin dirección** (`admin_kanban_screen.dart:140`,
  de la fase L): la barra de direcciones se queda en `#/admin/paquetes`.
- **La regla de los dos roles de administrador está en dos sitios:** `AppRoutes._isAdminRole` y
  `ShellViewModel.canOpenAdminPanel`. Un ViewModel no puede importar `app_router.dart`, que importa pantallas.
  Destino: llevarla a `SessionService` en una fase que lo tenga en su lista, o fila nueva, baja.
- **"Para N personas" es una función privada de la tarjeta** (`_peopleLabel`). El detalle (F) y la confirmación
  (G) dirán lo mismo: conviene subirla a `lib/utils/labels.dart`, que no está en la lista de esta fase. Para el
  ejecutor de F.
- **La tarjeta que se pulsa no se anuncia como botón** a un lector de pantalla: `AppCard` no pone
  `Semantics(button: true)` y `app_card.dart` no es de esta fase. Destino: fase F (toca la tarjeta) o fila nueva.
- **El orden de las categorías es el de la API,** y puede cambiar al crear un paquete.
- **"No hay paquetes en esta categoría."** solo se alcanza si se recarga el catálogo y la categoría elegida
  desapareció; hoy solo se recarga tras un error, así que desde la interfaz no se llega. Está probado en el
  ViewModel y pintado, como pide el mínimo 6.
- **Que el ViewModel no avisa tras cerrarse la pantalla no tiene prueba:** sería una prueba de "no lanza"
  (`AGENTS.md` §6). Está en `CatalogViewModel._notify` y `dispose`.
- **En un teléfono apaisado** (alto menor de unos 450 px) la portada ocupa toda la primera vista (su alto mínimo
  es 360 px) y el catálogo no asoma.
- **`app_top_bar.dart` usa `TextButton` y `TextButton.styleFrom(foregroundColor: AppColors.ink)`** para los
  enlaces de la barra: `AppButton.text` es azul y no lleva la flecha detrás del rótulo. Está en
  `lib/widgets/common/`, que el plan deja usar los botones de Material; el color sale del tema.
- **La guarda no corre al cerrar una página** (primer hallazgo de la auditoría de D): con `/` pública, lo que
  queda a la vista tras un `pop` es la portada, que no pide nada. La regla para G, I y J queda escrita en el
  comentario de `AppRoutes.redirect`.
- **El aviso de sesión terminada sigue sin pintarse** (fase H) y **el detalle sigue sin marco** (fase F).
- **`AGENTS.md` §2 sigue diciendo "navegación con `Navigator`"** (Residual 10 del plan): lo cambia David.
- **Línea base para la fase F:** formato 0, análisis 0, 130 pruebas.
