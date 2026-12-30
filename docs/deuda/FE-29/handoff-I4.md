# Handoff — FE-29, fase I4: pagar en la misma pestaña y volver a la reserva

**Estado: COMPLETA, en un commit.** Fecha: 2026-12-30. Rama `item/fe-29`. La fase es la Enmienda 16 del plan; el ADR es el 0010.
- `5d86456` (`feat(payments): pay in the same tab and come back to the reservation`).

`current_target` pasa a `Fase_J`. **Parada visual: SÍ, en dos partes, pendiente de David.** **Ningún agente vio estas pantallas en un navegador, ni pagó, ni
llamó a un backend.**

## Arranque
- `git status --short`, limpio. `git fetch origin`, sin error a la vista. `Base develop`, `origin/develop` y el `merge-base`: `038d4a3` los tres.
- Compuerta antes de tocar nada: formato 0, análisis 0, 423 pruebas. Es la línea base que da la enmienda.

## Leído, y no leído
- **Leído:** `AGENTS.md`; del plan, objetivo y decisiones, criterios, análisis, regla de alcance, el apartado viejo de I4, la verificación final, los residuales
  y la Enmienda 16 entera; `progress.json`; `handoff-I5.md`; parte de `handoff-I3.md`; los ADR 0006 y 0008; las dos skills.
- **No leído:** las demás fases y casi todo el resumen del plan, el texto de las enmiendas 1 a 15 y casi toda la verificación.
- Context7 no conectó. Ningún paquete nuevo. Lo del historial del navegador se leyó en `go_router` 17.5.0, en la caché local.

## Archivos (18; los previstos)
`git show --stat --format= 5d86456`:
```
 .../0010-el-pago-se-abre-en-la-misma-pestana.md    |  50 +++
 lib/app_router.dart                                |  40 ++-
 lib/main.dart                                      |   7 +-
 lib/models/reservation_model.dart                  |  37 +-
 lib/screens/checkout_screen.dart                   |  21 +-
 lib/screens/reservation_detail_screen.dart         | 132 +++++--
 lib/services/url_opener_service.dart               |  29 +-
 lib/view_models/checkout_viewmodel.dart            |  54 +--
 lib/view_models/payment_viewmodel.dart             | 283 ++++++++-------
 lib/view_models/reservation_detail_viewmodel.dart  |  93 +++--
 lib/widgets/reservations/payment_panel.dart        | 234 ++++++------
 test/app_router_test.dart                          |  43 ++-
 test/auth_flow_test.dart                           | 133 +++++--
 test/booking_flow_test.dart                        | 343 +++++++++++++-----
 test/checkout_viewmodel_test.dart                  |  97 ++++-
 test/models_test.dart                              |  32 ++
 test/payment_viewmodel_test.dart                   | 391 +++++++++++++--------
 test/reservation_detail_viewmodel_test.dart        | 138 ++++++--
 18 files changed, 1497 insertions(+), 660 deletions(-)
```

## Compuerta al terminar (`dart tool/check.dart`, con el código de `5d86456`, justo antes de su commit)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (456 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Sobre los 17 archivos `.dart`: `dart format`, "0 changed"; `flutter analyze`, "No issues found!".

## Criterio de aceptación (salida real)
| Comprobación | Esperado | Salida |
|---|---|---|
| `'_blank'` en `lib` | 0 | 0 |
| `'_self'` en `lib/services` | 1 | 1 |
| `se abre aparte` en `lib` | 0 | 0 |
| `30 minutos` en `lib` | 1 | 1 |
| `requestCheckout` u `openCheckout` en `lib` | 0 | 0 |
| `Router.neglect(` en `lib` | 2 | 2 |
| `_apiClient\.` en `lib/services` | 32 | 32 |
| Los ADR que ya existían (`git diff --stat -- docs/adr`, antes del commit) | sin cambios | sin salida |
| Comprobación de interfaz (tres `grep`) sobre las dos pantallas y `payment_panel.dart` | 0 | 0, 0 y 0 |
| Pruebas; `testWidgets` | 430 y 77 como mínimo | 456; 84 |

## Cómo se resolvió lo que el plan dejaba abierto
- **Mientras se pide el pago, nada se mueve:** el botón tocado se queda en su sitio, cargando, y el aviso cambia al terminar. Se va "Estamos preparando tu
  pago.".
