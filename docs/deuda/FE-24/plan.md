# PLAN — FE-24: Poner la compuerta en verde y hacer que el CI la corra

## Resumen para aprobación
- **Qué se hará:** seis fases, un commit cada una. A formatea todo el código con un solo comando. B, C y D dejan
  el análisis en cero. E hace que el CI corra `dart tool/check.dart`. F hace que el APK del CI reciba la
  dirección de la API.
- **Por qué:** hoy la compuerta falla antes de tocar nada, y la primera edición de cada archivo mezclaría su
  formato con el cambio. El resultado final se ensayó en una copia fuera del repositorio: `COMPUERTA: PASS`.
- **Lo que parece un retroceso y no lo es:** la fase A sube el análisis de 38 a 59. Está medido y es la salida esperada.
- **Riesgo principal:** la fase F no se puede probar aquí. Pide permiso para tres grupos de variables de Azure; si
  uno no existe, el CI entero no arranca y el PR a `develop` queda bloqueado. Por eso va sola y al final: se
  revierte sin perder lo demás.
- **Lo que haces tú:** antes del PR, dar permiso al pipeline en Azure (sección "A mano en Azure"); al terminar, una
  revisión de humo de la aplicación.
- **Qué NO se toca:** colores, textos, tamaños, las pruebas (salvo su formato), `pubspec.yaml`, `tool/check.dart`, `cd-frontend.yml`, las
  versiones de Flutter y de Gradle, ni los siete archivos generados.

## Objetivo y decisiones bloqueadas
Que `dart tool/check.dart` termine en `COMPUERTA: PASS`, que el CI lo exija en cada PR y que el APK del CI reciba
la dirección de la API, sin cambiar lo que la aplicación hace.

1. El commit de la fase A es solo formato: un comando, ninguna línea escrita a mano. Las 21 llaves que el
   formato vuelve necesarias van en C y D.
2. **Línea base del trinquete.** Para A, la de `verificacion.md`: formato 51, análisis 38, pruebas 12. **Desde B,
   para ejecutor y auditor: formato 0, análisis 59, pruebas 12** (adenda, punto 2). Además, cada fase espera al
   empezar el número con el que terminó la anterior:

   | Fase | A | B | C | D | E | F |
   |---|---|---|---|---|---|---|
   | Análisis al empezar → al terminar | 38 → 59 | 59 → 40 | 40 → 15 | 15 → 0 | 0 → 0 | 0 → 0 |
   | Formato al terminar | 0 | 0 | 0 | 0 | 0 | 0 |
   | Pruebas que pasan | 12 | 12 | 12 | 12 | 12 | 12 |

3. **Siete archivos generados que no entran en ningún commit:** `linux/flutter/generated_plugin_registrant.cc`,
   `linux/flutter/generated_plugin_registrant.h`, `linux/flutter/generated_plugins.cmake`,
   `macos/Flutter/GeneratedPluginRegistrant.swift`, `windows/flutter/generated_plugin_registrant.cc`,
   `windows/flutter/generated_plugin_registrant.h` y `windows/flutter/generated_plugins.cmake`. Si salen como
   modificados, el ejecutor no los toca, lo anota como hallazgo en el handoff y sigue; para el auditor es [OPCIONAL].
4. `tool/check.dart` no se toca: su conteo en Linux ya se arregló en `880839d`.
5. Ningún paquete nuevo: `MediaType` sale del `http` que `api_client.dart` ya importa.
6. No se itera contra Azure. Si en el PR la dirección sale vacía, el ítem se cierra igual y eso pasa a una fila.
7. Las líneas de `verificacion.md` son de antes del formato. Los sitios se buscan por texto, con los comandos de cada fase.

## Criterios de aceptación del ítem
Los cuatro de la fila, confirmados por David el 23 dic; no falta ninguno.

| Criterio de la fila | Fase que lo cubre |
|---|---|
| (1) `dart tool/check.dart` termina en `COMPUERTA: PASS` | D lo alcanza; E y F lo mantienen |
| (2) el formato va en un commit propio, que no cambia nada más | A |
| (3) los 38 problemas se arreglan sin cambiar lo que la aplicación hace: las 12 pruebas siguen pasando y no se borra ninguna | B, C y D (los 38 y los 21 que añade el formato) |
| (4) el CI corre `dart tool/check.dart` en lugar de solo `flutter test` (`.azure-pipelines/ci-frontend.yml`) | E |
| (4), nota de la fila: la dirección vacía del APK se arregla aquí; si sale vacía en el PR, pasa a una fila | F; el resultado lo dice la corrida del CI del PR |

