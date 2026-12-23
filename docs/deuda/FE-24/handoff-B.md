# Handoff — FE-24, fase B: `withOpacity` a `withValues`

**Estado:** completada · **Commit:** `b3d4bf7` · **Fecha:** 2026-12-23

## Arranque
- `current_target` en `Fase_B`. Lo único sin commitear era `docs/deuda/FE-24/gaps.md`, la salida de la auditoría
  de la fase A; no se editó ni entra en los commits de esta fase.
- `git fetch origin` terminó bien; `origin/develop` y el `merge-base` con `HEAD` son `4a94be3`, igual que
  `Base develop`.
- Compuerta antes de tocar nada: formato 0, análisis 59 (0 errores, 2 avisos, 57 infos), pruebas 12. Es la línea
  base que el plan fija desde B.
- `grep` de `withOpacity`: 19 usos en los 9 archivos, 28 en `lib`.

## Qué se hizo
El `sed` del plan sobre los 9 archivos y después `dart format` sobre los mismos:
```
Formatted lib/screens/splash_screen.dart
Formatted lib/widgets/catalog/image_carousel.dart
Formatted 9 files (2 changed) in 0.03 seconds.
```
En esos dos archivos el formato partió en varias líneas una expresión que ya no cabía en una (un `BoxShadow` y una
lista `colors`). Ningún número de alfa cambió.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 1)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  FAIL  (40 issues: 0 errors, 2 warnings, 38 infos)
tests     PASS  (12 passed, 0 failed)
=================================================
COMPUERTA: FAIL
```
Es lo esperado para B (59 → 40). Se corrió con los cambios ya hechos, justo antes del commit.

## Criterio de aceptación
| Comprobación | Resultado |
|---|---|
| `flutter analyze` en los 9 archivos | `No issues found! (ran in 0.8s)`, código 0 |
| `dart format --output=none --set-exit-if-changed` en los 9 | `Formatted 9 files (0 changed)`, código 0 |
| Análisis total | 40 |
| Pruebas | 12 pasan |
| `grep -rno "withOpacity" lib \| wc -l` | 9 |

## Archivos tocados (`git show --stat b3d4bf7`)
```
 lib/screens/details_screen.dart               |  4 ++--
 lib/screens/splash_screen.dart                | 13 ++++++++-----
 lib/screens/verification_screen.dart          |  4 ++--
 lib/widgets/admin/admin_bottom_nav_bar.dart   |  2 +-
 lib/widgets/catalog/image_carousel.dart       |  7 +++++--
 lib/widgets/catalog/tourist_card.dart         |  4 ++--
 lib/widgets/common/custom_bottom_nav_bar.dart |  6 +++---
 lib/widgets/common/diagonal_painter.dart      |  2 +-
 lib/widgets/common/grid_pattern_painter.dart  |  2 +-
 9 files changed, 25 insertions(+), 19 deletions(-)
```

## Dictado por el plan
Cuatro líneas añadidas contienen `Color(0x…)`: dos en `verification_screen.dart`, una en `tourist_card.dart` y una en
`custom_bottom_nav_bar.dart`. El color ya estaba; llevarlo al tema es de FE-12.

## Pruebas
Ninguna nueva, como dice el plan. `flutter-test-sanitizer`, como checklist: la fase no toca `test/`.

## Qué mirar a mano
No hay parada visual. En la revisión de humo del final del ítem, a tamaño de escritorio y de teléfono: que la
bienvenida abra y pase al inicio de sesión, y que el detalle de un paquete abra, deslice las fotos y muestre la barra
inferior. Ninguna prueba monta esas dos pantallas.

## Residuales y dudas
- Quedan 40 problemas del análisis: 25 de la fase C y 15 de la D, según el plan. De ellos, 9 son `withOpacity`, en
  `audit_log_screen.dart`, `auth_screen.dart` y `profile_screen.dart`.
- Los siete archivos generados de `linux/`, `macos/` y `windows/` no salieron como modificados tras la compuerta.
- Sin dudas.
