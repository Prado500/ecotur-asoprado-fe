# Handoff — FE-12, fase B: el tema "Arrozal", los componentes base y las tres pantallas sin cuenta

**Estado:** completada · **Commit:** `7cc36e8` · **Fecha:** 2026-12-24 · **Parada visual: sí** (no se sigue a la fase C
hasta que David mire)

## Arranque
- `git status --short`: solo `?? docs/deuda/FE-12/gaps.md` (del auditor de la fase A; no se tocó ni entra en ningún
  commit). `current_target` en `Fase_B`; rama `item/fe-12`.
- `git fetch origin` terminó bien; `origin/develop` y el `merge-base` con `HEAD` son `1b3a905`, igual que `Base develop`.
- Compuerta antes de tocar nada: `COMPUERTA: PASS`, código 0; formato 0, análisis 0, pruebas 12. Igual que la línea base.
- Leídas la sección "Enmiendas aprobadas" del plan (E1) y las skills `design-system` y `flutter-test-sanitizer`.
- APIs comprobadas en el SDK local (Flutter 3.38.9) y en Context7: `ThemeData.appBarTheme` e `inputDecorationTheme`
  aceptan `AppBarThemeData` e `InputDecorationThemeData`; `dialogTheme` es `DialogThemeData`; los 15 iconos usados
  existen en su variante `_outlined`.

## Qué se hizo (24 archivos, los de la fase y ninguno más)
1. **Tema.** `AppColors`: los 17 colores de la skill, `onForest` y `photoVeil`; todo lo viejo, borrado. `AppTextStyles`:
   los 11 estilos de la tabla del plan. `app_dimens.dart` (nuevo): `AppRadii`, `AppSpacing` y `AppSizes`, con los valores
   del plan. `main.dart`: el `ThemeData` se arma en `_buildTheme()` solo con esas constantes; el nombre pasa a
   `Ecotur ASOPRADO`. `pubspec.yaml`: fuera Montserrat e Inter (10 líneas).
2. **Componentes** en `lib/widgets/common/`, cada uno con su `///`: `AppButton` (`.primary`, `.secondary`, `.text`),
   `AppTextField`, `AppCard`, `AppNotice`, `AppEmptyState`, `AppErrorState`, `AppSkeleton` y `AppSkeletonList`,
   `AppContent` (y `AppContent.form`) y `AppBackButton`. `HoverZoomWrapper` gana `enabled`. En los dos dibujos de fondo
   cambia la constante del color. `custom_input.dart` se borró con `git rm` (E1, punto 1).
3. **`lib/utils/`.** `UIHelpers.showSnackBar` conserva su firma y pinta un `AppNotice`. `ResponsiveHelper` se queda con
   `isMobile` e `isDesktop`.
4. **Pantallas.** Bienvenida, inicio de sesión y registro, y contraseña, según "Cambios exactos, pantallas". Se borraron
   `_PrimaryButton` y `_PillInput`. Los validadores, las tres navegaciones y las llamadas a los ViewModels no cambian.
