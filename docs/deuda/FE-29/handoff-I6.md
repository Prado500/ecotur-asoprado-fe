# Handoff — FE-29, fase I6: el retoque tras la primera parte de la parada de I4

**Estado: COMPLETA, en dos commits.** Fecha: 2026-12-31. Rama `item/fe-29`. La fase es la Enmienda 17 del plan; el ADR es el 0011.
- `65f4432` (`fix(payments): tell of a rejected attempt without its transaction`).
- `384d842` (`fix(api): give up on a request that gets no answer`).

`current_target` pasa a `Fase_J`. **Parada visual: SÍ, pendiente de David, antes de J.** **Ningún agente vio estas pantallas en un navegador, ni pagó, ni llamó
a un backend.**

## Arranque
- `git status --short`, limpio. `git fetch origin`, sin error a la vista. `Base develop`, `origin/develop` y el `merge-base`: `038d4a3` los tres.
- Compuerta antes de tocar nada: formato 0, análisis 0, 456 pruebas. Es la línea base que da la enmienda.

## Leído, y no leído
- **Leído:** `AGENTS.md`; del plan, el resumen, los criterios, la regla de alcance y las Enmiendas 16 y 17 enteras; `progress.json`; `handoff-I4.md`; el
  ADR-0010; la bitácora del 31 dic; las dos skills.
- **No leído:** las demás fases, las otras enmiendas y casi toda la verificación.
- Context7 no conectó. Ningún paquete nuevo.

## Archivos (8; el plan preveía 7 y permitía el octavo)
`git show --stat --format= 65f4432`:
```
 ...to-rechazado-se-dice-tambien-sin-transaccion.md |  34 +++++
 lib/view_models/payment_viewmodel.dart             |  71 ++++++++--
 lib/widgets/reservations/payment_panel.dart        |  66 +++++++--
 test/booking_flow_test.dart                        |  39 +++++-
 test/payment_viewmodel_test.dart                   | 154 ++++++++++++++++++++-
 test/reservation_detail_viewmodel_test.dart        |   5 +-
 6 files changed, 343 insertions(+), 26 deletions(-)
```
`git show --stat --format= 384d842`:
```
 lib/abstractions/api_client.dart | 37 ++++++++---------
 test/api_client_test.dart        | 85 ++++++++++++++++++++++++++++++++++++++++
 2 files changed, 101 insertions(+), 21 deletions(-)
```

## Compuerta al terminar (`dart tool/check.dart`, sobre `384d842`)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (475 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Sobre los 7 archivos `.dart`: `dart format`, "0 changed"; `flutter analyze`, "No issues found!". Con el código del primer commit solo, la compuerta también dio
PASS, con 469 pruebas.

## Criterio de aceptación (salida real)
| Comprobación | Esperado | Salida |
|---|---|---|
| `Un intento de pago no fue aprobado` en `lib` | 1 | 1 |
| `Este pago no fue aprobado` en `lib` | 1 | 1 |
| `Tu reserva sigue pendiente de pago` en `lib` | 1 | 1 |
| `Estamos confirmando tu pago` en `lib` | 1 | 1 |
| `open_in_new_outlined` en `lib` | 0 | 0 |
| `\.timeout(` en `lib` | 1 o más, solo en `api_client.dart` | 1, en `api_client.dart` |
| `_apiClient\.` en `lib/services` | 32 | 32 |
| ADR 0001 a 0010 (`git diff --stat -- docs/adr`, antes del commit) | sin cambios | sin salida |
| Comprobación de interfaz (tres `grep`) sobre `payment_panel.dart` | 0 | 0, 0 y 0 |
| Pruebas; `testWidgets` (`grep -rn "testWidgets(" test`) | 462 y 85 como mínimo | 475; 87 |

La línea de `testWidgets` cuenta llamadas escritas, como la línea base: una de ellas está en un bucle y son cinco pruebas.

## Cómo se resolvió lo que el plan dejaba abierto
- **Los rechazos que ya había se anotan justo antes de abrir la página de pago,** y no en el instante del toque. Así entra también uno que llegue mientras se
  pide el pago. Se comparan uno a uno, porque varios pueden venir sin identificador.
