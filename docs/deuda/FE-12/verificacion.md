# Verificación — FE-12: "Que no se vea prototipo", sistema de diseño

**Veredicto:** confirmada
**Fuente del ítem:** docs/backlog.md (línea 31, fila FE-12; con FE-20, línea 39, FE-06, línea 25, y el marcador de FE-11, línea 30)
**Fecha:** 2026-12-24

## Qué describe el ítem
Un tema único ("Arrozal"), fuentes empaquetadas (cierra FE-20), componentes base con el efecto al pasar el ratón
(cierra FE-06) y el marcador de carga (parte de FE-11), aplicados a las 12 pantallas. Quita además "DESTACADO" y
"Disponible Hoy". La fila trae siete criterios confirmados por David (24 dic, 08:56). No nombra rutas de la API.

**Por qué "confirmada" y no "parcial":** ninguno de los criterios (1) a (6) se cumple hoy. Hay piezas de partida
(`lib/theme/`, `HoverZoomWrapper`, `UIHelpers`, el error con reintento del catálogo), pero ninguna es la que piden.
El (7) es de no regresión: hoy la compuerta pasa.

## Evidencia en el código

### (1) Un solo origen: las cinco cifras de la fila se reproducen
Líneas en `lib/screens/` y `lib/widgets/`: `Color(0x` 205 en 17 archivos; `fontSize:` 72 en 17; `fontFamily:` 34 en
15; `BorderRadius.circular(` 42 en 17; `Colors.` 117. (`docs/CONTEXT.md` §2 dice 207 colores: hoy son 205.)
- **Las 117 de `Colors.` incluyen `AppColors.`:** 37 líneas solo tienen `AppColors.`. Con límite de palabra
  (`\bColors\.`) son 80: 76 por quitar y 4 de `Colors.transparent` (`auth_screen.dart:743`, `details_screen.dart:39`,
  `image_carousel.dart:113`, `custom_bottom_nav_bar.dart:29`).
- **Lo que esos `grep` no ven:** un color partido en dos líneas (`admin_dashboard_screen.dart:172-173`, `0xFF00DAF3`);
  9 radios con `Radius.circular(` (`admin_kanban_screen.dart:82, 206`, `audit_log_screen.dart:92`,
  `auth_screen.dart:210, 211, 697, 698`, `details_screen.dart:62`, `tourist_card.dart:33`); 66 pesos `FontWeight.`; y
  162 líneas con `EdgeInsets.` o `SizedBox(height:/width:)`.
- Dispersión: 15 tamaños de letra (de 10 a 40) y 11 radios (4, 8, 11, 12, 16, 20, 24, 32, 40, 50 y 999).

### (2) Tema "Arrozal": no existe
- `lib/theme/app_colors.dart:6-59` y `lib/theme/app_text_style.dart:4-110`: paleta azul y naranja en Montserrat. No hay
  radios ni espaciados, ni ninguno de los colores de la skill.
- `lib/main.dart:42-93`: el `ThemeData` se arma a mano, sin importar `lib/theme/`.
- `0xFF13678A`: `lib/theme/app_colors.dart:6`. `0xFF006875`: 42 líneas en 13 archivos (`lib/main.dart:46, 80, 85` y 39
  en pantallas y widgets).
- Solo 6 archivos importan `lib/theme/`: `auth_screen.dart`, `splash_screen.dart`, `custom_input.dart`,
  `diagonal_painter.dart`, `grid_pattern_painter.dart` y `lib/utils/ui_helpers.dart`.

### (3) Fuentes
- `pubspec.yaml:35-45`: Montserrat (400 y 700) e Inter (400 y 600). `Bricolage` y `DM Sans` no aparecen en `lib/`,
  `assets/`, `test/` ni `pubspec.yaml`: los archivos de fuente no están en el repositorio.
- El código pide `'Space Grotesk'` 26 veces (24 en pantallas y widgets, `lib/main.dart:54, 60`) y `'monospace'` una
  (`audit_log_screen.dart:132`); ninguna está declarada. También pide pesos sin empaquetar: `w500`, `w600`, `w800` y
  `w900` (p. ej. `auth_screen.dart:189`, `splash_screen.dart:97, 109`, `app_text_style.dart:13, 41, 92`).
