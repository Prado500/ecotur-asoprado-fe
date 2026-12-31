# Handoff — FE-29, fase I8: el turista cancela su reserva, y los textos legales en el pie

**Estado: COMPLETA, en dos commits.** Fecha: 2026-12-31. Rama `item/fe-29`. La fase es la Enmienda 19 del plan; el ADR es el 0013.
- `2c5ba35` (`feat(reservations): let a tourist cancel a reservation`).
- `72ba1b2` (`feat(legal): link the terms and the data policy from the foot`).

`current_target` pasa a `Fase_J`. **Parada visual: SÍ, pendiente de David, antes de J.** **Este agente no vio estas pantallas en un navegador, ni pagó, ni llamó a
un backend.**

## Arranque
- `git status --short`, limpio. `git fetch origin` terminó bien. `Base develop`, `origin/develop` y el `merge-base`: `9e0912d` los tres.
- Compuerta antes de tocar nada: formato 0, análisis 0, 474 pruebas; 89 `testWidgets`. Es la línea base que da la enmienda.

## Leído, y no leído
- **Leído:** `AGENTS.md`; del plan, la Enmienda 19 entera, el principio de las fases y la verificación final; `progress.json`; `handoff-I7.md`; el final de
  `gaps.md`; las dos skills; y los bloques 4 y 12 de `docs/para-el-cliente.md` y `app/schemas/reservation_detail.py` en el clon local del backend
  (`origin/develop`, `92502db`, sin refrescar). El contrato coincide con el punto 1 de la enmienda.
- **No leído:** las demás fases y enmiendas, los demás ADR y la bitácora.
- Context7 no conectó. Ningún paquete nuevo.

## Archivos (23, los previstos)
`git show --stat --format= 2c5ba35`:
```
 ...sde-su-reserva-y-antes-de-eliminar-su-cuenta.md |  31 ++
 lib/app_router.dart                                |   3 +-
 lib/models/reservation_model.dart                  |  36 ++-
 lib/screens/profile_screen.dart                    | 108 ++++++-
 lib/screens/reservation_detail_screen.dart         |  30 +-
 lib/services/reservation_service.dart              |  24 +-
 lib/utils/date_formatter.dart                      |  12 +
 lib/view_models/profile_viewmodel.dart             |  49 ++-
 lib/view_models/reservation_detail_viewmodel.dart  | 149 ++++++++-
 lib/widgets/reservations/cancel_section.dart       | 250 +++++++++++++++
 test/auth_flow_test.dart                           |  77 ++++-
 test/booking_flow_test.dart                        |  70 ++++-
 test/models_test.dart                              |  39 +++
 test/profile_viewmodel_test.dart                   |  53 +++-
 test/reservation_detail_viewmodel_test.dart        | 350 +++++++++++++++++++++
 test/ui_render_test.mocks.dart                     |  16 +
 16 files changed, 1260 insertions(+), 37 deletions(-)
```
`git show --stat --format= 72ba1b2`:
```
 lib/app_router.dart                       |  1 +
 lib/screens/catalog_screen.dart           |  6 +++
 lib/view_models/legal_text_viewmodel.dart | 86 +++++++++++++++++++++++++++++
 lib/widgets/auth/register_form.dart       |  5 +-
 lib/widgets/auth/terms_sheet.dart         | 66 +++++++++++++++--------
 lib/widgets/common/app_footer.dart        | 32 ++++++++---
 lib/widgets/common/app_shell.dart         | 17 +++++-
 lib/widgets/common/legal_text_sheet.dart  | 90 +++++++++++++++++++++++++++++++
 test/auth_flow_test.dart                  | 60 +++++++++++++++++++++
 test/booking_flow_test.dart               |  4 +-
 10 files changed, 335 insertions(+), 32 deletions(-)
```

## Compuerta al terminar (`dart tool/check.dart`, con el código de `72ba1b2`)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (495 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Con el código del primer commit, salvo la redacción de un comentario que se arregló después: PASS, 494 pruebas. Sobre los 22 archivos `.dart`: `dart format`,
"0 changed"; `flutter analyze`, "No issues found!".

## Criterio de aceptación (salida real)
| Comprobación | Esperado | Salida |
|---|---|---|
| `/cancelar` en `lib` | 1 | 1 |
| `refund_if_cancelled` en `lib` | 1 | 1 |
| `_apiClient\.` en `lib/services` | 33 | 33 |
| `asoprado2008` en `lib` | 1 | 1 |
| `borrador` en `lib` | 0 | 0 |
| `36 horas\|80 ?%\|0\.80?\b` en `lib` | 1 | 1 |
| `LegalText.values` en `lib` | 1 | 1 |
| Los dos títulos entre comillas en `lib` | 2 | 2 |
| ADR 0001 a 0012, `pubspec.yaml` y `pubspec.lock` | sin cambios | solo aparece el 0013 |
| Comprobación de interfaz (tres `grep`) sobre los 9 archivos de `lib/screens/` y `lib/widgets/` | 0 | 0, 0 y 0 |
| Pruebas; `testWidgets` | 491 y 95 como mínimo | 495; 95 |

