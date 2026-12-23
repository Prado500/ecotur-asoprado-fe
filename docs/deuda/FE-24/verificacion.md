# Verificación — FE-24: la compuerta nace en rojo

**Veredicto:** confirmada
**Fuente del ítem:** docs/backlog.md (línea 43, fila FE-24)
**Fecha:** 2026-12-23

## Qué describe el ítem
`dart tool/check.dart` termina en `COMPUERTA: FAIL`: 51 de 53 archivos por formatear y 38 problemas del
análisis (2 avisos, 36 infos; 28 por `withOpacity`), con las 12 pruebas pasando. Además, el CI corre solo
`flutter test` y compila el APK con la dirección de la API vacía. El ítem no usa ninguna ruta de la API.

**Criterios de aceptación en la fila:** (1) la compuerta termina en `COMPUERTA: PASS`; (2) el formato va en un
commit propio que no cambia nada más; (3) los problemas del análisis se arreglan sin cambiar lo que la
aplicación hace, las 12 pruebas siguen pasando y no se borra ninguna; (4) el CI corre `dart tool/check.dart` en
lugar de solo `flutter test`, y el arreglo de la dirección del APK entra aquí, sin iterar contra Azure: si sale
vacía en el PR, pasa a una fila. La fila los da por confirmados por David el 23 dic: (1) a (3) con cita literal
(12:25); la mitad de (4) sobre la compuerta en el CI es la lectura que la sesión Mentor hizo de su respuesta de
las 12:35, y así lo dice la fila.

## Evidencia en el código

### 1. Formato: 51 archivos
Los 49 de `lib/` y 2 de `test/` (`admin_create_package_viewmodel_test.dart`, `ui_render_test.dart`). Ya están
formateados `test/ui_render_test.mocks.dart` (generado) y `tool/check.dart`. El hook que mezclaría formato y
cambio existe: `.claude/settings.json` (PostToolUse) → `.claude/hooks/dart_format_on_edit.py`.

### 2. Análisis: los 38 problemas, con las líneas de hoy (antes de formatear)

`withOpacity`, obsoleto: 28 usos en 26 líneas de 12 archivos.
- `lib/screens/audit_log_screen.dart:243`
- `lib/screens/auth_screen.dart:147` (dos), `:217`, `:256` (dos), `:582`
- `lib/screens/details_screen.dart:44`, `:144`
- `lib/screens/profile_screen.dart:84`, `:91`
- `lib/screens/splash_screen.dart:135`, `:146`, `:162`, `:201`, `:234`
- `lib/screens/verification_screen.dart:99`, `:127`
- `lib/widgets/admin/admin_bottom_nav_bar.dart:43`
- `lib/widgets/catalog/image_carousel.dart:99`, `:117`
- `lib/widgets/catalog/tourist_card.dart:18`, `:46`
- `lib/widgets/common/custom_bottom_nav_bar.dart:21`, `:47`, `:49`
- `lib/widgets/common/diagonal_painter.dart:8`
- `lib/widgets/common/grid_pattern_painter.dart:8`

Los otros 10:
- `lib/abstractions/api_client.dart:6` — `depend_on_referenced_packages`: importa `http_parser`, que
  `pubspec.yaml` no declara (`pubspec.lock:307`, transitiva). Solo se usa `MediaType`, en `:70`.
- `lib/abstractions/api_client.dart:59`, `:60`, `:61` — `curly_braces_in_flow_control_structures`
  (`else if (extension == 'webp') mimeType = 'image/webp';`).
- `lib/screens/admin_dashboard_screen.dart:138` — `unnecessary_string_interpolations`
  (`'${_viewModel.firstName.toUpperCase()}'`).
- `lib/screens/audit_log_screen.dart:159` — `deprecated_member_use`: `value: _selectedEntity` en
  `DropdownButtonFormField`.
- `lib/screens/profile_screen.dart:6` — **aviso** `duplicate_import`: `auth_screen.dart`, ya importado en `:1`.
- `lib/view_models/admin_create_package_viewmodel.dart:8` — `unintended_html_in_doc_comment` (`List<String>`).
- `lib/view_models/profile_viewmodel.dart:9` — **aviso** `unused_field`: `_userService`, que llega por el
  constructor (`:15`); se construye en `lib/screens/profile_screen.dart:27-30`.