## Análisis del redactor
**Contrastado en el código.** Las evidencias de la verificación se confirman. Se ensayaron las fases A a D
enteras en un clon desechable (Windows, Flutter 3.38.9): los números de la tabla son medidos. De E y F solo se
comprobó que el YAML final se lee bien; Azure no se ha ejecutado.

**Hallazgos nuevos que cambian el plan:**
- **El CI instala Flutter dentro del repositorio** (`$(pwd)/flutter`). `flutter analyze` recorre todas las
  subcarpetas: con una carpeta `flutter/packages/x` de prueba dentro del clon, reportó sus errores. Cambiar solo
  `flutter test` por la compuerta haría que el CI analizara el propio SDK. La fase E lo instala en
  `$(Agent.TempDirectory)`.
- **`dart fix` sobre `api_client.dart` añade `http_parser: any` a `pubspec.yaml`,** incluso limitado con `--code` a
  la regla de las llaves, y solo arregla la primera de las tres. Ese archivo se edita a mano.

**Por qué B, C y D se reparten por archivo y no por regla.** Ejecutor y auditor exigen cero problemas en los
archivos que toca la fase. Si `withOpacity` fuera en una fase y las llaves en otra, `auth_screen.dart` quedaría a
medias en la primera. Así, cada archivo se toca una vez después de A y sale limpio. Son 9 pantallas y el tope es
4: tres fases es el mínimo.

**Dependencias.** A va primero porque el hook formatea cada `.dart` editado. B, C y D dependen de A y van en ese
orden por los números. E depende de D: antes, el CI saldría en rojo. F depende de E porque edita el mismo archivo.

**El APK.** `System.PullRequest.TargetBranch` no existe al compilar el YAML, y el nombre de un grupo tiene que
conocerse entonces. Una condición de job sí se evalúa en ejecución. Opciones:

| Opción | Qué supone | Decisión |
|---|---|---|
| **Un job por rama destino**, cada uno con su grupo y su condición | Respeta la intención del commit `927161a`: cada PR, un APK contra su entorno. Pide permiso para tres grupos | Elegida |
| **Solo `VG-ECOTUR-DEV`** | Lo más simple y un solo permiso, pero el APK de un PR a `main` apuntaría a desarrollo sin avisar | Descartada; es la salida si falta un grupo |
| **La dirección escrita en el YAML** | Sin permisos, pero duplica un dato que es de Azure | Descartada |

El backend ya nombra esos tres grupos en un solo pipeline, con condiciones por rama
(`ecotur-asoprado/.azure-pipelines/cd-pipeline.yml:54`, `:83` y `:112`). Hace probable que existan; no lo demuestra.

**Qué congelan las pruebas.** `ui_render_test.dart` monta inicio de sesión, catálogo, verificación, panel, kanban y
los dos formularios de administración; ninguna prueba dispara los validadores. No monta bienvenida, detalle,
perfil ni auditoría. Ninguna usa `ProfileViewModel`, `ProfileScreen` ni `CustomInput`.

**Sin ADR.** No hay paquete nuevo ni cambia la navegación, el estado o un patrón de la aplicación. La decisión del
pipeline queda aquí y en el comentario del YAML.

## Regla de alcance
**Sí:** formato, los 59 problemas del análisis y `.azure-pipelines/ci-frontend.yml`.
**No:** lo que se ve o se lee en pantalla, reglas de validación, mover valores al tema (FE-12), pruebas (salvo su formato en A),
`pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `cd-frontend.yml`, `tool/`. Prohibido callar un problema
con `// ignore`.

**Mensajes de commit:** el texto exacto es el de cada fase. Si la herramienta añade al final una línea de
atribución (`Co-Authored-By`), no cuenta como diferencia.

## Fases

### Fase A — Formatear el código (mecánica: `dart format lib test tool`)
- **Archivos (51):** los 49 `.dart` de `lib/`, `test/admin_create_package_viewmodel_test.dart` y
  `test/ui_render_test.dart`. Sin tope por ser mecánica.
- **Cambios exactos:** correr `dart format lib test tool`; debe decir `Formatted 53 files (51 changed)`. Nada más:
  ni `dart fix` ni ediciones. `git diff --name-only -- lib test` da los 51 nombres que se pasan a `git add`.
