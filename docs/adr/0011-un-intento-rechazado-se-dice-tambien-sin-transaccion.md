# ADR-0011 — Un intento de pago rechazado se dice también sin la transacción en la dirección

- **Estado:** aceptada (David, 31 dic 2026, al aprobar la fase I6 del plan de FE-29; bitácora `2026-12-31`).
- **Cambia:** el punto 3 de ADR-0010, solo en su última frase ("Sin transacción no se afirma nada"). Lo demás de ADR-0010 sigue vigente.
- **Ámbito:** qué se le dice de un pago rechazado a quien vuelve de Wompi sin usar su botón.

## Contexto

- Wompi escribe su transacción en la dirección de vuelta solo si el turista toca "Volver al comercio". Con la flecha del navegador se vuelve a la dirección de la que
  se salió, que es anterior a la transacción. El cliente no puede leer lo que pasa en la página de Wompi.
- David lo hizo el 31 dic: pago rechazado, flecha, y "Actualizar estado" no cambiaba nada. Volver con la flecha es un camino normal.
- La API ya lo sabe: el detalle de la reserva trae `unapproved_payments`.
- Wompi deja pagar otra vez en la misma página tras un rechazo. Entre ese segundo pago y su aviso, unos siete segundos, la API trae el rechazo y la reserva sigue
  pendiente: decir "tu pago no fue aprobado" sería falso para quien acaba de pagar bien.

## Decisión

1. **Con la reserva pendiente y sin transacción en la dirección, el cliente dice que un intento no fue aprobado** si la API trae alguno, y ofrece pagar otra vez y
   actualizar. Habla de un intento, no del último pago, y dice qué hacer a quien ya pagó de nuevo: es cierto en los dos casos.
2. **Tras tocar pagar, solo cuenta un rechazo que no estaba antes.** El cliente recuerda los que había mientras la página siga abierta; si se recarga, los cuenta todos.
3. **Sin transacción y sin rechazo nuevo, no se afirma que haya un pago:** se dice que la reserva sigue pendiente, y qué hacer si ya se pagó y si no.
4. **Con transacción en la dirección, y en una reserva que ya no está pendiente, nada cambia.**

## Consecuencias

- Quien recarga una reserva pendiente con un rechazo viejo lo lee otra vez, hasta que pague, venza o se cancele. Es cierto y le da la salida.
- Quien pagó bien después de un rechazo y recarga antes de que llegue el aviso lee el rechazo viejo durante unos segundos, con "Actualizar estado" a la vista.
- El rechazo se dice en la página de la reserva y al volver; la lista de "Mis reservas" no lo sabe, porque la API no lo da ahí.

## Alternativas descartadas

- **Callar sin transacción,** como hasta ahora: deja a quien vuelve con la flecha sin saber que su pago falló.
- **Decir "tu pago no fue aprobado":** es falso para quien pagó otra vez en la misma página.
- **Escribir algo propio en la dirección antes de salir:** la transacción no existe todavía, y la API no dice a qué intento pertenece cada rechazo.