- **De dónde sale la descarga de FE-20** (leído en el SDK 3.38.9 de este equipo, no probado): el motor web pide Roboto a
  `fonts.gstatic.com` siempre que ninguna familia declarada se llame `Roboto`
  (`flutter_web_sdk/lib/_engine/engine/canvaskit/fonts.dart:98-115`), y espera esa descarga junto con las demás
  (`:119`). Si falla, sigue sin ella; si tarda, el arranque espera. **Declarar Bricolage y DM Sans no quita esa petición.**

### (4) Componentes base
En `lib/widgets/common/` hay `custom_bottom_nav_bar`, `custom_input`, `diagonal_painter`, `grid_pattern_painter` y
`hover_zoom_wrapper`: ninguno de los ocho componentes pedidos vive ahí como componente base.
- **Botones:** 20 en total y 18 `styleFrom` (17 en pantallas, 1 en `tourist_card.dart:142`):
  `admin_create_package_screen.dart:107, 438, 486, 524`, `admin_kanban_screen.dart:386, 472, 542, 626, 660`,
  `admin_user_form_screen.dart:312`, `audit_log_screen.dart:243`, `auth_screen.dart:429, 650`,
  `details_screen.dart:201`, `profile_screen.dart:162`, `verification_screen.dart:148, 214`. Hay un botón primario
  privado, `_PrimaryButton` (`auth_screen.dart:632-680`).
- **Efecto al pasar el ratón (FE-06):** `HoverZoomWrapper` envuelve 3 sitios (`admin_dashboard_screen.dart:72`,
  `admin_kanban_screen.dart:366, 599`).
- **Campos, cuatro versiones:** `AdminFormField` (`admin_form_field.dart:4`), `_PillInput` (`auth_screen.dart:763-853`),
  los de `audit_log_screen.dart:198-239` y `CustomInput` (`custom_input.dart:5`), que nadie usa y cuyo icono nunca se
  resalta (`:59`). Selectores dibujados a mano: `admin_create_package_screen.dart:184-209`,
  `admin_user_form_screen.dart:240-266`.
- **Tarjetas:** `admin_section_card.dart:17-23`, `tourist_card.dart:12-25`, `stat_card.dart:21-28`,
  `admin_kanban_screen.dart:319-327, 430-444, 493-507`, `profile_screen.dart:79-93`, `audit_log_screen.dart:307-313`,
  `verification_screen.dart:55-68`, `admin_dashboard_screen.dart:75-93`.
- **Aviso:** `UIHelpers.showSnackBar` (`lib/utils/ui_helpers.dart:7`) y otro a mano en `audit_log_screen.dart:50-58`.
- **Vacío:** dos textos sueltos (`catalog_screen.dart:107-111`, `audit_log_screen.dart:266-272`). **Error con
  reintento:** solo `catalog_screen.dart:191-214`.
- **Marcador de carga:** ninguno (`shimmer` y `skeleton`, 0 líneas en `lib/`). Hay 11 `CircularProgressIndicator`.

### (5) Las 12 pantallas y su ancho
- Son los 12 archivos de `lib/screens/`. **`password_screen.dart:14-24` está vacía:** un `// TODO` en blanco, sin barra ni
  botón de volver; se llega desde "¿Olvidaste tu contraseña?" (`auth_screen.dart:117-122, 428`).
- Ninguna limita el contenido a 1120 px. Los únicos anchos máximos son `auth_screen.dart:320` (420) y
  `verification_screen.dart:56` (500). `ResponsiveHelper` solo lo usa `auth_screen.dart:137-138`.
- Lo que la skill llama genérico: 5 degradados (`auth_screen.dart:162, 254, 279, 285`, `image_carousel.dart:108`), 14
  `BoxShadow`, tarjeta dentro de columna con borde en el kanban, acento morado `0xFF6834D1`
  (`admin_create_package_screen.dart:234`, `admin_user_form_screen.dart:183`, `audit_log_screen.dart:157`) y resplandor
  del nombre (`admin_dashboard_screen.dart:152-186`).
