# Handoff — FE-12, fase F: borrar las fuentes viejas y la verificación final

**Estado:** completada · **Commit:** `3189469` · **Fecha:** 2026-12-25 · **Parada visual: no** (aquí termina el plan y
toca la revisión visual de C, D, E y Ebis, que hace David)

## Arranque
- `git status --short`: solo ` M docs/deuda/FE-12/gaps.md`. Es el bloque "Auditoría Fase Ebis" que el auditor dejó
  sin commitear (36 líneas añadidas, 1 cambiada; veredicto `PASS (0 bloqueantes, 3 opcionales)`). No es de esta fase:
  no se editó ni entró en ningún commit, y sigue igual al terminar.
- Rama `item/fe-12`. `current_target` en `Fase_F`. Último commit, `6136a88`.
- `git fetch origin` terminó bien; `origin/develop` y el `merge-base` con `HEAD` son `1b3a905`, igual que
  `Base develop`.
- Compuerta antes de tocar nada: `COMPUERTA: PASS`, código 0; formato 0, análisis 0, pruebas 44. Igual que lo que
  dejó la fase Ebis.
- Leídos: `AGENTS.md`, el plan entero con "Enmiendas aprobadas" (E1 a E4), `progress.json`, `verificacion.md` (línea
  base), `handoff-Ebis.md` y el bloque nuevo de `gaps.md`. La skill `design-system` no aplica: la fase no toca
  `lib/screens/`, `lib/widgets/` ni `lib/theme/`.
- Antes de borrar: las tres carpetas tenían 82 archivos en git y 82 en disco (Inter 56, Montserrat 20, Space_Grotesk
  6), ninguno sin seguimiento; `grep -rnE 'assets/fonts/(Inter|Montserrat|Space_Grotesk)|Space_Grotesk'` sobre
  `pubspec.yaml`, `lib`, `web`, `test`, `tool` y `android/app/src/main` no da ninguna línea.

## Qué se hizo
`git rm -r --quiet assets/fonts/Inter assets/fonts/Montserrat assets/fonts/Space_Grotesk`, el comando del plan, y
ninguna línea escrita a mano. Ningún archivo de `lib/`, `test/`, `pubspec.yaml`, `web/` ni `android/` cambia.

`git show --stat 3189469`: `82 files changed, 0 insertions(+), 0 deletions(-)` (son binarios: git no cuenta
líneas). `git show --name-status 3189469`: 82 líneas, las 82 con `D`.

| Carpeta | Archivos borrados |
|---|---|
| `assets/fonts/Inter` | 56 |
| `assets/fonts/Montserrat` | 20 |
| `assets/fonts/Space_Grotesk` | 6 |

