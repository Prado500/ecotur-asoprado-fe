# ADR-0006 — El pago se abre fuera de la aplicación con `url_launcher`, y su estado lo dice la API

- **Estado:** aceptada (David, 26 dic 2026, 11:59, al aprobar el plan de FE-29; bitácora `2026-12-26`). El paquete lo aprobó
  David el 26 dic a las 09:10 ("doy mi si al punto 5"), y los dos toques, a las 10:02 ("vamos con 2"); cómo se
  vuelve de la pasarela fue propuesta de la sesión Mentor (adenda de la verificación, punto 3).
- **Ámbito:** cómo lleva el cliente a un turista a pagar y cómo sabe si pagó.

## Contexto

- `POST /reservas/{id}/pagos` responde `checkout_url`, la página de pago de Wompi. Sus datos van firmados: el
  cliente la abre tal como viene, sin leerla ni cambiarla (fila FE-13).
- `pubspec.yaml` no trae ningún paquete que abra una dirección externa, y el cliente es web y Android.
- La página de Wompi no vuelve sola a la aplicación: la dirección no lleva `redirect-url` (fila FE-13). Que
  la lleve es trabajo del backend.
- El aviso de pago llega del servidor de la pasarela al backend; en las rondas de David tardó unos siete
  segundos tras terminar el pago (fila FE-13).
- Una reserva tiene como mucho un intento de pago sin resultado: pedirlo otra vez devuelve el mismo, con 200
  (segunda adenda de la verificación, punto 2; `payment_service.py` no se leyó entero).

## Decisión

1. **Entra `url_launcher`,** uno de los dos paquetes nuevos de FE-29 (el otro es `go_router`, ADR-0005). Lo
   importa un solo archivo, `lib/services/url_opener_service.dart`, que las pantallas reciben como cualquier
   servicio y una prueba sustituye por un doble.
2. **`checkout_url` se abre fuera:** en una pestaña nueva en la web y en el navegador en Android
   (`launchUrl` con `LaunchMode.externalApplication` y `webOnlyWindowName: '_blank'`). No se usa
   `canLaunchUrl`, que en Android pediría declarar esquemas en el manifiesto.
3. **La página se abre con un toque de la persona, cuando la dirección ya se conoce. Pagar son dos toques.**
   Al confirmar la reserva (primer toque), la aplicación pide el pago sin otro toque: pedirlo no abre nada.
   Con la respuesta muestra `amount`, la hora local de `expires_at` y un solo botón, que abre la página
   (segundo toque). En "Mis reservas", "Pagar" pide el pago de una reserva pendiente y otro toque lo abre.
   Abrir una pestaña al terminar una petición, sin un toque, es lo que los navegadores bloquean.
4. **La aplicación se queda en la reserva y dice "Estamos confirmando tu pago".** El estado sale de
   `GET /reservas/mias`. Nunca se da por pagada una reserva por volver.
5. **Mientras la reserva siga pendiente se puede volver a la página de pago:** el 201 y el 200 de la ruta se
   tratan igual.

## Consecuencias

- El turista vuelve a la aplicación por su cuenta, cambiando de pestaña. Cuando el backend añada
  `redirect-url`, lo que haya que cambiar aquí lo dice su fila.
- Si el navegador bloquea la pestaña, `launchUrl` responde `false`: la aplicación lo dice y deja intentarlo
  otra vez.
- El cliente no sabe por sí mismo si un pago fue rechazado: solo ve que la reserva sigue pendiente. Por eso
  ofrece volver a pagar en lugar de afirmar un rechazo.
- Si pedir el pago falla nada más crear la reserva, la reserva ya existe: la página lo dice y deja
  reintentar, y reintentar pide solo el pago. Que pedirlo sin toque no choca con el backend se comprueba al
  conectar (David, 26 dic, 10:02).
- Los archivos de registro de complementos de `linux/`, `macos/` y `windows/` cambian al entrar el paquete.

## Alternativas descartadas

- **Abrir la página en la misma pestaña.** Se pierde la aplicación y, sin `redirect-url`, no hay vuelta.
- **Una vista web dentro de la aplicación.** No existe en la web y pide otro paquete.
- **`window.open` escrito a mano.** No sirve en Android.

## Evidencia

- Fila FE-13 de `docs/backlog.md` (notas de BE-16 y de BE-27).
- `docs/deuda/FE-29/verificacion.md`: adenda, puntos 1 (6), 3 y 5; segunda adenda, puntos 1 (3) y 2.
- `docs/deuda/FE-29/plan.md`, fase G y "Referencias".