- Zonas de toque por debajo de 48 px: `admin_kanban_screen.dart:472-476, 542-546` y `auth_screen.dart:429-433`
  (`shrinkWrap`), y `catalog_screen.dart:161-166`.

### (6) Iconos
44 distintos, 13 `_outlined`; en usos, 17 de 70. Los 31 restantes tienen variante `_outlined` en el SDK
(`lock_outline` pasa a `lock_outlined`). Riesgo: `Icons.circle` es un punto relleno de 8 px (`admin_section_card.dart:29`,
`stat_card.dart:62`); con `circle_outlined` pasa a ser un anillo.

### (7) Lo que no puede cambiar, y su excepción
- "DESTACADO": `tourist_card.dart:65`. "Disponible Hoy": `tourist_card.dart:117` y `details_screen.dart:96`. No hay más
  ocurrencias en `lib/` ni en `test/`.
- Las 12 pruebas: 9 de pantalla y 3 de ViewModel. Las 9 montan `MaterialApp(home: …)` **sin el tema de la aplicación**, y
  esperan rótulos exactos (`test/ui_render_test.dart:54-56, 83-84, 105-106, 129-131, 165-169, 195-199, 225-235, 252-257,
  292-302`). Las 9 usan `pumpAndSettle`.
- Sin prueba: bienvenida, detalle, perfil, auditoría y contraseña.

### Pantalla, ViewModel, servicio y rutas de la API

| Pantalla | ViewModel | Servicio | Rutas que llama |
|---|---|---|---|
| `splash_screen` | — | — | — |
| `auth_screen` | `LoginViewModel`, `RegisterViewModel` | `AuthService`, `SessionService`, `UserService` | `POST /usuarios/login`, `POST /usuarios/registro` |
| `password_screen` | — | — | — |
| `verification_screen` | `VerificationViewModel` | `AuthService` | `GET /usuarios/verificar-email` |
| `catalog_screen` | `CatalogViewModel` | `CatalogService`, `SessionService` | `GET /servicios/` |
| `details_screen` | `DetailsViewModel` | — | ninguna |
| `profile_screen` | `ProfileViewModel` | `SessionService` | ninguna |
| `admin_dashboard_screen` | `AdminDashboardViewModel` | `UserService` | `GET /usuarios/mi-perfil` |
| `admin_kanban_screen` | `AdminKanbanViewModel` | `CatalogService`, `UserService` | `GET /servicios/`, `/servicios/admin/inactivos`, `/servicios/admin/eliminados`; `PATCH …/activar`, `…/desactivar`, `…/recuperar`; `DELETE /servicios/{id}`; `GET /usuarios/`, `/usuarios/admin/eliminados`; `PATCH` y `DELETE /usuarios/{cedula}`, `PATCH …/recuperar` |
| `admin_create_package_screen` | `AdminCreatePackageViewModel` | `CatalogService` | `POST /servicios/`, `PUT /servicios/{id}`, `POST /servicios/upload-images/` |
| `admin_user_form_screen` | `AdminUserFormViewModel` | `UserService`, `SessionService` | `POST /usuarios/admin`, `PATCH /usuarios/{cedula}` |
| `audit_log_screen` | `AuditViewModel` | `AuditService` | `GET /auditoria/` |

Origen: `lib/services/audit_service.dart:25`, `auth_service.dart:14, 30`, `catalog_service.dart:14-116`,
`user_service.dart:25-123`.

## Ficheros afectados (mapa completo)

**Fuera de pantallas y widgets**
- `lib/main.dart:42-93` — tema a mano. `lib/theme/app_colors.dart`, `lib/theme/app_text_style.dart` — paleta y letra viejas.
- `lib/utils/ui_helpers.dart:16-26` — el aviso: tamaño (`:19`), radio (`:25`) y colores del tema viejo.
- `lib/utils/responsive_helper.dart` — sin ancho máximo de contenido.
- `pubspec.yaml:35-45` y `assets/fonts/` (28 MB; `pubspec.yaml` declara 4 archivos).
- `test/ui_render_test.dart` — sus 9 pruebas condicionan los rótulos y cómo se lee el tema.