Tamaño de lo borrado (`git ls-tree -r -l 3189469~1`): 28.471.260 bytes en 82 archivos. Lo que queda en
`assets/fonts` (`git ls-tree -r -l 3189469`): 542.906 bytes en 9 archivos.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (44 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Se corrió con los 82 borrados ya en el índice, que es el árbol que se commiteó. La fase no toca ningún `.dart`: no
hay archivos sobre los que correr `dart format` ni `flutter analyze` por separado. Formato y análisis, igual que la
línea base (0 y 0); pruebas, 44, las 43 de la fase E más la de Ebis, como fija E4.

## Criterio de aceptación de la fase

| Comprobación | Esperado | Resultado |
|---|---|---|
| `git show --stat 3189469` | 82 archivos, todos borrados | 82 archivos; los 82 con `D` |
| Mensaje del commit contra el del plan (`diff`) | idéntico | idéntico, más la línea `Co-Authored-By` (decisión 10) |
| La "Verificación final" da sus números | todos | todos (tabla siguiente) |
| Compuerta | PASS | PASS, código 0 |

## Verificación final (base `1b3a905`, sobre `3189469`)
Los comandos son los del plan, con los que E1, E2, E3 y E4 sustituyen. `D="lib/screens lib/widgets"`.

| N.º | Comando | Esperado | Resultado |
|---|---|---|---|
| 0 | `dart tool/check.dart` (E4) | `COMPUERTA: PASS`, código 0, 0 issues, las pruebas de E más la de Ebis | PASS, código 0, 0 issues, 44 passed |
| 1a | `grep -rnE 'Color\(0x\|\bColor\($\|fontSize:\|fontFamily:\|circular\(' $D \| wc -l` | 0 | 0 |
| 1b | `grep -rnE '\bColors\.' $D \| grep -v 'Colors\.transparent' \| wc -l` | 0 | 0 |
| 1c | `grep -rn 'FontWeight\.' $D \| wc -l` | 0 | 0 |
| 1d | El `grep` de los espaciados (`EdgeInsets…`, `SizedBox(…)`, `horizontal:` …) sobre `$D` | 0 | 0 |
| 2a | `grep -rnE '0xFF13678A\|0xFF006875' lib \| wc -l` | 0 | 0 |
| 2b | `grep -rnE "Montserrat\|Space Grotesk\|'Inter'\|monospace" lib pubspec.yaml \| wc -l` | 0 | 0 |
| 2c | `grep -c 'family:' pubspec.yaml` ; `grep -c 'asset: assets/fonts/' pubspec.yaml` | 3 y 6 | 3 y 6 |
| 2d | `grep -rhoE 'FontWeight\.\w+' lib \| sort -u` | solo w400, w500, w700 y w800 | `FontWeight.w400`, `.w500`, `.w700`, `.w800` |
| 2e | `git ls-files assets/fonts \| wc -l` | 9 | 9 |
| 2f | `flutter build web --no-web-resources-cdn && grep -c '"Roboto"' build/web/assets/FontManifest.json` (E1) | termina bien; 1 o más | código 0, `✓ Built build\web`; 1 |
| 2g | `grep -c '"useLocalCanvasKit":true' build/web/flutter_bootstrap.js` (E2) | 1 | 1 |
| 4a | `grep -rnE 'styleFrom\|ButtonStyle\(\|InputDecoration\(\|(Elevated\|Filled\|Outlined\|Text)Button\b' $D \| grep -v 'lib/widgets/common/' \| wc -l` | 0 | 0 |
| 4b | `grep -rl 'HoverZoomWrapper' lib \| wc -l` (E2) | 2 (él y `app_card`) | 2: `app_card.dart` y `hover_zoom_wrapper.dart` |
| 4c | `grep -rl 'CircularProgressIndicator' lib` | solo `lib/widgets/common/app_button.dart` | `lib/widgets/common/app_button.dart` |
| 5a | `grep -rnE 'BoxShadow\|LinearGradient\|ClipOval\|broken_image' $D \| wc -l` | 0 | 0 |
| 5b | `grep -rnoE '\bIcons\.[a-zA-Z0-9_]+' lib \| grep -v '_outlined$' \| wc -l` | 0 | 0 |
| 7a | `grep -rhoE 'Navigator\.push[a-zA-Z]*' lib \| sort \| uniq -c` | 11, 2 y 6 | 11 `push`, 2 `pushAndRemoveUntil`, 6 `pushReplacement` |
| 7b | `git diff --stat 1b3a905 HEAD -- lib/models pubspec.lock tool` (E2) | sin salida | sin salida |
| 7c | `git diff --name-only 1b3a905 HEAD -- lib/view_models lib/abstractions` (E3) | los tres de E3 y ninguno más | `api_client.dart`, `admin_user_form_viewmodel.dart` y `register_viewmodel.dart` |
| 7d | `git diff --name-only 1b3a905 HEAD -- lib/services` (E2) | `catalog_service.dart` y `user_service.dart`, y ninguno más | esos dos |
| 7e | `git diff --numstat 1b3a905 HEAD -- .azure-pipelines` (E1) | `1 1 .azure-pipelines/cd-frontend.yml` | `1	1	.azure-pipelines/cd-frontend.yml` |
| 7f | `git diff --stat 1b3a905 HEAD -- android \| tail -1` (E1) | 6 files changed, 1 insertion(+), 1 deletion(-) | `6 files changed, 1 insertion(+), 1 deletion(-)` |
| 7g | `grep -c 'testWidgets(' test/ui_render_test.dart` ; `grep -c 'find.text(' test/ui_render_test.dart` | 9 y 0 | 9 y 0 |
| 7h | `grep -rnE 'DESTACADO\|Disponible Hoy\|Failed to load\|un sendero a la vez' lib test \| wc -l` (E2) | 0 | 0 |
| 7i | `grep -rl 'Próximamente' lib` | solo `lib/widgets/catalog/availability_label.dart` | `lib/widgets/catalog/availability_label.dart` |
| 7j | `grep -cE 'ecotur_app\|A new Flutter project\|0175C2' web/index.html web/manifest.json` | 0 en los dos | `web/index.html:0`, `web/manifest.json:0` |
| 7k | `grep -c 'registerTourist' lib/view_models/admin_user_form_viewmodel.dart` (E3) | 0 | 0 |

Notas a la tabla:
- **0:** la línea original del plan dice "12 passed"; E2, E3 y E4 la sustituyen. Por archivo
  (`git grep -cE "^\s*(test|testWidgets)\("`): 3 + 10 + 7 + 15 + 9 = 44. Ninguna se borró.
- **2f:** `build/web/assets/FontManifest.json` nombra `MaterialIcons`, `Bricolage Grotesque` (700 y 800), `DM Sans`
  (400, 500 y 700), `Roboto` (400) y `CupertinoIcons`, y ninguna otra familia. En `build/web` viajan seis `.ttf` de
  `assets/fonts` (los dos de Bricolage Grotesque, los tres de DM Sans y Roboto) y los dos archivos de iconos.
- **2g:** la forma de E1 (`grep -c 'useLocalCanvasKit'`) da 2; rige la de E2, que da 1.
- Las líneas del plan que E1 y E2 retiran (`git diff --stat … .azure-pipelines android # sin salida` y
  `git diff --numstat … lib/services # catalog_service 1 1; user_service 2 2`) no se corrieron: ya no rigen.

## Pruebas
Ninguna nueva, como dice la fase (mecánica). Las 44 siguen pasando y no se borró ninguna. La checklist de
`flutter-test-sanitizer` no tiene sobre qué aplicarse: la fase no toca ninguna prueba.

## Lo que David mira a mano
Esta fase no cambia ninguna pantalla por sí misma: borra archivos que `pubspec.yaml` ya no declaraba. Pero con ella
termina el plan, y aquí cae toda la revisión que las fases C, D, E y Ebis aplazaron. Ningún agente ha visto ninguna
pantalla.

`flutter run -d chrome`, a **375 px** y a **1280 px** (F12 → barra de dispositivos). Necesita la API y una cuenta de
cada tipo (turista, administrador y superadministrador). En todas: ningún desborde (franja amarilla y negra), nada
pasa de 1120 px, una sola acción naranja y ningún texto cortado.

**1. Propio de F (que borrar las fuentes no dejó ningún texto sin su letra).**

| Pantalla | Estado | A 375 px (teléfono) | A 1280 px (escritorio) |
|---|---|---|---|
| Cualquiera, al arrancar | F12 → Network, "Disable cache", recargar | Ninguna petición a `fonts.gstatic.com` (criterio 3) y ninguna fuente de `assets/fonts/` con respuesta 404 | Igual |
| Bienvenida e inicio de sesión | Con datos | Los títulos y el texto salen con la misma letra que en la parada de B2 | Igual |

**2. La tabla del plan, "Al terminar, tras F"** (`plan.md:557-567`):

| Pantalla | A 375 px | A 1280 px | Estados |
|---|---|---|---|
| Verificación | Tarjeta a lo ancho | Tarjeta centrada de 480 px | Abre `/#/usuarios/verificar-email?token=x`: con un token falso, el aviso de error; con uno real, el éxito |
| Catálogo | Una tarjeta por fila | Tres por fila | Bloques grises al cargar; vacío; con la API apagada, error y "Reintentar"; paquete sin foto: bloque gris |
| Detalle | Foto a sangre y hoja encima | Dos columnas | Disponible y "Próximamente"; varias fotos y ninguna |
| Perfil | Tarjeta y "Cerrar sesión" | Columna de 480 px | Cerrar sesión vuelve al inicio |
| Panel | Tres tarjetas en columna | Tres en fila | Bloques grises al cargar |
| Tablero de paquetes y de usuarios | Columnas que se deslizan de lado | Las cuatro a la vez | Carga; columna vacía; las dos hojas de acciones |
| Auditoría | Filtros en columna | Filtros en una fila | Carga; vacío con un ID que no existe; error con la API apagada; "Ver cambios" |
| Paquete, crear y editar | Un campo por fila; los botones no tapan el último campo | Centrado | Enviar vacío; subir una imagen; el diálogo de confirmar |
| Usuario, crear y editar | Un campo por fila | Nombres y apellidos en una fila | Enviar vacío; el rol, solo con superadministrador |

**3. El detalle de cada fila, estado por estado,** está en la sección "Lo que David mira a mano" de cada handoff:
`handoff-C.md:139`, `handoff-D.md:176`, `handoff-E.md:238` y `handoff-Ebis.md:174`. La tabla de Ebis sustituye dos
filas de la de E ("El selector de rol · Empieza en Turista…" y "Con varias imágenes · Cada imagen, una fila con
borde…"). Lo que E3 y Ebis añadieron y la tabla del plan no nombra:
- Usuario, crear, con una cuenta de administrador que no es superadministrador: no hay formulario, hay un aviso
  ("Solo un superadministrador puede crear cuentas") y la forma de volver.
- Usuario, crear, con superadministrador: el selector de rol empieza en "Administrador" y no ofrece "Turista".
- Paquete, editar, en un teléfono o con el modo táctil del navegador: apoyar el dedo en el asa de una imagen, esperar
  un segundo y arrastrar mueve la fila.

**4. Lo que la parada de B2 no llegó a ver** (`plan.md:830-833`), en el registro, a 375 y a 1280 px: los términos
cargados y su hoja (abrirla no marca la casilla); las contraseñas que no coinciden; un rechazo de la API (un correo
o una cédula ya registrados; un campo que la API rechaza se marca en su campo); y el registro correcto, con la
dirección a la que se envió el enlace.

**5. Las seis filas de `docs/revision-visual-pendiente.md`** (FE-24), que David pasó a este momento el 24 dic
(15:40): bienvenida, inicio de sesión y registro, detalle, perfil, auditoría, y alta de paquete y de usuario. Al
hacer cada una se anota la fecha y lo visto en ese archivo; esta fase no lo tocó.

**6. Tras el merge, la sesión Mentor** (E1): en el cliente desplegado de `develop`, ninguna petición al arrancar a
`www.gstatic.com` ni a `fonts.gstatic.com`.

## Decisiones que el plan no dictaba
1. **Cuatro carpetas vacías, quitadas con `rmdir`.** Tras el `git rm`, en disco quedaron `assets/fonts/Inter/static`,
   `assets/fonts/Inter`, `assets/fonts/Space_Grotesk/static` y `assets/fonts/Space_Grotesk`, sin ningún archivo
   dentro (`find … -type f | wc -l` → 0). Git no sigue carpetas: no salían en `git status` ni entran en el commit.
   Se quitaron con `rmdir`, que solo borra una carpeta vacía. `ls assets/fonts` da ahora `bricolage_grotesque`,
   `dm_sans` y `roboto`.
2. **`current_target` queda en `null`:** no hay fase siguiente. Es lo que hace `docs/deuda/FE-24/progress.json`, el
   otro ítem con `progress.json`, que ya terminó sus fases.
3. **`flutter build web` se corrió antes del commit,** con los borrados ya en el índice, para no commitear un borrado
   que rompiera el build. Terminó bien; no cambió ningún archivo con seguimiento.

## Lo que no se pudo comprobar
- Cómo se ve ninguna pantalla, en ningún ancho. Ningún agente la ve.
- La pestaña de red del navegador: el criterio (3) lo mira David. Lo medido es que el build lleva seis fuentes
  propias, que su manifiesto nombra `Roboto` y que `"useLocalCanvasKit":true` está en `flutter_bootstrap.js`.
- El cliente desplegado y el CD de Azure: no se ejecutaron.
- Android: no se construyó ni se ejecutó.

## Residuales y dudas
1. **`docs/deuda/FE-12/gaps.md` sigue modificado y sin commitear.** Es el bloque de la auditoría de Ebis; no es de
   esta fase. `git status --short` no queda vacío por ese archivo, y solo por él.
2. **El historial de git conserva los 28 MB** (fuera de alcance, lo dice la fase).
3. **`build/web/assets/assets/fonts/Montserrat/static` existe, vacía,** de un build del 24 dic. `build/` está en
   `.gitignore` y la carpeta no tiene ningún archivo: no viaja ninguna fuente vieja. Un `flutter clean` la quita.
4. **Los tres opcionales de la auditoría de Ebis y los de C, D y E** quedan como están: se reparten al cerrar el
   ítem (`plan.md:878`).
5. **Los siete archivos generados de `docs/CONTEXT.md` §6:** ninguno salió como modificado, ni tras la compuerta ni
   tras el build.
6. **`docs/backlog.md` y `docs/revision-visual-pendiente.md` no se tocaron.**
