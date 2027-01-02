# Handoff — FE-29, fase I9: recuperar la contraseña, y dos arreglos de la parada de I8

**Estado: COMPLETA, en dos commits.** Fecha: 2027-01-02. Rama `item/fe-29`. La fase es la Enmienda 20 del plan; el ADR es el 0014.
- `7e8443f` (`feat(auth): let whoever forgot their password set a new one`).
- `4d9253a` (`fix(ui): say when the client takes long to open, and which bookings count`).

`current_target` pasa a `Fase_J`. **Parada visual: SÍ, pendiente de David, antes de J.**

## Arranque
- `git status --short`, limpio. `git fetch origin` terminó bien. `Base develop`, `origin/develop` y el `merge-base`: `9e0912d` los tres.
- Compuerta antes de tocar nada: formato 0, análisis 0, 495 pruebas; 95 `testWidgets`. Es la línea base que da la enmienda.
- Contrato leído en el clon local del backend (`origin/develop`, `92502db`, sin refrescar): bloque 13, `app/schemas/user.py` y las dos rutas. Coincide con el punto 1.
- Context7 no conectó. Ningún paquete nuevo.

## Archivos (18, los previstos)
`git show --stat 7e8443f`:
```
 ...-enlace-del-correo-y-sus-espacios-no-cuentan.md |  30 ++
 lib/app_router.dart                                |  65 ++++-
 lib/screens/auth_screen.dart                       |   8 +-
 lib/screens/new_password_screen.dart               | 307 ++++++++++++++++++++
 lib/screens/password_screen.dart                   |  86 ++++--
 lib/services/auth_service.dart                     |  41 +++
 lib/theme/app_theme.dart                           |   3 +-
 lib/view_models/login_viewmodel.dart               |   3 +
 lib/view_models/password_reset_viewmodel.dart      | 192 +++++++++++++
 lib/widgets/auth/email_link_form.dart              | 183 ++++++++++++
 lib/widgets/auth/resend_verification_form.dart     | 139 ++-------
 test/app_router_test.dart                          |  29 ++
 test/auth_flow_test.dart                           | 260 ++++++++++++++++-
 test/login_viewmodel_test.dart                     |  14 +
 test/password_reset_viewmodel_test.dart            | 314 +++++++++++++++++++++
 test/ui_render_test.mocks.dart                     |  26 ++
 web/index.html                                     |   6 +
 17 files changed, 1549 insertions(+), 157 deletions(-)
```
`git show --stat 4d9253a`:
```
 lib/screens/profile_screen.dart |  5 +++--
 test/auth_flow_test.dart        | 41 +++++++++++++++++++++++++++++++++
 web/index.html                  | 50 ++++++++++++++++++++++++++++++++++++-----
 3 files changed, 88 insertions(+), 8 deletions(-)
```

## Compuerta al terminar (`dart tool/check.dart`, con el código de `4d9253a`)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (525 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Con el código del primer commit: PASS, 523 pruebas. Sobre los 16 archivos `.dart` tocados: `dart format`, "0 changed"; `flutter analyze`, "No issues found!".

## Criterio de aceptación (salida real)
| Comprobación | Esperado | Salida |
|---|---|---|
| `contrasena` en `lib/services` | 2 | 2 |
| `_apiClient\.` en `lib/services` | 35 | 35 |
| `no-referrer` en `web/index.html` | 1 | 1 |
| `pagadas o por pagar` en `lib` | 1 | 1 |
| ADR 0001 a 0013, `pubspec.yaml` y `pubspec.lock` | sin cambios | solo aparece el 0014 |
| Comprobación de interfaz sobre las líneas añadidas en `lib/screens/` y `lib/widgets/` | 0 | 0 |
| Capas (dos `grep` del auditor) | 0 | 0 y 0 |
| Pruebas; `testWidgets` | 510 y 99 como mínimo | 525; 106 |

## Qué prueba cubre cada criterio
| Criterio | Prueba |
|---|---|
| 2 (a), (b) | `auth_flow_test.dart`, grupo "recovering a password" |
| 2 (c) a (h) | `auth_flow_test.dart`, grupo "the page that sets a new password"; la guarda, en `app_router_test.dart` |
| 2 (i) | `login_viewmodel_test.dart` y `password_reset_viewmodel_test.dart` |
| 2 (j) | sin prueba automática, como dice la enmienda; comprobado en un navegador (abajo) |
| 3 (a) | sin prueba automática; comprobado en un navegador (abajo) |
| 3 (b), y la de las reservas que no se pueden leer | `auth_flow_test.dart`, grupo "deleting the account" |