- **Pruebas:** ninguna: las existentes siguen pasando.
- **Parada visual:** no.
- **Criterio de aceptación:**
  - RESUMEN: `format PASS (0 files need formatting)`, `analysis FAIL (59 issues: 0 errors, 2 warnings, 57 infos)`,
    `tests PASS (12 passed, 0 failed)`, `COMPUERTA: FAIL`. **Es la salida esperada:** ni el paso de 38 a 59 ni los
    problemas en los archivos tocados son un retroceso o un hallazgo.
  - El commit solo tiene formato. Volver a formatear el commit anterior da el mismo resultado (debe decir `IGUAL`):
    ```bash
    T=$(mktemp -d); mkdir "$T/antes" "$T/despues"
    git archive <hash>^ lib test tool | tar -x -C "$T/antes"
    git archive <hash> lib test tool | tar -x -C "$T/despues"
    dart format "$T/antes" && diff -r "$T/antes" "$T/despues" && echo IGUAL
    ```
  - Los `Color(0x…)`, `fontSize:`, `circular(` o importaciones que el auditor vea como líneas añadidas son código
    que ya existía, partido de otra forma. `IGUAL` lo demuestra: no son hallazgos.
- **Fuera de alcance de esta fase:** los 59 problemas del análisis.
- **Commit:**
  ```text
  style: format lib and test with dart format

  The editing hook formats every Dart file an agent touches, and 51 of the 53
  files were not formatted: the first edit of each one would have mixed its
  formatting with the real change. This commit is the output of
  "dart format lib test tool" and nothing else.

  The analyzer goes from 38 to 59 issues, as measured beforehand: the formatter
  splits long one-line ifs, and the lint then asks for braces. The next commits
  fix them.
  ```

### Fase B — Reemplazar `withOpacity` donde es el único problema (mecánica: un patrón de reemplazo)
- **Archivos (9):** `lib/screens/details_screen.dart`, `lib/screens/splash_screen.dart`,
  `lib/screens/verification_screen.dart`, `lib/widgets/admin/admin_bottom_nav_bar.dart`,
  `lib/widgets/catalog/image_carousel.dart`, `lib/widgets/catalog/tourist_card.dart`,
  `lib/widgets/common/custom_bottom_nav_bar.dart`, `lib/widgets/common/diagonal_painter.dart`,
  `lib/widgets/common/grid_pattern_painter.dart`.
- **Localizar:** `grep -rn "withOpacity" <los 9 archivos>`; 19 usos.
- **Cambios exactos:** sobre los 9 archivos,
  `sed -i -b -E 's/\.withOpacity\(([0-9.]+)\)/.withValues(alpha: \1)/g' <archivos>` y después
  `dart format <archivos>` (el hook no actúa sobre un cambio hecho con `sed`). El número no cambia.
- **Pruebas:** ninguna: las existentes siguen pasando.
- **Parada visual:** no.
- **Criterio de aceptación:** `flutter analyze` en los 9 archivos, `No issues found!`; total, 40 problemas; formato 0;
  12 pruebas; `grep -rno "withOpacity" lib | wc -l` da 9.
- **Dictado por el plan:** cuatro líneas añadidas contienen `Color(0x…)`: dos en `verification_screen.dart`, una en
  `tourist_card.dart` y una en `custom_bottom_nav_bar.dart`. El color ya estaba; llevarlo al tema es de FE-12. No son
  hallazgos.
- **Fuera de alcance de esta fase:** los 9 usos de `audit_log`, `auth` y `profile` (C y D).
- **Commit:**
  ```text
  refactor(ui): replace withOpacity with withValues

  Color.withOpacity is deprecated because it rounds the alpha to 8 bits;
  withValues(alpha:) keeps the exact value. The alpha numbers are the same, so
  the difference on screen is below one 8-bit step.

  This covers the nine files where it was the only analyzer issue. The audit,
  auth and profile screens have others and are cleaned in their own commits, so
  each file is left with nothing to report.
  ```

### Fase C — Limpiar el área de administración y la subida de imágenes
- **Archivos (7):** `lib/screens/admin_create_package_screen.dart`, `lib/screens/admin_user_form_screen.dart`,
  `lib/screens/admin_dashboard_screen.dart`, `lib/screens/audit_log_screen.dart`, `lib/services/audit_service.dart`,
  `lib/abstractions/api_client.dart`, `lib/view_models/admin_create_package_viewmodel.dart`.