- **Al volver a una reserva que ya no está pendiente,** el panel de pago sale con su estado ("Tu reserva está confirmada" o "Esta reserva ya no está pendiente
  de pago."). Abierta sin transacción, ese panel no sale, como hoy.
- **En Android, al volver a la aplicación,** el panel pasa a "Estamos confirmando tu pago", con "Actualizar estado". Sin transacción no pregunta solo.
- **Las tres preguntas** cuentan desde la respuesta anterior. Si una falla, se ve su error y la siguiente sigue en pie.
- **Un pago confirmado dentro del detalle ya no pide la reserva otra vez:** la misma respuesta trae el estado y los pagos.

## Añadido que el plan no pide (para juzgar)
1. **El botón "atrás" de Android, en la página de una reserva sin sesión, lleva a la portada** (`PopScope`). Cerrar una página no pasa por la guarda: sin esto
   habría aparecido la lista, sin sesión.
2. **Si la persona cierra la página mientras se pide el pago, no se abre la de Wompi.** Con la misma pestaña, la sacaría de donde esté. Si ya había tocado
   "Confirmar y pagar", la reserva queda creada, en "Mis reservas".

## Desviaciones de forma
Ninguna. El mensaje es el del plan, más la línea `Co-Authored-By`.

## Pruebas
- 423 → 456; `testWidgets`, 72 → 84.
- **Se fueron las tres que nombra la enmienda:** buscar la reserva en los otros grupos; no abrir nada mientras no hay pago pedido; seguir "confirmada" cuando
  falla la segunda lectura.
- **Reescritas:** los grupos y casos del punto 12 de la enmienda. **Dos se juntaron en una** en `booking_flow_test.dart`, grupo "paying": "the reservation is not
  shown as confirmed until the API lists it so" y "coming back to the application asks the API for the state of the reservation". La nueva comprueba lo de
  las dos. En `payment_viewmodel_test.dart`, "an answer the API will not change is not asked for again" quedó dentro de las del 404 y del 409.
- **Más de las que pide la enmienda:** cerrar la página a mitad del pago o de la creación; la respuesta que llega cuando la sesión ya se cerró; otra
  transacción con la página abierta; el pago primero en teléfono; un administrador que entra ahí; y "atrás" en Android.
- **Fallan cuando deben** (21 cambios en una copia fuera del repositorio, los 21 en rojo): entre ellos, contar cualquier rechazo; un rechazo por encima de una
  confirmada; preguntar sin fin; no gastar la transacción; una entrada nueva en el historial; un 401 que saca de la página; la guarda abierta a un administrador.
- **Sin prueba propia:** `'_self'` (lo dice el ADR), el texto de la web al salir a pagar (las pruebas corren como Android) y los rótulos.

## Medido en el motor de pruebas (temporal, fuera del repositorio; no es un navegador)
A 320, 375, 599, 600, 899, 900 y 1280 px, con la letra a 1,0 y a 2,0 (14 casos), 11 estados en cada uno: la confirmación antes, al salir a pagar, sin abrir y con
el pago fallido; y el detalle pendiente, confirmando, confirmando con error, no aprobado, confirmado, cerrado con devolución y sin sesión. Ningún desborde.

## Textos que lee la persona
Son los de la tabla del punto 10 de la enmienda, sin cambios. Se van "Ir a pagar", "Estamos preparando tu pago." y "La página de pago se abre aparte…".
Siguen "No pudimos preparar el pago" y "No pudimos abrir la página de pago. Inténtalo de nuevo.".

## Qué mirar a mano (parada visual)
**En local, antes del PR, a 375 y a 1280 px.** Se pega `/#/mis-reservas/<id>?id=<transacción>&env=test` con datos de tu base.

| Pantalla | Qué mirar |
|---|---|
| Confirmar | El texto con los 30 minutos y "Confirmar y pagar": un toque, la misma pestaña |
| Mis reservas y detalle | "Pagar", con un toque |
| Vuelta, reserva pendiente recién creada, id inventado | "Estamos confirmando tu pago"; el botón carga solo tres veces y se detiene. En teléfono, el pago arriba |
| Vuelta, reserva pendiente, id de `unapproved_payments` | "Este pago no fue aprobado"; al tocar "Pagar", la dirección queda limpia, y "atrás" desde Wompi no repite el rechazo |
| Vuelta, reserva confirmada, id de `payments` | "Tu reserva está confirmada" y la tarjeta del pago |
| Vuelta, reserva cerrada, id de un rechazo viejo | No habla de un rechazo |
| Sin sesión | El texto y "Iniciar sesión"; al entrar, la misma reserva |
| Reserva de otra cuenta | "No encontramos esta reserva en tu cuenta." |

**En `develop`, entre el PR y la fase J:** un pago rechazado y uno aprobado, tocando "Volver al comercio" en los dos. Que el id de la dirección esté en su lista.

## Residuales y dudas
1. **Un administrador que entra desde la página de una reserva** hace que se pida esa reserva una vez antes de ir a su panel. La API la niega (403) y no se ve.
2. **Tras un 401 en esa página no se dice "Tu sesión terminó.":** solo se pide entrar, con el texto de la enmienda.
3. **Si se vuelve a pagar desde "Estamos confirmando" y pedir el pago falla,** queda "Reintentar" y no "Actualizar estado". Si el pago ya había entrado, el 409
   lleva a la reserva confirmada.
4. **`docs/CONTEXT.md` y `docs/backlog.md`** no se tocaron: no son de la fase.

## Qué no pude comprobar
Nada en un navegador, en Android, contra un backend ni con Wompi. En particular: que la página se abra en la misma pestaña; qué enseña el navegador al volver con
"atrás", si conserva la página en memoria; y que el id de Wompi sea el que da la API.

## Para seguir
Línea base de lo que venga: formato 0, análisis 0, 456 pruebas, 84 `testWidgets`.