**Pantallas y widgets: todas las líneas** (color incluye el partido; `Colors.` sin `transparent`; radio incluye
`Radius.circular`)
- `lib/screens/admin_create_package_screen.dart`
  - color: 87, 92, 99, 108, 124, 129, 138, 151, 176, 187, 234, 253, 280, 323, 324, 338, 384, 385, 397, 421, 427, 434, 441, 465, 488, 492, 525
  - `Colors.`: 112, 126, 320, 357, 396, 464, 469, 512, 517, 522
  - tamaño: 136, 175, 279, 372, 386
  - familia: 85, 135
  - radio: 80, 188, 327, 344, 445
  - icono: 129, 337, 356, 394, 426, 516
- `lib/screens/admin_dashboard_screen.dart`
  - color: 82, 97, 106, 119, 133, 144, 163, 172, 198
  - `Colors.`: 80, 88
  - tamaño: 104, 132, 161, 197
  - familia: 103, 130, 160
  - radio: 85
  - icono: 212, 226, 240
- `lib/screens/admin_kanban_screen.dart`
  - color: 98, 107, 110, 117, 136, 151, 165, 180, 222, 231, 234, 241, 260, 272, 283, 295, 324, 325, 339, 350, 356, 387, 415, 436, 453, 463, 482, 499, 516, 525, 535, 552, 565, 580, 628, 648, 655, 662, 678
  - `Colors.`: 80, 204, 348, 379, 384, 434, 439, 497, 502, 567, 614, 621
  - tamaño: 96, 105, 220, 229, 337, 452, 461, 480, 524, 535, 550, 573
  - familia: 95, 219, 336, 571
  - radio: 82, 206, 326, 349, 435, 498
  - icono: 116, 135, 150, 164, 179, 240, 259, 271, 282, 294, 378, 413, 514, 580, 613, 647
- `lib/screens/admin_user_form_screen.dart`
  - color: 85, 90, 99, 112, 183, 232, 246, 282, 313
  - `Colors.`: 87, 281, 285, 302, 305, 310
  - tamaño: 97, 231
  - familia: 96
  - radio: 248
  - icono: 90, 305
- `lib/screens/audit_log_screen.dart`
  - color: 56, 108, 116, 119, 125, 133, 151, 153, 155, 157, 159, 166, 176, 181, 192, 244, 262, 275, 293, 312, 353, 360, 370
  - `Colors.`: 54, 90, 168, 191, 249, 310
  - tamaño: 106, 115, 134, 175, 329, 339, 352, 359
  - familia: 105, 132, 173
  - radio: 92, 126, 207, 235, 246, 311
  - icono: 181, 249, 321, 369
- `lib/screens/auth_screen.dart`
  - `Colors.`: 190, 239, 242, 289, 290, 301, 306, 661, 673, 754
  - tamaño: 188, 556, 751, 796, 816, 821
  - familia: 187, 554, 750, 795, 815, 820
  - radio: 210, 211, 545, 697, 698, 744, 831, 835, 839, 843, 847
  - icono: 301, 410, 418, 484, 491, 498, 506, 514, 522, 671, 805, 806
- `lib/screens/catalog_screen.dart`
  - color: 53, 75, 83, 98, 155, 162, 170, 173, 182, 198, 203
  - `Colors.`: 154
  - tamaño: 73, 84, 179
  - familia: 72, 178
  - radio: 171
  - icono: 162, 173, 198
- `lib/screens/details_screen.dart`
  - color: 36, 48, 61, 77, 88, 89, 100, 101, 117, 128, 135, 142, 150, 158, 167, 182, 202, 203
  - `Colors.`: 44, 181, 185, 214, 225
  - tamaño: 75, 102, 115, 127, 156, 165, 223
  - familia: 114, 155
  - radio: 62, 205
  - icono: 48, 134
- `lib/screens/password_screen.dart`
  - sin valores de esos patrones