- **Localizar:** `flutter analyze <los 7 archivos>`; 25 problemas.
- **Cambios exactos:**
  1. Llaves (17): `dart fix --apply --code=curly_braces_in_flow_control_structures <archivo>`, archivo por archivo, en
     `admin_create_package_screen.dart` (6), `admin_user_form_screen.dart` (9) y `audit_service.dart` (2).
  2. `api_client.dart` (4), **a mano y sin `dart fix`**, que tocaría `pubspec.yaml`:
     - Quitar `import 'package:http_parser/http_parser.dart';` y usar `http.MediaType(mimeParts[0], mimeParts[1])`.
     - Poner llaves en las tres ramas de `if (extension == 'png')`, `else if (… 'webp')` y `else if (… 'gif')`, con
       las mismas asignaciones.
  3. `admin_dashboard_screen.dart`: `'${_viewModel.firstName.toUpperCase()}'` → `_viewModel.firstName.toUpperCase()`.
  4. `audit_log_screen.dart`: en el `DropdownButtonFormField`, `value: _selectedEntity` →
     `initialValue: _selectedEntity`; y `actionColor.withOpacity(0.1)` → `actionColor.withValues(alpha: 0.1)`.
  5. `admin_create_package_viewmodel.dart`: en el comentario de la clase, `List<String>` entre acentos graves.
- **Pruebas:** ninguna: la fase no crea ni cambia lógica (mismas condiciones, mismos resultados). Las existentes siguen
  pasando.
- **Parada visual:** no.
- **Criterio de aceptación:** `flutter analyze` en los 7 archivos, `No issues found!`; total, 15 problemas; formato 0;
  12 pruebas; `git show --name-only <hash>` no lista `pubspec.yaml` ni `pubspec.lock`; ninguna condición ni texto
  de validación cambia en el diff.
- **Fuera de alcance de esta fase:** `max_capacity` (FE-21), valores al tema (FE-12), los textos de los validadores.
- **Commit:**
  ```text
  refactor(admin): clear the analyzer issues of the admin area

  Same behaviour, no analyzer issues left in these files:
  - admin forms and audit_service: braces around the ifs that the formatter
    split into two lines; conditions and messages are the same.
  - api_client: MediaType now comes from package:http, which re-exports it, so
    the app stops importing http_parser without declaring it. Declaring it would
    add a dependency for a single class.
  - audit_log_screen: the dropdown uses initialValue, the replacement of the
    deprecated value parameter, and withValues instead of withOpacity.
  - admin_dashboard_screen and the package view model: a needless string
    interpolation and a type in a doc comment that read as HTML.
  ```

### Fase D — Limpiar la autenticación y el perfil; compuerta en verde
- **Archivos (4):** `lib/screens/auth_screen.dart`, `lib/screens/profile_screen.dart`,
  `lib/view_models/profile_viewmodel.dart`, `lib/widgets/common/custom_input.dart`.
- **Localizar:** `flutter analyze <los 4 archivos>`; 15 problemas.
- **Cambios exactos:**
  1. `auth_screen.dart` (6 usos) y `profile_screen.dart` (2): el mismo `sed` de la fase B.
  2. `auth_screen.dart`: las 4 llaves con `dart fix --apply --code=curly_braces_in_flow_control_structures lib/screens/auth_screen.dart`.
  3. `profile_viewmodel.dart`: quitar el campo `_userService`, su parámetro del constructor y la importación de
     `user_service.dart`. Comentario de la clase, segunda línea: `/// It consumes [SessionService] to close the session.`
     Comentario del constructor: `/// Injects the session service, the only one this screen uses today.`
  4. `profile_screen.dart`: quitar `import 'package:ecotur_app/screens/auth_screen.dart';` (queda la relativa), la
     importación de `user_service.dart`, el parámetro `userService` y su campo; construir
     `ProfileViewModel(widget.sessionService ?? SessionService())`. Comentario de esa línea:
     `// Dependency injection: a test may pass its own session service.`
  5. `custom_input.dart`: quitar `_isFocused`, que siempre vale `false`, y dejar en el icono el color que ya se pintaba,
     `AppColors.iconInactive`.
  6. `dart format <los 4 archivos>`.
