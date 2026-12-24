# Handoff — FE-12, fase B2: el registro rehecho, con los términos, y lo que dejó la parada de B

**Estado:** completada · **Commit:** `0298e28` · **Fecha:** 2026-12-24 · **Parada visual: sí** (no se sigue a la fase C
hasta que David y la sesión Mentor miren, y David confirme los textos nuevos)

## Arranque
- `git status --short`: sin salida. Rama `item/fe-12`. `current_target` en `Fase_B2`.
- `git fetch origin` terminó bien; `origin/develop` y el `merge-base` con `HEAD` son `1b3a905`, igual que `Base develop`.
- Compuerta antes de tocar nada: `COMPUERTA: PASS`, código 0; formato 0, análisis 0, pruebas 12. Igual que la línea base.
- Leídos: `AGENTS.md`, el plan entero con "Enmiendas aprobadas" (E1 y E2), `progress.json`, `gaps.md`, `handoff-B.md` y
  las skills `design-system` y `flutter-test-sanitizer`.
- APIs comprobadas en el SDK local (Flutter 3.38.9) y en Context7: `FormField.forceErrorText`,
  `FormFieldState.hasError` y `validate`, `Checkbox.isError` y `semanticLabel`,
  `CheckboxThemeData.materialTapTargetSize`, `AutofillGroup` y `AutofillHints`, y los cinco iconos nuevos en `_outlined`.
- El formato de `raw_field` se miró, solo lectura, en el backend local (`origin/develop` en `2353859`,
  `app/main.py`): es el último tramo de `loc`, el nombre del campo sin prefijo, como transcribe el plan.

## Qué se hizo (20 archivos; el tope de la fase es 25)

| Archivo | Qué cambia |
|---|---|
| `lib/abstractions/api_client.dart` | La respuesta de error gana `statusCode` y, en un 422 con `detalle`, `field` (`raw_field`). Lo que ya devolvía no cambia |
| `lib/services/user_service.dart` | `fetchTerms()` (`GET /usuarios/terminos`); `registerTourist` envía `accepted_terms_version`, y `phone` solo si no está vacío; el mensaje en inglés pasa a español |
| `lib/view_models/register_viewmodel.dart` | Reescrito: términos (cargando, listos, con error), las dos aceptaciones, validación, y el reparto de un rechazo de la API (campo, casilla o aviso) |
| `lib/utils/validators.dart` (nuevo) | Las reglas de los campos del inicio de sesión y del registro, y los cuatro requisitos de la contraseña, una vez |
| `lib/widgets/auth/register_form.dart` (nuevo) | El formulario del registro |
| `lib/widgets/auth/password_requirements.dart` (nuevo) | Los requisitos de la contraseña, que se van cumpliendo mientras se escribe |
| `lib/widgets/auth/consent_checkbox.dart` (nuevo) | Casilla con su frase, enlace opcional y mensaje de lo que falta |
| `lib/widgets/auth/terms_sheet.dart` (nuevo) | La hoja con el texto de los términos |
| `lib/widgets/auth/register_success.dart` (nuevo) | El estado "Revisa tu correo" |
| `lib/screens/auth_screen.dart` | Usa lo anterior; el selector queda fijo y solo cambia el formulario; logotipo más grande; en teléfono la foto se desplaza con la página |
| `lib/screens/splash_screen.dart` | Sin "Explorando Prado-Tolima, un sendero a la vez" |
| `lib/screens/password_screen.dart` | El aviso y su botón, centrados en la página |
| `lib/main.dart` | La casilla mide 48 px en toda plataforma (`materialTapTargetSize`), su borde depende del estado, estilo del texto de ayuda de un campo, y el comentario corregido |
| `lib/widgets/common/app_button.dart` | Ya no envuelve el botón en `HoverZoomWrapper` |
| `lib/widgets/common/app_text_field.dart` | Parámetros nuevos (ayuda, error externo, autocompletado, Enter, foco, `onChanged`) y cuándo valida |
| `lib/widgets/common/hover_zoom_wrapper.dart` | Pierde `enabled`, que ya nadie pasa; comentario al día |
| `test/register_viewmodel_test.dart` (nuevo) | 15 pruebas |
| `test/api_client_test.dart` (nuevo) y `test/api_client_test.mocks.dart` (generado) | 7 pruebas y el doble de `http.Client` |
| `test/ui_render_test.mocks.dart` (regenerado) | `MockUserService` con la forma nueva de `UserService` |

