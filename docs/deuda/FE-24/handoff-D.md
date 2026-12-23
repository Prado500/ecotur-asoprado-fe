# Handoff — FE-24, fase D: autenticación y perfil; compuerta en verde

**Estado:** completada · **Commit:** `7184c62` · **Fecha:** 2026-12-23

## Arranque
- `current_target` en `Fase_D`. Lo único sin commitear era `docs/deuda/FE-24/gaps.md`, la salida de la auditoría de
  las fases A, B y C; no se editó ni entra en los commits de esta fase.
- `git fetch origin` terminó bien; `origin/develop` y el `merge-base` con `HEAD` son `4a94be3`, igual que
  `Base develop`.
- Compuerta antes de tocar nada: formato 0, análisis 15 (0 errores, 2 avisos, 13 infos), pruebas 12. Es el número
  con el que terminó C.
- `flutter analyze` en los 4 archivos: `15 issues found.`

## Qué se hizo
1. `withOpacity` a `withValues(alpha:)` con el `sed` de la fase B: 6 usos en `auth_screen.dart` y 2 en
   `profile_screen.dart`, con los mismos números.
2. `auth_screen.dart`: 4 llaves con `dart fix --apply --code=curly_braces_in_flow_control_structures`. En el diff, las
   condiciones y los mensajes de los validadores son los mismos.
3. `profile_viewmodel.dart`: fuera `_userService`, su parámetro y su importación; los dos comentarios, los del plan.
4. `profile_screen.dart`: fuera la importación repetida de `auth_screen.dart`, la de `user_service.dart` y el parámetro
   `userService`; `ProfileViewModel(widget.sessionService ?? SessionService())`. Los dos sitios que abren
   `ProfileScreen` (`admin_dashboard_screen.dart` y `custom_bottom_nav_bar.dart`) lo hacen sin argumentos.
5. `custom_input.dart`: fuera `_isFocused`; el icono pide `AppColors.iconInactive`.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (12 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Se corrió con los cambios ya hechos, justo antes del commit.

## Criterio de aceptación
| Comprobación | Resultado |
|---|---|
| `dart tool/check.dart` | `COMPUERTA: PASS`, código 0, 0 issues, 12 passed |
| `flutter analyze` en los 4 archivos | `No issues found! (ran in 1.0s)` |
| `dart format --output=none --set-exit-if-changed` en los 4 | `Formatted 4 files (0 changed)`, código 0 |
| `withOpacity`, `_isFocused` o `// ignore` en `lib/` | 0 |
| `auth_screen.dart` en `profile_screen.dart` | 1 |

## Archivos tocados (`git show --stat 7184c62`)
```
 lib/screens/auth_screen.dart           | 24 ++++++++++++++----------
 lib/screens/profile_screen.dart        | 16 +++++-----------
 lib/view_models/profile_viewmodel.dart |  8 +++-----
 lib/widgets/common/custom_input.dart   |  6 +-----
 4 files changed, 23 insertions(+), 31 deletions(-)
```

## Pruebas
Ninguna nueva, como dice el plan. `flutter-test-sanitizer`: la fase no toca `test/`, así que no hay pruebas que
revisar.

## Qué mirar a mano
No hay parada visual. En la revisión de humo del final del ítem, a tamaño de escritorio y de teléfono:
- **Inicio de sesión y registro:** en el registro, enviar vacío, una cédula de 3 dígitos y una contraseña sin mayúscula
  muestran su mensaje; un inicio de sesión válido entra. Ninguna prueba dispara los validadores.
- **Perfil:** abre desde la barra inferior y desde el panel de administración, y "Cerrar Sesión" vuelve al inicio de
  sesión. Ninguna prueba monta esta pantalla.
- `CustomInput` no se puede mirar: ninguna pantalla lo usa.

## Residuales y dudas
- Los residuales 1 (`CustomInput` no se resalta) y 2 (el perfil no carga datos) del plan siguen abiertos. En
  `profile_viewmodel.dart` queda el comentario interno que cita `_touristService`, que no existe.
- Los siete archivos generados de `linux/`, `macos/` y `windows/` no salieron como modificados tras la compuerta.
- Sin dudas.
