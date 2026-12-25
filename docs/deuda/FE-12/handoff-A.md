# Handoff — FE-12, fase A: empaquetar las fuentes y ponerle nombre a la página

**Estado:** completada · **Commit:** `1fd606e` · **Fecha:** 2026-12-24

La fase se ejecutó tal como queda tras la enmienda E1 del plan (13 archivos, cambio exacto 5, criterio y mensaje de
commit ampliados).

## Arranque
- Árbol limpio; `current_target` en `Fase_A`; rama `item/fe-12`.
- `git fetch origin` terminó bien; `origin/develop` y el `merge-base` con `HEAD` son `1b3a905`, igual que
  `Base develop`.
- Compuerta antes de tocar nada: `COMPUERTA: PASS`, código 0; formato 0, análisis 0, pruebas 12. Igual que la línea
  base de `verificacion.md`.
- **"Antes de empezar" del plan:** `find /c/projects/ecotur-fuentes -name '<archivo>'` encontró los cinco `.ttf` (los
  dos de `Bricolage_Grotesque/static/` y los tres de `DM_Sans/static/`) y dos `OFL.txt`. Primera línea de cada uno:
  `Copyright 2022 The Bricolage Grotesque Project Authors (…)` y `Copyright 2014 The DM Sans Project Authors (…)`.
