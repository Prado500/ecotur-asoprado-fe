# Relevo entre sesiones Mentor

> **Escrito el 30 dic 2026 a las 16:28 y repasado a las 16:46** (hora de `date`) por la sesión Mentor que abrió ese día a las 09:34. Se reescribe entero en cada cierre; los
> anteriores están en el historial de `git`. Es un punto de partida, no una fuente de verdad: si algo de aquí contradice a otro archivo, manda el dueño del
> dato (`docs/CONTEXT.md` §0) y se le dice a David.

## 1. Dónde está el trabajo, y cómo comprobarlo

| Afirmación | Cómo se comprueba |
|---|---|
| Rama `item/fe-29`; arriba, el commit "docs(item-fe29): close the day with I5 approved", y debajo `a4894f0` | `git --no-optional-locks log --oneline -3` |
| Árbol limpio, y la rama en el remoto y al día | `git --no-optional-locks status -sb` nombra `origin/item/fe-29`, sin `ahead` y sin archivos |
| FE-29: fases A a I, I2, I3 e I5 hechas y auditadas en PASS. A a I están en `develop` (PR #30); I2, I3 e I5, solo en la rama | `docs/deuda/FE-29/progress.json`; `git --no-optional-locks log --oneline origin/develop -1` da `038d4a3` |
| I4 es la fase que sigue en `progress.json`, y **no está aprobada: no se lanza `/implementar-item FE-29`** | `current_target` en `progress.json`; "BLOQUEADA" en la fase I4 de `plan.md` |
| Compuerta en verde, 423 pruebas, 72 `testWidgets` (corrida del auditor de I5) | último bloque de `docs/deuda/FE-29/gaps.md`; la corre David: `dart tool/check.dart` |
| A1 y A2 están en el `develop` del backend desde `ce29502` (PR #137). Si `develop` avanzó, sigue siendo cierto | en el backend, `git --no-optional-locks log --oneline origin/develop` contiene ese commit; y `docs/para-el-cliente.md`, bloque 11 |

## 2. Lo primero que hace la sesión que entra

1. **Poner al día la fase I4** (pagar en la misma pestaña, con un toque, y volver de Wompi al detalle de la reserva) y llevársela a David para que la apruebe, con el
   ADR-0010 que lleva dentro. Está escrita de antes de saber cómo vuelve Wompi. Lo que cambia, para una enmienda nueva (la 16):
   - La vuelta es al detalle, no a la lista: Enmienda 14, que ya reescribe sus mínimos 4 y 5.
   - Tres sitios que todavía dicen que se vuelve a "Mis reservas": el punto 3 del ADR-0010, el mensaje de commit de la fase y su lista de archivos, hecha para la lista.
   - El contrato, que el plan dejó en blanco: bloque 11 de `docs/para-el-cliente.md` del backend (`unapproved_payments` y la forma de la dirección).
   - **Quien vuelve sin sesión:** ese bloque pide que la ruta se conserve mientras se inicia sesión, y hoy el cliente manda a la portada sin decir nada
     (`AppRoutes.redirect`, en `lib/app_router.dart`). El plan lo dejó como residual. Hay que proponerle algo.
   - El 409 al pagar, que hoy deja "Pendiente de pago" arriba y "ya no se puede pagar" al lado: lo cubre su mínimo 6, pensado para la lista.
   - La línea base: 423 pruebas y 72 `testWidgets`.
2. **Medirla antes de escribirla,** como se hizo con I5: los cambios en una copia, compilada y mirada en el contenedor de la sesión (`docs/CONTEXT.md` §6, "Qué puede medir la
   sesión"). Los guiones de esa revisión (la API falsa y las capturas) están en `revision-visual.zip`, que tiene David, fuera del repositorio: si no lo adjuntó, se le pide.
   Con I5 funcionó: apareció un servicio que faltaba pasar, y la fase salió a la primera.
3. Cuando David apruebe: la enmienda, su commit y `/implementar-item FE-29`.

**El camino, en este orden: I4; un PR a `develop`; J, K y L reescritas; otro PR** (`docs/CONTEXT.md` §4). Primero todo el turista y después todo el administrador.

## 3. Decidido por David y sin ejecutar

- Volver de Wompi al detalle de la reserva, "para probar": lo juzga en la parada visual de I4 (Enmienda 14).
- Un PR a `develop` al terminar I4, y otro al terminar L.
- **Cancelar una reserva (BE-72 del backend, en curso):** la devolución la hace ASOPRADO por fuera, el turista ve cuánto se le devuelve y un administrador la marca. Lo decidido, en A6
  de `docs/para-el-backend.md`; en el cliente, `(backlog FE-32)` y `(backlog FE-35)`. **No se diseña hasta que el backend publique rutas y campos. No toca a I4.** FE-35, las
  devoluciones que marca un administrador, va en la fase J (David, 16:43).
- **El backend, para el turista, hace dos cosas más y ninguna otra** (David, 16:43 y 16:45): terminar BE-72, y recuperar la contraseña con BE-108 dentro (que un turista no cambie
  su propio correo). El camino del turista se cierra con ellas.
- **BE-85 no se hace; lo resuelve el cliente:** con una reserva activa, el aviso de eliminar la cuenta pide cancelarla primero. Va en la fase de cancelar `(backlog FE-32)`.
- J, K y L se reescriben sobre el contrato de hoy antes de correrlas. No se corren como están.

## 4. Espera respuesta de David

1. **La aprobación de I4 y del ADR-0010,** cuando estén al día. Dentro van dos textos: "Tendrás 30 minutos para pagarla", que escribe un plazo que en el backend es un
   ajuste, y qué lee quien vuelve sin sesión.
2. **Dos pruebas de dinero** (que el detalle pinte los pagos y el aviso de devolución): primer opcional de la auditoría de I3. La sesión propone que entren en I4.
3. **Cancelar por parte de ASOPRADO** (B1): si entra, antes de reescribir la J.
4. **Las fechas cerradas** (B3): ¿basta con las franjas de cada paquete, sin código?
5. La severidad y los criterios de `(backlog FE-32)` a `(backlog FE-35)`.
6. Qué pasa con la pantalla de contraseña si el 6 de enero el backend no ha empezado A7.


De una en una y en pocas líneas. De la 3 a la 6, ninguna frena nada hasta terminar I4.

## 5. Propuesto por la sesión y sin decidir: no presentarlo como decidido

- Que las dos pruebas de dinero entren en I4.
- Dejar sin arreglar los detalles menores de `(backlog FE-34)` hasta ver si sobra tiempo.
- Que un enlace de verificación vencido siga pidiendo un toque antes de decirlo: la sesión lo recomendó, y David aprobó I5 así, sin hablar de eso.
- El orden dentro de cada apartado de `docs/para-el-backend.md`. El orden entre apartados sí es de David.

## 6. Dónde se equivocó la sesión que sale, para no repetirlo

- **Tenía delante una prueba que exigía lo que la fase quitaba y no lo dijo:** `test/ui_render_test.dart` pedía el logo del diálogo, e I2 quedó parcial. Antes de aprobar una
  fase se busca en `test/` lo que cambia.
- **Habló de cambios mientras corría `/implementar-item`,** y David detuvo la corrida creyendo que hacía falta. Se le dice siempre si la corrida sigue.
- **Le dio a David una prueba de Wompi con vuelta a `localhost`,** que Wompi rechaza con un 403. No se comprobó antes.
- **Leyó mal un límite de David** (A7: el 6 de enero vale para los dos repositorios).
- **Le pidió abrir un enlace vencido y no dejó claro que el cambio sale después de tocar el botón.** Un paso para él lleva el gesto y lo que debe ver.

## 7. No comprobado

- **La vuelta de Wompi con el cliente:** nadie la ha visto. No se puede en local. Tampoco el id de un pago rechazado dentro de `unapproved_payments`, que pide un rechazo de punta a
  punta en `develop`.
- **Que el despliegue del backend con BE-105 haya terminado bien:** el PR está mezclado; su CD, no visto.
- **Dónde se hará la parada visual de I4:** un túnel hacia el equipo de David, o `develop` tras el PR. Lo segundo desplegaría I4 sin mirar.
- **El `.env` del backend de David:** que su `FRONTEND_URL` tenía `127.0.0.1` se dedujo del enlace del correo. El 30 dic por la tarde los enlaces abrieron en `localhost`; si es
  por el cambio o porque los editó a mano, no se preguntó.
- El cliente desplegado, a ancho de teléfono; y Android: nadie ha instalado el APK `(backlog FE-30)`.

**Comprobado, para que nadie lo repita:** el registro, la verificación, pedir otro enlace, el perfil, eliminar una cuenta, el detalle de una reserva pagada y el 409 de una reserva sin
pagar, por David contra su backend local (30 dic). Y las pantallas de I2, I3 e I5, a 375 y a 1280 px, por la sesión, con datos inventados.