- **Pruebas:** ninguna: se quita código sin uso y no cambia ninguna lógica. Las existentes siguen pasando.
- **Parada visual:** no: ninguna fase posterior construye pantallas.
- **Criterio de aceptación:** `dart tool/check.dart` termina en `COMPUERTA: PASS` con código 0, `0 issues` y
  `12 passed, 0 failed`.
- **Dictado por el plan:** una línea añadida en `profile_screen.dart` contiene `Color(0xFF00E5FF)`; el color ya estaba.
  No es un hallazgo.
- **Fuera de alcance de esta fase:** que el perfil cargue datos reales y que el icono se resalte (Residuales 1 y 2).
- **Commit:**
  ```text
  refactor(app): clear the last analyzer issues and drop dead fields

  The quality gate passes for the first time. Behaviour does not change:
  - auth_screen: four braces in the validators, same conditions and messages, and
    withValues instead of withOpacity.
  - profile_viewmodel and profile_screen: UserService was injected and never
    used, so it leaves both. The change that loads the profile from the API will
    inject it again when it has a use.
  - profile_screen: auth_screen was imported twice.
  - custom_input: _isFocused was never set, so the icon always had the inactive
    colour; it now asks for that colour directly.
  ```

### Fase E — El CI corre la compuerta completa
- **Archivos (1):** `.azure-pipelines/ci-frontend.yml`.
- **Localizar:** `grep -n "flutter test\|(pwd)\|depth 1\|Pruebas unitarias" .azure-pipelines/ci-frontend.yml`; 4 líneas.
- **Cambios exactos:**
  1. En el paso "Instalar Flutter SDK" (la sangría del archivo no cambia):
     ```yaml
          git clone https://github.com/flutter/flutter.git -b 3.38.9 --depth 1 "$(Agent.TempDirectory)/flutter"
          echo "##vso[task.prependpath]$(Agent.TempDirectory)/flutter/bin"
     ```
  2. El paso de las pruebas queda así:
     ```yaml
      - script: dart tool/check.dart
        displayName: 'Quality Gate: formato, análisis y pruebas (tool/check.dart)'
     ```
  3. En la cabecera, `(Pruebas unitarias)` → `(formato, análisis y pruebas)`.
- **Pruebas:** ninguna: no hay código de la aplicación. Las existentes siguen pasando.
- **Parada visual:** no.
- **Criterio de aceptación:** `grep -c "flutter test" .azure-pipelines/ci-frontend.yml` da 0; `grep -c "check.dart"`, 2;
  `grep -c "(pwd)"`, 0; compuerta local en PASS. Que pase en Azure lo dice el PR: no se le exige a esta fase.
- **Fuera de alcance de esta fase:** el grupo de variables (F) y `cd-frontend.yml`, que no analiza nada.
- **Commit:**
  ```text
  ci: run the whole quality gate on every pull request

  The CI only ran the tests, so a change could reach develop unformatted or with
  analyzer issues. It now runs tool/check.dart, the same gate used locally.

  The Flutter SDK is cloned into the agent's temporary folder instead of the
  repository: flutter analyze walks every folder below the project and would
  have reported the issues of the SDK as ours.
  ```

### Fase F — El APK recibe la dirección de la API de su rama destino
- **Archivos (1):** `.azure-pipelines/ci-frontend.yml`.
- **Localizar:** el tramo que va desde la línea `variables:` del primer nivel hasta la línea anterior a `steps:`.
- **Cambios exactos:** ese tramo se sustituye por este, con la sangría tal cual; `steps:` y todo lo que sigue queda igual,
  con 4 espacios más de sangría:

```yaml
# One entry per target branch and the variable group that holds its DEPLOYED_BACKEND.
# The group name must be known when the pipeline is compiled, and
# System.PullRequest.TargetBranch has no value until it runs: that is why there is one
# job per branch, and its condition, which is evaluated at run time, picks the right one.
parameters:
  - name: targets
    type: object
    default:
      - branch: develop
        group: VG-ECOTUR-DEV
      - branch: staging
        group: VG-ECOTUR-STG
      - branch: main
        group: VG-ECOTUR-MAIN

jobs:
  - ${{ each target in parameters.targets }}:
      - job: Compilar_y_Probar_APK_${{ target.branch }}
        displayName: 'Quality Gate y APK (${{ target.branch }})'
        condition: and(succeeded(), in(variables['System.PullRequest.TargetBranch'], '${{ target.branch }}', 'refs/heads/${{ target.branch }}'))
        variables:
          - group: ${{ target.group }}

        steps:
```

