# Handoff — FE-12, fase Ebis: el arrastre de las imágenes en táctil y dos costuras de la fase E

**Estado:** completada · **Commit:** `c670c9e` · **Fecha:** 2026-12-25 · **Parada visual: no** (C, D, E y Ebis se miran
tras la fase F)

## Arranque
- `git status --short`: sin salida. Rama `item/fe-12`. `current_target` en `Fase_Ebis`. Último commit, `e1bc984`.
- `git fetch origin` terminó bien; `origin/develop` y el `merge-base` con `HEAD` son `1b3a905`, igual que `Base develop`.
- Compuerta antes de tocar nada: `COMPUERTA: PASS`, código 0; formato 0, análisis 0, pruebas 43. Igual que lo que dejó
  la fase E (E3: "las 34 de B2 más las de E").
- Leídos: `AGENTS.md`, el plan entero con "Enmiendas aprobadas" (E1 a E4), `progress.json`, el bloque "Auditoría Fase E"
  de `gaps.md`, `handoff-E.md` y las skills `design-system` y `flutter-test-sanitizer`.
- `Tooltip.triggerMode`, en el SDK local (Flutter 3.38.9, `material/tooltip.dart:349-358` y `:609-638`) y en Context7
  (`/websites/api_flutter_dev`): "This property does not affect mouse devices. Setting triggerMode to
  TooltipTriggerMode.manual will not prevent the tooltip from showing when the mouse cursor hovers over it." Con
  `manual`, el `Tooltip` no añade ningún reconocedor de pulsación larga; la etiqueta para el lector de pantalla
  (`Semantics(tooltip: …)`, `:918-923`) no depende de él.

## Qué se hizo (4 archivos, de los 5 que la fase permite)

| Archivo | Qué cambia |
|---|---|
| `lib/screens/admin_create_package_screen.dart` | El `Tooltip` del asa gana `triggerMode: TooltipTriggerMode.manual` (cambio 1). Cada imagen deja de ser `Padding` + `AppCard` y pasa a ser una fila con 8 px arriba y abajo y una línea `AppColors.line` debajo, salvo la última (cambio 3); se va el `import` de `app_card.dart` |
| `lib/screens/admin_user_form_screen.dart` | La lista de roles del selector pasa de `['superadmin', 'admin', 'tourist']` a `['superadmin', 'admin']` y se llama `_creatableRoles` (cambio 2) |
| `lib/view_models/admin_user_form_viewmodel.dart` | `_selectedRole` arranca en `'admin'`, no en `'tourist'`; `selectedRole` gana su comentario `///` (cambio 2) |
| `test/admin_user_form_viewmodel_test.dart` | Una prueba nueva; el ayudante `fillForm` acepta `role: null` para no tocar el selector |

`test/ui_render_test.dart` no hizo falta: la prueba 7 busca `Key('user_form_role')`, que sigue ahí.

`git show --stat c670c9e`: `4 files changed, 49 insertions(+), 12 deletions(-)`.

