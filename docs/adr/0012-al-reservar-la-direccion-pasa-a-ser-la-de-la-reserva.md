# ADR-0012 — Al reservar, la dirección pasa a ser la de la reserva

- **Estado:** aceptada (David, 31 dic 2026, al aprobar la fase I7 del plan de FE-29; bitácora `2026-12-31`).
- **Cambia:** el punto 3 de ADR-0008, que contaba los usos de `Router.neglect` (ADR-0010 añadió el segundo; este es el tercero). Lo demás de ADR-0008, ADR-0010 y ADR-0011 sigue vigente.
- **Ámbito:** qué dirección queda en el navegador cuando un turista confirma una reserva y sale a pagarla.

## Contexto

- El pago se abre en la misma pestaña (ADR-0010). Con la flecha del navegador se vuelve a la dirección de la que se salió, que era la de confirmar.
- El navegador a veces conserva la página en memoria y a veces la carga de cero, y el cliente no lo decide. De cero, la página de confirmar no sabe que ya hay una reserva y ofrece crearla otra vez.
- La API no deja reservar dos veces, pero a quien acaba de pagar le contesta que la fecha ya está reservada, sin decir que es suya.

## Decisión

1. **En cuanto la API crea la reserva, su página ocupa el lugar de la de confirmar,** en la misma entrada del historial (`Router.neglect`), y es ella la que lleva a pagar. Sigue siendo un toque.
2. **El encargo de pagar viaja en el `extra` de la navegación, no en la dirección.** Se pierde al recargar y al volver: nadie es llevado a pagar dos veces por un solo toque.
3. **La página de confirmar solo crea.** Lo que pasa con el pago se dice en un solo sitio, la página de la reserva, también cuando falla.

## Consecuencias

- Volver con la flecha dice lo mismo con la página en memoria que cargada de cero.
- "Atrás" desde la reserva lleva al paquete, y no a confirmarla. En Android, y con la flecha de la página, a "Mis reservas".
- Se pierde la página "Tu reserva" con su aviso de reserva creada.
- Quien cierra la página de confirmar antes de que la API conteste no es llevado a pagar: la reserva está en su lista.

## Alternativas descartadas

- **Dejar la dirección y preguntar a la API, al abrir, si esa reserva ya existe:** añade una consulta cada vez y deja dos páginas que cuentan lo mismo.
- **Escribir en la dirección que hay que pagar:** recargar o volver llevaría otra vez a Wompi.
- **Impedir que el navegador cargue de cero:** no está en manos del cliente.