- **E1, punto 2 (licencia de Roboto):** en `C:\src\flutter\bin\cache\artifacts\material_fonts\` están
  `roboto-regular.ttf` (171 676 bytes) y `roboto_license.txt` (11 358 bytes; empieza por `Apache License`,
  `Version 2.0, January 2004`). No hubo que detenerse.

## Qué se hizo
1. Nueve archivos copiados a `assets/fonts/`, con el nombre de la tabla "Fuentes": de `C:\projects\ecotur-fuentes`,
   los cinco `.ttf` y los dos `OFL.txt`; del SDK, `roboto-regular.ttf` → `roboto/Roboto-Regular.ttf` y
   `roboto_license.txt` → `roboto/LICENSE.txt`. `cmp` entre origen y copia: idénticos.
2. `pubspec.yaml`: tres familias añadidas detrás de Inter, cada archivo con su `weight:`. Montserrat e Inter siguen.
3. `web/index.html`: `description`, `apple-mobile-web-app-title` y `<title>`.
4. `web/manifest.json`: `name`, `short_name`, `description`, `background_color` (`#FFFFFF`) y `theme_color` (`#123524`).
5. `.azure-pipelines/cd-frontend.yml:50`: `--no-web-resources-cdn` detrás de `--release`. `git show --numstat`: `1 1`.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (12 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Se corrió en Windows con los cambios ya hechos, justo antes del commit. La fase no toca ningún `.dart`: no hay
archivos propios que pasar por `dart format` ni por `flutter analyze`. Totales iguales a la línea base (0, 0, 12).

## Criterio de aceptación (medido tras el commit)

| Comprobación | Esperado | Resultado |
|---|---|---|
| `git ls-files assets/fonts/bricolage_grotesque assets/fonts/dm_sans assets/fonts/roboto \| wc -l` | 9 | 9 |
| `head -c4 <archivo> \| od -An -tx1`, en los seis `.ttf` | `00 01 00 00` | `00 01 00 00` en los seis |
| `grep -c "family:" pubspec.yaml` | 5 | 5 |
| `grep -cE 'ecotur_app\|A new Flutter project\|0175C2'` en `web/index.html` y `web/manifest.json` | 0 y 0 | 0 y 0 |
| `flutter build web --no-web-resources-cdn` | termina bien | `✓ Built build\web`, código 0 |
| `grep -c '"Roboto"' build/web/assets/FontManifest.json` | 1 o más | 1 |
| `grep -c 'useLocalCanvasKit' build/web/flutter_bootstrap.js` | 1 o más | 2 |
| `grep -c -- '--no-web-resources-cdn' .azure-pipelines/cd-frontend.yml` | 1 | 1 |
| Compuerta | PASS | PASS |

Evidencia añadida, que el plan no pide:
- El tamaño de cada `.ttf` dentro del commit (`git cat-file -s`) es el del archivo de origen: 90 984, 90 988, 56 408,
  56 396, 56 304 y 171 676 bytes. `core.autocrlf=true` no los alteró.
- La entrada de `FontManifest.json`: `{"family":"Roboto","fonts":[{"weight":400,"asset":"assets/fonts/roboto/Roboto-Regular.ttf"}]}`.
- La configuración del build, literal: `_flutter.buildConfig = {"engineRevision":"587c18f8…","builds":[…],"useLocalCanvasKit":true};`
  y `build/web/canvaskit/` contiene `canvaskit.js`, `canvaskit.wasm` y los `skwasm*`.
- El build se hizo sobre el mismo árbol que se commiteó (no hubo ningún cambio entre el build y el commit). `build/`
  está en `.gitignore`.

## Archivos tocados (`git show --stat 1fd606e`)
```
 .azure-pipelines/cd-frontend.yml                   |   2 +-
 .../BricolageGrotesque_24pt-Bold.ttf               | Bin 0 -> 90984 bytes
 .../BricolageGrotesque_24pt-ExtraBold.ttf          | Bin 0 -> 90988 bytes
 assets/fonts/bricolage_grotesque/OFL.txt           |  93 ++++++++++
 assets/fonts/dm_sans/DMSans_18pt-Bold.ttf          | Bin 0 -> 56304 bytes
 assets/fonts/dm_sans/DMSans_18pt-Medium.ttf        | Bin 0 -> 56396 bytes
 assets/fonts/dm_sans/DMSans_18pt-Regular.ttf       | Bin 0 -> 56408 bytes
 assets/fonts/dm_sans/OFL.txt                       |  93 ++++++++++
 assets/fonts/roboto/LICENSE.txt                    | 202 +++++++++++++++++++++
 assets/fonts/roboto/Roboto-Regular.ttf             | Bin 0 -> 171676 bytes
 pubspec.yaml                                       |  20 +-
 web/index.html                                     |   6 +-
 web/manifest.json                                  |  10 +-
 13 files changed, 416 insertions(+), 10 deletions(-)
```
Los siete archivos generados de `docs/CONTEXT.md` §6 no salieron como modificados ni tras el build ni tras la
compuerta.

## Pruebas
Ninguna nueva, como dice el plan. `flutter-test-sanitizer`: la fase no toca `test/`, así que no hay pruebas que
revisar. Siguen siendo 12 y pasan.

## Qué mirar a mano (David)
La fase no repinta ninguna pantalla y el plan no le pone parada visual. Lo que cambia y un agente no puede ver:
1. **El nombre de la pestaña del navegador.** `web/index.html` ya dice `Ecotur ASOPRADO`, pero `lib/main.dart:39`
   sigue con `title: 'Ecotur Asoprado'` hasta la fase B. Cuál de los dos textos se lee en la pestaña entre A y B no
   lo he comprobado; el plan lo mira en la parada tras B.
2. **La pestaña de red (criterio 3).** No se ha mirado: el plan lo deja para la parada tras B. Lo medido aquí es solo
   lo que el build declara (Roboto en `FontManifest.json` y `"useLocalCanvasKit":true`), no lo que el navegador pide.
3. **El CD.** La línea cambiada no se ha ejecutado en Azure. Lo comprobado es que el mismo indicador funciona en este
   equipo con Flutter 3.38.9, la versión que el pipeline clona (`cd-frontend.yml:38`).

## Decisiones que el plan no dictaba
- **Dónde van las tres familias en `pubspec.yaml`:** detrás de Inter, en el orden Bricolage Grotesque, DM Sans,
  Roboto. El archivo terminaba sin salto de línea final; ahora termina con uno (por eso el diff marca `weight: 600`
  como línea cambiada: 19 añadidas y 1 quitada).
- **Ningún comentario en `pubspec.yaml`.** El plan no dicta ninguno y la "Verificación final" cuenta `family:`.
  Consecuencia: nada en el archivo dice por qué se declara Roboto si ningún texto la usa; lo explican el plan y el
  mensaje del commit.
- **Finales de línea de las licencias.** Los dos `OFL.txt` llegaron con CRLF y `LICENSE.txt` con LF; con
  `core.autocrlf=true` los tres quedan con LF dentro del repositorio, como el resto de archivos de texto. El texto es
  el mismo. Git avisó al añadir `LICENSE.txt`: `LF will be replaced by CRLF the next time Git touches it`.

## Residuales
Ninguno de formato ni de análisis.

## Dudas y observaciones
1. **El `grep` de `useLocalCanvasKit` es una comprobación débil.** De las 2 líneas que encuentra, una es
   `"useLocalCanvasKit":true` y la otra es código del cargador (`…e.engineRevision&&!e.useLocalCanvasKit?I("https://www.gsta…`),
   que por su forma no depende del indicador. No construí sin el indicador para confirmarlo, pero si es así el `grep`
   daría 1 aunque el indicador faltara. La comprobación que distingue es
   `grep -c '"useLocalCanvasKit":true' build/web/flutter_bootstrap.js` (hoy, 1). Para el auditor y para la
   "Verificación final".
2. **`gstatic` sigue apareciendo una vez en `build/web/flutter_bootstrap.js`:** es la dirección de reserva de ese
   mismo código del cargador. Que no se use con `"useLocalCanvasKit":true` es lo que dice el plan (E1, punto 3); en
   el navegador no se ha comprobado.
3. **Tamaño del build:** `build/web` pesa 33 MB, de los que 27 MB son `build/web/canvaskit/`. No construí sin el
   indicador, así que no sé si esa carpeta ya viajaba antes ni si el indicador cambia el tamaño.