```
 lib/screens/admin_create_package_screen.dart   | 22 +++++++++++++++++-----
 lib/screens/admin_user_form_screen.dart        |  8 +++++---
 lib/view_models/admin_user_form_viewmodel.dart |  5 ++++-
 test/admin_user_form_viewmodel_test.dart       | 26 +++++++++++++++++++++++---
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
Se corrió sobre el árbol que se commiteó. Sobre los 4 archivos tocados: `dart format --output=none
--set-exit-if-changed` → `Formatted 4 files (0 changed)`, código 0; `flutter analyze` → `No issues found!`. Formato y
análisis, igual que la línea base (0 y 0); pruebas, de 43 a 44.

## Criterio de aceptación

| Comprobación | Esperado | Resultado |
|---|---|---|
| Prueba desechable: tres imágenes, el asa de la primera arrastrada 1,6 filas hacia abajo, con el dedo apoyado 20, 300, 700 y 1500 ms, y con el ratón | El mismo orden final en todos | `[foto_1.jpg, foto_2.jpg, foto_0.jpg]` en los catorce casos (a 375 y a 1280 px) |
| "Mover imagen" sigue como texto de ayuda del asa | Sí | Tres `Tooltip` con ese mensaje; sale al dejar el ratón quieto; el nodo de semántica lo lleva |
| Al crear como superadministrador, el menú del rol no tiene "Turista" | Sin "Turista" | `turistaInMenu=0`; empieza en "Administrador" |
| Primera comprobación de archivos repintados, en las dos pantallas | 0 | 0 |
| Segunda comprobación (espaciados), en las dos pantallas | 0 | 0 |
| Compuerta | PASS, con las pruebas de la fase E y la nueva | PASS, 44 (43 + 1) |
| Mensaje del commit contra el del plan (`diff`) | idéntico | idéntico, más la línea `Co-Authored-By` (decisión 10) |

Lo que no debe moverse y no se movió: `grep -c 'registerTourist' lib/view_models/admin_user_form_viewmodel.dart` da 0;
`git diff --name-only 1b3a905 HEAD -- lib/view_models lib/abstractions` da `api_client.dart`,
`admin_user_form_viewmodel.dart` y `register_viewmodel.dart`; `Navigator.push*` en `lib/` sigue en 11, 2 y 6;
`grep -rl 'HoverZoomWrapper' lib` da 2; los iconos de las dos pantallas, todos `_outlined`.

## Pruebas: 44 (43 de antes, 1 nueva; ninguna borrada)
**Nueva, en `test/admin_user_form_viewmodel_test.dart`, grupo `saveUser`:** `sends the admin role when the superadmin
leaves the selector alone`. Un superadministrador rellena el formulario sin llamar a `setRole` y guarda; el cuerpo que
recibe `createAdminUser` lleva `role: admin`.

**Que puede fallar:** con `_selectedRole = 'tourist'` (el valor de antes) da `Expected: 'admin'  Actual: 'tourist'`;
después se restauró el archivo, comprobado con `cmp`.

**El ayudante `fillForm`:** su parámetro pasa de `String role = 'admin'` a `String? role = 'admin'`, y solo llama a
`setRole` si no es nulo. Las llamadas que ya había hacen lo mismo que antes; ninguna de las 9 pruebas de E cambió.

**Checklist `flutter-test-sanitizer`:** dobles generados, los que ya había (1); se dobla el servicio y el ViewModel es el
real (2); sin widgets, por los argumentos de la llamada (3); el fallo de la API y el borde de `saveUser` ya estaban
(4); sin esperas (7); usa los ayudantes del archivo (8); el nombre dice el caso (9); puede fallar (10).

## Evidencia: prueba desechable (29 casos, todos en verde)
Fuera del repositorio. Monta las pantallas reales con el tema real (leído de `EcoturApp`), las cinco fuentes de
`assets/fonts/` cargadas con `FontLoader` y dobles de los servicios. "new" es el formulario de esta fase; "old", el de
`e1bc984` (el de la fase E), montado al lado con los mismos gestos.

### 1. El arrastre (cambio 1)
El dedo o el ratón se apoya en el asa de la primera imagen, espera, y arrastra 1,6 filas hacia abajo. El ratón llega
como uno de verdad: primero se posa sobre el asa (sale el texto) y después pulsa.
```
D1 w=375.0 hold=20 ms kind=touch: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0
D1 w=375.0 hold=300 ms kind=touch: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0
D1 w=375.0 hold=700 ms kind=touch: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_0.jpg, foto_1.jpg, foto_2.jpg] tooltipShown=1
D1 w=375.0 hold=1500 ms kind=touch: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_0.jpg, foto_1.jpg, foto_2.jpg] tooltipShown=1
D1 w=375.0 hold=20 ms kind=mouse: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0
D1 w=375.0 hold=700 ms kind=mouse: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0
D1 w=375.0 hold=1500 ms kind=mouse: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0
D1 w=1280.0 hold=20 ms kind=touch: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0
D1 w=1280.0 hold=300 ms kind=touch: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0
D1 w=1280.0 hold=700 ms kind=touch: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_0.jpg, foto_1.jpg, foto_2.jpg] tooltipShown=1
D1 w=1280.0 hold=1500 ms kind=touch: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_0.jpg, foto_1.jpg, foto_2.jpg] tooltipShown=1
D1 w=1280.0 hold=20 ms kind=mouse: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0
D1 w=1280.0 hold=700 ms kind=mouse: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0
D1 w=1280.0 hold=1500 ms kind=mouse: new=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0 | old=[foto_1.jpg, foto_2.jpg, foto_0.jpg] tooltipShown=0
```
`tooltipShown` se lee tras la espera, con el botón o el dedo ya abajo. Con el ratón da 0 en los dos formularios porque
pulsar cierra el texto que el ratón había abierto al posarse. Con el dedo, el formulario de E lo abría a los 500 ms y
perdía el arrastre: es el bloqueante, reproducido. El orden de "new" es el que el auditor midió antes de la fase E.

### 2. "Mover imagen" (cambio 1)
```
D2 w=375.0: handleTooltips=3 removeTooltips=3 semanticsTooltip="Mover imagen" mouseHover: shown=1 afterLeave=0 fingerStill1500ms: shown=0 order=[foto_0.jpg, foto_1.jpg, foto_2.jpg]
D2 w=1280.0: handleTooltips=3 removeTooltips=3 semanticsTooltip="Mover imagen" mouseHover: shown=1 afterLeave=0 fingerStill1500ms: shown=0 order=[foto_0.jpg, foto_1.jpg, foto_2.jpg]
```
Un `Tooltip` "Mover imagen" por asa; el texto sale con el ratón posado y se va al retirarlo; el nodo de semántica del
asa lleva `tooltip: "Mover imagen"`; con el dedo quieto 1,5 s, sin arrastrar, no sale ningún texto y nada se mueve.

### 3. Las filas (cambio 3), con las fuentes reales
```
D3 w=320.0
  new: exception=null/null sectionCards=1 rowCards=0 separators=2 list=(36,248.0x203.0) pitch=69.5 handle=48.0x48.0 handleX=36.0 delete=48.0x48.0 name=76.1x21.0 label0=92.0x38.0
  old: exception=null/null sectionCards=1 rowCards=3 separators=0 list=(36,248.0x227.0) pitch=77.5 handle=48.0x48.0 handleX=44.0 delete=48.0x48.0 name=76.0x21.0 label0=76.0x38.0
