# Handoff — FE-29, fase A: pantalla de carga en `web/index.html`

**Estado:** completada · **Commit:** `5be4c42` · **Fecha:** 2026-12-26

## Arranque
- Árbol limpio en `item/fe-29`, `HEAD` en `a93e778`, `current_target` en `Fase_A`.
- `git fetch origin` terminó bien. `origin/develop` y el `merge-base` con `HEAD` son `5eaae73`, igual que
  `Base develop` en `verificacion.md`.
- Compuerta antes de tocar nada (`dart tool/check.dart`, código de salida 0): formato 0, análisis 0, 44 pruebas.
  Es la línea base de `verificacion.md`.

## Qué se hizo
Un archivo, `web/index.html`, sin código Dart. Dentro de `<body>`, antes del `<script>` de arranque:
- un `<div id="loading">` con su `<style>` dentro, la imagen `icons/Icon-192.png` (`alt=""`) y un indicador
  hecho con dos `<div>` y una animación de CSS (`@keyframes loading-slide`);
- `@media (prefers-reduced-motion: reduce)` deja el indicador sin animación;
- un `<script>` de una línea que escucha `flutter-first-frame` en `window` y retira el bloque.

Sin texto, sin fuentes y sin ninguna dirección de otro dominio.

Lo que decidí dentro de lo que el plan deja abierto:
- **El `<style>` va dentro del bloque,** para que la línea que retira el bloque retire también su estilo.
- **Valores escritos en el HTML:** `#FBFAF6` (el que nombra el plan) y dos más, `#D5DDD6` y `#123524`, que
  repiten `line` y `forest` de `lib/theme/app_colors.dart`; 6 px y 999 px de radio y 24 px de separación, que
  repiten `AppRadii.card`, `AppRadii.pill` y `AppSpacing.xl`. El icono se pinta a 96 px. Un comentario del
  archivo dice de dónde salen. El HTML no puede leer el tema: si la paleta cambia, este archivo se cambia a mano.
- **El oyente lleva `{ once: true }`:** un segundo evento no encuentra ya el bloque.

## Criterio de aceptación de la fase (salida real)
```
grep -c 'id="loading"' web/index.html          -> 1
grep -c 'flutter-first-frame' web/index.html   -> 1
grep -ci 'FBFAF6' web/index.html               -> 1
grep -cE 'https?://' web/index.html            -> 1   (en a93e778: 1, el comentario de <base>)
```
`flutter build web --no-web-resources-cdn`, código de salida 0:
```
Compiling lib\main.dart for the Web...                             44.8s
✓ Built build\web
```
Sobre ese build: `grep -c '"useLocalCanvasKit":true' build/web/flutter_bootstrap.js` da 1 (ADR-0002, punto 3),
y `build/web/index.html` lleva el bloque (`id="loading"`, 1) y `build/web/icons/Icon-192.png` existe.

`git show --stat 5be4c42`:
```
 web/index.html | 55 +++++++++++++++++++++++++++++++++++++++++++++++++++++++
 1 file changed, 55 insertions(+)
```

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (44 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
La fase no toca ningún `.dart`: no hay archivo propio que pasar por `dart format` ni por `flutter analyze`.
Tras el build y la compuerta, `git status` solo marcaba `web/index.html`: ninguno de los siete archivos
generados cambió.

## Comprobación añadida: el bloque se retira (no es una revisión visual)
El plan no la pide. Con el build servido en local (`python -m http.server` sobre `build/web`, ya detenido) y
Chrome sin ventana (`--headless=new --dump-dom`), se contó el bloque en el DOM, no se miró ninguna imagen:

| Caso | `id="loading"` en el DOM | `<flutter-view` en el DOM |
|---|---|---|
| La aplicación arranca (`--virtual-time-budget=30000`) | 0 | 1 |
| El motor no llega a arrancar (el mismo `index.html` abierto como archivo: `flutter_bootstrap.js` no carga) | 1 | 0 |

Dice que el bloque está en la página mientras no hay primer cuadro y que deja de estar cuando lo hay. No dice
cómo se ve.

## Pruebas
Ninguna nueva, como dice el plan; las 44 siguen pasando y no se borró ninguna. `flutter-test-sanitizer`, como
checklist: la fase no escribe ni edita pruebas.

## Textos nuevos que lee la persona
Ninguno.

## Desviaciones de forma
Ninguna: los criterios (2), (3) y (5) no tocan esta fase.

## Qué mirar a mano
Ningún agente vio la pantalla. La fase no tiene parada visual: se mira en la parada de E, con el cliente web
(`flutter run -d web-server --web-port 8123`, `docs/CONTEXT.md` §6) o con un build.

| Pantalla | Estado | Teléfono (375 px) | Escritorio (1280 px) |
|---|---|---|---|
| Carga inicial, antes del primer cuadro | Recarga sin caché (Ctrl+Shift+R; con la red en "3G lenta" en las herramientas del navegador dura lo bastante para verla) | En lugar de la página en blanco: el fondo del color de la página a toda la ventana, el icono centrado y el indicador debajo, moviéndose; nada desborda ni queda pegado a un borde | Lo mismo, centrado en la ventana |
| Paso de la carga a la aplicación | El primer cuadro de Flutter | El bloque desaparece entero y no queda nada suyo encima ni debajo de la aplicación; si el cambio da un salto que moleste, decirlo | Lo mismo |
| Carga con menos movimiento | El sistema o el navegador con "reducir movimiento" activado (en Chrome: herramientas, Rendering, "Emulate CSS media feature prefers-reduced-motion") | El indicador se ve y está quieto | Lo mismo |
| Icono | — | Sus esquinas y su tamaño (96 px, 6 px de radio) junto al indicador: si se ve como parte de la aplicación | Lo mismo |

## Residuales y dudas
- **Si el motor no llega a cargar, la pantalla de carga se queda para siempre,** sin mensaje (segundo caso de
  la tabla de arriba). Antes quedaba la página en blanco, también sin mensaje. Un aviso pediría texto, y el
  plan dice "sin texto". Destino propuesto: fila nueva en `docs/backlog.md`, baja; no la escribí (la decide David).
- **Un lector de pantalla no anuncia nada mientras carga:** el bloque no lleva texto ni nombre accesible, y la
  imagen es decorativa (`alt=""`). Darle nombre es añadir un texto que la persona oye. Duda para David.
- **Tres colores y tres medidas del tema quedan copiados en el HTML** (ver "Qué se hizo"). No es `lib/screens/`
  ni `lib/widgets/`, así que `AGENTS.md` §4 no lo alcanza, pero es una segunda copia que nadie comprueba.
- `web/manifest.json` conserva `background_color` `#FFFFFF`: ya es el Residual 6 del plan (FE-30).
- Línea base para la fase B: formato 0, análisis 0, 44 pruebas.