- **Una respuesta que llega mientras se pide el pago no mueve el aviso** que la persona está mirando.
- **El texto de "Estamos confirmando" no cambia mientras se pide otra vez el pago:** pasa a "Tu reserva sigue pendiente de pago" cuando se vuelve de la página.
- **Con el aviso nuevo a la vista, volver a la aplicación también pregunta a la API,** aunque no se haya tocado "Pagar" desde esa página. No pregunta por tiempo.
- **Los 30 segundos cuentan desde que sale la petición hasta tener la respuesta entera.** Lo que llegue después se descarta; la petición no se cancela en el
  servidor.

## Desviaciones
- **`test/reservation_detail_viewmodel_test.dart`, el octavo archivo:** cambió el nombre y la última comprobación de una prueba. Con la página abierta, si la
  sesión se cierra y se vuelve a entrar, la reserva se carga de nuevo y ahora dice el intento rechazado; antes no decía nada.
- El mensaje de los commits es el del plan, más la línea `Co-Authored-By`.

## Pruebas
- 456 → 475; `testWidgets`, 84 → 87. Ninguna borrada.
- **Cambiadas:** las dos que nombra el punto 6 de la enmienda, con otro nombre, y la de la desviación de arriba.
- **Añadidas de más:** el fallo al actualizar desde el aviso nuevo; la respuesta que llega mientras se pide el pago; un rechazo nuevo sin identificador; que solo
  se hable de confirmar un pago si se volvió con transacción; y los 30 segundos en los cinco métodos.
- **Fallan cuando deben:** 13 cambios en una copia fuera del repositorio, los 13 en rojo. Entre ellos: contar todos los rechazos tras pagar; no contar los que
  no tienen identificador; un rechazo por encima de una reserva cerrada; preguntar sola desde el aviso; quitar el límite, o ponerlo en 25 o en 40 segundos.
- **Sin prueba propia:** qué texto pinta cada caso de "volver" (se prueba el dato que lo decide), el icono, y que la subida de fotos siga sin límite.

## Medido en el motor de pruebas (temporal, fuera del repositorio; no es un navegador)
El panel solo, dentro de un margen de 40 px, a 320, 375, 599, 900 y 1280 px, con la letra a 1,0 y a 2,0 (10 casos): el aviso nuevo con un error al actualizar, y
"Tu reserva sigue pendiente de pago". Ningún desborde.

## Textos que lee la persona
Los dos de la tabla del punto 2 de la enmienda, sin cambios. Ningún otro.

## Qué mirar a mano (parada visual)
En tu equipo, con el túnel, a 375 y a 1280 px.

| Qué hacer | Qué mirar |
|---|---|
| Pagar con la tarjeta que se rechaza y volver con la flecha | "Un intento de pago no fue aprobado", al volver o al tocar "Actualizar estado"; debajo, la hora límite, "Pagar" y "Actualizar estado" |
| Recargar esa reserva | El mismo aviso; no pregunta sola |
| Ir a pagar y volver con la flecha sin pagar | "Tu reserva sigue pendiente de pago". Si había un rechazo viejo, no lo repite |
| Pagar bien después del rechazo y volver con la flecha | No repite el rechazo viejo; al actualizar queda confirmada |
| Lo mismo desde "Mis reservas" | Al volver, la tarjeta sí puede decir un rechazo anterior: la lista no lo trae y cuenta como nuevo (aceptado en el plan) |
| "Ir a la página de pago" y "Volver a la página de pago" | El icono de tarjeta |
| Detener el backend a mitad de una carga, o dejarlo sin contestar | A los 30 segundos como mucho, el error con "Reintentar" |

La segunda parte de la parada de I4, en `develop`, sigue pendiente y no cambia.

## Residuales y dudas
1. **Los 30 segundos no se midieron contra `develop`.** Si su API tarda más en despertar, la primera carga terminará en error con "Reintentar".
2. **Un rechazo que la página no había leído al salir a pagar otra vez** cuenta como nuevo al volver. El texto sigue siendo cierto.
3. **El límite vale también para lo que crea o cambia algo:** el cliente puede decir que no hubo respuesta y que el servidor sí lo haya hecho. En reservar y pagar
   el plan ya dice cómo se sale; en la administración no se revisó.

## Qué no pude comprobar
Nada en un navegador, en Android, contra un backend ni con Wompi. En particular: si al volver con la flecha la página pregunta sola o hace falta tocar
"Actualizar estado".

## Para seguir
Línea base de lo que venga: formato 0, análisis 0, 475 pruebas, 87 `testWidgets`. J, K y L no se corren hasta que David mire esta parada.