D3 w=375.0
  new: exception=null/null sectionCards=1 rowCards=0 separators=2 list=(36,303.0x192.0) pitch=64.0 handle=48.0x48.0 handleX=36.0 delete=48.0x48.0 name=76.1x21.0 label0=113.8x19.0
  old: exception=null/null sectionCards=1 rowCards=3 separators=0 list=(36,303.0x216.0) pitch=72.0 handle=48.0x48.0 handleX=44.0 delete=48.0x48.0 name=76.1x21.0 label0=113.8x19.0
D3 w=600.0
  new: exception=null/null sectionCards=1 rowCards=0 separators=2 list=(44,512.0x192.0) pitch=64.0 handle=48.0x48.0 handleX=44.0 delete=48.0x48.0 name=76.1x21.0 label0=113.8x19.0
  old: exception=null/null sectionCards=1 rowCards=3 separators=0 list=(44,512.0x216.0) pitch=72.0 handle=48.0x48.0 handleX=52.0 delete=48.0x48.0 name=76.1x21.0 label0=113.8x19.0
D3 w=1280.0
  new: exception=null/null sectionCards=1 rowCards=0 separators=2 list=(100,1080.0x192.0) pitch=64.0 handle=48.0x48.0 handleX=100.0 delete=48.0x48.0 name=76.1x21.0 label0=113.8x19.0
  old: exception=null/null sectionCards=1 rowCards=3 separators=0 list=(100,1080.0x216.0) pitch=72.0 handle=48.0x48.0 handleX=108.0 delete=48.0x48.0 name=76.1x21.0 label0=113.8x19.0
```
- `rowCards`: `AppCard` dentro de la lista de imágenes. Pasa de 3 a 0; la única tarjeta es la de la sección
  (`sectionCards=1`).
- `separators`: filas con el borde inferior en `#D5DDD6` (`line`) y 1 px. Con tres imágenes, 2: la última no lleva.
- Cada fila mide 64 px (antes 72, contando sus 8 px de separación); el asa y la papelera siguen en 48 × 48; el asa
  empieza donde empiezan los campos de la sección (8 px más a la izquierda que antes); al texto le quedan 16 px más.
- A 320 px "Portada principal" sigue partiendo en dos líneas (le quedan 92 px y pide 113,8); con la fase E le
  quedaban 76.
- Ninguna excepción, al montar ni después, en ningún ancho.