- **Pruebas:** ninguna: no hay código de la aplicación. Las existentes siguen pasando.
- **Parada visual:** no.
- **Criterio de aceptación:** `git show -w <hash>` solo cambia ese tramo y ninguna línea desde `steps:`; los comandos de CI
  de "Verificación final" dan sus números; compuerta local en PASS. Que la dirección llegue lo dice el CI del PR; si no
  llega, no es un bloqueante de esta fase.
- **Fuera de alcance de esta fase:** hacer fallar el paso si la dirección llega vacía (Residual 3).
- **Commit:**
  ```text
  fix(ci): give the APK the API address of its target branch

  The APK was built with an empty API_URL: the variable group was chosen with
  System.PullRequest.TargetBranch inside a template expression, which Azure
  resolves before that variable exists, so no group was ever loaded.

  There is now one job per target branch with its group written down, and a
  run-time condition runs only the one that matches the pull request; the other
  two are skipped. Not run on Azure yet: the CI of this pull request will show
  whether the address arrives. The pipeline needs permission on the three groups.
  ```

## A mano en Azure (David)
**Antes de abrir el PR** (mejor, antes de la fase F):
1. Azure DevOps → **Pipelines** → **Library**. Comprueba que existen `VG-ECOTUR-DEV`, `VG-ECOTUR-STG` y
   `VG-ECOTUR-MAIN`, y que cada uno tiene `DEPLOYED_BACKEND`, que empieza por `https://` y no termina en `/`.
2. En cada grupo: pestaña **Pipeline permissions** → **+** → elige `ci-pipeline-ecotur-frontend`.
3. **Si un grupo no existe, no lances F:** dilo, y el plan se enmienda quitando esa entrada.

**Si el CI del PR se queda esperando** con "This pipeline needs permission to access a resource before this run can
continue": abre la corrida → **View** → **Permit** → **Permit**, una vez por cada grupo. Hazlo aunque el PR vaya a
`develop`: los tres están escritos en el archivo.

**Cómo leer el resultado,** en el paso "CI: Construir Instalador Android (APK)":
- `Compilando APK conectado al backend: https://…` (o `***`, si la variable es secreta): la dirección llegó.
- Nada tras los dos puntos y `DEPLOYED_BACKEND: command not found`: salió vacía. El ítem se cierra igual y pasa a una fila.
- La corrida no arranca y dice que un grupo no existe o no está autorizado: da el permiso. Si el grupo no existe,
  `git revert <hash de F>` deja el CI con la compuerta de E, y el APK pasa a una fila. Hace falta porque `develop`
  exige el check `ci-pipeline-ecotur-frontend` para mezclar.

## Verificación final
Base: `0feff93`. Ejecutar tras la fase F:
```bash
dart tool/check.dart                                        # COMPUERTA: PASS, código 0, 0 issues, 12 passed
grep -rno "withOpacity" lib test | wc -l                    # 0
grep -rn "package:http_parser" lib test | wc -l             # 0
grep -c "auth_screen.dart" lib/screens/profile_screen.dart  # 1
grep -c "_userService" lib/view_models/profile_viewmodel.dart   # 0
grep -rn "_isFocused" lib | wc -l                           # 0
grep -c "testWidgets(\|  test(" test/admin_create_package_viewmodel_test.dart test/ui_render_test.dart  # 3 y 9
grep -rn "// ignore" lib | wc -l                            # 0
CI=.azure-pipelines/ci-frontend.yml
grep -c "flutter test" $CI                                  # 0
grep -c "check.dart" $CI                                    # 2 (el script y su displayName)
grep -c "Agent.TempDirectory" $CI                           # 2
grep -c "TargetBranch" $CI                                  # 2 (el comentario y la condición)
grep -c "group:" $CI                                        # 4 (tres entradas y su uso)
grep -c 'ENTORNO\|{{ if\|{{ elseif' $CI                     # 0
git diff --stat 0feff93 HEAD -- pubspec.yaml pubspec.lock analysis_options.yaml tool linux macos windows .azure-pipelines/cd-frontend.yml   # sin salida
```