## Lo que la enmienda no dictaba
- **Si no se pueden leer las reservas al eliminar la cuenta,** el aviso es el mensaje de la petición ("No recibimos respuesta del servidor…"), donde ya salía el de
  no poder eliminarla. La enmienda pide decirlo y no da un texto. Mientras se miran, el botón espera.
- **Qué texto de la pregunta sale:** con algo que devolver, el de la devolución; con $0 y la reserva confirmada, el del plazo que pasó; con $0 y sin confirmar,
  el de "sin pagar".
- **"Rótulo y valor, en `h2`"** se leyó así: "Se te devolverá" en el estilo de los rótulos, y el valor en `h2`.
- **Sin el valor de la devolución no hay botón,** aunque la API diga que se puede cancelar: no habría qué mostrar antes del sí. Por contrato no pasa.
- **Mientras se cancela, "Pagar" no hace nada, y no se ve deshabilitado:** hacerlo pide tocar `payment_panel.dart`, que no es de la fase.
- **"Ver mi reserva" es el botón naranja de su diálogo;** "Entendido", secundario.
- **El pie:** 24 px sobre los dos enlaces y 8 entre ellos y la frase final, donde antes había 32.
- `ProfileViewModel` gana además `cancellableAmong` y `isCheckingReservations`: cuáles se pueden cancelar todavía es una regla, y la pantalla no las guarda.
- **21 pruebas en vez de 17.** Las de más: el aviso de un pago no aprobado se va al cancelar, la sesión que se cierra a mitad, la ruta y el cuerpo que viajan de
  verdad, y una segunda del modelo.

## Comprobado aparte (motor de pruebas, no un navegador)
- **14 combinaciones** (320, 375, 599, 600, 899, 900 y 1280 px, con la letra a 1,0 y a 2,0), con las fuentes del proyecto y una prueba temporal ya borrada: la pregunta
  en sus tres textos, un 409, los avisos de devolución, la línea de hoy, los dos diálogos de la cuenta y la hoja legal con su texto y su error. Ningún desborde.
- **13 roturas hechas a propósito,** una por vez y deshechas: las 13 ponen en rojo alguna prueba.

## Lo que David tiene que mirar (parada visual, punto 10 de la enmienda)
En su equipo con su backend, a 1280 y a 375 px:

| Qué hacer | Qué mirar |
|---|---|
| Cancelar una sin pagar | La pregunta dice que no hay dinero que devolver; "Cancelada", "Tu reserva quedó cancelada", y ya no está "Pagar". Reservar otra enseguida |
| Cancelar una pagada, para dentro de tres días o más | "Se te devolverá" con su valor antes del sí; después, "Devolución pendiente" |
| La misma reserva en dos pestañas, cancelada en una y después en la otra | El mensaje de la API, y la reserva pasa a "Cancelada". **A 375 px, si el aviso queda a la vista** |
| Volver a la lista tras cancelar | Ya no sale en "Próximas" |
| Una reserva para hoy | Sin botón; la línea con el correo, que abre el programa de correo |
| Recién vuelto de Wompi, en "Estamos confirmando tu pago" | No hay "Cancelar reserva" hasta que se sepa qué pasó |
| Eliminar la cuenta con una reserva por delante, con varias y con una para hoy | Los tres diálogos; los dos primeros llevan a la reserva o a la lista |
| Los dos enlaces del pie, con y sin sesión | La hoja con el texto; con el backend detenido, el error con "Reintentar" |
| El registro, "términos y condiciones" y "Leer la política" | Igual que antes |

## Residuales
1. **Volver de Wompi con una transacción, tocar "Volver a la página de pago" y que falle:** la página vuelve a ofrecer cancelar, aunque el primer pago podría seguir en
   camino. Si ya entró, la API responde 409 y no cancela nada; si no ha entrado, queda la ventana de unos segundos de la que habla el ADR-0013.
2. **Una reserva recién creada no ofrece cancelar** hasta que se vuelve a leer (punto 11 de la enmienda).
3. **"Devolución hecha" solo se ve si se marca por la API,** hasta la J (punto 11 de la enmienda).

## Qué no pude comprobar
Nada en un navegador, en Android, contra un backend ni con Wompi.

## Para seguir
Línea base de lo que venga: formato 0, análisis 0, 495 pruebas, 95 `testWidgets`. J, K y L no se corren hasta que David mire esta parada.