Mover y quitar, con las filas nuevas:
```
D5 kind=touch: start=[foto_0.jpg, foto_1.jpg, foto_2.jpg] [Portada principal, Cargada, Cargada] | hold 700 ms + drag=[foto_1.jpg, foto_2.jpg, foto_0.jpg] [Portada principal, Cargada, Cargada] | removed the cover=[foto_2.jpg, foto_0.jpg] [Portada principal, Cargada] exception=null
D5 kind=mouse: start=[foto_0.jpg, foto_1.jpg, foto_2.jpg] [Portada principal, Cargada, Cargada] | hold 700 ms + drag=[foto_1.jpg, foto_2.jpg, foto_0.jpg] [Portada principal, Cargada, Cargada] | removed the cover=[foto_2.jpg, foto_0.jpg] [Portada principal, Cargada] exception=null
```

### 4. El selector de rol (cambio 2)
Pantalla real, sesión de superadministrador, a 375 y a 1280 px (las seis líneas son iguales salvo el ancho; van las de
375):
```
D4 w=375.0 choice=null: start {Administrador=1 Turista=0 Superadministrador=0} menu(open)=[Superadministrador, Administrador, Administrador] turistaInMenu=0 sent=[{cedula: 1005911792, first_name: Ana María, last_name: Pérez, phone: 3120000000, email: ana@correo.com, password: Temporal123, role: admin, data_consent: true, is_active: true}] exception=null
D4 w=375.0 choice=Superadministrador: start {…} menu(open)=[Superadministrador, Administrador, Administrador] turistaInMenu=0 sent=[{…, role: superadmin, data_consent: true, is_active: true}] exception=null
D4 w=375.0 choice=Administrador: start {…} menu(open)=[Superadministrador, Administrador, Administrador] turistaInMenu=0 sent=[{…, role: admin, data_consent: true, is_active: true}] exception=null
D4 edit tourist: role=0 fields=4 sent=[100001, {first_name: Luis, last_name: Rojas, phone: 3001234567, email: luis@correo.com}] otherCalls=none exception=null
```
- Empieza en "Administrador". Con el menú abierto hay dos opciones, "Superadministrador" y "Administrador" (el segundo
  "Administrador" de la lista es el del campo cerrado, que sigue montado debajo del menú); "Turista", 0.
- Sin tocar el selector se envía `role: admin`; eligiendo, `superadmin` o `admin`. Las claves del cuerpo son las de
  antes. El servicio no recibe ninguna otra llamada (`verifyNoMoreInteractions`).
- Editar una cuenta de turista: sin selector de rol, cuatro campos, y `updateUser` con las cuatro claves de antes. No
  cambia nada: el formulario de editar nunca pintó el rol.

**Límite de toda esta evidencia:** dice qué se mueve, qué se envía, qué mide cada cosa y que nada lanza; no dice cómo
se ve. El dedo y el ratón son simulados. Toda foto de red falla en una prueba: las miniaturas montadas son el bloque
gris.

## Textos que lee el usuario
Ninguno nuevo y ninguno cambia. "Turista" deja de salir en el selector de rol del formulario de crear; "Mover imagen"
se conserva.

## Lo que David mira a mano (tras la fase F, con C, D y E; aquí, lo de Ebis)
`flutter run -d chrome`, a **375 px** y a **1280 px**. Necesita la API, una cuenta de superadministrador y un paquete
con tres imágenes o más. El primer punto pide un teléfono o el modo táctil del navegador (F12 → barra de
dispositivos).

| Pantalla | Estado | A 375 px (teléfono, con el dedo) | A 1280 px (escritorio, con el ratón) |
|---|---|---|---|
| Paquete, editar | Mover una imagen apoyando el dedo | Apoya el dedo en el asa, espera un segundo y arrastra: la fila se mueve y, si llega arriba, pasa a ser "Portada principal". No sale ningún texto | Pulsa el asa, espera y arrastra: se mueve igual |
| Paquete, editar | Mover una imagen sin esperar | Arrastra el asa de inmediato: se mueve | Igual |
| Paquete, editar | "Mover imagen" y "Quitar imagen" | No salen con el dedo en el asa (es lo que pide el plan) | Con el ratón quieto sobre el asa sale "Mover imagen"; sobre la papelera, "Quitar imagen" |
| Paquete, editar | Las filas de imágenes | Dentro de la tarjeta "Precio e imágenes", cada imagen es una fila sin caja propia: asa, miniatura, nombre, etiqueta y papelera roja; una línea fina entre fila y fila, y ninguna bajo la última | Igual, a todo el ancho de la tarjeta |
| Paquete, editar | La fila mientras se arrastra | La fila levantada lleva fondo blanco y sombra, y no deja ver lo de detrás | Igual |
| Paquete, editar | Una sola imagen · diez imágenes | Una fila sin línea debajo · la lista se desplaza por dentro a partir de 300 px de alto | Igual |
| Paquete, crear | Subir una imagen | Aparece su fila; mientras sube otra, el asa y la papelera se apagan | Igual |
| Usuario, crear | Superadministrador, el selector de rol | Empieza en "Administrador"; al abrirlo ofrece "Superadministrador" y "Administrador", y no "Turista" | Igual |
| Usuario, crear | Crear sin tocar el selector | La cuenta nueva sale en el tablero de usuarios con el icono del escudo, el de administrador (`admin_kanban_screen.dart:623`), no con el de la persona | Igual |
| Usuario, editar | Una cuenta de turista | Igual que antes: sin selector de rol | Igual |