- `lib/screens/profile_screen.dart`
  - color: 55, 60, 69, 85, 100, 103, 110, 120, 130, 138, 153, 159, 163
  - `Colors.`: 57, 83, 88
  - tamaño: 67, 118, 136, 157
  - familia: 66, 117
  - radio: 84, 131, 165
  - icono: 60, 108, 153
- `lib/screens/splash_screen.dart`
  - tamaño: 96, 108, 273
  - familia: 95, 107, 272
  - radio: 255
  - icono: 233
- `lib/screens/verification_screen.dart`
  - color: 51, 60, 85, 115, 121, 149, 178, 184, 194, 215, 220
  - `Colors.`: 58, 63, 137, 157, 201
  - tamaño: 128, 137, 163, 191, 201, 221
  - familia: 129, 192
  - radio: 59, 70
  - icono: 119, 182
- `lib/widgets/admin/admin_bottom_nav_bar.dart`
  - color: 27, 37, 38, 52
  - `Colors.`: 51, 55
  - tamaño: 34
  - familia: 33
  - icono: 66, 82, 99, 116
- `lib/widgets/admin/admin_form_field.dart`
  - color: 35, 49, 55, 59, 63, 67
  - tamaño: 34
  - radio: 56, 60, 64, 68
- `lib/widgets/admin/admin_section_card.dart`
  - color: 21, 41
  - `Colors.`: 20
  - tamaño: 34
  - radio: 22
  - icono: 29
- `lib/widgets/admin/stat_card.dart`
  - color: 27, 40, 54, 65, 66, 75, 76, 85
  - `Colors.`: 25
  - tamaño: 38, 52, 72
  - familia: 51
  - radio: 26
  - icono: 62
- `lib/widgets/catalog/image_carousel.dart`
  - color: 75, 91, 133
  - `Colors.`: 80, 94, 112, 134
  - radio: 131
  - icono: 78, 93
- `lib/widgets/catalog/tourist_card.dart`
  - color: 17, 42, 61, 67, 88, 97, 110, 111, 120, 121, 144, 148, 152
  - `Colors.`: 15, 20, 45, 145, 147
  - tamaño: 68, 86, 98, 122, 160
  - familia: 85
  - radio: 16, 33, 62, 154
  - icono: 44
- `lib/widgets/common/custom_bottom_nav_bar.dart`
  - color: 28, 35, 36, 48, 49, 63
  - `Colors.`: 62, 66
  - tamaño: 44
  - familia: 43
  - radio: 30
  - icono: 75, 78, 82, 85
- `lib/widgets/common/custom_input.dart`
  - color: 73, 76, 79, 82
  - `Colors.`: 57
  - icono: 64, 65
- `lib/widgets/common/diagonal_painter.dart`
  - sin valores de esos patrones
- `lib/widgets/common/grid_pattern_painter.dart`
  - sin valores de esos patrones
- `lib/widgets/common/hover_zoom_wrapper.dart`
  - sin valores de esos patrones

## Rincones no mencionados por la fuente
1. **Un error se pinta como lista vacía.** En auditoría, el error sale en un aviso y debajo se lee "No hay registros de
   auditoría…" (`audit_log_screen.dart:48-60, 266-272`); en el kanban, las columnas quedan vacías sin decir nada
   (`admin_kanban_screen.dart:54-58, 672-731`). `AGENTS.md` §4 pide los cuatro estados.
2. **Textos que afirman lo que el cliente no sabe,** fuera de la excepción: "Próximamente" (`tourist_card.dart:117`,
   `details_screen.dart:97`), "CARGANDO... N%", que es una animación fija de 3,8 s (`splash_screen.dart:16, 270`), y
   "V 0.2.0" escrito a mano (`admin_dashboard_screen.dart:128`).
3. **Controles que no hacen nada:** "Reservas" y "Mapa" (`custom_bottom_nav_bar.dart:76-82`), "AJUSTES"
   (`admin_bottom_nav_bar.dart:114-122`), el menú del catálogo (`catalog_screen.dart:167-174`) y la búsqueda del kanban
   (`admin_kanban_screen.dart:411-422`). El criterio (7) los deja como están.
