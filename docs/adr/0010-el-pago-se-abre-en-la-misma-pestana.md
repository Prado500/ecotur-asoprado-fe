# ADR-0010 — El pago se abre en la misma pestaña, con un toque, y la vuelta solo afirma lo que dice la API

- **Estado:** aceptada (David, 30 dic 2026, al aprobar la fase I4 del plan de FE-29; bitácora `2026-12-30`).
- **Cambia:** los puntos 2, 3 y 4 de ADR-0006 (el 1 y el 5 siguen vigentes); el punto 5 de ADR-0004 y el punto 5 de ADR-0005, solo para la página de una
  reserva; y el punto 3 de ADR-0008, que contaba un único uso de `Router.neglect`.
- **Ámbito:** cómo lleva el cliente a un turista a pagar, cómo vuelve y qué se le dice al volver.

## Contexto

- David probó los dos toques el 29 dic: tras el primero sale un aviso "pero no pasa nada hasta el siguiente clic". HU-04 pide llevar al turista al pago al crear la
  reserva. Los dos toques existían porque un navegador bloquea una pestaña nueva que nadie pidió con un toque; en la misma pestaña esa razón no existe.
- Wompi devuelve al turista a `/#/mis-reservas/<reserva>?id=<transacción>&env=test`, con un botón y no solo, tras pagar y tras un rechazo (ADR-0046 del backend).
  La página se carga de nuevo: el cliente solo conserva la sesión guardada.
- El aviso de Wompi llega al backend unos siete segundos después de terminar el pago.
- Wompi deja pagar otra vez en la misma página tras un rechazo. Una señal indirecta llamaría "rechazado" a quien acaba de pagar.
- La sesión dura 30 minutos por defecto, como el plazo para pagar: quien vuelve puede no tenerla, también en su propio navegador. Y quien paga desde Android vuelve
  al navegador del teléfono, donde quizá nunca la abrió. Hoy los dos acaban en la portada y pierden la dirección de su reserva.
- ADR-0006 dice que `launchUrl` responde `false` si el navegador bloquea la pestaña. En la web no es así: `url_launcher_web` 2.4.3 responde siempre `true`, salvo con
  esquemas prohibidos.

## Decisión

1. **La misma pestaña.** `checkout_url` se abre con `webOnlyWindowName: '_self'` en la web, y en el navegador en Android. Se entrega tal como viene.
2. **Un toque.** Crea la reserva si hace falta, pide el pago y abre la página. El total y el plazo se leen antes.
3. **Se vuelve al detalle de la reserva que se pagó,** y se dice solo lo que dice la API. Una reserva confirmada manda sobre todo. Un rechazo se afirma solo de la
   transacción que trae la dirección, y solo si la API la da por no aprobada. Si la API no la conoce, "Estamos confirmando tu pago". Sin transacción no se afirma nada.
4. **Mientras no la conoce, la página pregunta sola tres veces** (3, 5 y 8 segundos después de la anterior) y se detiene. Después queda el botón.
5. **La transacción se gasta al volver a pagar:** sale de la dirección en la misma entrada del historial (`Router.neglect`), para que "atrás" no repita un rechazo viejo.
6. **La página de una reserva pide la sesión ella misma y conserva su dirección,** también cuando un 401 la cierra. Al entrar, aparece la reserva. Las demás páginas
   siguen llevando a la portada. Un administrador también va a la portada: no tiene reservas.

## Consecuencias

- Al salir a pagar se pierde lo que no esté en la dirección ni en la sesión guardada.
- Depende de dos datos del backend: `redirect-url` y `unapproved_payments` (BE-105).
- "30 minutos" queda escrito en el cliente, en un solo sitio, porque la API da la hora límite solo después de reservar. Decidido por David: si el ajuste del backend
  cambia, se corrige ahí.
- Quien abra la dirección de una reserva sin sesión lee que tiene que entrar, en lugar de la portada. No revela nada: la API no se consulta hasta que haya sesión, y
  responde lo mismo a una reserva ajena que a una que no existe.
- En Android, la aplicación relee la reserva al volver a primer plano, sin transacción: no afirma un rechazo.
- Ninguna prueba automática comprueba que se abre en la misma pestaña: `url_launcher` se sustituye por un doble. Se comprueba con un `grep` y mirándolo.

## Alternativas descartadas

- **Seguir con una pestaña nueva:** pide el segundo toque y deja dos pestañas de la aplicación.
- **Deducir el rechazo de un cambio de referencia, o de que la reserva siga pendiente:** da falsos rechazos.
- **Volver a la lista:** no dice cuál se pagó.
- **Llevar a la portada a quien vuelve sin sesión:** acaba de pagar y no ve nada de su reserva.
- **Preguntar sin tope, o solo con el botón:** lo primero no termina nunca si el aviso no llega; lo segundo deja "confirmando" un pago que ya entró.
- **Un plazo sin número:** no miente si el ajuste cambia, pero no dice cuánto tiempo hay. David prefirió el número.