## Revisión visual
De humo: que todo abra y responda, **sin comparar colores** (la diferencia es menor que un paso de 8 bits). Una vez,
tras la fase F, con `flutter run -d chrome` y la API disponible, con la ventana a tamaño de escritorio y otra vez a
ancho de teléfono.

| Pantalla | Qué mirar | Fase |
|---|---|---|
| Bienvenida | Abre, se ven el logotipo y su anillo, y pasa al inicio de sesión | B |
| Inicio de sesión y registro | Abre; en el registro, enviar vacío, una cédula de 3 dígitos y una contraseña sin mayúscula muestran su mensaje; un inicio de sesión válido entra | D |
| Detalle de un paquete | Abre desde el catálogo, las fotos se deslizan y se ve la barra inferior | B |
| Perfil | Abre, y "Cerrar Sesión" vuelve al inicio de sesión | D |
| Auditoría (administrador) | Carga la lista; elegir "Paquetes" y filtrar cambia la lista, y el selector conserva lo elegido; volver a "Todas" funciona. Estados de carga y de lista vacía (filtra por un ID que no exista) y de error (con la API apagada) | C |
| Alta de paquete y de usuario (administrador) | Enviar el formulario vacío muestra los mensajes; al elegir una imagen PNG, su subida termina bien. Guardar el paquete contra `develop` puede responder 422 por `(backlog FE-21)`: no es de este ítem (E1) | C |

## Residuales
1. **El icono de `CustomInput` nunca se resalta al enfocar,** y ninguna pantalla importa ese widget
   (`lib/widgets/common/custom_input.dart`). Destino: FE-12, que decide si es el campo base o se borra.
2. **El perfil no carga datos:** `loadUserProfile` espera 500 ms y no llama a la API
   (`lib/view_models/profile_viewmodel.dart`), y la pantalla dice siempre "Usuario del Sistema". El comentario interno
   cita un `_touristService` que no existe. Destino: fila nueva.
3. **El CI publica un APK sin dirección y sale en verde.** Cuando se haya visto llegar la dirección, conviene que el
   paso falle si está vacía. Destino: fila nueva.
4. **Los filtros de la auditoría van a la URL sin codificar** (`&entity_id=$entityId`, en
   `lib/services/audit_service.dart`): un `&` en el campo cambiaría la consulta. Destino: fila nueva, severidad baja.

## Referencias
Consultadas el 23 dic con Context7, salvo donde se dice.
- `withOpacity` → `withValues(alpha:)` · Flutter 3.38.9 · https://docs.flutter.dev/release/breaking-changes/wide-gamut-framework
- `DropdownButtonFormField`, `value` → `initialValue` (obsoleto desde 3.33.0-1.0.pre) · Flutter 3.38.9 · https://docs.flutter.dev/release/breaking-changes/deprecate-dropdownbuttonformfield-value
- `MediaType` · `http` 1.6.0 (`pubspec.lock`) · https://pub.dev/documentation/http/latest/http/MultipartFile/MultipartFile.fromBytes.html · la reexportación se leyó en el código del paquete, `lib/http.dart:17`
- `dart fix --code` · Dart 3.10.8 · https://dart.dev/tools/dart-fix
- Variables predefinidas (`System.PullRequest.TargetBranch`, no disponible en plantillas; `Agent.TempDirectory`) · Azure Pipelines · https://learn.microsoft.com/en-us/azure/devops/pipelines/build/variables?view=azure-devops
- Expresiones `${{ }}`, `each` y condiciones en ejecución · Azure Pipelines · https://learn.microsoft.com/en-us/azure/devops/pipelines/process/expressions?view=azure-devops
- Grupos de variables y su permiso · Azure Pipelines · https://learn.microsoft.com/en-us/azure/devops/pipelines/library/variable-groups?view=azure-devops
- Corrida que espera un permiso · Azure Pipelines · https://learn.microsoft.com/en-us/azure/devops/pipelines/troubleshooting/troubleshooting?view=azure-devops

## Enmiendas aprobadas

- **Aprobación.** David aprobó este plan el 23 dic a las 15:30 (hora de su mensaje a la sesión Mentor):
  "apruebo plan con E1 y con un job por rama destino para el APK." Sobre la tabla de opciones del APK
  (Análisis del redactor): "nos vamos con tu opcion recomendada", que es la elegida por el plan, un job por
  rama destino.