4. **Código sin uso:** `StatCard`, `CustomInput`, `ResponsiveHelper.getValue` e `isMobile`; de `AppColors`: `primaryDark`,
   `accentTint`, `eco`, `background`, `fieldFillTint`, `border`, `borderStrong`, `fieldFillWarm` y `accentGradient`; de
   `AppTextStyles`: `title`, `heroTitle`, `heroBody`, `buttonSecondary`, `link` e `inputError`.
5. **Imágenes:** las tres `Image.network` no tienen `loadingBuilder`; una foto que falta pinta `Icons.broken_image`
   (`tourist_card.dart:44`, `image_carousel.dart:78, 93`, `admin_create_package_screen.dart:356`), que la skill prohíbe
   en una tarjeta. El logotipo sale recortado por `ClipOval` con `BoxFit.cover` (`auth_screen.dart:248-251`,
   `splash_screen.dart:168-173`).
6. **Fuera de `lib/`:** `web/index.html:21, 32` y `web/manifest.json:6-8` conservan los textos y el azul `#0175C2` de la
   plantilla de Flutter. La fila no los nombra.
7. **Mensajes en inglés que llegan al usuario:** `catalog_service.dart:24`, `user_service.dart:72, 90`. Sin fila que los
   nombre directamente.
8. **Accesibilidad:** 11 de los 12 `IconButton` del código no llevan `tooltip` (sí lo lleva
   `audit_log_screen.dart:372`), y no hay ningún `Semantics` en `lib/`.
9. Residual de FE-24: el constructor sin comentario es `lib/screens/profile_screen.dart:11`.

## Patrones de detección (copiables)
```bash
# Criterio (1): los cuatro primeros, tal como están en la fila; meta, 0 líneas
grep -rnF 'Color(0x' lib/screens lib/widgets
grep -rnF 'fontSize:' lib/screens lib/widgets
grep -rnF 'fontFamily:' lib/screens lib/widgets
grep -rnF 'BorderRadius.circular(' lib/screens lib/widgets
# Colors. sin contar AppColors.; hoy, 76
grep -rnE '\bColors\.' lib/screens lib/widgets | grep -v 'Colors\.transparent'
# Lo que esos no ven: color partido (1), radios sueltos (9), pesos (66), espaciados (162)
grep -rnE '\bColor\($' lib/screens lib/widgets
grep -rnE '\bRadius\.circular\(' lib/screens lib/widgets
grep -rnE 'FontWeight\.' lib/screens lib/widgets
grep -rnE 'EdgeInsets\.|SizedBox\((height|width):' lib/screens lib/widgets
# Criterio (2): meta, 0
grep -rnE '0xFF13678A|0xFF006875' lib
# Criterio (3): familias que se piden y las que se declaran
grep -rnE "fontFamily" lib ; grep -nE 'family:|asset:|weight:' pubspec.yaml
# Criterio (4)
grep -rnE 'styleFrom|ButtonStyle\(|InputDecoration\(' lib/screens lib/widgets
grep -rnE 'HoverZoomWrapper|CircularProgressIndicator' lib
# Criterio (6): meta, 0
grep -rnoE '\bIcons\.[a-zA-Z0-9_]+' lib | grep -v '_outlined$'
# Excepción a (7): meta, 0
grep -rnE 'DESTACADO|Disponible Hoy' lib test
```

## Línea base (`dart tool/check.dart`, AGENTS §7)
- Base develop: `1b3a905`
- `git fetch origin` terminó bien, y `git merge-base HEAD origin/develop` es igual a `origin/develop`.
- Comando: `dart tool/check.dart` · código de salida: `0`
- La compuerta pasa antes de tocar nada.

```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (12 passed, 0 failed)
=================================================
COMPUERTA: PASS
```

## Conclusión para el planificador
- **Resolver:** primero el tema, las fuentes y los componentes base; después las 12 pantallas, sus 11 widgets y
  `ui_helpers.dart`. El plan decide qué pasa con `CustomInput`, comenta `profile_screen.dart:11` y lleva a su primera parada
  visual las seis filas de `docs/revision-visual-pendiente.md`.
