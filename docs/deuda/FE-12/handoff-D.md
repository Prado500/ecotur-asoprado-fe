# Handoff — FE-12, fase D: el panel, el tablero y la auditoría

**Estado:** completada · **Commit:** `1905d98` · **Fecha:** 2026-12-24 · **Parada visual: no** (D se mira tras la fase F,
con C y E)

## Arranque
- `git status --short`: solo ` M docs/deuda/FE-12/gaps.md` (el bloque del auditor de la fase C; no se tocó ni entra en
  ningún commit). Rama `item/fe-12`. `current_target` en `Fase_D`. Último commit, `6297d0f`.
- `git fetch origin` terminó bien; `origin/develop` y el `merge-base` con `HEAD` son `1b3a905`, igual que `Base develop`.
- Compuerta antes de tocar nada: `COMPUERTA: PASS`, código 0; formato 0, análisis 0, pruebas 34. Igual que la línea base
  que E2 fija desde C.
- Leídos: `AGENTS.md`, el plan entero con "Enmiendas aprobadas" (E1, E2 y E3), `progress.json`, `handoff-B.md`,
  `handoff-B2.md`, `handoff-C.md`, el bloque de la fase C en `gaps.md` y las skills `design-system` y
  `flutter-test-sanitizer`.
- Context7 (`/websites/api_flutter_dev`) y el SDK local (Flutter 3.38.9, `material/dropdown.dart`):
  `DropdownButtonFormField` tiene `initialValue`, y `value` está obsoleto; acepta `style`, `icon`, `dropdownColor` y
  `borderRadius`. `ModalRoute.canPopOf` existe (`widgets/routes.dart:1315`). Los 20 iconos de la fase existen en
  `_outlined` (comprobado en `material/icons.dart`, y lo confirma el análisis: 0 problemas).

## Qué se hizo (9 archivos, los de la fase y ninguno más)

| Archivo | Qué cambia |
|---|---|
| `lib/widgets/common/app_dropdown.dart` (nuevo) | `AppDropdown<T>` y `AppDropdownItem<T>`: rótulo encima y `DropdownButtonFormField` con `initialValue`, en `AppTextStyles.body` (E2) y con la decoración del tema |
| `lib/widgets/admin/admin_bottom_nav_bar.dart` | Conserva sus cuatro destinos y lo que hace cada uno, y los pinta con `AppNavBar` |
| `lib/widgets/admin/stat_card.dart` | Borrado con `git rm` (E1, punto 1) |
| `lib/utils/labels.dart` | Gana `auditActionLabel` y `auditEntityLabel`; un valor desconocido se devuelve tal cual |
| `lib/screens/admin_dashboard_screen.dart` | Saludo `h1` sin resplandor; la pregunta sin cursiva y con su entrada; tres `AppCard` con `onTap`; `AppSkeletonList` al cargar; barra inferior como parte del `Scaffold` |
| `lib/screens/admin_kanban_screen.dart` | "Crear …" primario; "Catálogo público" y "Ver historial completo" secundarios; "Inspeccionar" de texto; columnas sin caja; hojas con la forma del tema; `AppSkeletonList` al cargar; 280 px con desplazamiento lateral, y las cuatro a la vez desde 900 px |
| `lib/screens/audit_log_screen.dart` | `AppDropdown`, `AppTextField` y "Filtrar" secundario; error con `UIHelpers.showSnackBar`; `AppSkeletonList` al cargar y al pie; `AppEmptyState`; colores por acción; JSON en `bodySmall` |
| `lib/services/user_service.dart` | Dos textos: `No pudimos cargar los usuarios.` y `No pudimos cargar los usuarios eliminados.` |
| `test/ui_render_test.dart` | Pruebas 4, 5 y 6: buscan por `Key` |

`git show --stat 1905d98`: `9 files changed, 1298 insertions(+), 1307 deletions(-)` (1 nuevo, 7 modificados, 1 borrado).
Las cifras por archivo cuentan el archivo entero en las tres pantallas y la barra: se reescribieron.