Esta tabla sustituye dos filas de `handoff-E.md`: "El selector de rol · Empieza en Turista…" y "Con varias imágenes ·
Cada imagen, una fila con borde…".

Puntos donde un defecto es más probable, porque dependen de lo que solo se ve:
1. **La fila levantada al arrastrar.** Ya no es una tarjeta: es la fila sobre el fondo que le pone Material al
   levantarla (blanco con el tema: `canvasColor=ffffffff`, leído del tema real) y con su sombra. Si la fila no es la
   última, arrastra consigo su línea inferior.
2. **La línea entre filas mientras se arrastra:** las demás filas se desplazan con su línea; al soltar, la que queda
   la última la pierde.
3. **El asa queda a ras del borde izquierdo de los campos** (antes, 8 px hacia dentro, por la tarjeta).
4. **A 320 px, "Portada principal" en dos líneas** (ya pasaba).

## Decisiones que el plan no dictaba
1. **`TooltipTriggerMode.manual` y no quitar el `Tooltip`.** Es el cambio de una línea que deja el texto para el
   ratón y para el lector de pantalla y saca la pulsación larga de la disputa por el gesto. En táctil ya no hay forma
   de ver "Mover imagen": es lo que el plan describe ("al dejar el ratón quieto y para el lector de pantalla").
2. **La línea es el borde inferior de la fila** (`Border(bottom: BorderSide(color: AppColors.line))`, el mismo
   recurso que la barra de botones de la pantalla), no un `Divider`: así la fila y su línea son un solo elemento de la
   lista reordenable, y no se escribe ningún grosor a mano.
3. **La última fila no lleva línea:** el plan dice "separada de la siguiente".
4. **8 px arriba y abajo en cada fila** (`AppSpacing.xs`), los mismos que tenía la tarjeta por dentro.
5. **El valor de inicio vive en el ViewModel** (`'admin'`) y la lista de opciones, en la pantalla, como antes.
   `setRole` sigue aceptando cualquier texto: la pantalla ya no ofrece `tourist`, y el plan no pide que el ViewModel
   lo rechace.
6. **La lista se llama `_creatableRoles`:** el selector solo se pinta al crear.

## Lo que no se pudo comprobar
- Cómo se ve ninguna pantalla, en ningún ancho. Ningún agente la ve.
- El arrastre con un dedo de verdad, en un teléfono o en el modo táctil del navegador, y con un ratón de verdad.
- Un lector de pantalla: la etiqueta está en el árbol de semántica; nadie la ha oído.
- La API real: `POST /usuarios/admin` con `role: admin` no se llamó.
- Android: no se construyó ni se ejecutó.

## Residuales y dudas
1. **`roleLabel` conserva "Turista"** (`lib/utils/labels.dart:37`): el archivo no está en la lista de la fase y hoy
   solo lo usa este selector, así que esa rama ya no se alcanza. No estorba, y vuelve a servir si otra pantalla pinta
   el rol.
2. **El `Tooltip` del nombre de archivo** (el que enseña el nombre entero, `admin_create_package_screen.dart:352`)
   conserva su disparo por pulsación larga. No está sobre el asa y no compite con el arrastre; el plan no lo nombra.
3. **La prueba 2 de `saveUser` sigue llamando a `fillForm(role: 'tourist')`:** no se tocó. Afirma que quien no es
   superadministrador no llama a ningún servicio, y eso no depende del rol elegido.
4. **Los opcionales 1, 3, 4 y 6 de la auditoría de E** quedan como estaban: fuera de alcance de la fase.
5. **Los siete archivos generados de `docs/CONTEXT.md` §6:** ninguno salió como modificado.
6. **`docs/backlog.md` no se tocó.**