`git show --stat 0298e28`: `20 files changed, 2440 insertions(+), 463 deletions(-)`. `test/ui_render_test.dart` no se tocó.

## Compuerta al terminar (`dart tool/check.dart`, código de salida 0)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (34 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Se corrió sobre el árbol que se commiteó. Sobre los 20 archivos: `dart format --output=none --set-exit-if-changed` →
`Formatted 20 files (0 changed)`, código 0; `flutter analyze` → `No issues found!`, código 0. Formato y análisis, igual
que la línea base (0 y 0); pruebas, de 12 a 34. **Línea base de pruebas desde la fase C: 34.**

## Criterio de aceptación

| Comprobación | Esperado | Resultado |
|---|---|---|
| Primera comprobación de archivos repintados, en las tres pantallas y en `lib/widgets/auth/` | 0 | 0 |
| Segunda comprobación (espaciados), en los mismos | 0 | 0 |
| `grep -rn 'un sendero a la vez' lib` | 0 líneas | 0 |
| `grep -rn 'Unexpected network error during registration' lib` | 0 líneas | 0 |
| `grep -rn '/usuarios/terminos' lib/services \| wc -l` | 1 | 1 |
| `grep -c 'accepted_terms_version' lib/services/user_service.dart` | 1 o más | 1 |
| `grep -c 'HoverZoomWrapper' lib/widgets/common/app_button.dart` | 0 | 0 |
| La casilla, con `TargetPlatform.windows`, a 375 y a 1280 px | 48 × 48 | 48 × 48 las dos casillas, en los dos anchos (abajo) |
| `Navigator.push*` en `lib/` | 11, 2 y 6 | 11 `push`, 2 `pushAndRemoveUntil`, 6 `pushReplacement` |
| Compuerta | PASS, con las 12 de antes y las nuevas | PASS, 34 (12 + 22) |
| El handoff lista cada texto nuevo y cada mínimo del que se apartó | — | secciones "Textos" y "Mínimos" |

**La medida de la casilla.** Prueba desechable, fuera del repositorio, que lee el tema montando `EcoturApp` con
`debugDefaultTargetPlatformOverride` puesto antes y monta `AuthScreen` en el registro con ese tema. Salida literal:
```
[TargetPlatform.windows 375.0] themeTapTarget=MaterialTapTargetSize.shrinkWrap terms=Size(48.0, 48.0) data=Size(48.0, 48.0) submit=Size(343.0, 48.0) namesInRow=false firstNameWidth=343.0 link=Size(287.0, 48.0) tab=Size(170.5, 48.0)
[TargetPlatform.windows 1280.0] themeTapTarget=MaterialTapTargetSize.shrinkWrap terms=Size(48.0, 48.0) data=Size(48.0, 48.0) submit=Size(480.0, 48.0) namesInRow=true firstNameWidth=232.0 link=Size(313.5, 48.0) tab=Size(239.0, 48.0)
```
`themeTapTarget=…shrinkWrap` demuestra que la plataforma de escritorio estaba activa: es el valor con el que la casilla
medía 40 en la auditoría de B. Con Windows y Android, a 320, 375, 700 y 1280 px, las dos casillas miden 48 × 48 (ocho
casos). El enlace "términos y condiciones" mide 48 de alto.

De la "Verificación final" recalculada por E2, lo que ya se puede medir:

| Comprobación | Resultado |
|---|---|
| `git diff --name-only 1b3a905 HEAD -- lib/view_models lib/abstractions` | `api_client.dart` y `register_viewmodel.dart`, y ninguno más |
| `git diff --name-only 1b3a905 HEAD -- lib/services` | `user_service.dart` (el de `catalog_service.dart` es de C) |
| `git diff --stat 1b3a905 HEAD -- lib/models pubspec.lock tool` | sin salida |
| `grep -rl 'HoverZoomWrapper' lib \| wc -l` | 4: él, `app_card` y las dos pantallas de la fase D. Será 2 tras D |
| Iconos sin `_outlined` en los archivos de la fase | 0 |
| `CircularProgressIndicator` en los archivos de la fase | solo `app_button.dart` |
| `pubspec.yaml`, `web/`, `android/`, pipelines, `lib/models/` entre `7cc36e8` y `0298e28` | sin cambios |
| `flutter build web --no-web-resources-cdn --output <fuera del repositorio>` | `✓ Built`, código 0 |
| Mensaje del commit contra el del plan (`diff`) | idéntico, más la línea `Co-Authored-By` (decisión 10) |

## Pruebas: 34 (12 de antes, ninguna borrada ni editada; 22 nuevas)

**`test/register_viewmodel_test.dart` (15),** con `MockUserService` generado:
1. `exposes the text of the terms once they load`
2. `reports the failure and sends nothing when the terms do not load`
3. `treats terms that arrive without a version as a failure`
4. `asks again after a failure and not once they are loaded`
5. `sends the version of the loaded terms and leaves an empty phone out`
6. `sends the phone when the tourist gave one`
7. `calls nothing and says what is missing when only one of the two acceptances is marked`
8. `calls nothing while the two passwords are not the same`
9. `cannot be sent twice while the request is running`
10. `a 409 with new terms loads them again, unmarks the acceptance and sends the new version on the next attempt`
11. `a 409 with the same terms is told with the message of the API and keeps the acceptance`
12. `a 422 flags the input the API rejected until it is edited`
13. `a 422 about an acceptance is told under its checkbox`
14. `a rejection that names no input goes to the notice of the form, and editing any input takes it away`
15. `reset empties the form after a sign-up and keeps the terms`

**`test/api_client_test.dart` (7),** con un doble generado de `http.Client` puesto con `http.runWithClient`; `ApiClient`
y `UserService` son los reales. No hizo falta reestructurar el cliente HTTP:
1. `a 422 with "detalle" gives the message, the status code and the rejected input`
2. `a 409 with "detail" gives the message and the status code, and no input`
3. `an error whose body is not JSON still gives its status code`
4. `a 201 still gives only the decoded data`
5. `carries the accepted terms version and no phone when there is none` (el cuerpo JSON que sale hacia `/usuarios/registro`)
6. `carries the phone when there is one`
7. `asks for the terms on their public route`

Las tres últimas son de `UserService` y **no están en la lista de pruebas del plan**: el fallo que cierra FE-25 es,
literalmente, lo que viaja en ese cuerpo, y solo ahí se ve. Si sobran, se quitan sin tocar nada más.

**Que pueden fallar:** se rompieron cinco cosas a propósito (enviar el teléfono vacío desde el ViewModel y desde el
servicio, no desmarcar al cambiar la versión, no exigir las dos aceptaciones, no devolver `field`) y fallaron cinco
pruebas; después se restauró el código.

**Checklist `flutter-test-sanitizer`:** dobles generados y regenerados con `dart run build_runner build` (1); se dobla
el servicio o la red, no lo que se prueba (2); el ViewModel se prueba sin widgets (3); por cada camino feliz, un fallo
de la API y un borde (4); no hay pruebas de pantalla nuevas (5 y 6 no aplican); sin esperas a ciegas (7); la preparación
vive en ayudantes del archivo (8); los nombres dicen el caso (9); ninguna afirma solo "no lanza" (10). Un texto se afirma
solo cuando viene de la API.

**Efecto de regenerar los dobles:** `MockCatalogService` gana `uploadStagingImages`, que `CatalogService` ya tenía y el
doble commiteado no. El doble estaba atrasado; ahora tiene la forma real. Las 12 pruebas de antes pasan igual.

## Evidencia añadida: la prueba desechable (20 casos, todos en verde)
Fuera del repositorio. Monta las pantallas reales con el tema real y un `UserService` de mentira, a 320, 375, 700 y
1280 px de ancho por 800 de alto. En ningún estado hubo una excepción de desborde. Comprobó:
- **Términos:** cargando (bloque gris, botón deshabilitado), con error (mensaje y "Reintentar", botón deshabilitado) y
  cargados tras reintentar (2 peticiones).
