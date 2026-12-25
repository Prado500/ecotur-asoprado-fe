# Handoff — FE-12, fase E: los formularios de paquete y de usuario

**Estado:** completada · **Commit:** `c76096a` · **Fecha:** 2026-12-24 · **Parada visual: no** (C, D y E se miran tras la
fase F)

## Arranque
- `git status --short`: solo ` M docs/deuda/FE-12/gaps.md` (los bloques de los auditores de C y D; no se tocó ni entra en
  ningún commit). Rama `item/fe-12`. `current_target` en `Fase_E`. Último commit, `9e01eae`.
- `git fetch origin` terminó bien; `origin/develop` y el `merge-base` con `HEAD` son `1b3a905`, igual que `Base develop`.
- Compuerta antes de tocar nada: `COMPUERTA: PASS`, código 0; formato 0, análisis 0, pruebas 34. Igual que la línea base
  que E2 fija desde C.
- Leídos: `AGENTS.md`, el plan entero con "Enmiendas aprobadas" (E1, E2 y E3), `progress.json`, `gaps.md` (los bloques de
  C y D enteros), `handoff-B.md`, `handoff-B2.md`, `handoff-C.md`, `handoff-D.md` y las skills `design-system` y
  `flutter-test-sanitizer`.
- Context7 (`/websites/api_flutter_dev`) y el SDK local (Flutter 3.38.9): `ReorderableListView.builder` tiene
  `shrinkWrap` y `ReorderableDragStartListener` tiene `enabled`. La documentación de hoy da `onReorder` por obsoleto
  desde la 3.41 y nombra `onReorderItem`; **en la 3.38.9 de este equipo `onReorderItem` no existe** (`grep -c` en
  `material/reorderable_list.dart` da 0) y `onReorder` no avisa: se queda (Residual 9). Los cuatro iconos de la fase
  existen en `_outlined` (lo confirma el análisis: 0 problemas).

## Qué se hizo (8 archivos, los de la fase tras E3 y ninguno más)

| Archivo | Qué cambia |
|---|---|
| `lib/screens/admin_create_package_screen.dart` | `AppTextField`, `AppDropdown` para la categoría, cada imagen una `AppCard` con `AppPhoto` y sus dos controles con `tooltip`, botones base, diálogo con `AppButton.primary` y `.text`, `AppContent`, barra inferior como parte del `Scaffold` |
| `lib/screens/admin_user_form_screen.dart` | `AppTextField`, `AppDropdown` para el rol, `AppContent`, botón base con `isLoading`; al crear, quien no es superadministrador ve el `AppNotice` de E3 y la forma de volver; mientras se lee el rol, bloques grises |
| `lib/widgets/admin/admin_section_card.dart` | Sobre `AppCard`, título `h3`; fuera el punto y `dotColor` |
| `lib/widgets/admin/admin_form_field.dart` | Borrado con `git rm` (E1, punto 1) |
| `lib/utils/labels.dart` | Gana `roleLabel`; un valor desconocido se devuelve tal cual |
| `lib/view_models/admin_user_form_viewmodel.dart` | E3: `saveUser` solo llama a `createAdminUser`, y si quien guarda no es superadministrador no llama a nada; gana `access` y `loadRole` (decisión 1) |
| `test/admin_user_form_viewmodel_test.dart` (nuevo) | 9 pruebas unitarias del ViewModel |
| `test/ui_render_test.dart` | Pruebas 7, 8 y 9: buscan por `Key`; comentario de la 9 corregido |

`git show --stat c76096a`: `8 files changed, 990 insertions(+), 828 deletions(-)` (1 nuevo, 6 modificados, 1 borrado).
Las dos pantallas se reescribieron: sus cifras cuentan el archivo entero.

