# Handoff — FE-29, fase I7: la flecha del navegador lleva a la reserva y no a confirmarla otra vez

**Estado: COMPLETA, en un commit.** Fecha: 2026-12-31. Rama `item/fe-29`. La fase es la Enmienda 18 del plan; el ADR es el 0012.
- `d489126` (`fix(payments): hand over to the reservation before paying it`).

`current_target` pasa a `Fase_J`. **Parada visual: SÍ, pendiente de David, antes de J.** **Este agente no vio estas pantallas en un navegador, ni pagó, ni llamó a
un backend.**

## Arranque
- `git status --short`, limpio. `git fetch origin` terminó bien. `Base develop`, `origin/develop` y el `merge-base`: `038d4a3` los tres.
- Compuerta antes de tocar nada: formato 0, análisis 0, 475 pruebas. Es la línea base que da la enmienda.

## Leído, y no leído
- **Leído:** `AGENTS.md`; del plan, el resumen, los criterios, la regla de alcance, la Enmienda 16 hasta su punto 15 y la 18 entera; `progress.json`;
  `handoff-I6.md`; el ADR-0011; las dos skills.
- **No leído:** las demás fases y enmiendas, los demás ADR, la bitácora y casi toda la verificación.
- Context7 no conectó. Ningún paquete nuevo. Lo que hace `go_router` 17.5.0 con el `extra` se miró en su código y se probó.

## Archivos (9, los previstos)
`git show --stat --format= d489126`:
```
 ...var-la-direccion-pasa-a-ser-la-de-la-reserva.md |  30 ++++
 lib/app_router.dart                                |  24 ++-
 lib/screens/checkout_screen.dart                   | 119 ++++++--------
 lib/screens/reservation_detail_screen.dart         |  33 ++--
 lib/view_models/checkout_viewmodel.dart            |  70 +++------
 lib/view_models/reservation_detail_viewmodel.dart  |  33 ++--
 test/booking_flow_test.dart                        | 109 +++++++++----
 test/checkout_viewmodel_test.dart                  | 174 ++-------------------
 test/reservation_detail_viewmodel_test.dart        |  90 ++++++++++-
 9 files changed, 340 insertions(+), 342 deletions(-)
```

## Compuerta al terminar (`dart tool/check.dart`, con el código de `d489126`)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (474 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Sobre los 8 archivos `.dart`: `dart format`, "0 changed"; `flutter analyze`, "No issues found!".

## Criterio de aceptación (salida real)
| Comprobación | Esperado | Salida |
|---|---|---|
| `Router.neglect(` en `lib` | 3 | 3 |
| `NewReservation(` en `lib` | 2 | 2 |
| `checkout_reservation_created` en `lib` y `test` | 0 | 0 |
| `PaymentPanel(viewModel` en `lib` | 2 | 2 |
| `UrlOpener` en la pantalla y el ViewModel de confirmar | 0 | 0 |
| `_apiClient\.` en `lib/services` | 32 | 32 |
| ADR 0001 a 0011 (`git show --stat d489126 -- docs/adr`) | sin cambios | solo aparece el 0012 |
| Comprobación de interfaz (tres `grep`) sobre las dos pantallas | 0 | 0, 0 y 0 |
| Pruebas; `testWidgets` | 473 y 89 como mínimo | 474; 89 |

## Lo que la enmienda no dictaba
- **"La página sigue abierta" se comprueba con algo más que `mounted`.** Al tocar la flecha, la página de confirmar sigue montada mientras dura su animación de
  salida. Con `mounted` solo, si la API contestaba en ese instante, quien ya se había ido era llevado a pagar: la prueba lo mostró. `_confirm()` mira además que
  la página siga en el navegador (`ModalRoute.isActive`).
- **Una prueba de más que las cuatro del plan:** la del servicio real de confirmar era la única que miraba la ruta `/reservas/<id>/pagos`. Al quedarse en una sola
  petición, nadie la comprobaba; ahora lo hace una en `reservation_detail_viewmodel_test.dart`.