- **No tocar:** ViewModels, servicios, rutas de la API, navegación, `max_capacity` (FE-21), el registro (FE-25), "Reservar
  Ahora" (FE-13), el catálogo sin sesión (FE-22) ni los datos del perfil (FE-26).
- **Riesgos:** las 9 pruebas de pantalla no cargan el tema, así que un componente que exija una extensión del tema sin valor
  por defecto las rompe; un marcador de carga con animación infinita cuelga `pumpAndSettle` si sigue en pantalla; 5 pantallas
  no tienen prueba y dependen de la revisión visual; los archivos de Bricolage y DM Sans hay que traerlos de fuera, con su
  licencia.
- **Criterios:** los siete están confirmados en la fila; no falta ninguno. **Por aclarar con David antes del plan:**
  (a) en (1), si `Colors.` excluye `AppColors.` (literal, prohíbe usar el tema con su nombre actual) y si cuentan también
  `Radius.circular`, pesos y espaciados, que `AGENTS.md` §4 sí prohíbe; (b) en (3), si basta con que los textos se vean con el
  dominio bloqueado o si no debe haber ninguna petición a `fonts.gstatic.com`; (c) en (5), qué se pinta en
  `password_screen.dart`, que está vacía; (d) en (7), si se pueden cambiar los rótulos en mayúsculas que las pruebas exigen,
  porque la skill pide no usarlas en frases ("VERIFICACIÓN DE SEGURIDAD", "ROL DEL USUARIO (Exclusivo Superadmin)"); (e) si
  "Próximamente" y "CARGANDO... N%" se quedan; (f) si las pantallas repintadas usan ya el marcador y los estados de vacío y
  error, o eso sigue en FE-11, como dice su fila.

## Adenda de la sesión Mentor (24 dic, 11:41): lo que el plan respeta

Esta adenda manda sobre el resto del documento donde lo contradiga.

1. **Criterios.** Los siete de la fila, confirmados por David (24 dic, 08:56). Tras esta verificación, David cambió
   dos y amplió la excepción del (7) (24 dic, 11:39). El texto vigente es el de la **segunda** nota del 24 dic de
   la fila FE-12 ("Nota del 24 dic (11:39), tras la verificación"); el plan copia ese. No se añade ninguno.
2. **Los seis puntos "por aclarar" de la Conclusión, respondidos:**
   - **(a) Criterio (1).** `Colors.` se mide con límite de palabra: `AppColors.` no cuenta (el 117 de la primera
     nota de la fila fue un error de medida de la sesión Mentor; son 80, y 76 sin `Colors.transparent`). Los 9
     `Radius.circular(` y el color partido en dos líneas sí cuentan: son radios y colores (consecuencia del
     criterio). Los pesos (66 líneas) y los espaciados (162) no entran en el criterio como `grep` a cero, pero
     `AGENTS.md` §4 ya los prohíbe escritos a mano: toda línea que este ítem escriba en `lib/screens/` y
     `lib/widgets/` los toma del tema, y el auditor lo mira sobre las líneas añadidas. El plan dice con qué
     comando se comprueba.
   - **(b) Criterio (3): "ninguna petición"** (David, 11:39). `pubspec.yaml` declara además una familia llamada
     `Roboto`, con su archivo empaquetado, para que el motor web no la descargue (lo que este documento leyó en
     el SDK, la sesión lo contrastó en el código de Flutter `3.38.9`: `canvaskit/fonts.dart:16-17` y `:100-121`).
     El criterio se comprueba al arrancar: ninguna petición a `fonts.gstatic.com` en la pestaña de red.
     Límite conocido, que el plan declara: un carácter que ninguna fuente empaquetada tenga (un emoji en el texto
     de un paquete) puede pedir una fuente de reserva; no es de este ítem.
   - **(c) `password_screen.dart`: "aviso honesto"** (David, 11:39). Se pinta con los componentes base: dice que
     la recuperación de la contraseña todavía no está disponible y tiene cómo volver. No promete una fecha ni
     inventa un contacto. El enlace del inicio de sesión se queda. El texto lo propone el plan.
   - **(d) Rótulos: "según la skill"** (David, 11:39). Los rótulos pasan al tono de la skill (sin mayúsculas
     sostenidas salvo en rótulos de una o dos palabras), y las 9 pruebas de pantalla se editan para buscar por
     `Key`, por tipo o por semántica (`AGENTS.md` §6). No se borra ninguna: siguen siendo 12 y pasan. El plan
     lista cada rótulo que cambia, con su texto de antes y de después.
   - **(e)** El porcentaje de "CARGANDO... N%" se quita; **"Próximamente" se conserva** (David, 11:39). "V 0.2.0"
     no se decidió: se queda como está.
   - **(f) "Se estrenan donde ya hay un estado"** (David, 11:39). Donde una pantalla ya pinta carga, vacío o error
     (las 11 ruedas, los dos textos de vacío, el error con reintento del catálogo), el repintado usa el
     componente base. Añadir un estado que hoy no existe (Rincones, punto 1) sigue en FE-11.
