# ADR-0015 — La devolución se registra desde la reserva, y no se deshace

- **Estado:** aceptada (David, 2 ene 2027, al aprobar la fase J del plan de FE-29; bitácora `2027-01-02`).
- **Ámbito:** cómo navega quien administra, y cómo registra el cliente que se devolvió un dinero. La regla es del backend (su ADR-0047).

## Contexto

- El dinero lo devuelve ASOPRADO por fuera de la aplicación. La API solo anota que se hizo, con un comprobante, y no deja deshacerlo ni corregirlo.
- En cuanto se anota, el turista lo lee como hecho.
- La administración tenía su propia barra, con un destino que no llevaba a nada, y ninguna pantalla enseñaba una reserva.

## Decisión

1. **La administración usa el marco común,** con sus cinco destinos en lugar de "Experiencias".
2. **Una devolución se registra desde el detalle de su reserva,** no desde el listado.
3. **Antes se pregunta, con el valor, el turista y el comprobante a la vista,** y se dice que no se puede deshacer.
4. **Tras un 200 no se vuelve a ofrecer,** aunque la reserva no se pueda volver a leer. Sin respuesta, sí: si la primera llegó, la API responde 409 y la página lo muestra.
5. **ASOPRADO no cancela reservas desde la aplicación en esta entrega.**

## Consecuencias

- Quien se equivoca de comprobante necesita al equipo de desarrollo.
- Registrar varias devoluciones seguidas pide abrir cada reserva.
- Si ASOPRADO no puede prestar un servicio, el turista cancela, y la diferencia con lo que pagó se arregla por fuera.

## Alternativas descartadas

- **Registrar desde el listado:** más rápido, pero sin ver los pagos ni el historial antes de algo que no se deshace.
- **Dejar la barra inferior y añadirle destinos:** seis no caben en un teléfono, y el resto del cliente ya navega por arriba.