- **E1 (dos textos para David; no cambia ninguna fase, ningún archivo de código ni ninguna cifra de la
  Verificación final, así que no vuelve al planificador).**
  1. **Revisión visual, fila del alta de paquete y de usuario.** Lo que se mira es que la imagen se suba, y
     eso ocurre al elegirla (`lib/view_models/admin_create_package_viewmodel.dart:81`, `uploadStagingImages`).
     Guardar el paquete (`:142`, `createService`) contra `develop` puede responder 422, porque el cliente
     todavía envía `max_capacity` `(backlog FE-21)`: no es un hallazgo de este ítem. La fila de la tabla ya lo
     dice.
  2. **A mano en Azure.** Dicho por David (15:30): los tres grupos existen; no sabe si cada uno tiene
     `DEPLOYED_BACKEND` ni si el pipeline del CI tiene permiso sobre ellos; y el check que `develop` exige
     para mezclar es el del pipeline, no el de un trabajo, así que el cambio de nombre del trabajo en la fase
     F no lo afecta. Consecuencia: la condición del paso 3 de esa sección ("si un grupo no existe, no lances
     F") está cumplida; los pasos 1 y 2 siguen pendientes y se pueden hacer mientras corren las fases. Si no
     se hacen, el PR lo dice: la corrida espera el permiso (se da con **Permit**), o la dirección sale vacía y
     eso pasa a una fila.
- **E2 (decisión de David, 23 dic, 16:47 y 16:50; colocada por la sesión Mentor, sin fase y sin auditoría): el
  APK sale del CI y se construye en el CD.**
  1. **Sus palabras:** "me es absurdo esperar 10 minutos a que se construya un apk para poder mergear […] sigo
     creyend que el paso de la construccion del apk deberia ser del cd y no del ci" (16:47); "quiero correjir
     lo del cd ya, sin fila, y si falla en la proxima fila, entonces ahi se resuelve" (16:50).
  2. **Qué cambia.** `.azure-pipelines/ci-frontend.yml` queda con un solo trabajo, `Quality_Gate`, que instala
     Flutter, crea el `.env` vacío, instala dependencias y corre `dart tool/check.dart`: sin grupos de
     variables, sin `System.PullRequest.TargetBranch`, sin JDK, sin APK y sin artefacto.
     `.azure-pipelines/cd-frontend.yml` gana una etapa, `Build_APK`, con los mismos pasos del APK que tenía el
     CI y el grupo que el CD ya elige por rama con `Build.SourceBranchName` (`verificacion.md`, sección 3: esa
     elección sí funciona al compilar el YAML). La etapa lleva `dependsOn: []`: no espera al despliegue web ni
     se salta si este falla.
  3. **Qué sustituye.** El bloque de la fase F (un trabajo por rama destino, con tres grupos) sale del CI; su
     commit, `df0e500`, queda en la historia. La opción elegida en la tabla del APK del "Análisis del
     redactor" deja de regir. De "A mano en Azure", los pasos 1 y 2 ya no hacen falta: el CI no usa ningún
     grupo, y el pipeline del CD ya los usaba.
  4. **"Verificación final", valores nuevos para el CI:** `flutter test` 0, `check.dart` 2,
     `Agent.TempDirectory` 2, `TargetBranch` 0, `group:` 0, y `ENTORNO`, `{{ if` y `{{ elseif` 0.
     `cd-frontend.yml` sale de la lista de lo que no se toca; en él, `grep -c "flutter build apk"` da 1 y
     `grep -c "dependsOn: \[\]"`, 1. Las demás líneas de esa sección no cambian.
  5. **Medido por la sesión:** los dos archivos se leen como YAML válido (PyYAML), con un trabajo y cuatro
     pasos en el CI y dos etapas en el CD, la del APK con seis pasos; y los `grep` del punto anterior. **No
     medido:** ninguno de los dos pipelines ha corrido en Azure con este texto.
  6. **Qué se mira.** En la corrida del CI del PR: que el paso de la compuerta termine en `COMPUERTA: PASS` en
     Linux, y cuánto tarda. Tras el merge, en la corrida del CD: que la etapa del despliegue web publique como
     antes, y que en la etapa del APK, tras "Compilando APK conectado al backend:", haya una dirección (o
     `***`). **Si algo de esto falla, se resuelve en el ítem siguiente** (David, 16:50): no pasa a una fila ni
     reabre este ítem. Deshacerlo es `git revert` del commit de esta enmienda.