```
 lib/screens/admin_dashboard_screen.dart     |  412 ++++-----
 lib/screens/admin_kanban_screen.dart        | 1198 +++++++++++++--------------
 lib/screens/audit_log_screen.dart           |  606 +++++++-------
 lib/services/user_service.dart              |    4 +-
 lib/utils/labels.dart                       |   17 +
 lib/widgets/admin/admin_bottom_nav_bar.dart |  175 ++--
 lib/widgets/admin/stat_card.dart            |   90 --
 lib/widgets/common/app_dropdown.dart        |   76 ++
 test/ui_render_test.dart                    |   27 +-
```

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (34 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Se corrió sobre el árbol que se commiteó. Sobre los 8 `.dart` que quedan: `dart format --output=none
--set-exit-if-changed` → `Formatted 8 files (0 changed)`, código 0; `flutter analyze` → `No issues found!`. Formato,
análisis y pruebas, igual que la línea base (0, 0 y 34).

## Criterio de aceptación

| Comprobación | Esperado | Resultado |
|---|---|---|
| Primera comprobación de archivos repintados, en las tres pantallas y en `admin_bottom_nav_bar.dart` | 0 | 0 |
| Segunda comprobación (espaciados), en los mismos cuatro | 0 | 0 |
| `grep -rnE 'StatCard\|monospace' lib` | 0 | 0 |
| `git show --numstat 1905d98 -- lib/services` | `2 2` | `2	2	lib/services/user_service.dart` |
| Compuerta | PASS; el plan dice 12 pruebas y E2 lo lleva a 34 | PASS, 34 |

`app_dropdown.dart`, que el criterio no cuenta: las dos comprobaciones dan 0 también.

De la "Verificación final" (con lo recalculado por E1, E2 y E3), lo que ya se puede medir:

| Comprobación | Resultado |
|---|---|
| `grep -rl 'HoverZoomWrapper' lib` | 2: `hover_zoom_wrapper.dart` y `app_card.dart`. Es la cifra final de E2 |
| `Navigator.push*` en `lib/` | 11 `push`, 2 `pushAndRemoveUntil`, 6 `pushReplacement`, como antes |
| `grep -rnE 'DESTACADO\|Disponible Hoy\|Failed to load\|un sendero a la vez' lib test` | 0 líneas |
| Iconos sin `_outlined` en los cinco archivos de `lib/screens` y `lib/widgets` de la fase | 0 |
| `0xFF006875` y `0xFF13678A` | 0 en los archivos de la fase; quedan en tres archivos de E |
| `grep -rl 'CircularProgressIndicator' lib` | `app_button.dart` y las dos pantallas de E |
| `Space Grotesk` | 3 líneas, las tres en las dos pantallas de E |
| `git diff --name-only 1b3a905 HEAD -- lib/view_models lib/abstractions` | `api_client.dart` y `register_viewmodel.dart` (los de B2), y ninguno más |
| `git diff --name-only 1b3a905 HEAD -- lib/services` | `catalog_service.dart` y `user_service.dart`, y ninguno más |
| `git diff --stat 1b3a905 HEAD -- lib/models pubspec.lock tool` | sin salida |
| `lib/main.dart`, `lib/theme/`, `pubspec.yaml`, `web/`, `android/`, pipelines, `lib/widgets/auth/`, `app_content.dart` entre `6297d0f` y `1905d98` | sin cambios |
| `grep -c 'testWidgets(' test/ui_render_test.dart` · `grep -c 'find.text(' …` | 9 · 13 (eran 26; las que quedan son de E) |
| `flutter build web --no-web-resources-cdn --output <fuera del repositorio>` | `✓ Built`, código 0 |
| Mensaje del commit contra el del plan (`diff`) | idéntico, más la línea `Co-Authored-By` (decisión 10) |

Lo que las enmiendas piden no tocar: los once archivos del icono (E1, punto 4), sin cambios; el botón "Crear usuario" del
tablero sigue donde estaba (`admin_kanban_screen.dart:318`) y abre el mismo formulario (E3); la cadena de la casilla de
datos del registro vive en `lib/widgets/auth/`, que no está en el commit.

## Pruebas: 34, las mismas (ninguna nueva, ninguna borrada; 3 editadas)
- **Prueba 4 (panel):** deja sus tres textos; busca `Key('dashboard_packages')` y `Key('dashboard_users')`, y conserva
  su `verify`.
- **Pruebas 5 y 6 (tablero):** dejan sus cinco textos cada una; buscan `Key('kanban_column_auditar')`, `_eliminados`,
  `_inactivos` y `_activos`; la 5 exige `Key('kanban_public_catalog')` y la 6 exige que no esté.
- `test/ui_render_test.dart`: `14 13` en `--numstat`. Los dobles no se regeneraron: ninguna firma de servicio cambió.
- **Que pueden fallar:** se rompieron cuatro cosas a propósito (cambiar la `Key` de la tarjeta de usuarios, cambiar la
  de las columnas, y poner "Catálogo público" en el tablero de usuarios y quitarlo del de paquetes) y fallaron las tres
  pruebas (`Found 0 widgets with key [<'dashboard_users'>]`, `Found 0 widgets with key [<'kanban_column_eliminados'>]`,
  `Found 0 widgets with key [<'kanban_public_catalog'>]` en paquetes y `Found 1 widget with key
  [<'kanban_public_catalog'>]` en usuarios); después se restauró el código, comprobado con `cmp`.
- **Checklist `flutter-test-sanitizer`:** dobles generados (1); se doblan los servicios (2); buscan por `Key` (6); sin
  esperas a ciegas (7); ninguna afirma solo "no lanza" (10). El estándar 5 (el tema real) sigue sin cumplirse por
  decisión del plan: va a FE-13 según E2.

## Evidencia añadida: tres pruebas desechables (56, 9 y 8 casos, todos en verde)
Fuera del repositorio. Montan las pantallas reales con el tema real (leído de `EcoturApp`) y dobles de los servicios.

### 1. Lo que cada pantalla hace (Android y Windows; 320, 375, 700 y 1280 px por 800)
Ninguna excepción de desborde en ningún caso (244 lecturas de `takeException`, todas nulas). Las medidas de Windows y de
Android son idénticas. Con la letra de prueba, que es un cuadrado por carácter.

| Ancho | Panel: tarjetas | Tablero: columnas (x de cada una) | Tablero: "Crear …" | Auditoría: selector · campo · "Filtrar" | Barra inferior |
|---|---|---|---|---|---|
| 320 | en columna, 288 de ancho | 280 de ancho: 16–296, 312–592, 608–888, 904–1184 | 288 × 48 | uno debajo de otro, 288 × 48 cada uno | 320 × 64 |
| 375 | en columna, 343 | 280: 16–296 y la siguiente desde 312 (asoman 63 px) | 343 × 48 | uno debajo de otro, 343 × 48 | 375 × 64 |
| 700 | en columna, 652 | 280: 24–304, 320–600, 616–896, 912–1192 | 284 × 48, a la izquierda | en fila, los tres con la base a la misma altura | 700 × 64 |
| 1280 | en fila, 357,3 cada una, de x = 80 a 1200 | las cuatro a la vez, 268 cada una, de x = 80 a 1200 | 284 × 48, a la izquierda | en fila, de x = 80 a 1200 | 1280 × 64 |

- **Panel, carga:** `AppSkeletonList` (tres bloques en columna; en escritorio, tres en fila); ninguna rueda; "V 0.2.0"
  ya está. **Con datos:** "Hola, David" en 32 px y peso 800, sin sombra; la pregunta pasa de opacidad 0 a 1 y no va en
  cursiva; ningún botón naranja. **Si el perfil falla:** "Hola, ADMIN" (Residual 3 del plan) y el aviso con el mensaje.
- **Panel, navegación:** la tarjeta de usuarios abre el tablero de usuarios; la tercera, el perfil; "Ajustes" no hace
  nada; "Inicio", estando en el inicio, tampoco. En el tablero, "Paquetes" de la barra reemplaza la pantalla.
- **Tablero, carga:** las cuatro columnas con su título, tres `AppSkeletonList` y ninguna rueda. **Con datos:** un solo
  botón relleno ("Crear …"); "Catálogo público" solo en paquetes; "Inspeccionar" mide 48 de alto; la lupa mide 48 × 48
  y muestra "Módulo de búsqueda en construcción."; la X lleva al panel.
- **Tablero, hojas** (paquetes · usuarios): en Activos, "Editar detalles · Desactivar (pasa a Por activar) · Eliminar
  (pasa a Eliminados)" · "Editar perfil · Suspender acceso (desactivar) · Eliminar (pasa a Eliminados)"; en Por activar,
  "… Activar (se publica en el catálogo) …" · "… Activar cuenta …"; en Eliminados, "Recuperar cuenta de usuario".
  "Eliminar" llama una vez a `softDeleteService(1)` o a `deleteUser('100001')`, la hoja se cierra y sale el aviso.
  A 700 y a 1280 px el contenido de la hoja mide 640 px, centrado.
- **Tablero, columna vacía:** el título, su "0" y la lupa; ninguna tarjeta.
- **Auditoría, carga:** `AppSkeletonList`; "Filtrar" deshabilitado con su rueda, la única de la pantalla. **Con datos:**
  "Creación" en `positive`, "Actualización" en `info`, "Eliminación" en `danger`, "Recuperación" en `forest`, una acción
  desconocida ("PURGE") tal cual y en `inkMuted`; "Usuario #0", "Paquete #1" y una entidad desconocida ("Booking #5") tal
  cual; "Ver cambios" solo en las entradas que traen cambios (ni con `null` ni con `{}`).
- **Auditoría, hoja:** "Datos del cambio", "Actualización: Paquete #2" y el JSON en DM Sans de 14 px.
- **Auditoría, filtros:** el selector muestra "Todas" en DM Sans 16 / 400 (E2), y sus opciones también; elegir
  "Paquetes", escribir ` nadie ` y tocar "Filtrar" pide `name=TouristService id=nadie` y pinta `AppEmptyState`.
  **Error:** el aviso con el mensaje del servicio; debajo, el estado vacío (Residual 6 del plan).
- **Auditoría, más páginas:** al llegar al final pide `offset=20`; mientras esa petición dura, un `AppSkeletonList` al
  pie y ninguna rueda; si la página llega vacía, el bloque del pie desaparece.

### 2. Las medidas con las fuentes reales
La tercera prueba carga los cinco `.ttf` de `assets/fonts/` con `FontLoader`: los anchos de los textos son los de
Bricolage Grotesque y DM Sans. Los iconos siguen siendo cuadrados. A 320, 360, 375, 600, 700, 900, 1024 y 1280 px.

| Qué | Medida |
|---|---|
| `AppDropdown` y `AppTextField` | 75 de alto los dos (rótulo 19, hueco 8, campo 48), en todos los anchos |
| "Ver historial completo" | El texto mide 172,5 px. Cabe en una línea con la columna de 280, 268 (1280 px) y 232 (1024 px). **Con la ventana a 900 px la columna mide 201 y el botón parte en dos líneas (72 de alto)** |
| "Crear paquete" · "Crear usuario" · "Catálogo público" | 189,4 · 181,6 · 208,4 de ancho desde 600 px; a todo el ancho en teléfono, en una línea también a 320 |
| Tarjetas del panel, en fila | A 900 px miden 268 y sus títulos (215,5 · 208,6 · 210,1) caben en una línea, con 4,5 px de sobra el más largo |
| Tarjetas del panel, en columna | 56 de alto. **A 320 px el título parte en dos líneas** (78 de alto); a 360 ya no |
| Saludo con un nombre largo ("Maria Fernanda") | 336 px: en una línea desde 375; en dos a 320 y a 360 |
| Tarjeta del tablero | 143 de alto con un nombre de dos líneas; "Inspeccionar", 113,2 × 48 |
| Hojas del tablero | Cada acción, 56 de alto; a 320 px "Desactivar (pasa a Por activar)" parte en dos líneas (64) |
| Auditoría a 600 px | Selector y campo, 198,6 cada uno; "Filtrar", 122,7 |
| Barra inferior | 63 de alto; el rótulo más ancho, "Paquetes", 59 px |

### 3. Deslizar el tablero con el dedo, antes y después
A 375 px, con el código de `0e5fcd6` y con el de esta fase: un deslizamiento de 150 px que empieza **sobre el nombre de
una tarjeta** no mueve el tablero en Android (0 px, antes y después; en paquetes y en usuarios); el mismo gesto empezado
en el espacio vacío sí lo mueve (130 px antes, 150 ahora). No es de esta fase: ver Residual 2.

**Límite de toda esta evidencia:** dice qué mide cada cosa, qué se llama y que nada desborda ni lanza; no dice cómo se
ve. Los estados salen de dobles, no de la API.

## Lo que David mira a mano (tras la fase F; aquí, lo de D)
`flutter run -d chrome`, a **375 px** y a **1280 px**, con una cuenta de administrador. Necesita la API con paquetes y
usuarios en los tres estados (activos, por activar y eliminados) y con entradas en la auditoría.

| Pantalla | Estado | A 375 px | A 1280 px |
|---|---|---|---|
| Panel | Cargando | Tres bloques grises en columna; "V 0.2.0" arriba a la derecha | Tres bloques en fila |
| Panel | Con datos | "Hola, Nombre" en letra de titular; la pregunta entra desde abajo; tres tarjetas a todo el ancho, cada una con su icono verde, su título y una flecha | Las tres en fila, con el icono grande encima del título; crecen un poco al pasar el ratón |
| Panel | El perfil falla (API apagada) | "Hola, ADMIN" y el aviso rojo abajo | Igual |
| Barra del administrador | — | Cuatro destinos repartidos; el actual, en azul y en negrita | Los cuatro juntos en el centro (480 px) |
| Tablero, paquetes | Cargando | Los cuatro títulos y bloques grises bajo tres de ellos | Igual, las cuatro columnas a la vez |
| Tablero, paquetes | Con datos | "Crear paquete" naranja y "Catálogo público" con borde, uno debajo de otro y a todo el ancho; columnas de 280 px que se deslizan de lado, y se ve asomar la siguiente | Los dos botones a la izquierda; las cuatro columnas a la vez, sin caja alrededor; ninguna pasa de 1120 px |
| Tablero, usuarios | Con datos | Solo "Crear usuario"; cada tarjeta con su icono (escudo si es administrador), nombre, correo e "Inspeccionar" | Igual |
| Tablero | Columna vacía | El título con su "0" y, abajo, la lupa | Igual |
| Tablero | Hoja de acciones (una por columna) | Hoja blanca con las esquinas de arriba redondeadas; "Eliminar" en rojo | La hoja sale abajo, centrada, de 640 px |
| Tablero | Tras una acción | El tablero pasa a bloques grises y vuelve; aviso verde o rojo abajo | Igual |
| Auditoría | Cargando | Bloques grises; "Filtrar" apagado con su rueda | Igual |
| Auditoría | Con datos | Filtros uno debajo de otro sobre una franja blanca; cada entrada, una tarjeta con la acción en color, el registro, quién y cuándo | Filtros en una fila, con "Filtrar" a la altura de los campos; nada pasa de 1120 px |
| Auditoría | Vacío (un ID que no existe) | Icono y "No hay registros de auditoría que coincidan con la búsqueda." | Igual |
| Auditoría | Error (API apagada) | Aviso rojo abajo y, detrás, el estado vacío | Igual |
| Auditoría | "Ver cambios" | Hoja con "Datos del cambio", qué pasó y el JSON en una caja clara | Igual, centrada |
| Auditoría | Al final de la lista | Un bloque gris mientras llega la página siguiente | Igual |

Puntos donde un defecto es más probable, porque dependen de lo que solo se ve:
1. **El selector abierto** (auditoría): la lista de opciones sale sobre el campo, blanca y con las esquinas del campo.
   Es la primera vez que la aplicación pinta un `AppDropdown`.
2. **"Ver historial completo" con la ventana entre 900 y unos 980 px:** parte en dos líneas dentro de su píldora.
3. **La columna "Auditar"** ya no lleva un "0" junto al título, y su botón va arriba, no en mitad de la columna.
4. **La lupa al pie de cada columna:** sin la caja de la columna alrededor, queda sola sobre la barra inferior.
5. **La barra superior del tablero y de la auditoría no lleva línea debajo** (la del catálogo sí): blanco sobre el
   fondo de la página. En la auditoría la línea está bajo la franja de los filtros.
6. **El JSON sin letra de ancho fijo:** la sangría se conserva, pero las columnas no se alinean.
7. **Los colores de las acciones** sobre blanco: verde, azul, rojo y el verde oscuro de la recuperación, que se parece
   al color del texto.
8. **El panel a 1280 px en una ventana alta:** el bloque va centrado en vertical.
9. **Al tocar "Filtrar" desde 600 px,** los dos campos cambian 2 px de ancho mientras dura la petición (Residual 4).

## Decisiones que el plan no dictaba
Cada una vive en un solo sitio. Ninguna añade un valor fuera de la skill ni un paquete.

### Las que alcanzan a pantallas fuera de la fase
1. **La forma de `AppDropdown`,** que la fase E usa en sus dos formularios y **no puede cambiar** (no está en su lista
   de archivos): recibe `label`, `items` (una lista de `AppDropdownItem(value, label)`), `initialValue` y `onChanged`
   (con `null` queda deshabilitado). **No tiene validador ni texto de ayuda:** hoy ningún selector los usa. Guarda él
   su valor: `initialValue` solo dice dónde empieza. Si E necesita otra cosa, hace falta una enmienda.
2. **`initialValue` tiene que ser el valor de una de las opciones;** si no, Material lanza. Es lo mismo que hoy con el
   `value` de los dos selectores de E: un paquete cuya categoría no sea una de las cuatro ya rompía ese formulario.
3. **`AppDropdown`, lo demás:** flecha `expand_more_outlined` en `inkMuted`; la lista, `surface` con el radio del
   campo; ocupa todo el ancho que le dan.
4. **`labels.dart`:** `auditActionLabel` y `auditEntityLabel` comparan el valor exacto de la API (`CREATE`, `User`).
5. **El tablero pinta la categoría con `categoryLabel`** ("Agroturismo"); antes, el valor de la API en mayúsculas.
   Si viene vacía, nada.

### Las de las tres pantallas de la fase
**Textos**
6. Los títulos de las tarjetas del panel pierden el salto de línea forzado: "Administrar paquetes", no
   "Administrar⏎paquetes". El nombre del saludo sale como lo da la API, sin pasarlo a mayúsculas.
7. La columna "Auditar" no lleva número: el "0" que tenía estaba escrito en el código, no venía de la API.
8. Textos que no están en la lista y no cambian: "¿Qué haremos hoy?", "V 0.2.0", "Auditar", "Eliminados", "Activos",
   "Módulo de búsqueda en construcción.", "Todas", "Usuarios", "Paquetes", "Ejecutado por: …" y el del estado vacío.
   Textos nuevos, los tres de la lista del plan: "Cerrar" (la X del tablero), "Buscar" (la lupa) y "Volver".

**Comportamiento**
9. **"Filtrar" se deshabilita y muestra su rueda mientras dura la petición** (`AGENTS.md` §4). Antes seguía activo.
10. **Mientras el tablero carga, las columnas conservan su título** y muestran bloques grises; antes, una rueda
    ocupaba todo el tablero. Sigue pasando también tras cada acción, como antes.
11. **La flecha de volver del tablero** es `AppBackButton` y solo se pinta si hay pantalla a la que volver: la misma
    condición con la que Material ponía la suya. Medido: abierto desde una tarjeta del panel, lleva flecha; como
    primera pantalla, no.
12. Tras cerrar una hoja, la navegación usa el contexto de la pantalla, no el de la hoja que se acaba de cerrar.
13. Cada columna del tablero se desplaza por separado (`primary: false`).
14. El gesto de tirar hacia abajo para recargar la auditoría se conserva, con el color del tema.
15. El selector de la auditoría ya no repinta la pantalla al cambiar: guarda él su valor.
16. El panel se desplaza si no cabe; antes, el contenido se cortaba.

**Aspecto y composición**
17. **La barra inferior es parte del `Scaffold`** en el panel y en el tablero; antes iba superpuesta y el tablero dejaba
    80 px libres debajo para que no tapara nada.
18. **Panel:** "V 0.2.0" va en su propia fila, arriba a la derecha, dentro de los 1120 px; antes, clavada a la esquina.
    Las tarjetas van en fila desde 900 px (icono de 48 px en `forest` sobre el título `h3`) y, por debajo, en columna
    (icono, título y una flecha).
19. **Tablero, botones:** en teléfono, uno debajo de otro y a todo el ancho; desde 600 px, a la izquierda y con el
    ancho de su texto. Los tres conservan su icono salvo "Ver historial completo", que lo pierde para caber en una
    línea, va arriba de su columna y ocupa su ancho.
20. **Tablero, columnas:** 16 px entre ellas; la cuenta, en una píldora `surface` con borde `line`; la lupa sigue al
    pie de cada columna, centrada. Las tarjetas: nombre en `bodyStrong`, categoría en `label` e `inkMuted`, correo en
    `bodySmall` e `inkMuted`, icono del usuario en `inkMuted`.
21. **Hojas del tablero:** el tipo de registro en pequeño, el nombre en `h3`, una línea y las acciones; "Eliminar", en
    `danger`; los demás iconos, en `inkMuted`. Se desplazan si no caben.
22. **Auditoría, filtros:** sobre una franja `surface` con línea debajo, como antes. En fila desde 600 px, no desde 900:
    a 600 caben (medido).
23. **Auditoría, entrada:** la acción va encima del registro, no a su lado; se va el círculo con el icono del reloj,
    que era igual en todas; "Ver cambios", en `info`.
24. **Auditoría, hoja:** el JSON va en una caja `canvas` con borde `line`; antes, verde sobre negro. La hoja tiene el
    alto de su contenido; antes, siempre el máximo.
25. La barra superior del tablero y la de la auditoría siguen sin línea debajo, como antes.
26. Dos `Key` que el plan no pide: `dashboard_options` y `dashboard_greeting`. Ninguna prueba del repositorio las usa.

## Hallazgo para E
`AppContent` dentro de un `bottomNavigationBar` (aviso del auditor de C) **no se da en esta fase:** las dos barras
inferiores de D son `AdminBottomNavBar`, que no lo usa. En D, `AppContent` va siempre dentro de una columna, de una
lista o de algo que se desplaza. El aviso sigue vigente para las dos barras de botones de E.

## Lo que no se pudo comprobar
- Cómo se ve ninguna pantalla, en ningún ancho. Ningún agente la ve.
- **La API real:** `GET /usuarios/mi-perfil`, `GET /usuarios/`, `GET /usuarios/admin/eliminados`, `GET /servicios/` y
  `GET /auditoria/` no se llamaron. Tampoco la forma real de `changes` ni de `performed_by`.
- En un navegador: el selector abierto y su manejo con el teclado, el zoom de las tarjetas del panel con el ratón, los
  textos "Cerrar", "Buscar" y "Ver cambios" al dejar el ratón quieto, seleccionar y copiar un texto del tablero, y
  tirar hacia abajo para recargar.
- Los iconos reales: en las pruebas son cuadrados.
- Un lector de pantalla: las etiquetas están puestas; nadie las ha oído.
- Android: no se construyó ni se ejecutó. La web sí compila.

## Residuales y dudas
1. **Un mensaje en inglés puede llegar al panel:** `Unexpected network error loading profile.`
   (`lib/services/user_service.dart`, `fetchMyProfile`). El plan autoriza dos textos de ese servicio y son otros. No se
   tocó. Destino propuesto: FE-26, que rehace los datos del perfil, o una enmienda de una línea.
2. **En un teléfono, deslizar el tablero empezando sobre el nombre de una tarjeta no lo mueve** (medido, antes y
   después de la fase): el texto seleccionable se queda con el gesto. El plan manda que esos textos sigan siendo
   seleccionables. Destino propuesto: FE-08.
3. **Un error se pinta como lista vacía** en el tablero y en la auditoría: es el Residual 6 del plan (FE-11). Medido en
   la auditoría: aviso y, detrás, "No hay registros…".
4. **`AppButton` cambia 4 px de ancho al pasar del icono (20 px) a la rueda (16 px).** En la auditoría, desde 600 px,
   los dos campos ceden 2 px cada uno mientras "Filtrar" carga (medido: el selector, de 450 a 452). Se arregla en
   `app_button.dart`, que no es de esta fase.
5. **"Ver historial completo" en dos líneas entre 900 y unos 980 px de ventana** (medido a 900).
6. **Mensajes del ViewModel con jerga:** "Fallo de red al intentar mutar el estado del paquete." y el del usuario
   (`admin_kanban_viewmodel.dart`). El plan excluye los ViewModels. Destino propuesto: FE-19.
7. **Un superadministrador sale con el icono de persona** en el tablero: el escudo es solo para `role == 'admin'`. Era
   así; no se tocó.
8. **"Hola, ADMIN" si el perfil no carga:** Residual 3 del plan (FE-26).
9. **Las pruebas de pantalla siguen sin montar el tema de la aplicación** (va como nota a FE-13 según E2).
10. **Los siete archivos generados de `docs/CONTEXT.md` §6:** ninguno salió como modificado, tampoco tras el build web.
11. **`docs/backlog.md` no se tocó:** los residuales 1, 2, 4 y 6 quedan aquí para que la sesión Mentor les ponga destino.