- **Validación:** escribir "ana" en el correo no muestra error; al salir del campo, sí; al corregirlo, desaparece.
- **Enviar vacío:** los seis mensajes de campo y los dos de casilla a la vez, ninguna llamada al servicio, y el cursor
  en "Nombres", dentro de la ventana.
- **Teléfono:** vacío, pasa; "123", su mensaje.
- **Requisitos:** con "abc", uno cumplido y tres pendientes; con "Secreta123", los cuatro.
- **Contraseñas distintas:** "Las contraseñas no coinciden.", ninguna llamada, cursor en "Confirmar contraseña".
- **Términos:** el enlace abre la hoja (el 85 % del alto de la ventana como mucho; 640 de ancho y centrada a 1280), el texto se ve y
  la versión no; "Cerrar" la cierra y la casilla sigue sin marcar. La casilla se marca al tocarla; la de datos, también
  al tocar su frase.
- **422 con `field: cedula`:** el mensaje sale dentro del campo de la cédula, no en el aviso; el cursor va a ese campo;
  al editarlo, desaparece. Se envió `phone: null` y `version: borrador-1`.
- **400:** el aviso rojo queda 16 px encima del botón.
- **409 con versión nueva:** la casilla se desmarca, sale su mensaje, no hay aviso; el siguiente envío lleva `borrador-2`.
- **Enviando:** la rueda en el botón; un segundo toque no envía otra vez.
- **Registro correcto:** el bloque "Revisa tu correo" con la dirección, dentro de la ventana; el selector no está.
  "Ir a iniciar sesión" lleva al inicio de sesión con el correo ya escrito; al volver al registro, el formulario está
  vacío y los términos siguen cargados, sin otra petición.
- **Enter:** recorre los siete campos en orden (de "Contraseña" salta a "Confirmar contraseña", no al ojo) y en el último
  envía. En el inicio de sesión, Enter en la contraseña envía.
- **Autocompletado:** `givenName`, `familyName`, `telephoneNumberNational`, `email`, `newPassword` (dos); la cédula, sin pista.
- **Cédula:** pegar `1.234.567abc8901234` deja `1234567890`.
- **Selector:** su posición es la misma antes y después de cambiar de modo.
- **Botón base:** con el ratón encima no hay `AnimatedScale` y su rectángulo no cambia.
- **Contraseña:** el centro del bloque coincide con el centro de la página (428 y 428) en los cuatro anchos.
- **Bienvenida:** no hay texto con "sendero"; siguen la marca y "Cargando…"; pasa sola al inicio de sesión.

**Límite de esa evidencia:** la letra de prueba es un cuadrado por carácter, no hay fotos reales ni navegador. Dice qué
mide cada cosa y que nada desborda ni lanza; no dice cómo se ve.

## Textos nuevos que lee el usuario (David los confirma en la parada)

**Registro**