## Comprobado aparte
- **Chrome sin ventana, con la compilación web y una API simulada en este equipo.** No es el backend ni un correo de verdad, y no reemplaza la parada visual.
  - Las dos páginas abren a 375 y a 1280 px. Sin token, la dirección pasa a `/recuperar-contrasena`.
  - A 375 px: el 422 más largo del backend sale entero, en tres líneas, con el cursor en su campo; el 400 deja solo el formulario para pedir otro; tras el 200, "Iniciar sesión" deja la dirección en `/#/ingresar`.
  - Las peticiones que registró la API, 6 `GET` y 4 `POST`, llegaron con `Origin` y sin `Referer`. La contraseña escrita con espacios llegó sin ellos.
  - Con `main.dart.js` retenido 40 s: a los 27 s no hay aviso, a los 32 sí, y a los 49 la aplicación está abierta. "Reintentar" recarga la página.
- **14 roturas hechas a propósito** en el código del primer commit, una por vez y deshechas: las 14 ponen en rojo alguna prueba.

## Lo que la enmienda no dictaba
- **Otro rechazo que no sea 400, `token` ni `new_password`** se trata como un fallo que se puede reintentar: no ofrece otro enlace.
- **La contraseña rechazada se recuerda en el ViewModel:** si se vuelve a escribir la misma, su campo repite el motivo y no se envía.
- **Si la página se cierra antes de que llegue el 200,** la sesión del aparato se cierra igual.
- **El botón "Volver al inicio de sesión" ya no está** en `/recuperar-contrasena`: no sale en la tabla de textos. Queda la flecha.
- **El aviso de los 30 segundos** lleva un botón blanco con borde, como "Reintentar" en el resto del cliente.
- "¿Olvidaste tu contraseña?" gana una clave, `login_forgot_password`, para las pruebas.

## Lo que David tiene que mirar (parada visual, punto 9 de la enmienda)
En su equipo con su backend y un correo de verdad, a 1280 y a 375 px:

| Qué hacer | Qué mirar |
|---|---|
| En iniciar sesión, escribir el correo y tocar "¿Olvidaste tu contraseña?" | El correo ya está puesto y no sale en la dirección; "Enviar enlace" muestra el mensaje y el formulario se queda |
| Abrir el enlace del correo y cambiar la contraseña | Solo el logo en la barra; las reglas se marcan; el mensaje y "Iniciar sesión"; se entra con la nueva |
| Abrir el mismo enlace otra vez y enviar | El motivo, y el formulario para pedir otro |
| Abrir un enlace con la sesión abierta | Al cambiarla, la sesión queda cerrada y no sale "Tu sesión terminó" |
| Enviar con el backend detenido | El motivo sobre el botón, lo escrito sigue ahí, y se puede reintentar |
| Una contraseña de más de 72 caracteres | El mensaje entero bajo su campo |
| La pantalla del logo con la red muy lenta (herramientas de desarrollo) | El aviso a los 30 segundos y "Reintentar" |
| Eliminar la cuenta con varias reservas | "Tienes reservas activas, pagadas o por pagar…" |
| Pedir otro enlace de verificación, desde iniciar sesión | Igual que antes: ahora usa el formulario compartido |
| **Pagar una reserva hasta Wompi y volver** | Que siga igual con `no-referrer`: aquí no se pudo probar |

## Residuales
1. **Si la API cambió la contraseña y su respuesta se perdió,** el reintento recibe un 400 y la página ofrece otro enlace, aunque la contraseña nueva ya sirve.
2. **Una copia del cliente que el navegador ya tenía guardada** puede abrirse una vez más tras publicar: pasó en la prueba de los 30 segundos, al reutilizar el perfil de Chrome. No lo cambia esta fase.
3. **`(backlog FE-34)`:** `verification_screen.dart` conserva sus 40 px de más; no es de esta fase.

## Qué no pude comprobar
Nada contra el backend, con un correo de verdad, con Wompi ni en Android.

## Para seguir
Línea base de lo que venga: formato 0, análisis 0, 525 pruebas, 106 `testWidgets`. J, K y L no se corren hasta que David mire esta parada.
