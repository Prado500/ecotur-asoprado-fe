# Relevo entre sesiones Mentor

> **Escrito el 30 dic 2026 a las 18:18** (hora de `date`) por la sesión Mentor que abrió ese día a las 16:48. Se reescribe entero en cada cierre; los
> anteriores están en el historial de `git`. Es un punto de partida, no una fuente de verdad: si algo de aquí contradice a otro archivo, manda el dueño del
> dato (`docs/CONTEXT.md` §0) y se le dice a David.

## 1. Dónde está el trabajo, y cómo comprobarlo

| Afirmación | Cómo se comprueba |
|---|---|
| Rama `item/fe-29`; arriba, el commit "docs(item-fe29): close the day with I4 built and audited", y debajo `7139c3f` | `git --no-optional-locks log --oneline -3` |
| Árbol limpio, y la rama en el remoto y al día | `git --no-optional-locks status -sb` nombra `origin/item/fe-29`, sin `ahead` y sin archivos |
| FE-29: fases A a I, I2, I3, I5 e I4 hechas y auditadas en PASS. A a I están en `develop` (PR #30); las otras cuatro, solo en la rama | `docs/deuda/FE-29/progress.json`; `git --no-optional-locks log --oneline origin/develop -1` da `038d4a3` |
| **La parada visual de I4 está sin hacer.** Va en dos partes: en local antes del PR, y en `develop` apenas entre | punto 15 de la Enmienda 16, al final de `docs/deuda/FE-29/plan.md` |
| `current_target` es `Fase_J`, y **J, K y L no se corren como están: no se lanza `/implementar-item FE-29`** | `progress.json`; `docs/CONTEXT.md` §4, punto 5 |
| Compuerta en verde, 456 pruebas, 84 `testWidgets` (corrida del auditor de I4) | último bloque de `docs/deuda/FE-29/gaps.md`; la corre David: `dart tool/check.dart` |

## 2. Lo primero que hace la sesión que entra

**La parada visual de I4** (pagar en la misma pestaña, con un toque, y volver de Wompi a la reserva), primera parte, en el equipo de David. Se le da **un caso a la vez,** con el gesto y lo que
debe ver, a ancho de escritorio y de teléfono. El caso 1 ya lo tiene escrito en la conversación; no lo ha hecho.

1. **Un toque, y volver sin aviso.** Reinicia el cliente en el puerto 3000. Reserva, toca "Confirmar y pagar" una vez: Wompi se abre en la misma pestaña. No paga; vuelve con "atrás"; "Mis reservas",
   "Ver detalles" en la pendiente; pega `?id=prueba-123&env=test` al final de la dirección. Debe decir "Estamos confirmando tu pago"; el botón carga solo tres veces, en unos 16 segundos, y se detiene.
   Si Wompi responde 403, el backend local está mandando la vuelta a `localhost`: le falta `PAYMENT_RETURN_ENABLED=false`.
2. **Aprobado.** En una reserva ya pagada, con un `gateway_transaction_id` de su lista `payments` (la respuesta de `GET /reservas/mias/<id>`, en la pestaña de red del navegador): "Tu reserva está confirmada" y
   la tarjeta del pago.
3. **Rechazo viejo.** En una reserva vencida o pagada, con un id de `unapproved_payments`: no habla de un rechazo. **"Este pago no fue aprobado" solo sale con la reserva pendiente:** se ve en `develop`.
4. **Sin sesión.** La misma dirección con la sesión cerrada: pide entrar y, al entrar, queda en esa reserva.
5. **Reserva de otra cuenta:** "No encontramos esta reserva en tu cuenta."

Además, "Pagar" con un toque desde "Mis reservas" y desde el detalle. Cada ronda deja una reserva sin pagar: **tres vencidas en 24 horas impiden reservar.**

**Después, en este orden** (`docs/CONTEXT.md` §4): lo que David pida corregir; el PR a `develop`; **la segunda parte,** un pago rechazado y uno aprobado con "Volver al comercio", mirando que el id
de la dirección esté en su lista; y el encargo que reescribe J, K y L sobre el contrato de hoy.

**Tras el PR, antes de lanzar ninguna fase, se anota la base nueva de `develop`** al final de `docs/deuda/FE-29/verificacion.md` (hoy, `038d4a3`): el ejecutor la compara al arrancar y, si no coincide, se detiene.

## 3. Decidido por David y sin ejecutar

- La parada visual en dos partes, sin túnel (30 dic, 17:29). Los cinco casos, con datos reales de su base.
- Un PR a `develop` al terminar I4, y otro al terminar L.
- J, K y L se reescriben antes de correrlas. **Las devoluciones que marca un administrador `(backlog FE-35)` van en la J.**
- **Cancelar una reserva `(backlog FE-32)`,** con el aviso al eliminar la cuenta que hace de BE-85: no se diseña hasta que el backend publique rutas y campos en su `docs/para-el-cliente.md`. A las 18:17 del 30 dic su BE-72
  tenía las fases A a E auditadas en PASS e iba por la F, sin mezclar.
- El backend, para el turista, hace dos cosas más y ninguna otra: BE-72 y recuperar la contraseña, con BE-108 dentro. **Si el 6 de enero no ha empezado la segunda, no se hace, ni allá ni aquí.**

## 4. Espera respuesta de David

1. **Lo que diga de la parada de I4.** Con eso se le llevan dos detalles que caben en el mismo retoque: el icono de los botones que llevan a la página de pago, que es el de "abrir en otra
   pestaña" (`lib/widgets/reservations/payment_panel.dart`); y si gana prueba que la tarjeta del pago salga al volver de Wompi a una reserva confirmada (primer opcional de la auditoría; habla de dinero).
2. **Cancelar por parte de ASOPRADO** (B1 de `docs/para-el-backend.md`): si entra, antes de reescribir la J.
3. **Las fechas cerradas** (B3): ¿basta con las franjas de cada paquete, sin código?
4. La severidad y los criterios de `(backlog FE-32)` a `(backlog FE-35)`.
5. Qué pasa con la pantalla de contraseña si el 6 de enero el backend no ha empezado A7.

De una en una. De la 2 a la 5, ninguna frena el PR.

## 5. Propuesto por la sesión y sin decidir: no presentarlo como decidido

- Juntar el icono con lo que David encuentre en la parada, en un solo retoque.
- Dejar sin arreglar los detalles menores de `(backlog FE-34)` hasta ver si sobra tiempo.
- El orden dentro de cada apartado de `docs/para-el-backend.md`. El orden entre apartados sí es de David.

## 6. Dónde se equivocó la sesión que sale, para no repetirlo

- **Repitió el trabajo de los agentes:** rompió pruebas a propósito y midió desbordes en una copia, que es lo del auditor. David lo paró: "vas a haber durado mas tu haciendo comprobaciones". Lo que ningún agente
  puede hacer es mirar la pantalla; ahí sí vale la pena compilar.
- **Le llevó cinco decisiones juntas y con códigos,** aunque las había pedido de una en una: "no entendi ni 1". Lo que funcionó: una pregunta por mensaje, un ejemplo contado paso a paso, dos opciones con lo que se
  pierde en cada una, y la recomendación.
- **Trabajó 27 minutos sin decirle en qué iba.**

## 7. No comprobado

- **I4 contra un backend de verdad, con Wompi o en Android.** La sesión la miró en Chrome con datos inventados y una página de pago neutra.
- **Que el id que Wompi escribe en la dirección sea el que da la API** en `unapproved_payments` o en `payments`.
- **Qué enseña el navegador al volver con "atrás" si conserva la página en memoria:** el Chrome de la sesión la carga de nuevo.
- **Que en `develop` quien vuelve de Wompi caiga hoy en la portada:** leído en el código del cliente publicado (`038d4a3`), que no tiene la ruta de una reserva; no visto.
- **Que el despliegue del backend con BE-105 haya terminado bien,** y su `FRONTEND_URL` en `develop`.
- El cliente desplegado, a ancho de teléfono; y Android: nadie ha instalado el APK `(backlog FE-30)`.

**Comprobado, para que nadie lo repita:** las pantallas de I4 a 375 y a 1280 px con datos inventados (un toque, una sola pestaña, la dirección intacta, las formas de volver, tres preguntas y ninguna más, entrar desde la
reserva y "atrás" sin repetir un rechazo). Los guiones, con lo que I4 necesitaba, van en `revision-visual.zip`, que tiene David, fuera del repositorio.