| Dónde | Texto | Antes |
|---|---|---|
| Subtítulo | La necesitas para reservar y pagar tu experiencia. (confirmado en E2) | Regístrate para empezar a explorar Prado-Tolima |
| Título de grupo | Tus datos | — |
| Título de grupo | Tu acceso | — |
| Rótulo | Teléfono (opcional) | Teléfono |
| Rótulo | Confirmar contraseña | — |
| Ejemplo dentro del campo, teléfono | 3001234567 | Ej. 3115673216 |
| Ejemplo dentro del campo, correo (también en el inicio de sesión) | nombre@correo.com | tu@gmail.com · correo@gmail.com |
| Ejemplos que se van | — | Ej. Juan · Ej. Pérez · Ej. 1234567901 · Crea una contraseña · "......" (inicio de sesión) |
| Ayuda bajo el correo | Ahí te enviaremos el enlace para activar tu cuenta. | — |
| Sobre los requisitos | Tu contraseña debe tener: | — |
| Requisitos | 8 caracteres o más · Una mayúscula · Una minúscula · Un número | eran errores al enviar |
| Solo lector de pantalla, tras cada requisito | cumplido · pendiente | — |
| Casilla de términos | Acepto los **términos y condiciones** (lo subrayado es el enlace) | — |
| Casilla de datos | Acepto la política de privacidad y el tratamiento de mis datos personales. | igual: no cambia |
| Términos con error | No pudimos cargar los términos y condiciones. Sin ellos no puedes crear tu cuenta. | — |
| Hoja, título | Términos y condiciones | — |
| Hoja, botón de cerrar (al dejar el ratón quieto) | Cerrar (está en la lista del plan) | — |
| Bajo el botón | ¿Ya tienes cuenta? Inicia sesión | — |
| Falta la casilla de términos | Acepta los términos y condiciones para crear tu cuenta. | — |
| Falta la casilla de datos | Autoriza el tratamiento de tus datos personales para crear tu cuenta. | Debes aceptar el tratamiento de datos para continuar. |
| Tras un 409 con versión nueva | Los términos y condiciones cambiaron. Léelos y acéptalos de nuevo para crear tu cuenta. | — |
| La API rechaza sin mensaje | No pudimos crear tu cuenta. Inténtalo de nuevo. | — |
| `user_service.dart`, si falla el envío | No pudimos crear tu cuenta. Revisa tu conexión e inténtalo de nuevo. | Unexpected network error during registration. |

**Registro correcto** (sustituye al aviso flotante "¡Cuenta creada! Revisa tu correo electrónico e inicia sesión.")

| Pieza | Texto |
|---|---|
| Título | Revisa tu correo |
| Texto | Te enviamos un enlace a **correo@ejemplo.com**. Ábrelo para activar tu cuenta y después inicia sesión. |
| Nota | Si no lo encuentras, revisa la carpeta de correo no deseado. |
| Botón | Ir a iniciar sesión |

**Mensajes de validación** (los del correo y la contraseña salen también en el inicio de sesión)

| Campo | Texto | Antes |
|---|---|---|
| Nombres, vacío | Escribe tus nombres. | Requerido |
| Apellidos, vacío | Escribe tus apellidos. | Requerido |
| Nombres o apellidos | Escribe al menos 2 letras. · Usa 65 letras como máximo. · Usa solo letras, con un espacio entre palabras. | Mínimo 2 letras · — · Solo letras |
| Cédula | Escribe tu número de cédula. · La cédula tiene entre 6 y 10 dígitos, sin puntos. | Requerido · Solo numérico (6 a 10 dígitos) |
| Teléfono | Escribe un celular de 10 dígitos que empiece por 3. | Requerido · Debe iniciar con 3 y tener 10 dígitos |
| Correo | Escribe tu correo electrónico. · Este correo no parece válido. Revísalo. | Requerido · Correo inválido |
| Contraseña nueva | Crea una contraseña. · A tu contraseña le falta cumplir los requisitos. | Mínimo 8 caracteres · Debe tener al menos una mayúscula · … una minúscula · … un número |
| Confirmar contraseña | Escribe otra vez tu contraseña. · Las contraseñas no coinciden. | — |
| Contraseña del inicio de sesión | Escribe tu contraseña. | Requerido |

**Bienvenida:** se va "Explorando Prado-Tolima, un sendero a la vez". **Contraseña:** ningún texto cambia.

## Mínimos de los que me aparté, y por qué
1. **"Nombres y apellidos, en una fila desde 600 px"** (mínimo 2). Van en una fila cuando el formulario mide 400 px o
   más, que ocurre con la ventana desde unos 900 px. Entre 600 y 900 px el formulario ocupa media ventana menos los
   márgenes (252 a 400 px) y cada campo, con su icono, mediría entre 118 y 192 px: un nombre no cabe. Medido: a 700 px,
   uno debajo de otro, de 302 px; a 1280 px, en fila, de 232 px cada uno.
2. **"Un 422 se pinta en el campo que lo causó"** (mínimo 7). Se pinta el primero de la lista `detalle`, no todos: el
   cliente HTTP ya devolvía solo el primero y el límite de la fase es que "solo gana datos". Si la API rechaza dos
   campos, el segundo sale en el intento siguiente. Las reglas del cliente son las de la API, así que un 422 de formato
   debería ser raro.
