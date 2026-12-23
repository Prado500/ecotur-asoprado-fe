# Handoff — FE-24, fase F: el APK recibe la dirección de la API de su rama destino

**Estado:** completada · **Commit:** `df0e500` · **Fecha:** 2026-12-23

## Arranque
- `current_target` en `Fase_F`. Lo único sin commitear era `docs/deuda/FE-24/gaps.md`, la salida de la auditoría de
  las fases A a E; no se editó ni entra en los commits de esta fase.
- `git fetch origin` terminó bien; `origin/develop` y el `merge-base` con `HEAD` son `4a94be3`, igual que
  `Base develop`.
- Compuerta antes de tocar nada: `COMPUERTA: PASS`, código 0; formato 0, análisis 0, pruebas 12. Es el número con el
  que terminó E.

## Qué se hizo
En `.azure-pipelines/ci-frontend.yml`, el tramo de `variables:` a la línea anterior a `steps:` se sustituyó por el
bloque del plan, copiado de `plan.md` por un script. `steps:` y lo que sigue solo ganan 4 espacios de sangría.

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
- `git show -w df0e500` tiene un solo bloque (`@@ -17,26 +17,28 @@`), el del tramo; ninguna línea cambia desde `steps:`.
- "Verificación final" del plan, ejecutada entera:

| Comprobación | Esperado | Resultado |
|---|---|---|
| `withOpacity` en `lib` y `test` | 0 | 0 |
| `package:http_parser` en `lib` y `test` | 0 | 0 |
| `auth_screen.dart` en `profile_screen.dart` | 1 | 1 |
| `_userService` en `profile_viewmodel.dart` | 0 | 0 |
| `_isFocused` en `lib` | 0 | 0 |
| Pruebas en los dos archivos de `test/` | 3 y 9 | 3 y 9 |
| `// ignore` en `lib` | 0 | 0 |
| CI: `flutter test` | 0 | 0 |
| CI: `check.dart` | 2 | 2 |
| CI: `Agent.TempDirectory` | 2 | 2 |
| CI: `TargetBranch` | 2 | 2 |
| CI: `group:` | 4 | 4 |
| CI: `ENTORNO`, `{{ if` o `{{ elseif` | 0 | 0 |
| `git diff --stat 0feff93 HEAD` de lo que no se toca | sin salida | sin salida |

Además, el archivo se leyó con el paquete `yaml` de Dart: es YAML válido, con las tres entradas de `targets` y los 7
pasos en el mismo orden. Eso no comprueba que Azure expanda el `each` ni que acepte el archivo.

## Archivos tocados (`git show --stat df0e500`)
```
 .azure-pipelines/ci-frontend.yml | 110 ++++++++++++++++++++-------------------
 1 file changed, 56 insertions(+), 54 deletions(-)
```
Sin contar la sangría (`-w`): 19 líneas añadidas y 17 quitadas.

## Pruebas
Ninguna nueva, como dice el plan. `flutter-test-sanitizer`: la fase no toca `test/`, así que no hay pruebas que
revisar.

## Qué mirar a mano (David)
1. **Antes del PR, en Azure:** los pasos 1 y 2 de "A mano en Azure": que cada grupo tenga `DEPLOYED_BACKEND`, y dar
   permiso a `ci-pipeline-ecotur-frontend` sobre los tres.
2. **La aplicación:** esta fase no cambia ninguna pantalla, pero es la última: toca la revisión de humo de la tabla
   "Revisión visual" del plan, en escritorio y a ancho de teléfono.
3. **En la corrida del CI del PR:** debe correr solo el job de la rama destino y saltarse los otros dos. En "CI:
   Construir Instalador Android (APK)", tras `Compilando APK conectado al backend:` debe salir la dirección o `***`.

## Residuales y dudas
- **No ejecutado en Azure.** Si la dirección sale vacía, el ítem se cierra igual y pasa a una fila. Si la corrida no
  arranca por un grupo, da el permiso; si el grupo no existiera, `git revert df0e500` deja el CI como en E.
- `current_target` queda en `null`: no hay más fases y ninguna regla dice qué valor poner al terminar la última.
- Los siete archivos generados de `linux/`, `macos/` y `windows/` no salieron como modificados tras la compuerta.
- Los residuales del plan (1 a 4) siguen pendientes; esta fase no los toca.
