# ADR-0013 — El turista cancela desde su reserva, y antes de eliminar su cuenta

- **Estado:** aceptada (David, 31 dic 2026, al aprobar la fase I8 del plan de FE-29; bitácora `2026-12-31`).
- **Ámbito:** cuándo ofrece el cliente cancelar una reserva, qué envía y qué pide antes de eliminar una cuenta. La regla de la devolución es del backend (su ADR-0047).

## Contexto

- La API dice en el detalle si una reserva se puede cancelar y cuánto se devuelve, y al cancelar exige recibir ese mismo valor: si cambió, responde 409.
- Un pago tarda unos siete segundos en llegar a la API. Si se cancela en ese rato, el pago se debe entero, y hoy nadie puede marcar esa devolución.
- Eliminar una cuenta no cancela sus reservas: siguen ocupando su fecha, y ya nadie puede entrar a cancelarlas. El backend no lo impide (David, 30 dic).
- Una reserva para hoy sigue activa y ya no se puede cancelar.

## Decisión

1. **Se cancela desde el detalle,** pagada o no, cuando la API lo permite, y viendo antes cuánto se devuelve, también si es cero.
2. **El valor viaja como texto, tal como llegó, y es el que la persona leyó.** El cliente no lo calcula ni lo cambia por uno más nuevo.
3. **No se ofrece mientras un pago va en camino.** Vuelve en cuanto la API dice qué pasó con él.
4. **Eliminar la cuenta mira antes las reservas de hoy en adelante.** Con alguna que se pueda cancelar, lleva a ella y no elimina. Con solo una para hoy, pide esperar a mañana. Si no se pueden leer, tampoco elimina.

## Consecuencias

- Nadie cancela creyendo que recibe otra cantidad.
- Quien vuelve de Wompi con la flecha, sin transacción, sí puede cancelar aunque acabe de pagar: el cliente no lo sabe. La pregunta le pide esperar a que el pago se confirme.
- Lo de la cuenta lo garantiza solo la pantalla: quien llame directo a la API se lo salta.
- Quien quiera eliminar su cuenta el día de su reserva espera hasta el día siguiente.

## Alternativas descartadas

- **Cancelar también desde la lista:** no trae si se puede ni cuánto se devuelve; habría que pedir cada detalle.
- **Calcular la devolución en el cliente:** repite una regla del backend, y las dos pueden separarse.
- **Eliminar la cuenta y avisar de que la reserva queda puesta:** deja una reserva que su dueño ya no puede ver.