- El mensaje del commit es el del plan, más la línea `Co-Authored-By`.

## Pruebas
- 475 → 474 (se van 6, entran 5); `testWidgets`, 87 → 89.
- **Se van:** las 6 del grupo "the only tap", como manda el punto 6 de la enmienda.
- **Cambian:** las del ViewModel de confirmar que hablaban del pago, y tres de pantalla que buscaban claves que se van. En `booking_flow_test.dart`, además, leer
  lo que se le dice al navegador pasó a un ayudante, porque ya lo usan dos pruebas; la que lo tenía escrito comprueba lo mismo.
- **Fallan cuando deben:** 9 cambios en una copia fuera del repositorio, los 9 en rojo: quitar `Router.neglect`; no pagar al llegar; pagar siempre al abrir;
  no mirar si la página se está yendo; navegar sin el encargo; que el botón se reactive al crear; no tomar la reserva nueva; que el ViewModel pague solo; y pedir a
  la API la reserva nueva. Se corrieron antes de añadir la prueba de la ruta y de retocar tres comentarios.
- **Comprobado aparte, con una prueba temporal en esa copia:** con la aplicación abierta, ir atrás al paquete y "adelante" a la reserva, con el estado que el
  navegador guardó. La reserva se pide otra vez, no se pide otro pago y no se abre nada: el `extra` se guarda como `null`.

## Textos que lee la persona
Ninguno nuevo. Se van "Tu reserva está creada. Si sales de aquí, la encuentras en Mis reservas." y, en la página de confirmar, el título "Tu reserva" y la fila
"Estado".

## Qué mirar a mano (parada visual)
En tu equipo, con el túnel y con `flutter run --release -d web-server --web-port 3000`, a 1280 y a 375 px. Sin `--release` esta vuelta no se prueba (punto 9 de
la enmienda).

| Qué hacer | Qué mirar |
|---|---|
| "Confirmar y pagar" | La página pasa a ser la de la reserva y de ahí a Wompi, con un solo toque |
| Volver con la flecha sin pagar | La dirección es `/mis-reservas/<id>`; "Pendiente de pago"; nada lleva otra vez a Wompi |
| Otra vez la flecha | El paquete, y no la página de confirmar |
| Pagar con la tarjeta que se rechaza y volver con la flecha | El aviso de I6, "Un intento de pago no fue aprobado", al volver o al tocar "Actualizar estado" |
| Recargar | Lo mismo; no lleva a Wompi |
| Pagar bien y volver con la flecha | La reserva, confirmada al volver o al actualizar; nada dice que la fecha está tomada |
| Tocar "Confirmar y pagar" y enseguida la flecha de la página | Se queda en el paquete; la reserva está en "Mis reservas" |

Sirve también para lo que falta de la de I6. La segunda parte de la de I4, en `develop`, sigue pendiente y no cambia.

## Residuales y dudas
1. **La reserva recién creada se titula "Tu reserva" y no dice "Reservada el".** Lo que la API contesta al crearla no trae el nombre del paquete ni esa hora, y la
   página no la vuelve a pedir. Salen cuando la reserva se lee otra vez: al recargar o al actualizar. Si el navegador conserva la página en memoria, quien vuelve
   puede ver ese título hasta entonces.
2. **En teléfono, si pedir el pago falla, el aviso sale debajo de los datos de la reserva,** porque la persona no viene de pagar. Hay que ver si a 375 px queda a la
   vista.
3. **Quien se va antes de que la API conteste no recibe ningún aviso de que la reserva existe.** Está en su lista, como dice el ADR.

## Qué no pude comprobar
Nada en un navegador, en Android, contra un backend ni con Wompi.

## Para seguir
Línea base de lo que venga: formato 0, análisis 0, 474 pruebas, 89 `testWidgets`. J, K y L no se corren hasta que David mire esta parada.