3. **"Autocompletado del navegador en cada campo"** (mínimo 8). La cédula no lleva pista: no existe una estándar para un
   documento de identidad. El navegador le sigue ofreciendo lo escrito antes en ese campo.

Los demás mínimos están cumplidos como dicen. Dos aclaraciones de cómo: "sin las dos marcadas no se envía" no
deshabilita el botón (un botón apagado no dice qué falta): al tocarlo, cada casilla sin marcar dice lo suyo y no se
llama al servicio; el botón solo se deshabilita mientras los términos cargan o fallaron, y ahí el porqué está escrito
justo encima.

## Decisiones que el plan no dictaba
Cada una vive en un solo sitio. Ninguna añade un valor fuera de la skill ni un paquete.

**Comportamiento**
1. **Cuándo se queja un campo** (`AppTextField`; la fase B decía "valida al escribir"). Ya no mientras se escribe por
   primera vez: al salir del campo con algo escrito y al enviar; y, si ya muestra un mensaje, en cada tecla, para que se
   quite en cuanto el valor es correcto. Antes, además, el formulario entero validaba al primer carácter: escribir el
   nombre ponía en rojo todos los campos vacíos (leído en `widgets/form.dart` del SDK, `AutovalidateMode.onUserInteraction`
   en el `Form`; nadie lo vio). Afecta también al inicio de sesión y a lo que C, D y E monten con él.
2. **Al enviar con algo mal, el cursor va al primer campo que hay que corregir,** y la página se desplaza hasta él.
   Igual cuando lo rechaza la API.
3. **Las reglas viven en `lib/utils/validators.dart`** y el ViewModel valida con ellas antes de enviar (no confía en
   que la pantalla lo haya hecho). Más estrictas que antes: nombres de 65 letras como mucho; cédula y teléfono solo
   admiten dígitos al teclear o pegar, hasta 10; el teléfono, si se da, sigue siendo `^3\d{9}$`. La expresión del correo
   y las de la contraseña no cambian.
4. **La contraseña se mide sin los espacios de los extremos,** porque así se envía (ya se enviaba recortada) y así la
   compara el inicio de sesión.
5. **Tras el registro, "Ir a iniciar sesión" deja el correo escrito** en el inicio de sesión y vacía el formulario del
   registro. Los términos siguen cargados.
6. **Un 409 cuya recarga de términos falla:** se muestra el mensaje de la API junto al botón y el sitio de los términos
   pasa a su estado de error con "Reintentar".
7. **Al editar cualquier campo se quita el aviso del intento anterior;** el mensaje de un campo, al editar ese campo.
8. **Enter en la contraseña del inicio de sesión no envía dos veces** mientras dura la petición.
9. **Si una petición termina con la pantalla ya cerrada, el ViewModel no avisa a nadie** (evita un error al iniciar
   sesión mientras cargan los términos).

**Aspecto y composición**
10. **El selector "Iniciar sesión · Registro" queda fijo** y solo se cruza el formulario de debajo. Antes cada
    formulario pintaba el suyo y se desvanecían juntos. En "Revisa tu correo" no se pinta: la única salida es su botón.
11. **Desde 600 px el bloque cuelga del 8 % del alto de la ventana** en vez de ir centrado: centrado, al pasar del
    formulario corto al largo el logotipo y el selector saltaban, y la píldora recién pulsada se iba de debajo del ratón.
12. **Logotipo:** 112 px de alto desde 600 px y 96 en teléfono (antes 96 en los dos). Con el archivo ya recortado, el
    dibujo ocupa toda esa caja. Entre el logotipo y el selector, 32 px; dentro del formulario, 24 entre grupos y 16
    entre campos.
13. **En teléfono la foto se desplaza con la página.** Antes quedaba fija y el formulario se desplazaba en los tres
    cuartos de abajo: con siete campos, o con el teclado abierto, quedaba una franja estrecha.