- `lib/widgets/common/custom_input.dart:31` — `prefer_final_fields`: `_isFocused` nunca cambia; se lee en `:58`.

### 3. CI y dirección del APK
- `.azure-pipelines/ci-frontend.yml:55` — `- script: flutter test`; ningún paso corre formato ni análisis.
- `.azure-pipelines/ci-frontend.yml:21-28` — `ENTORNO` se elige con `System.PullRequest.TargetBranch` dentro de
  `${{ if }}`; `:37-39` carga el grupo solo si `ENTORNO` no está vacío; `:66-67` usan `$(DEPLOYED_BACKEND)`.
- **Causa: confirmada con la documentación, no probada en Azure.** La tabla de variables predefinidas de
  Microsoft marca `System.PullRequest.TargetBranch` como no disponible en plantillas ("Available in
  templates?": No), y las expresiones `${{ }}` se resuelven al compilar. Cae siempre en `else` (`:27-28`) y no
  se carga ningún grupo. Una macro sin valor queda escrita como `$(DEPLOYED_BACKEND)`, y Bash la ejecuta como
  comando: es el `DEPLOYED_BACKEND: command not found` del registro. En ejecución la variable sí tiene valor:
  el job corrió en el PR #26 y su condición (`:35`) exige que no esté vacía.
- `.azure-pipelines/cd-frontend.yml:20-25` usa `Build.SourceBranchName`, que sí está disponible en plantillas:
  el CD no tiene este defecto.
- Efecto en el APK (leído, no ejecutado): `lib/abstractions/api_client.dart:16-19` recibe `API_URL` vacía y va a
  `dotenv.env`; el `.env` del CI está vacío, `dotenv.load` lanza `EmptyEnvFileError` (`lib/main.dart` lo captura) y
  leer `dotenv.env` lanza `NotInitializedError`, que el cliente convierte en "Falla de conexión a la red".
- El permiso `INTERNET` está en `android/app/src/main/AndroidManifest.xml:3`; no hay
  `usesCleartextTraffic` ni `networkSecurityConfig`, así que la dirección debe ser `https`.

## Ficheros afectados (mapa completo)
- **Formato (51):** todo `lib/**/*.dart` (49), `test/admin_create_package_viewmodel_test.dart` y
  `test/ui_render_test.dart`.
- **Análisis, con los problemas de hoy (17):** `lib/abstractions/api_client.dart`;
  `lib/screens/` `admin_dashboard`, `audit_log`, `auth`, `details`, `profile`, `splash` y `verification`
  (`_screen.dart`); `lib/view_models/admin_create_package_viewmodel.dart` y `profile_viewmodel.dart`;
  `lib/widgets/admin/admin_bottom_nav_bar.dart`; `lib/widgets/catalog/image_carousel.dart` y
  `tourist_card.dart`; `lib/widgets/common/` `custom_bottom_nav_bar`, `custom_input`, `diagonal_painter` y
  `grid_pattern_painter` (`.dart`).
- **Análisis, solo después de formatear (3 más):** `lib/screens/admin_create_package_screen.dart`,
  `lib/screens/admin_user_form_screen.dart`, `lib/services/audit_service.dart`.
- **CI:** `.azure-pipelines/ci-frontend.yml` — compuerta (`:55`) y grupo de variables (`:21-39`).
- **Posible, lo decide David:** `tool/check.dart` — conteo del análisis en Linux (ver abajo).

## Rincones no mencionados por la fuente
1. **Formatear sube el análisis de 38 a 59.** Medido en una copia desechable fuera del repositorio, con
   `dart format lib test tool` y la compuerta: `format PASS (0 files need formatting)`, `analysis FAIL (59
   issues: 0 errors, 2 warnings, 57 infos)`, `tests PASS (12 passed, 0 failed)`. Los 21 nuevos son todos
   `curly_braces_in_flow_control_structures`: el formateador parte en dos líneas un `if (...) return ...;`
   largo, y la regla solo lo admite en una. Por archivo: `admin_user_form_screen.dart` 9,
   `admin_create_package_screen.dart` 6, `auth_screen.dart` 4, `audit_service.dart` 2. Todos son `if` de
   validadores o de parámetros de consulta. Las líneas de la sección 2 cambian tras el formato.
2. **El trinquete de `fase-ejecutor` choca con lo anterior** (`.claude/agents/fase-ejecutor.md`: "totales de
   formato y de análisis ≤ línea base", y detenerse si los números son peores que los de la verificación).
3. **En Linux el RESUMEN contará 0 problemas aunque el análisis falle.** `tool/check.dart` busca
   `'^\\s*$severity - '`, y el SDK separa con `-` solo en Windows y con `•` en lo demás
   (`flutter_tools/lib/src/dart/analysis.dart:235`). El veredicto no se afecta: sale del código de salida.
   Leído en el SDK, no ejecutado en Linux. `fase-ejecutor` tiene prohibido editar `tool/check.dart`.
4. **`package:http` 1.6.0 reexporta `MediaType`** (`http.dart:17`) y `api_client.dart:2` ya lo importa como
   `http`: el aviso de `http_parser` se puede resolver sin declarar otro paquete. `dart fix` propone lo
   contrario: añadirlo a `pubspec.yaml`.
5. **`dart fix --dry-run`** (en la copia formateada) cubre 27 arreglos en 10 archivos; no cubre `withOpacity`,
   `unused_field` ni `unintended_html_in_doc_comment`.
6. **Equivalencias, leídas en el SDK 3.38.9:** `initialValue` y `value` acaban en el mismo parámetro
   (`dropdown.dart`, `initialValue ?? value`). `withOpacity` redondea el alfa a 1/255 y `withValues(alpha:)` no:
   la diferencia es menor que un paso de color de 8 bits.
7. **Ninguna prueba monta** la bienvenida, el detalle, el perfil ni la auditoría: que "las 12 pruebas pasen" no
   dice nada de esas pantallas.
8. **Correr la compuerta ensucia `git status`:** siete archivos generados de `linux/`, `macos/` y `windows/`
   salen como modificados; `git diff` no muestra contenido distinto (fin de línea, `core.autocrlf=true`).
9. `docs/CONTEXT.md:38` dice 47 archivos Dart en `lib/`; son 49 (las 5 877 líneas sí coinciden).

## Patrones de detección (copiables)
```bash
dart tool/check.dart                                              # objetivo: COMPUERTA: PASS, salida 0
dart format --output=none --set-exit-if-changed lib test tool     # objetivo: 0 changed
flutter analyze                                                   # objetivo: No issues found!
grep -rno "withOpacity" lib test | wc -l                          # hoy 28; objetivo 0
grep -rn "package:http_parser" lib test                           # hoy 1
grep -c "auth_screen.dart" lib/screens/profile_screen.dart        # hoy 2; objetivo 1
grep -n "_userService" lib/view_models/profile_viewmodel.dart     # hoy 2 líneas (9 y 15)
grep -n "flutter test\|check.dart" .azure-pipelines/ci-frontend.yml       # hoy solo flutter test, en 55
grep -n "TargetBranch\|DEPLOYED_BACKEND\|group:" .azure-pipelines/ci-frontend.yml
grep -c "testWidgets(\|  test(" test/admin_create_package_viewmodel_test.dart test/ui_render_test.dart  # 3 y 9
```

## Línea base (`dart tool/check.dart`, AGENTS §7)
- Base develop: `4a94be3`
- `git fetch origin` terminó bien, y `git merge-base HEAD origin/develop` es igual a `origin/develop`.
- Comando: `dart tool/check.dart` · código de salida: `1`
- **La compuerta ya falla antes de tocar nada**, por formato y por análisis; las pruebas pasan.

```
==================== RESUMEN ====================
format    FAIL  (51 files need formatting)
analysis  FAIL  (38 issues: 0 errors, 2 warnings, 36 infos)
tests     PASS  (12 passed, 0 failed)
=================================================
COMPUERTA: FAIL
```

## Conclusión para el planificador
- **Resolver:** el formato (51 archivos, commit propio y mecánico), el análisis hasta 0 y, en
  `ci-frontend.yml`, la compuerta y la carga del grupo de variables sin depender de `TargetBranch` en `${{ }}`.
- **Contar con 59, no con 38:** tras el formato el análisis sube a 59. El plan debe escribir ese número como
  salida esperada de la fase de formato; si no, `fase-ejecutor` se detiene por el trinquete. Las líneas de la
  sección 2 se vuelven a medir después de formatear.
- **No tocar:** colores, textos, tamaños ni estructura de las pantallas (FE-12 y siguientes), la versión de
  Flutter o de Gradle, `cd-frontend.yml`, ni los siete archivos generados que ensucia la compuerta.
- **Riesgos:** cuatro pantallas con cambios no tienen prueba (bienvenida, detalle, perfil, auditoría) y piden
  revisión visual; quitar `_userService` toca también `profile_screen.dart`; el arreglo del APK no se puede
  probar aquí, y nunca se ha visto a este pipeline cargar un grupo: puede faltarle el permiso.
- **Criterios:** los cuatro figuran confirmados en la fila; no falta ninguno. Por decidir por David: si se
  corrige el conteo de `tool/check.dart` en Linux.

## Adenda de la sesión Mentor (23 dic, 14:28): lo que el plan respeta

1. **Criterios.** Los cuatro de la fila, confirmados por David (23 dic, 12:25 y 12:35). No se añade ninguno.
2. **Línea base en dos escalones.** Es consecuencia del criterio (2), que David confirmó: el commit del
   formato no cambia nada más, así que las 21 llaves que el formato vuelve necesarias (Rincones, punto 1) no
   van en él. La fase del formato es mecánica (ADR-0001), de un solo comando, y su salida esperada es la
   medida en ese punto: `format PASS (0 files need formatting)`,
   `analysis FAIL (59 issues: 0 errors, 2 warnings, 57 infos)` y `tests PASS (12 passed, 0 failed)`. Que el
   análisis pase de 38 a 59 en esa fase no es un retroceso ni un hallazgo de auditoría. **Desde la fase
   siguiente, la línea base del trinquete de `fase-ejecutor` y de `handoff-auditor` es esa: formato 0,
   análisis 59, pruebas 12.** El plan lo escribe así en el criterio de aceptación de la fase del formato y en
   el de las que siguen.
3. **El APK** (David, 12:25 y 12:35). El arreglo se escribe en este ítem, apoyado en la documentación de Azure
   Pipelines, y no se itera contra Azure. La corrida del CI del propio PR dice si la dirección llegó
   (`.azure-pipelines/ci-frontend.yml:66` la imprime); si sale vacía, el ítem se cierra igual y eso pasa a una
   fila. El plan dice qué tiene que hacer David a mano en Azure si el pipeline pide permiso para el grupo de
   variables la primera vez (Conclusión, Riesgos).
4. **Los siete archivos generados** (Rincones, punto 8) no se tocan ni se commitean en ninguna fase. La sesión
   comparó cuatro de ellos byte a byte con `HEAD` y son iguales; `git` los marca porque su tamaño en disco ya
   no es el que su índice recuerda. David los limpia con `git add` antes de planear. Si vuelven a salir como
   modificados durante una fase, se reporta como hallazgo.
5. **Propuestas de la sesión; el plan puede apartarse de una si dice por qué:** (a) `MediaType` sale del
   `http` que `api_client.dart` ya importa, sin declarar un paquete nuevo (AGENTS §2; Rincones, punto 4); (b)
   `_userService` se quita del ViewModel y de donde se construye, salvo que una prueba lo use; (c) la revisión
   visual de este ítem es de humo: arrancar la aplicación y pasar por la bienvenida, el inicio de sesión, el
   detalle, el perfil y la auditoría, sin comparar colores, porque el cambio de `withOpacity` es menor que un
   paso de color de 8 bits (Rincones, punto 6).
6. **`tool/check.dart` cuenta también en Linux** (David, 23 dic, 14:34: "voy con arreglarlo aqui"; Rincones,
   punto 3). Lo colocó la sesión Mentor, medido antes en una copia con Dart 3.10.8: la expresión de
   `tool/check.dart:73` acepta los dos separadores de `flutter analyze`, el guion de Windows y el `•` de los
   demás sistemas. Va en un commit propio, anterior a la fase A. El plan no toca ese archivo, que
   `fase-ejecutor` no edita. La línea base de este documento no cambia: se midió en Windows, donde el conteo
   ya era correcto.