3. **Rincones, lo decidido por David (11:39):** `web/index.html` y `web/manifest.json` entran en este ítem (punto
   6: nombre, descripción y colores de la plantilla); los tres mensajes en inglés de los servicios entran
   también, sin fila nueva ("se resuelve de una a sentidfo comun"): solo se cambia el texto de
   `catalog_service.dart:24` y `user_service.dart:72, 90`, nada más de esos archivos (punto 7); y **no se oculta
   ningún control** ("no ocultes nada"): los del punto 3 se repintan y siguen como están.
4. **Consecuencias de la skill `design-system`, que el plan aplica sin preguntar:** el logotipo va entero, sin
   `ClipOval` que lo recorte; una tarjeta o un carrusel sin foto no pinta `Icons.broken_image` (punto 5); los
   controles sin texto de las pantallas repintadas llevan `tooltip` (punto 8); las zonas de toque miden 48 px;
   y el contenido en escritorio no pasa de 1120 px.
5. **Residuales de FE-24 que este ítem recibe:** el comentario del constructor de `profile_screen.dart:11`, y
   `CustomInput`: es el campo base o se borra, y el plan lo decide y dice por qué.
6. **Propuestas de la sesión; el plan puede apartarse de una si dice por qué:**
   - (i) Los valores del tema son constantes de `lib/theme/` (colores, estilos de texto, radios, espaciados), y
     `lib/main.dart` arma su `ThemeData` con ellas. Así un componente base no depende de que la prueba monte el
     tema de la aplicación (Riesgos de la Conclusión).
   - (ii) El marcador de carga es un bloque gris quieto, sin animación infinita: no cuelga `pumpAndSettle` y es
     lo que David pidió ("marcadores grises", fila FE-11).
   - (iii) La fase con `Parada visual: sí` lleva, además del tema, las fuentes y los componentes base, las tres
     pantallas que se ven sin cuenta (bienvenida, inicio de sesión y contraseña), para que en la parada haya
     componentes en uso que mirar. En esa parada se hacen también las seis filas de
     `docs/revision-visual-pendiente.md`.
   - (iv) El plan dice de dónde sale cada archivo de fuente y con qué licencia (Bricolage Grotesque y DM Sans,
     OFL; Roboto, Apache 2.0), cuáles son exactamente, quién los trae (David a mano antes de la fase, o el
     ejecutor) y qué se hace con lo que `assets/fonts/` tiene hoy y deja de declararse (28 MB).
   - (v) El código que nadie usa (Rincones, punto 4) no se repinta: lo que esté en un archivo que este ítem
     reescribe se borra, y lo demás va a Residuales.
   - (vi) Ninguna skill externa hace falta para este plan (decisión de David del 23 dic: se instalan a demanda).
7. **Sin decidir por David:** nada que frene el plan. El texto del aviso de (c) y la lista de rótulos de (d) los
   propone el plan y los confirma él al aprobarlo.