14. **Dos grupos con título** ("Tus datos", "Tu acceso"), en `h3`.
15. **Los términos se abren en una hoja inferior,** de 85 % del alto como mucho; se cierra con su botón (probado) y,
    por lo que Material hace por defecto, tocando fuera o arrastrando (sin probar). Cada párrafo del texto va separado.
    No tiene botón de aceptar: aceptar es marcar la casilla.
16. **La casilla:** su borde es `danger` si falta la aceptación, `info` si está marcada y `inkMuted` si no (antes,
    `inkMuted` siempre, también alrededor del relleno azul). Vive en el tema.
17. **Los campos conservan su icono,** como en el inicio de sesión que David ya vio.
18. **`HoverZoomWrapper` pierde `enabled`:** solo lo pasaba el botón.
19. **Contraseña:** el mismo aviso y el mismo botón, centrados en vertical. No se añadió nada.

**Técnicas**
20. **`acceptedTermsVersion` y `phone` son parámetros opcionales de `registerTourist`.** No pueden ser obligatorios:
    `lib/view_models/admin_user_form_viewmodel.dart` llama al mismo método y no es de esta fase (ver residual 1).
21. **`fetchTerms()` devuelve el mapa del cliente HTTP** y el ViewModel comprueba que traiga `version` y `text`. Un
    modelo en `lib/models/` sería más limpio, pero la fase lo excluye.
22. **`accepted_terms_version` se escribe con `?`** (`'accepted_terms_version': ?acceptedTermsVersion`): lo exige la
    regla `use_null_aware_elements` del análisis. Significa "esta clave solo va si el valor no es nulo".

## Lo que David mira a mano (parada visual)
`flutter run -d chrome`, a **375 px** y a **1280 px**. Las otras nueve pantallas se ven a medias: no se juzgan. El
registro necesita la API en marcha con BE-74 para los estados de términos cargados, 409, 422 y registro correcto.

| Pantalla | Estado | A 375 px | A 1280 px |
|---|---|---|---|
| Bienvenida | Única | Anillo, marca y barra, sin la frase; que no quede un hueco raro donde estaba | Igual, centrado |
| Inicio de sesión | Reposo | Foto arriba, hoja con el logotipo (más grande que en B); al desplazar, la foto sube con la página | Foto a la izquierda; a la derecha el bloque empieza cerca de arriba, no centrado: mirar si con la ventana alta queda descompensado |
| Inicio de sesión | Enviar vacío; clave errónea; enviando | Mensajes nuevos bajo los campos; aviso rojo abajo; rueda | Igual; Enter en la contraseña envía |
| Inicio de sesión ↔ Registro | Cambiar de pestaña | El selector no se mueve; solo cambia lo de debajo | Igual, y el logotipo no salta |
| Registro | Términos cargando | Bloque gris donde irá la casilla; "Crear mi cuenta" apagado | Igual |
| Registro | Términos con error (API apagada) | Mensaje y "Reintentar" en ese sitio; botón apagado | Igual |
| Registro | Términos cargados | Dos casillas; el enlace azul subrayado abre la hoja; cerrarla no marca nada | La hoja sale abajo, centrada, de 640 px: mirar si en escritorio convence o pide un diálogo |
| Registro | Escribiendo | Nombres y apellidos uno debajo de otro; el teclado de números en cédula y teléfono; los requisitos pasan de círculo a marca verde | Nombres y apellidos en una fila; Enter pasa de campo en campo |
| Registro | Contraseñas que no coinciden | Mensaje bajo "Confirmar contraseña" al salir del campo o al enviar | Igual |
| Registro | Enviar con casillas sin marcar | Mensaje rojo bajo cada casilla y borde rojo | Igual |
| Registro | Rechazo de la API | Correo ya registrado (400): aviso rojo sobre el botón. Un 422 es difícil de provocar: el cliente valida antes | Igual |
| Registro | Registro correcto | "Revisa tu correo" con la dirección en negrita, bajo el logotipo; el botón lleva al inicio de sesión con el correo puesto | Igual |
| Contraseña | Única | Aviso y botón en mitad de la página | Columna de 480 px, centrada también en vertical |

