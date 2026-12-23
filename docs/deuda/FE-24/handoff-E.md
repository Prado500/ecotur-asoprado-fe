# Handoff — FE-24, fase E: el CI corre la compuerta completa

**Estado:** completada · **Commit:** `9350dbf` · **Fecha:** 2026-12-23

## Arranque
- `current_target` en `Fase_E`. Lo único sin commitear era `docs/deuda/FE-24/gaps.md`, la salida de la auditoría de
  las fases A a D; no se editó ni entra en los commits de esta fase.
- `git fetch origin` terminó bien; `origin/develop` y el `merge-base` con `HEAD` son `4a94be3`, igual que
  `Base develop`.
- Compuerta antes de tocar nada: `COMPUERTA: PASS`, código 0; formato 0, análisis 0, pruebas 12. Es el número con el
  que terminó D.
- El comando de "Localizar" dio las 4 líneas esperadas: 3, 43, 44 y 55.

## Qué se hizo
En `.azure-pipelines/ci-frontend.yml`, los tres cambios del plan:
1. "Instalar Flutter SDK" clona en `"$(Agent.TempDirectory)/flutter"` y añade al `PATH` su carpeta `bin`.
2. El paso `flutter test` pasa a ser `dart tool/check.dart`, con el nombre que dicta el plan.
3. En la cabecera, `(Pruebas unitarias)` pasa a `(formato, análisis y pruebas)`.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (12 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Se corrió en Windows con el cambio ya hecho, justo antes del commit.

## Criterio de aceptación
| Comprobación en `ci-frontend.yml` | Esperado | Resultado |
|---|---|---|
| `grep -c "flutter test"` | 0 | 0 |
| `grep -c "check.dart"` | 2 | 2 |
| `grep -c "(pwd)"` | 0 | 0 |
| Compuerta local | PASS | PASS, código 0 |

Además, el archivo se leyó con el paquete `yaml` de Dart: es YAML válido y conserva sus 7 pasos en el mismo orden. Eso
no comprueba que Azure lo acepte. La fase no toca ningún `.dart`, así que no hay formato ni análisis por archivo.

## Archivos tocados (`git show --stat 9350dbf`)
```
 .azure-pipelines/ci-frontend.yml | 10 +++++-----
 1 file changed, 5 insertions(+), 5 deletions(-)
```

## Pruebas
Ninguna nueva, como dice el plan. `flutter-test-sanitizer`: la fase no toca `test/`, así que no hay pruebas que
revisar.

## Qué mirar a mano
Ninguna pantalla cambia. En la corrida del CI del PR, el paso "Quality Gate: formato, análisis y pruebas
(tool/check.dart)" debe terminar en `COMPUERTA: PASS`.

## Residuales y dudas
- **No ejecutado en Azure.** Ni el clon en `Agent.TempDirectory` ni la compuerta en Linux se han probado; lo dice el PR.
- La dirección vacía del APK sigue igual hasta la fase F.
- Pendiente de David, antes del PR: los pasos 1 y 2 de "A mano en Azure" (que cada grupo tenga `DEPLOYED_BACKEND` y dé
  permiso al pipeline).
- Los siete archivos generados de `linux/`, `macos/` y `windows/` no salieron como modificados tras la compuerta.
- Sin dudas.