5. **Prueba 1.** Deja los tres textos y busca las cuatro `Key` que la pantalla añade (`4 3` en `--numstat`). Las otras
   ocho de pantalla y las tres de ViewModel no se tocaron.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (12 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Se corrió sobre el árbol que se commiteó (ningún cambio entre la compuerta y el commit). Sobre los 22 `.dart` tocados:
`dart format --output=none --set-exit-if-changed` → `Formatted 22 files (0 changed)`, código 0; `flutter analyze` →
`No issues found!`, código 0. Totales iguales a la línea base (0, 0, 12).

## Criterio de aceptación

| Comprobación | Esperado | Resultado |
|---|---|---|
| Primera comprobación de archivos repintados, en `splash_screen`, `auth_screen` y `password_screen` | 0 | 0 |
| Segunda comprobación (espaciados), en las tres | 0 | 0 |
| `grep -rnE '0xFF13678A\|0xFF006875' lib/theme lib/main.dart` | 0 | 0 |
| `grep -rnE "Montserrat\|'Inter'" lib pubspec.yaml` | 0 | 0 |
| `grep -rn "CustomInput" lib` | 0 | 0 |
| Compuerta | PASS, 12 pruebas | PASS, 12 pruebas |

Los doce archivos de `lib/widgets/common/` de la fase: la segunda comprobación da 0; la primera da cinco líneas, las
cinco de lo que el plan les permite (los botones y la decoración de Material): `app_button.dart:80, 84, 87, 94` y
`app_text_field.dart:78`.

De la "Verificación final", lo que ya se puede medir en los archivos de B:

| Comprobación | Resultado |
|---|---|
| `grep -c 'family:' pubspec.yaml` · `grep -c 'asset: assets/fonts/' pubspec.yaml` | 3 · 6 |
| `FontWeight.` en `lib/theme`, `main.dart` y los archivos de B | solo `w400`, `w500`, `w700` y `w800` |
| Iconos sin `_outlined` en los archivos de B | 0 |
| `CircularProgressIndicator` en los archivos de B | solo `app_button.dart` |
| `Navigator.push*` en `lib/` | 11, 2 y 6, como antes |
| `git status` sobre `lib/view_models`, `lib/models`, `lib/abstractions`, `lib/services`, `pubspec.lock`, `tool`, `android`, `web`, `.azure-pipelines` | sin cambios |
| `flutter build web --no-web-resources-cdn` | `✓ Built build\web`, código 0; `FontManifest.json` lleva Bricolage Grotesque (2), DM Sans (3) y Roboto (1) |
| Mensaje del commit contra el del plan (`diff`) | idéntico, más la línea `Co-Authored-By` (decisión 10 del plan) |

`grep -rl 'HoverZoomWrapper' lib` da 5 y no 3: `admin_dashboard_screen.dart` y `admin_kanban_screen.dart` lo siguen
usando hasta la fase D. Es lo esperado. `grep -c "find.text(" test/ui_render_test.dart` da 30: son de C, D y E.

## Evidencia añadida, que el plan no pide
Una prueba desechable, fuera del repositorio, montó `EcoturApp` con su tema y recorrió bienvenida → inicio de sesión →
registro → contraseña → volver, a 320, 375, 700 y 1280 px de ancho, y montó cada componente base. Pasó en los cuatro
anchos, sin ninguna excepción de desborde. Medidas que dio:

| Ancho | Botón de enviar | Píldora | Campo | "¿Olvidaste…?" | Casilla | Flecha de volver | Aviso de contraseña |
|---|---|---|---|---|---|---|---|
| 375 | 343 × 48 | 170,5 × 48 | 343 × 48 | alto 48 | 48 × 48 | 56 × 56 | 343 de ancho |
| 1280 | 480 × 48 | 239 × 48 | 480 × 48 | alto 48 | 48 × 48 | 56 × 56 | 480 de ancho |

También comprobó: enviar vacío da dos "Requerido"; una cédula de 3 dígitos y una contraseña sin mayúscula dan su
mensaje; el ojo cambia de "Mostrar contraseña" a "Ocultar contraseña"; el botón y la flecha de la pantalla de contraseña
vuelven al inicio de sesión; el aviso flotante no pasa de 480 px; `AppContent` no pasa de 1120 px; el botón en carga
muestra la rueda. No comprobó que un botón en carga ignore el toque: eso se lee en el código (`onPressed` es `null`
mientras `isLoading`).

**Límite de esa evidencia:** las pruebas usan una letra de prueba en la que cada carácter es un cuadrado, no Bricolage
ni DM Sans, y no cargan fotos. Demuestra que nada desborda ni lanza; no dice cómo se ve nada.

## Lo que David mira a mano (parada visual)
`flutter run -d chrome`, a **375 px** y a **1280 px**. Las otras nueve pantallas se ven a medias: no se juzgan.

| Pantalla | A 375 px | A 1280 px | Estados |
|---|---|---|---|
| Bienvenida | Logotipo entero dentro del anillo; el avión da vueltas sobre el anillo; la marca cabe sin cortarse | Igual, centrado | "Cargando…" sin número; pasa sola al inicio de sesión |
| Inicio de sesión | Foto con velo arriba y la marca legible sobre ella; hoja con las esquinas de arriba redondeadas; logotipo entero | Foto a la izquierda, solo la cabaña, sin franjas blancas; marca en dos líneas abajo a la izquierda; formulario a la derecha, 480 px | Enviar vacío: mensajes; clave errónea: aviso rojo abajo; al enviar, el botón se bloquea y muestra la rueda |
| Registro | Los seis campos y la casilla se alcanzan al desplazarse; con el teclado abierto se llega al botón | Igual que el inicio de sesión | Cédula de 3 dígitos y contraseña sin mayúscula: su mensaje; registro correcto: aviso verde |
| Contraseña | El aviso azul claro y el botón naranja | Columna centrada de 480 px | La flecha y el botón vuelven |

Además, del plan: la red (criterio 3: ninguna petición a `fonts.gstatic.com`), el efecto del ratón en los botones, el
nombre y el icono de la pestaña, y las **seis filas de `docs/revision-visual-pendiente.md`**.

Puntos donde un defecto es más probable, porque dependen de lo que solo se ve:
1. **El recorte de la foto** (x 604–1192, y 8–540): que no asome ninguna franja blanca en ningún ancho ni alto.
2. **La marca sobre la foto:** que el blanco se lea sobre la parte de la foto que le toca. El contraste no se pudo medir:
   depende de la foto.
3. **El velo:** va del 90 % de `forest` abajo a transparente arriba. Si tapa demasiado o demasiado poco, es un valor de
   `AppColors.photoVeil`.
4. **El logotipo:** el archivo trae mucho margen blanco; a 96 px de alto puede verse pequeño.
5. **La bienvenida en una ventana baja:** el bloque se desplaza en vez de desbordar.
6. **Las letras nuevas:** Bricolage Grotesque en los títulos y DM Sans en lo demás.

## Decisiones que el plan no dictaba
Todas están en un solo sitio y se cambian con una línea. Ninguna añade un valor fuera de la skill.

1. **Botón secundario:** fondo `surface`, borde `line`, texto `ink`; con `isDanger`, texto y borde `danger`. Botón de
   texto: `info`. Rótulo de los botones: `bodyStrong` (16/700); el de texto, `bodySmallStrong` (14/700).
2. **`AppNotice`:** informativo, fondo `infoTint` y texto `ink`; éxito, fondo `positive`; error, fondo `danger`; los dos
   con texto `onForest` (es para lo que el plan define `onForest`). Cada tipo lleva su icono. Radio de tarjeta.
3. **Radio de los diálogos:** `AppRadii.field` (12). La skill no da un radio para diálogos.
4. **`visualDensity: VisualDensity.standard` en el tema.** Flutter encoge 8 px los botones, los campos y las casillas en
   escritorio; sin esto, los 48 px del plan no se cumplen a 1280 px. Afecta a las doce pantallas.
5. **`errorMaxLines: 2` en los campos,** para que un mensaje de validación largo no salga cortado.
6. **Bienvenida:** anillo en `line`; avión y barra en `forest` (el naranja es solo del botón principal, según la skill).
   Caja del logotipo, 200 × 120; anillo, 248. La frase "Explorando Prado-Tolima, un sendero a la vez" se queda: no está
   en la lista de rótulos.
7. **Inicio de sesión:** la píldora elegida va rellena de `info` con texto `onForest`; la otra, texto `inkMuted`; el
   carril, `canvas` con borde `line`. Se quitaron la flecha del botón de enviar y la brújula junto a la marca. En
   escritorio la marca va en dos líneas y se encoge antes de partir una palabra: se ve a 64 px solo si la mitad de la
   ventana da para ello.
8. **El ojo de la contraseña** muestra lo que hará el toque, igual que su `tooltip` (antes mostraba el estado).
9. **Aviso flotante:** la barra de Material queda transparente y el aviso no pasa de 480 px de ancho.
10. **Los dos dibujos de fondo:** cambia la constante del color y se conserva su transparencia (0,4 y 0,03).
11. **`AppBackButton`** usa `Navigator.maybePop`: no hace nada si no hay pantalla anterior.
12. **Otros componentes:** `AppCard` acepta `padding` (una tarjeta con foto pasa cero); `AppSkeletonList` recorta sus
    bloques si no caben, en vez de desbordar; "Reintentar" es secundario, con icono; el icono por defecto del estado
    vacío es `inbox_outlined`.
13. **Texto por defecto del tema:** `bodyMedium` es `body` (16 px), como hacía el tema anterior.

## Lo que no se pudo comprobar
- Cómo se ve ninguna pantalla, en ningún ancho. Ningún agente la ve.
- La red al arrancar (criterio 3), el efecto del ratón y el foco de teclado en un navegador.
- Las fuentes reales: sus anchos, y si algún rótulo se parte en dos líneas a 375 px.
- Android: no se construyó ni se ejecutó.
- Las seis filas de `docs/revision-visual-pendiente.md`: necesitan la API y una cuenta de cada tipo.

## Residuales y dudas
1. **Las pruebas de pantalla montan `MaterialApp` sin el tema de la aplicación.** El estándar 5 de
   `flutter-test-sanitizer` pide el tema real; el plan decide lo contrario (decisión 1). No se cambió.
2. **`lib/utils/ui_helpers.dart` importa `lib/widgets/common/app_notice.dart`.** Lo pide el plan ("pinta con él"); queda
   una dependencia de `utils` hacia `widgets`.
3. **Los siete archivos generados de `docs/CONTEXT.md` §6:** ninguno salió como modificado.
4. Sin hallazgos fuera de alcance que anotar en `docs/backlog.md`.