Además: que **ningún botón crezca** al pasar el ratón (sí cambia de tono), que el navegador **ofrezca autocompletar**
nombre, correo y contraseña y **guardar la contraseña** al terminar, y, con el teclado abierto en un teléfono, que se
llegue al botón.

Puntos donde un defecto es más probable, porque dependen de lo que solo se ve:
1. **La casilla no está alineada con el borde de los campos:** su cuadro visible queda unos 15 px hacia dentro, porque
   va centrado en sus 48 px de toque. Es lo habitual en Material; si molesta, hay que decidir cómo.
2. **La hoja de términos en escritorio.**
3. **El bloque del inicio de sesión a 1280 px en una ventana alta** (decisión 11).
4. **Los cuatro requisitos:** en qué línea parte cada uno a 375 px con la letra real.
5. **El largo de los mensajes nuevos** bajo los campos, a 375 px.

## Lo que no se pudo comprobar
- Cómo se ve ninguna pantalla, en ningún ancho. Ningún agente la ve.
- **La API real:** no se llamó a `GET /usuarios/terminos` ni a `POST /usuarios/registro`. El 201, el 409, el 422 y el
  400 se probaron con dobles que tienen la forma que transcribe el plan.
- En un navegador: el autocompletado, la oferta de guardar la contraseña, Enter (en las pruebas se envía la acción del
  teclado, no la tecla), el cambio de tono del botón con el ratón y el foco con el tabulador.
- Las fuentes reales: anchos, y dónde parte cada texto.
- Un lector de pantalla: las etiquetas están puestas; nadie las ha oído.
- Android: no se construyó ni se ejecutó. La web sí compila (`flutter build web`).

## Residuales y dudas
1. **Un administrador que no es superadministrador ya no puede crear usuarios, y esta fase no lo arregla.**
   `admin_user_form_viewmodel.dart:96` usa `registerTourist` (el registro público) sin versión de términos; según el
   contrato, desde BE-74 la API responde 422 (leído, no ejecutado). Ya era así antes de esta fase. No es de B2 (el plan excluye "los demás ViewModels") y arreglarlo
   pide decidir qué acepta un administrador en nombre de otro. Destino propuesto: fila nueva, alta, o la fase E, que
   repinta ese formulario. Efecto lateral de B2 en esa ruta: un teléfono vacío ya no viaja como `""`.
2. **El mensaje de red del cliente HTTP está de usted** ("Falla de conexión a la red. Verifique su internet.") y puede
   salir en el aviso del registro. El límite de la fase no dejaba tocarlo. Destino propuesto: FE-01.
3. **La expresión del correo rechaza direcciones válidas** (con `+`, o con un dominio de más de cuatro letras, como
   `.travel`). Es la de antes: el límite era "al menos tan estrictas". Destino propuesto: fila nueva, baja.
4. **"Una mayúscula" no cuenta la Ñ ni las vocales con tilde** (`[A-Z]`). Es la regla de antes; cuál aplica la API no
   está en el contrato transcrito.
5. **La casilla de datos dice "política de privacidad"** y el cliente no enseña ninguna. El texto ya existía y el plan
   lo conserva; lo decide David.
6. **"Ábrelo para activar tu cuenta"** sale de lo que dice la pantalla de verificación ("Estás a un paso de activar tu
   cuenta"). El contrato transcrito dice que hay un enlace, no qué hace: si no activa nada, el texto se corrige.
7. **El registro no tiene prueba de pantalla en el repositorio.** El plan pide las del ViewModel y las del cliente HTTP,
   y `AGENTS.md` §6 lista dónde va una de pantalla (reservar, pagar, el inicio de sesión al reservar, la sesión vencida).
   Si David quiere una, la prueba desechable sirve de base.
8. **Las pruebas de pantalla siguen sin montar el tema de la aplicación** (opcional de la auditoría de B; va como nota a
   FE-13 según E2). No se tocó.
9. **Los siete archivos generados de `docs/CONTEXT.md` §6:** ninguno salió como modificado.
10. **`docs/backlog.md` no se tocó:** los residuales 1 a 4 quedan aquí para que la sesión Mentor les ponga fila.