```
 lib/screens/admin_create_package_screen.dart   | 823 ++++++++++++-------------
 lib/screens/admin_user_form_screen.dart        | 540 ++++++++--------
 lib/utils/labels.dart                          |   8 +
 lib/view_models/admin_user_form_viewmodel.dart |  83 ++-
 lib/widgets/admin/admin_form_field.dart        |  75 ---
 lib/widgets/admin/admin_section_card.dart      |  44 +-
 test/admin_user_form_viewmodel_test.dart       | 203 ++++++
 test/ui_render_test.dart                       |  42 +-
```

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (43 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Se corrió sobre el árbol que se commiteó. Sobre los 7 `.dart` que quedan: `dart format --output=none
--set-exit-if-changed` → `Formatted 7 files (0 changed)`, código 0; `flutter analyze` → `No issues found!`. Formato y
análisis, igual que la línea base (0 y 0); pruebas, de 34 a 43.

## Criterio de aceptación

| Comprobación | Esperado | Resultado |
|---|---|---|
| Primera comprobación de archivos repintados, en las dos pantallas y en `admin_section_card.dart` | 0 | 0 |
| Segunda comprobación (espaciados), en los mismos tres | 0 | 0 |
| `grep -rnE 'AdminFormField\|dotColor' lib` | 0 | 0 |
| `grep -c "find.text(" test/ui_render_test.dart` | 0 | 0 (eran 13) |
| **E3:** `grep -c 'registerTourist' lib/view_models/admin_user_form_viewmodel.dart` | 0 | 0 |
| Compuerta | PASS; el plan dice 12 pruebas, E2 y E3 lo llevan a "las 34 de B2 más las de E" | PASS, 43 (34 + 9) |

De la "Verificación final" (con lo recalculado por E1, E2 y E3), todo lo que se puede medir antes de F da ya su cifra:

| Comprobación | Esperado | Resultado |
|---|---|---|
| `Color(0x`, `Color(` partido, `fontSize:`, `fontFamily:`, `circular(` en `lib/screens lib/widgets` | 0 | 0 |
| `Colors.` que no sea `Colors.transparent` | 0 | 0 |
| `FontWeight.` en `lib/screens lib/widgets` | 0 | 0 |
| Espaciados a mano | 0 (eran 192) | 0 |
| `0xFF13678A\|0xFF006875` en `lib` | 0 | 0 |
| `Montserrat\|Space Grotesk\|'Inter'\|monospace` en `lib pubspec.yaml` | 0 | 0 |
| `FontWeight.\w+` en `lib` | solo w400, w500, w700 y w800 | esos cuatro |
| Estilos de botón o de campo fuera de `lib/widgets/common/` | 0 | 0 |
| `grep -rl 'HoverZoomWrapper' lib` | 2 | 2 |
| `grep -rl 'CircularProgressIndicator' lib` | solo `app_button.dart` | solo `app_button.dart` |
| `BoxShadow\|LinearGradient\|ClipOval\|broken_image` | 0 | 0 |
| Iconos sin `_outlined` en `lib` | 0 | 0 |
| `Navigator.push*` en `lib` | 11, 2 y 6 | 11, 2 y 6 |
| `git diff --name-only 1b3a905 HEAD -- lib/view_models lib/abstractions` | los tres de E3 | `api_client.dart`, `admin_user_form_viewmodel.dart` y `register_viewmodel.dart` |
| `git diff --name-only 1b3a905 HEAD -- lib/services` | los dos de E2 | `catalog_service.dart` y `user_service.dart` |
| `git diff --stat 1b3a905 HEAD -- lib/models pubspec.lock tool` | sin salida | sin salida |
| `grep -c 'testWidgets(' test/ui_render_test.dart` | 9 | 9 |
| `DESTACADO\|Disponible Hoy\|Failed to load\|un sendero a la vez` en `lib test` | 0 | 0 |
| `flutter build web --no-web-resources-cdn --output <fuera del repositorio>` | termina bien | `✓ Built`, código 0 |
| Mensaje del commit contra el del plan con la viñeta de E3 (`diff`) | idéntico | idéntico, más la línea `Co-Authored-By` (decisión 10) |

Lo que las enmiendas piden no tocar: los once archivos del icono (E1, punto 4), sin cambios; la cadena de la casilla de
datos del registro sigue en `lib/widgets/auth/register_form.dart:167`, que no está en el commit (E3, punto 2); el botón
"Crear usuario" del tablero sigue en `admin_kanban_screen.dart:318` y abre el mismo formulario (E3). Entre `9e01eae` y
`c76096a` no cambia nada en `lib/models`, `lib/abstractions`, `lib/services`, `lib/theme`, `lib/main.dart`,
`lib/widgets/common` (ni `app_content.dart` ni `app_dropdown.dart`), `lib/widgets/auth`, `pubspec.yaml`, `pubspec.lock`,
`web/`, `android/`, los pipelines, `tool/` ni `assets/`.

## Pruebas: 43 (34 de antes, 9 nuevas; ninguna borrada; 3 editadas)
`git grep -cE "^\s*(test|testWidgets)\(" c76096a -- test`: 3 + 9 + 7 + 15 + 9.

**Nuevas, `test/admin_user_form_viewmodel_test.dart`** (el ViewModel es el real; se doblan `UserService` y
`SessionService` con los dobles generados que ya había en `ui_render_test.mocks.dart`: no se regeneró nada, porque
ninguna firma de servicio cambió):
1. `creates the account through the superadmin route with the chosen role`: las dos que pide E3 en una; `createAdminUser`
   una vez, con el cuerpo entero, y ninguna otra llamada al servicio.
2. `calls no service when whoever saves is not a superadmin`: la otra que pide E3; `verifyZeroInteractions` sobre el
   servicio (ni `createAdminUser` ni `registerTourist` ni nada).
3. `exposes the message of the API and stops loading when it rejects`: el fallo de la API.
4. `waits for the role before offering the creation form`.
5. `denies the creation form to an admin`.
6. `denies the creation form when there is no session left`: el borde (sin sesión guardada).
7. `tells the screen when the role is known`.
8. `offers the form to an admin without waiting for the role` (al editar).
9. `lets an admin update the account with what was typed`: "editar una cuenta no cambia" (E3).

**Editadas, `test/ui_render_test.dart`** (`15 27` en `--numstat`):
- **Prueba 7 (usuario):** deja sus cinco textos; busca `Key('user_form_cedula')`, `user_form_password`, `user_form_role`
  y `user_form_submit`.
- **Prueba 8 (crear paquete):** deja sus tres textos; busca `Key('package_form_upload')` y `package_form_submit`, y exige
  que no haya `Key('package_image_label_0')`.
- **Prueba 9 (editar paquete):** deja sus cinco textos; busca `package_image_label_0` y `_1` y los dos botones. Su
  comentario decía que el botón de subir no se pinta al editar; ahora dice lo que la prueba afirma.

**Que pueden fallar:** se rompieron cinco cosas a propósito y falló una prueba cada vez; después se restauró el código,
comprobado con `cmp`. Quitar la guarda de `saveUser` (`MissingStubError: 'createAdminUser'` en la 2); no esperar al rol
(`Expected: AdminUserFormAccess.checking  Actual: AdminUserFormAccess.granted` en la 4); invertir la condición del
selector de rol (`Found 0 widgets with key [<'user_form_role'>]`); esconder el botón de subir al editar (`Found 0 widgets
with key [<'package_form_upload'>]`); y pintar solo la portada (`Found 0 widgets with key [<'package_image_label_1'>]`).

**Checklist `flutter-test-sanitizer`:** dobles generados (1); se doblan los servicios y el ViewModel es el real (2); el
ViewModel se prueba sin widgets, por su estado público y las llamadas con sus argumentos (3); camino feliz, fallo de la
API y borde (4); buscan por `Key`, y el único texto afirmado es el mensaje de la API (6); sin esperas a ciegas (7); lo
repetido vive en tres ayudantes del archivo (8); los nombres dicen el caso (9); ninguna afirma solo "no lanza" (10). El
estándar 5 (el tema real en las pruebas de pantalla) sigue sin cumplirse por decisión del plan: va a FE-13 según E2.

## Evidencia añadida: tres pruebas desechables (71, 5 y 8 casos, todos en verde)
Fuera del repositorio. Montan las pantallas reales con el tema real (leído de `EcoturApp`) y dobles de los servicios.

### 1. Lo que cada pantalla hace (Android y Windows; 320, 375 × 800, 375 × 667, 700 y 1280 px)
Ninguna excepción en ningún caso (204 lecturas de `takeException`, todas nulas). Las medidas de Windows y de Android
son idénticas. Con la letra de prueba, que es un cuadrado por carácter.

- **Los avisos de los auditores, comprobados:**
  - `AppContent` en la barra inferior: mide el alto de su botón (`barAppContent=Size(375.0, 48.0)`, y lo mismo a 1280),
    la barra mide 80 px, y el primer campo y la flecha de volver reciben el toque (`cedulaHit=true backHit=true`,
    `nameHit=true backHit=true`) en los diez tamaños de las dos pantallas. Se resolvió como en el detalle: un `Column`
    con `MainAxisSize.min`. `app_content.dart` no se tocó.
  - `admin_section_card.dart` a 375 px con la letra de prueba: ya no desborda (el título parte en vez de salirse). El
    formulario anterior, montado al lado en la segunda prueba, sí lanza a 375 px (tres desbordes).
  - `AppDropdown` alcanzó sin tocarlo: `shownBefore(Turista)=1 options=[1, 1, 2]` y, tras elegir "Administrador", el
    cuerpo enviado lleva `role: admin`; en el paquete, `options=[1, 1, 2, 1]` y `category: agroturismo`.
- **Usuario, crear, superadministrador:** seis campos, el selector de rol y un solo botón relleno. Enviar vacío no llama
  a nada y pinta los mensajes (`requerido=5 min8=1`). Relleno, llama una vez a `createAdminUser` con `{cedula, first_name,
  last_name, phone, email, password, role, data_consent: true, is_active: true}` (las mismas claves que antes) y nunca a
  `registerTourist`; el rechazo de la API sale en el aviso flotante.
- **Usuario, crear, administrador (E3):** el aviso con sus dos textos literales (`title=1 text=1`), ningún campo, ninguna
  barra de envío (`fields=0 submit=0`), un botón relleno; el botón y la flecha vuelven (`after back: screen=0 open=1`);
  el servicio no recibe ninguna llamada (`verifyZeroInteractions`). A 375 px el aviso ocupa el ancho; desde 600, 480 px
  centrados.
- **Usuario, crear, mientras se lee el rol:** `skeleton=1 notice=0 fields=0 submit=0 spinners=0`; al resolverse como
  superadministrador, `skeleton=0 notice=0 fields=6 submit=1`. El aviso de E3 no llega a pintarse para quien sí puede.
- **Usuario, editar, administrador:** el formulario sale sin esperar al rol, con cuatro campos (sin cédula, contraseña
  ni rol) y sin aviso; envía `updateUser('100001', {first_name, last_name, phone, email})` y la pantalla se cierra.
- **Usuario, nombres y apellidos:** uno debajo de otro a 320 y a 375; en una fila a 700 (298 px cada uno) y a 1280 (532).
- **Paquete, crear:** el selector empieza en "Metalmecánico" (el valor de antes); enviar vacío pinta los mensajes; un
  formulario válido sin imágenes no llama a `createService` y sale "Debes seleccionar al menos una imagen…"; el precio
  se formatea (`price="85.000"`); "Cancelar" cierra la pantalla.
- **Paquete, editar con 2 y con 10 imágenes:** "Portada principal" en la primera y "Nueva, sin guardar" en una recién
  subida; la lista mide lo que sus filas (144 px con dos, a 1280) y como mucho 300 (con diez); quitar la portada deja
  como portada la siguiente; los dos controles de cada fila miden 48 × 48 y reciben el toque. "Actualizar" abre el
  diálogo (un botón relleno y uno de texto); "Cancelar" no llama a nada; "Sí, actualizar" llama una vez a
  `updateService(1, …)` con `category: recreacional` y las claves de antes (`name, description, category, base_price,
  max_capacity, image_urls, is_available`).
- **Paquete, subiendo imágenes** (con un selector de archivos de mentira): "Cargando…" con la única rueda de la
  pantalla; el botón de subir, "Cancelar" y el de enviar, apagados; en las filas que ya hay, quitar y mover apagados, y
  la fila no se desplaza (`nameX` igual antes y después). Al terminar: `uploadEnabled=true cancelEnabled=true
  submitEnabled=true spinners=0`.
- **Mientras dura el envío:** el botón queda apagado con su rueda y un segundo toque no llama otra vez (`called(1)`) en
  las dos pantallas.
- **Teclado de un teléfono** (simulado con 300 px, a 375 × 667 y a 320 × 568): ninguna excepción en ninguna de las dos.

### 2. Reordenar las imágenes, antes y después
El formulario de `9e01eae` y el de esta fase, lado a lado, con dedo y con ratón, a 375 y a 1280 px: arrastrar el asa de
la primera imagen 1,6 filas hacia abajo da el mismo orden en los ocho casos
(`before=[foto_0.jpg, foto_1.jpg, foto_2.jpg] after=[foto_1.jpg, foto_2.jpg, foto_0.jpg]`).

### 3. Las medidas con las fuentes reales
Carga los cinco `.ttf` de `assets/fonts/` con `FontLoader`. Los iconos siguen siendo cuadrados. A 320, 360, 375, 600,
900 y 1280 px; ninguna excepción.

| Qué | Medida |
|---|---|
| Campo y selector | 75 de alto (rótulo 19, hueco 8, campo 48), en todos los anchos |
| Título de la barra: "Nuevo usuario" · "Editar paquete" | 139,5 · 142,3 px: caben a 320 |
| Usuario, botón de enviar | A todo el ancho en teléfono (288 a 320, 343 a 375); desde 600 px, 178,7 × 48 a la derecha |
| Usuario, nombres y apellidos en fila | 248 cada uno a 600 px; 398 a 900; 532 a 1280 |
| "Rol del usuario (solo superadministrador)" | 261,8 px: una línea desde 360; **dos líneas a 320** |
| Aviso de E3 | El título parte en dos líneas en teléfono (279 px de hueco a 375) y cabe en una desde 600 (394,9 px); el aviso mide 156 de alto en teléfono y 108 desde 600 |
| Paquete, "Cancelar" y "Guardar/Actualizar" | Dos mitades de 136 × 48 a 320, 156 a 360 y 163,5 a 375, en una línea; desde 600 px, 118,5 y 154,9 de ancho, a la derecha |
| Paquete, fila de imagen | 72 de alto desde 360 px; el hueco para el nombre y su etiqueta mide 76 px a 320 (**"Portada principal" parte en dos líneas**), 116 a 360 y 131 a 375 |
| Paquete, campos a 1280 px | 1080 de ancho (la tarjeta, 1120) |
| Diálogo de confirmar | Botones en fila desde 375 px; **uno debajo de otro a 320 y a 360** (85,7 + 146,8 px no caben en el diálogo) |

**Límite de toda esta evidencia:** dice qué mide cada cosa, qué se llama y que nada desborda ni lanza; no dice cómo se
ve. Los estados salen de dobles, no de la API. Una foto de red siempre falla en una prueba: las miniaturas que se
montaron son el bloque gris.

## Textos que lee el usuario
**Nuevos:**
- `Solo un superadministrador puede crear cuentas` y `Un turista crea la suya desde el registro. Tú puedes editar las
  cuentas que ya existen.` (los dos literales de E3).
- `Volver`, como rótulo del botón de ese estado. El plan lo lista como texto de la flecha; aquí además es un botón
  (decisión 3).
- `Quitar imagen` y `Mover imagen` (los dos de la lista del plan, al dejar el ratón quieto o en un lector de pantalla).
- `Superadministrador`, `Administrador` y `Turista` (`roleLabel`), y `Agroturismo`, `Recreacional`, `Metalmecánico` y
  `Otro` en el selector de categoría (`categoryLabel`, que ya existía).

**Los que cambian, todos de la tabla de rótulos (filas "Paquete (E)", "Usuario (E)" y "Categorías"):** `Crear nuevo
paquete`, `Editar paquete`, `Datos del paquete`, `Capacidad y servicio`, `Precio e imágenes`, `Nombre del paquete`,
`Categoría`, `Descripción del paquete`, `Capacidad máxima de turistas`, `Precio base (COP)`, `Imágenes del paquete`,
`Portada principal`, `Nueva, sin guardar`, `Seleccionar imágenes`, `Cargando…`, `Cancelar`, `Guardar`, `Actualizar`,
`Confirmar actualización`, `Sí, actualizar`; `Nuevo usuario`, `Editar perfil`, `Información personal`, `Seguridad y
acceso`, `Cédula de ciudadanía`, `Nombres`, `Apellidos`, `Teléfono`, `Correo electrónico`, `Contraseña temporal`, `Rol
del usuario (solo superadministrador)`, `Crear cuenta`, `Actualizar datos` y `Cuenta de usuario creada con éxito`.

**Los que no están en la lista y no cambian:** las pistas de los campos (`Ej. 1005911792`, `Nombres`, `Apellidos`,
`3120000000`, `usuario@ecotur.com`, `Mínimo 8 caracteres, 1 mayúscula, 1 número`, `Ej. Ruta de la Cascada Prado`,
`Detalle exhaustivo de la experiencia...`, `Ej. 15`, `Ej. 85.000`), todos los mensajes de validación, `Cargada`, el
texto del diálogo, `Usuario actualizado exitosamente`, `¡Paquete creado exitosamente!` y `¡Paquete actualizado
exitosamente!`.

## Lo que David mira a mano (tras la fase F; aquí, lo de E)
`flutter run -d chrome`, a **375 px** y a **1280 px**. Necesita la API, una cuenta de superadministrador y una de
administrador, y un paquete con varias imágenes.

| Pantalla | Estado | A 375 px | A 1280 px |
|---|---|---|---|
| Usuario, crear | Superadministrador | Dos tarjetas ("Información personal", "Seguridad y acceso"), un campo por fila, también nombres y apellidos; abajo, una barra blanca con "Crear cuenta" naranja a todo el ancho | Nombres y apellidos en una fila; los demás campos, a todo el ancho de la tarjeta (1120 px); "Crear cuenta" a la derecha de la barra |
| Usuario, crear | Administrador (no super) | Barra "Nuevo usuario", el aviso azul claro con su título y su texto, y "Volver" naranja; ningún campo ni barra abajo | El aviso y el botón, 480 px centrados |
| Usuario, crear | Al abrir, un instante | Dos bloques grises antes del formulario o del aviso; con el administrador no debe verse el formulario, ni con el superadministrador el aviso | Igual |
| Usuario, crear | Enviar vacío | "Requerido" bajo cinco campos y "Mínimo 8 caracteres" bajo la contraseña | Igual |
| Usuario, crear | El selector de rol | Empieza en "Turista"; abre "Superadministrador · Administrador · Turista" | Igual |
| Usuario, crear | Enviando · rechazo · éxito | El botón se apaga con su rueda · aviso rojo abajo · aviso verde y vuelve al tablero | Igual |
| Usuario, editar | Con cualquiera de las dos cuentas | "Editar perfil"; sin cédula, contraseña ni rol; "Actualizar datos" | Igual, nombres y apellidos en fila |
| Paquete, crear | Vacío | Tres tarjetas; el selector en "Metalmecánico"; "Seleccionar imágenes" con borde; abajo "Cancelar" y "Guardar" en dos mitades; el último campo no queda tapado por la barra | Campos a todo el ancho de la tarjeta; los dos botones a la derecha de la barra |
| Paquete, crear | Enviar vacío · válido sin imágenes | Los mensajes bajo cada campo · aviso rojo "Debes seleccionar al menos una imagen…" | Igual |
| Paquete, crear | Subir una imagen | "Cargando…" con su rueda y los tres botones apagados; después, la fila con su miniatura, su nombre y "Portada principal" | Igual |
| Paquete, editar | Con varias imágenes | Cada imagen, una fila con borde: el asa, la miniatura, el nombre, su etiqueta y la papelera roja; la primera dice "Portada principal" en negrita | Igual, a todo el ancho |
| Paquete, editar | Mover y quitar | Arrastrar el asa cambia el orden y la portada; la papelera quita la fila | Igual, con el ratón; al dejarlo quieto salen "Mover imagen" y "Quitar imagen" |
| Paquete, editar | "Actualizar" | El diálogo "Confirmar actualización", con "Cancelar" de texto y "Sí, actualizar" naranja | Igual |

Puntos donde un defecto es más probable, porque dependen de lo que solo se ve:
1. **Tarjetas dentro de una tarjeta:** las filas de imagen son `AppCard` y viven dentro de la tarjeta "Precio e
   imágenes". Las dos cosas las dicta el plan; la skill lo lista entre lo que delata una interfaz genérica (Residual 1).
2. **Los campos a 1280 px miden 1080 px de ancho.** El plan manda la columna a 1120 px; un campo de una línea tan ancho
   puede verse estirado.
3. **La portada ya no lleva borde verde ni más grueso:** se distingue por su texto y por la negrita.
4. **Las miniaturas con fotos reales:** si el servidor de las fotos no deja leerlas desde el navegador, quedan en gris.
5. **La fila de imagen a 375 px:** al nombre le quedan 131 px; un nombre de archivo largo se corta (se ve entero al
   dejar el ratón quieto, y el texto se puede seleccionar, como antes).
6. **El diálogo a 360 px o menos:** los dos botones van uno debajo de otro.
7. **El formulario valida al salir de cada campo y al enviar,** ya no mientras se escribe (heredado de `AppTextField`,
   fase B2).
8. **Las pistas "Nombres" y "Apellidos"** repiten el rótulo que tienen encima (Residual 3).
9. **La barra de botones con el teclado de un teléfono abierto:** queda detrás del teclado; antes, en el paquete,
   flotaba sobre él (decisión 6).
10. **La barra superior de los dos formularios no lleva línea debajo,** como la del tablero y la de la auditoría.

## Decisiones que el plan no dictaba
Cada una vive en un solo sitio. Ninguna añade un valor fuera de la skill ni un paquete.

### Las de E3 (quién crea cuentas)
1. **Un tercer estado, "leyendo el rol", y vive en el ViewModel.** La pantalla crea su propio `SessionService`, que
   dice "turista" hasta que lee el token guardado. Sin esperar, un superadministrador vería primero el aviso "Solo un
   superadministrador puede crear cuentas" y después el formulario. `AdminUserFormViewModel` gana `access`
   (`checking`, `granted` o `denied`, el enumerado `AdminUserFormAccess`) y `loadRole()`, que lee la sesión y avisa;
   la pantalla pinta un estado por valor y ya no llama ella a `checkExistingSession`. Si no hay sesión o leerla falla,
   el rol cuenta como conocido: nadie es superadministrador y la pantalla no se queda esperando. `loadRole` no avisa si
   la pantalla ya se cerró (el mismo `_isDisposed` de `RegisterViewModel`). Tiene sus cuatro pruebas.
2. **`saveUser` sin ser superadministrador vuelve sin hacer nada y sin mensaje.** El plan dice "no llama a ningún
   servicio"; a ese camino no se llega desde la pantalla, que no pinta el formulario.
3. **El aviso de E3 va como el de la pantalla de contraseña:** `AppContent.form` (480 px), centrado en la página, con
   un `AppButton.primary` "Volver" debajo, y sin barra inferior. La flecha de la barra hace lo mismo.
4. **Al editar no se espera al rol:** editar no depende de él.
5. **El selector de rol conserva la condición de hoy** (`isSuperAdmin`, solo al crear), como manda el plan. Desde E3 el
   formulario de crear solo lo ve un superadministrador, así que la condición siempre se cumple cuando se evalúa.

### Las de las dos pantallas
**Comportamiento**
6. **La barra de botones es `bottomNavigationBar` en las dos.** En el paquete era un `bottomSheet` sobre el contenido,
   con 120 px en blanco al final para que no tapara el último campo. Ahora el contenido termina donde empieza la barra.
   Con el teclado de un teléfono, la barra queda detrás del teclado en vez de flotar sobre los campos.
7. **Mientras se suben imágenes, el asa de cada fila se apaga en vez de desaparecer,** para que la fila no se mueva.
   Antes desaparecía.
8. **La lista de imágenes mide lo que sus filas, hasta 300 px;** con más, se desplaza por dentro. Antes medía siempre
   300 px, también con una sola imagen.
9. **Los validadores son los de hoy, letra por letra:** pasan de estar escritos dentro del árbol de widgets a
   funciones privadas del mismo archivo. No se usó `lib/utils/validators.dart`: sus reglas y sus mensajes son los del
   registro (allí el teléfono es opcional y los nombres solo admiten letras), y el plan manda "los mismos validadores".
10. **Los teclados son los de hoy:** numérico en cédula, teléfono, capacidad y precio; de texto en los demás, también
    en la descripción de cuatro líneas (Enter no añade una línea, como antes).
11. **El rótulo es "Teléfono", no "Teléfono (opcional)"** como dice hoy el registro: aquí el validador lo exige.
12. **El diálogo se cierra con su propio contexto** y sale del tema (forma, color y letra); el texto de su cuerpo no
    cambia.

**Aspecto y composición**
13. **Botones de la barra:** en teléfono, a todo el ancho (usuario) o en dos mitades (paquete); desde 600 px, a la
    derecha y con el ancho de su texto.
14. **"Guardar" y "Actualizar" no llevan icono en teléfono** (sí desde 600 px, y "Crear cuenta" siempre). Medido con
    las fuentes reales: con el icono, "Actualizar" partía en dos líneas a 320 px y cabía por 1 px a 360.
15. **Nombres y apellidos en fila desde 600 px** (`ResponsiveHelper.isMobile`), no desde 900.
16. **La fila de imagen:** `AppCard` con 8 px de margen; asa de 48 px en `inkMuted`; miniatura de 48 px con el radio de
    tarjeta; nombre en `bodySmall` (en negrita si es la portada), seleccionable y con su texto al dejar el ratón
    quieto, como antes; etiqueta en `label`; papelera en `danger`, de 48 px. El cursor del ratón cambia sobre el asa.
17. **`AdminSectionCard`:** 20 px de margen interior, como tenía; conserva la línea bajo el título, con el color del
    tema; el título se anuncia como encabezado a un lector de pantalla.
18. **"Seleccionar imágenes" conserva su icono de nube;** mientras sube, lo cambia por la rueda de `AppButton`.
19. **Mientras se lee el rol,** dos bloques grises de 240 px (`AppSkeletonList`), sin barra inferior.
20. **Cinco `Key` que el plan no pide:** `user_form_superadmin_only`, `user_form_back`, `package_form_category`,
    `package_form_cancel` y `package_form_confirm`. Ninguna prueba del repositorio las usa.
21. **La estructura de la barra inferior está escrita en las dos pantallas** (unas quince líneas cada una, las mismas
    que en el detalle): sacarla a un widget pedía un archivo que no está en la lista.

**Pruebas**
22. **Nueve unitarias, no las dos que nombra E3:** las dos del plan, el fallo de la API y el borde que pide `AGENTS.md`
    §6, y las de la lógica que la decisión 1 añade.

## Lo que no se pudo comprobar
- Cómo se ve ninguna pantalla, en ningún ancho. Ningún agente la ve.
- **La API real:** `POST /usuarios/admin`, `PATCH` de usuario, `POST` y `PUT` de paquete y la subida de imágenes no se
  llamaron. Los cuerpos que se envían son los de antes, comparados clave por clave con dobles.
- **Elegir archivos de verdad:** el selector de archivos del navegador se sustituyó por uno de mentira.
- **Una miniatura que carga bien:** en las pruebas toda foto de red falla.
- En un navegador: arrastrar una fila con el ratón y con el dedo (en las pruebas el gesto es simulado), los textos
  "Mover imagen" y "Quitar imagen", el selector abierto, el foco con el tabulador y el teclado de un teléfono
  (simulado aquí).
- Cuánto dura de verdad el estado "leyendo el rol" en un navegador.
- Un lector de pantalla: las etiquetas están puestas; nadie las ha oído.
- Android: no se construyó ni se ejecutó. La web sí compila.

## Residuales y dudas
1. **Tarjetas dentro de una tarjeta** en "Precio e imágenes": el plan dicta las dos (`AdminSectionCard` sobre `AppCard`
   y "cada imagen es una `AppCard`"). Si al mirarlo no convence, la salida es una línea por fila en lugar de una
   tarjeta: una enmienda.
2. **Un administrador que toca "Crear usuario" llega a un aviso,** no a un formulario: es lo que E3 decide, y el botón
   se queda (David, 11:39).
3. **Las pistas "Nombres" y "Apellidos" repiten su rótulo.** No están en la lista de rótulos y no se tocaron. Quitarlas
   son dos líneas.
4. **Una categoría que no sea una de las cuatro** sigue rompiendo el formulario de editar en modo de depuración (el
   selector exige que su valor sea una de sus opciones). Ya era así con `value` (handoff de D, decisión 2).
5. **Los dos ViewModels avisan después de cerrarse su pantalla** si se vuelve atrás mientras dura el envío
   (`_handleResponse` en `admin_user_form_viewmodel.dart` y en `admin_create_package_viewmodel.dart`). Leído, no
   reproducido; es de antes y de la misma familia que el segundo opcional de la auditoría de C. E3 solo autoriza tocar
   `saveUser`. Destino propuesto: FE-19.
6. **`AppButton` cambia 4 px de ancho entre el icono y la rueda** (octavo opcional de la auditoría de D). En el
   formulario de usuario, desde 600 px, "Crear cuenta" se estrecha 4 px mientras envía (medido: de x = 932 a 936).
7. **El formulario valida al salir del campo y al enviar,** no en cada tecla (sexto opcional de la auditoría de B2).
8. **Mensajes que no están en la lista y siguen con otro tono:** "Requerido", "Falta mayúscula", "Usuario actualizado
   exitosamente" y los dos del paquete.
9. **`ReorderableListView.onReorder` quedará obsoleto** al subir Flutter a la 3.41 o más (lo sustituye
   `onReorderItem`, que no existe en la 3.38.9). Hoy el análisis no avisa.
10. **Las pruebas de pantalla siguen sin montar el tema de la aplicación** (va como nota a FE-13 según E2).
11. **Los siete archivos generados de `docs/CONTEXT.md` §6:** ninguno salió como modificado, tampoco tras el build web.
12. **`docs/backlog.md` no se tocó:** los residuales 3, 4, 5 y 9 quedan aquí para que la sesión Mentor les ponga
    destino.
