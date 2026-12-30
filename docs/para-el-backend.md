# Para el backend: lo que el cliente necesita de él, por orden de prioridad

> **Qué es.** Lo que las sesiones Mentor del cliente han visto que toca al backend (`C:\projects\ecotur-asoprado`). Este
> repositorio no escribe allí: **David lleva este documento a la sesión Mentor del backend.** Su espejo es
> `docs/para-el-cliente.md`, en el repositorio del backend, que escribe la sesión de allá y esta solo lee.
>
> **Vale a hoy.** Cada petición se volvió a comprobar el **29 dic 2026, 16:00–16:01**, solo lectura, sobre `d688510` de la rama
> `item/be-102`: todo lo de los apartados A, B y C sigue sin estar. Lo que ya se hizo está en "Resuelto".
>
> **El orden lo fijó David el 29 dic (15:39 y 15:59).** Al terminar el ítem en curso (BE-102): primero, todo lo que haga falta
> para que el camino del turista funcione entero y use de punta a punta lo que el backend le permite (A). Después, el camino del
> administrador y del superadministrador, a la par con las fases J, K y L del cliente (B). Al final, lo demás (C). **Dentro de
> cada apartado va arriba lo que se hace antes.** El orden dentro de cada uno lo propone la sesión del cliente.
>
> **David lo precisó el 30 dic (09:40 y 09:49), y eso manda:** A1 y A2; después BE-72 entero (A3 y A6, juntas); después BE-85 (A4); y después A7,
> **que no se hace si el 6 de enero no se ha empezado.**
> **Ningún ítem se parte.** La prueba de la vuelta de Wompi, que A1 esperaba, está hecha. El cliente avanza en paralelo y no espera: usa lo
> que esté terminado cuando le toque. BE-102 está en `develop` desde el 30 dic (PR #136), y sobre `4a19778` A1 y A2 siguen sin estar; lo demás no se
> volvió a medir ese día.
>
> **A8 es nueva (30 dic, 14:16)** y va antes de A7. Se comprobó ese día sobre `9b2ff29`, en `item/be-105`, solo lectura.
>
> **Cómo se mantiene.** Lo escribe la sesión Mentor del cliente. Un punto hecho pasa a "Resuelto", con su fecha, y no se borra.
> Los números cambiaron el 29 dic: "antes B2" es el que el punto tenía esa mañana.

## Resumen

| Orden | Qué se pide | Tamaño, por lo que toca | Fila del backend | Qué espera |
|---|---|---|---|---|
| **A1** | Wompi devuelve al turista al cliente (`redirect-url`) | Un parámetro en el adaptador de Wompi y un ADR | **BE-105** (30 dic), las dos en un ítem | Que diga si puede llevar el id de la reserva. La espera la fase I4 del cliente |
| **A2** | El turista puede saber que un pago no se aprobó | El detalle de su reserva y un ADR | **BE-105** (30 dic), las dos en un ítem | **La fase I4 del cliente** |
| **A3** | El turista cancela su reserva **sin pagar** | Una ruta nueva, sin dinero | BE-72, entero, con A6 | `(backlog FE-32)` |
| **A6** | El turista cancela su reserva **pagada** | Devolver dinero por la pasarela | BE-72, entero, con A3 | `(backlog FE-32)` |
| **A4** | Borrar una cuenta suelta sus reservas vivas | El borrado que ya existe | BE-85 | Nada: el cliente ya borra cuentas |
| **A8** | Un turista no cambia su propio correo | Una regla en la política de acceso y sus pruebas | No tiene | Nada: el cliente deja de enviarlo en la fase I5. **Va antes de A7** |
| **A7** | Recuperar la contraseña | Dos rutas y un correo | No tiene | Que BE-85 esté hecha. **Si el 6 de enero no se ha empezado, no se hace** (David, 30 dic) |
| **B1** | ASOPRADO cancela una reserva | Solicitud, aprobación y devolución | BE-71 | La fase J, si entra |
| **B2** | "Qué incluye", como dato del paquete | Un campo nuevo | No tiene | `(backlog FE-31)`, fase K |
| **B3** | Fechas cerradas para todos los paquetes | Una regla nueva, si hace falta | No tiene | **Que David diga si basta con las franjas** |
| **B4** | El nombre de quien hizo cada cambio en la auditoría | Un dato más en el listado | No tiene | La fase L |
| **B5** | Más contenido del paquete | Tablas nuevas | No tiene | Nada en FE-29 |
| **C1** | Un 500 llega al navegador sin cabeceras CORS | Un manejador general | Cabe en BE-99 | Nada |
| **C2** | El README nombra un servicio que no existe | Una línea en dos archivos | No tiene | Nada |

**Reparto en ítems, decidido por David el 30 dic (09:40):** BE-72 se hace entero, con A3 y A6 juntas, y ningún ítem se parte; sustituye a la
propuesta de la sesión de hacer A3 con la parte sin dinero de A4. A1 y A2 van juntas en BE-105, abierta ese día en el backend. A5 no entra: está en "No entra".

**Ningún punto de A cambia lo que ya lee el camino del administrador** (comprobado el 29 dic, 16:35, `d688510`): A2 toca solo el detalle
que lee el turista, y A3, A4 y A6 producen reservas `cancelled`, un estado que ya existe, se cuenta y se filtra, con su rastro en el
`audit_trail` del detalle del administrador. **El que sí le añade pantallas es B1.**

## A. Primero: el camino del turista

- **A1. Que Wompi devuelva al turista: `redirect-url` en la dirección de pago** (antes B3). Decidido por David el 29 dic (15:39): el
  pago se abre en la misma pestaña y vuelve a sus reservas. **Es código, no solo un ADR.**
  - **La dirección, cambiada por David el 30 dic (10:57):** la del cliente web de cada entorno, seguida de `/#/mis-reservas/<id de la reserva>`, con un
    solo `/#` (en `staging`, `FRONTEND_URL` ya termina en `/#`: su fila BE-105). Antes se pedía la lista, `/#/mis-reservas`. **Por qué el id de la reserva:** al
    volver, el cliente se carga de nuevo y no recuerda qué se estaba pagando; y buscar "la que está sin pagar" falla cuando el pago ya se confirmó.
  - **La prueba de David, hecha el 30 dic** (la recogió la sesión del backend): Wompi respeta el `#` y añade al final `?id=<transacción>&env=test`; vuelve
    también tras un rechazo; no vuelve solo, sino con un botón; y responde 403 si la vuelta es a `localhost`.
  - **Qué se toca:** `WompiAdapter.start_payment` arma la consulta con `urlencode`, y ahí entra un parámetro más. La firma no lo
    cubre (`signature_of` recibe referencia, monto, moneda, hora límite y secreto), así que no cambia. El adaptador necesita
    recibir la dirección. ADR-0035, punto 2, dice que no se envía porque el cliente no tenía pantalla: se cambia por la vía de
    ADR-0009.
  - **Para probarlo en `develop`:** Wompi guarda una sola URL de eventos por ambiente (`docs/CONTEXT.md` del backend, §4). Si el
    entorno de pruebas quedó apuntando al túnel de David, `develop` cobra y nunca se entera.
- **A2. Que el turista pueda saber que un pago suyo no se aprobó.** Hoy `GET /reservas/mias/{id}` le da solo los aprobados
  (ADR-0042, punto 3), y David vio la pantalla decir "Estamos confirmando tu pago" después de un rechazo.
  - **Se pide:** en ese detalle, también las transacciones que terminaron sin aprobarse, cada una con su
    `gateway_transaction_id` y su `status`. Ni el motivo ni el medio de pago hacen falta.
  - **Por qué por transacción y no "el último intento":** David puso como condición que no haya falsos positivos. Wompi devuelve
    al turista con el `id` de su transacción, y tras un rechazo se puede pagar otra vez con la misma referencia (ADR-0036). El
    cliente dirá "no fue aprobado" solo si ese `id` está en la lista con ese resultado.
- **A3. Que el turista cancele su reserva sin pagar.** Hoy, quien reserva y se arrepiente no puede reservar otra cosa hasta que pasen
  30 minutos (visto por David el 29 dic). *Mientras tanto:* el cliente lo lleva a pagarla. Va con A6, en BE-72 entero (David, 30
  dic). El documento de requisitos no pide ninguna de las dos.
- **A4. Que borrar una cuenta suelte sus reservas vivas.** El cliente ya ofrece borrar la cuenta (fase I). Hoy, una reserva
  `confirmed` de una cuenta borrada ocupa su fecha para siempre (su fila BE-85, con lo que David decidió). La parte pagada depende de
  A6.
- **A6. Que el turista cancele su reserva pagada,** con la política que David ya decidió (su fila BE-72). Es lo más grande de este
  apartado, porque devuelve dinero por la pasarela.
- **A8. Que un turista no cambie su propio correo.** Decidido por David el 30 dic (14:05 y 14:16): lo pide a ASOPRADO por correo, y ASOPRADO lo cambia.
  - **Hoy:** `PATCH /usuarios/{cedula}` acepta `email` en la cuenta propia (`UserAccessPolicy.assert_can_update` solo frena `role` e `is_active`), sin pedir la
    contraseña y sin comprobar que el correo nuevo sea suyo. David lo probó en su backend local: lo cambió y entró con el nuevo.
  - **El riesgo:** nadie cambia la cuenta de otro desde la suya, pero quien encuentre una sesión abierta se la puede llevar a su correo, y con A7 hecha podría
    además poner otra contraseña. También deja escribir un correo ajeno, y su dueño ya no podría registrarse.
  - **Se pide:** 403 cuando un turista envía `email` sobre su propia cuenta. Un administrador sigue pudiendo cambiar el de un turista: es el camino que queda, y el
    panel ya tiene ese campo. **Quitarlo solo de la pantalla no basta:** la ruta seguiría abierta.
  - **Por decidir allí con David:** si vale también para la cuenta propia de un administrador y de un superadministrador. Este último no tiene a nadie por encima
    que se lo cambie. En el cliente, el perfil deja de ofrecerlo a todos.
  - **Por qué antes de A7:** la recuperación manda el enlace al correo de la cuenta; mientras ese correo se pueda cambiar sin más, quien lo cambia se queda con ella.
  - **Más adelante, si se quiere que lo haga el turista:** OWASP pide la contraseña actual, dejar el cambio pendiente y confirmarlo desde los dos correos, el viejo
    y el nuevo (Authentication Cheat Sheet, sin segundo factor).
- **A7. Recuperar la contraseña.** David dijo el 25 dic que "sí se tendrá", y el cliente conserva un enlace y una pantalla que hoy solo
  dicen que no está disponible: una puerta que no lleva a nada. El documento de requisitos no la pide, y en el
  backend salió del alcance (BE-11 y BE-52). **Va después de BE-85 (David, 30 dic).** Si el
  6 de enero el backend no la ha empezado, no se hace, y tampoco su fase en el cliente.

## B. Después: el camino del administrador y del superadministrador

**Las fases J, K y L del cliente no esperan a nada de este apartado:** el contrato de hoy les alcanza. Esto les añade algo.

- **B1. Que ASOPRADO cancele una reserva,** pagada o no: la pide un administrador y la aprueba un superadministrador (su fila
  BE-71). En el cliente no está en ninguna fase; se decide al reescribir la J.
- **B2. Lo que incluye un paquete, como dato** (antes C1). Etiquetas cortas, de hasta cinco palabras (refrigerio, transporte, guía),
  que quien administra elige al crear y al editar un paquete. *Mientras tanto:* el cliente las lee del último párrafo de
  `description` cuando empieza por `Incluye:` `(ADR-0009; backlog FE-31)`.
- **B3. Fechas cerradas para todos los paquetes** (antes C3): el 24, el 25 y el 31 de diciembre, y del 1 al 6 de enero. **Ya se puede
  lograr sin código,** paquete por paquete, con el modo `date_ranges` y franjas que salten esos días. Una regla para todos a la vez sí
  pide código. A hoy no está puesta de ninguna forma: el 29 dic el calendario dejó elegir el 31. El cliente no las oculta por su
  cuenta, porque la API seguiría aceptando la reserva.
- **B4. El nombre de quien hizo cada cambio en la auditoría** (antes C4). La API responde `performed_by` con la cédula, y el cliente no
  puede resolverla: un administrador corriente solo lista turistas. *Mientras tanto:* se muestra la cédula.
- **B5. Más contenido del paquete** (antes C2): dónde empieza, sus paradas, cada una con su foto y unas líneas, y preguntas frecuentes.
  *Mientras tanto:* el cliente pinta la descripción por párrafos, en 1000 caracteres como mucho.

## C. Al final: calidad

- **C1. Un 500 por una excepción sin manejar sale sin cabeceras CORS** (antes B1). El navegador lo recibe como un fallo de red
  `(backlog FE-01)`. Sigue sin haber un manejador general en `app/main.py`: solo los de validación, integridad y dominio. *Mientras
  tanto:* el cliente dice "no llegó respuesta" sin afirmar una causa.
- **C2. `README.md:224` y `README.es.md:224` dicen `docker-compose exec web alembic upgrade head`** (antes B5), y el servicio de
  `docker-compose.yml` se llama `api`.

## D. Para saber: no hace falta hacer nada

- **D1. No hay una ruta pública para un solo paquete.** El cliente pide el catálogo entero y busca en él; con seis paquetes no pesa
  `(ADR-0007)`.
- **D2. Las fotos se guardan como llegan,** hasta 10 por paquete, sin reducirlas.
- **D3. Los paquetes de la demostración** tienen nombres, textos y fotos nuevos desde el 28 dic en el backend local de David, no en
  `develop`; los carga un guion fuera de los dos repositorios (`C:\projects\ecotur-fotos`).
- **D4. Los 409 de `POST /reservas/` no traen un código que diga la causa.** El cliente lo resuelve pidiendo las reservas `pending` del
  turista después de un 409.

## No entra

- **A5. Que el nombre de un paquete se guarde como lo escribe quien administra** (antes B2). `.title()`, en `format_service_name`
  (`app/schemas/service.py:106`), lo deja en "Cabalgata Guiada Y Día De Finca Con Almuerzo Campesino". **David, 29 dic (16:35): "desde
  ya te digo que no entra".** El cliente lo pinta como llega.

## Acuse de recibo de `docs/para-el-cliente.md` (su versión 1.1, 29 dic)

Leído entero el 29 dic (14:16). Lo que el cliente hace hoy con cada bloque, medido en `lib/` sobre `ee21c7c`, en la rama
`item/fe-29`, que no está mezclada. "Implementado" es que el código existe y sus pruebas pasan con dobles. **Los bloques 2 y 3 los
recorrió David el 29 dic contra su backend local y el sandbox de Wompi:** reserva, pago rechazado y pago aprobado.

| Bloque | Estado en el cliente |
|---|---|
| 1. El registro envía dos versiones | **No implementado, y el registro está roto contra el backend de hoy.** El cliente envía `accepted_terms_version` y `data_consent` (`lib/services/user_service.dart:41-49`); no pide `GET /usuarios/politica-de-datos` ni envía `accepted_privacy_policy_version`, que es obligatoria: todo registro recibe 422 `(backlog FE-28)`. Va en la fase I2 |
| 2. Ver los días y reservar | Implementado (FE-29, fases F y G) |
| 3. Pagar | Implementado (FE-29, fases G e I) |
| 4. Historial y detalle | **En parte.** Los cuatro grupos, de 20 en 20 (fase I). Faltan `group=all`, los filtros por estado y por fechas, y el detalle con la fecha y la referencia del pago: fase I3 |
| 5. Antelación mínima | Se lee y se pinta. Escribirla, y `reservations_left_outside`, van en la fase K |
| 6. Buscar cuentas | Va en la fase L. Hasta entonces, el tablero enseña solo las primeras 20 |
| 7. Auditoría | Lista por páginas. Los filtros entran al reescribir la fase L |
| 8. Reservas para un admin | Va en la fase J, escrita sobre el contrato anterior: sin nombre, correo, búsqueda ni detalle |
| 9. Panel de paquetes y métricas | Entra al reescribir la fase J |
| 10. Avisar de cada vista | Va en la fase I3 |

**Lo que el backend preguntó:**

1. **A qué ruta vuelve el turista tras pagar:** al detalle de la reserva que pagó, `/#/mis-reservas/<id de la reserva>` del cliente web, en la misma pestaña
   (decidido por David el 29 dic, 15:39). El detalle y lo que falta probar, en A1.
2. **Si el turista puede corregir sus datos y borrar su cuenta:** sí, en el perfil (fase I, `e8c04f2`), con pruebas y sin
   comprobar todavía contra el backend.
3. **Qué bloques usa ya el cliente:** la tabla de arriba.

## Resuelto

- **Verificar el correo en Brave** (antes B4, "por comprobar"): **no es del backend ni del navegador.** El 30 dic (12:00) falló igual en Chrome y en Brave. El enlace del
  correo abre el cliente en `127.0.0.1:3000` y la API local de David solo admite el origen `localhost:3000`, así que la petición previa recibe un 400. Reproducido por
  la sesión con el `CORSMiddleware` de Starlette. Se arregla en el `.env` local, con `FRONTEND_URL=http://localhost:3000/#`, como dice `.env.example`; su
  bitácora del 10 nov ya lo contaba. Que el `.env` tenga `127.0.0.1` está deducido del enlace: no se leyó. En `develop` no se ha comprobado.
- **HU-09, el detalle de una reserva con su pago y los filtros del historial:** `(backlog BE-95)`, PR #133, 28 dic.
- **HU-08, las métricas por paquete:** las cuentas, el valor confirmado y la conversión, `(backlog BE-75)`, PR #134, 28
  dic; las visualizaciones, `(backlog BE-96)`, PR #135, 29 dic.
- **HU-10, el nombre y el correo del turista en el listado, y su búsqueda:** `(backlog BE-95)`, PR #133, 28 dic.
- **HU-12, los filtros de la auditoría:** `(backlog BE-94)`, PR #132, 26 dic.
- **RNF-01, la política de tratamiento de datos:** `GET /usuarios/politica-de-datos`, y se guarda la versión que
  aceptó cada cuenta, `(backlog BE-98)`, PR #131, 26 dic.
- **BE-97, los listados de cuentas con páginas, búsqueda y filtro por rol:** mezclada y desplegada en `develop` el
  26 dic (11:49). El tablero de usuarios del cliente la usa en la fase L de FE-29.
