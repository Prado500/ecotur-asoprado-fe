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
> **A8 es nueva (30 dic, 14:16)** y va antes de A7. Se comprobó ese día sobre `9b2ff29`, en `item/be-105`, solo lectura. **A1 y A2 están hechas:** en `develop`
> desde ese día (PR #137), y pasan a "Resuelto". Al cerrar el día, el backend está en `item/be-72` (A3 y A6), verificada y
> decidida, sin plan: lo que David decidió allí está en A6. A8 ya tiene fila, BE-108, después de BE-85.
>
> **David lo cambió el 30 dic (16:43 y 16:45), y manda sobre lo anterior.** Literal: "despues de que termine be-72, seguira lo de la contraseña (recuperarla) y no
> voy a tocar mas el backend para temas del camino del turista". Queda así:
>
> 1. **BE-72** (A3 y A6), en curso.
> 2. **Recuperar la contraseña (A7), con A8 (BE-108) dentro del mismo trabajo:** el enlace va al correo de la cuenta, y ese correo no lo puede cambiar quien encuentre una
>    sesión abierta.
> 3. **Nada más para el turista.** A4 (BE-85) no se hace: el cliente pide cancelar la reserva antes de eliminar la cuenta `(backlog FE-32)`. C3 tampoco, por consecuencia.
> 4. Después, solo lo que pida el camino del administrador, "si hubiere uno (creo que no)".
>
> A David se le dio el mensaje para que lo lleve él; esta sesión no escribe allí.
>
> **Al cerrar el 31 dic: del apartado A no queda nada por pedir.** BE-72 (A3 y A6) está en `develop` desde ese día (PR #138); y BE-110 (A7, con A8), también (PR #139). Los cuatro
> puntos pasan a "Resuelto". Lo que sigue por decidir es B1 y B3.
>
> **El 2 ene (10:50) David decidió la B1: no entra en esta entrega.** Queda por decidir la B3. Ese día entra la C4, que se ve en los correos.
>
> **Cómo se mantiene.** Lo escribe la sesión Mentor del cliente. Un punto hecho pasa a "Resuelto", con su fecha, y no se borra.
> Los números cambiaron el 29 dic: "antes B2" es el que el punto tenía esa mañana.

## Resumen

| Orden | Qué se pide | Tamaño, por lo que toca | Fila del backend | Qué espera |
|---|---|---|---|---|
| **A4** | Borrar una cuenta suelta sus reservas vivas | El borrado que ya existe | BE-85 | **No se hace (David, 30 dic, 16:45):** lo resuelve el cliente |
| **B1** | ASOPRADO cancela una reserva | Solicitud, aprobación y devolución | BE-71 | **No entra en esta entrega (David, 2 ene, 10:50)** |
| **B2** | "Qué incluye", como dato del paquete | Un campo nuevo | No tiene | `(backlog FE-31)`, fase K |
| **B3** | Fechas cerradas para todos los paquetes | Una regla nueva, si hace falta | No tiene | **Que David diga si basta con las franjas** |
| **B4** | El nombre de quien hizo cada cambio en la auditoría | Un dato más en el listado | No tiene | La fase L |
| **B5** | Más contenido del paquete | Tablas nuevas | No tiene | Nada en FE-29 |
| **C1** | Un 500 llega al navegador sin cabeceras CORS | Un manejador general | Cabe en BE-99 | Nada |
| **C2** | El README nombra un servicio que no existe | Una línea en dos archivos | No tiene | Nada |
| **C3** | Los mensajes de la API tratan de usted | Los textos que lee un turista | No tiene | No se hace: consecuencia de lo que David decidió el 30 dic (16:43) |
| **C4** | El botón de los correos no se ve en todos los buzones, y su pie dice 2026 | Una plantilla (`app/core/email.py`) | No tiene | Nada. **Llevado por David el 2 ene (11:06)** |
| **C5** | La regla 3 de los términos promete lo que la aplicación no hace | El texto y su versión (`app/core/terms.py`) | No tiene | Nada. **Llevado por David el 2 ene (11:06); en su local desde las 11:33** |

**Reparto en ítems, decidido por David el 30 dic (09:40):** BE-72 se hace entero, con A3 y A6 juntas, y ningún ítem se parte; sustituye a la
propuesta de la sesión de hacer A3 con la parte sin dinero de A4. A1 y A2 van juntas en BE-105, abierta ese día en el backend. A5 no entra: está en "No entra".

**Ningún punto de A cambia lo que ya lee el camino del administrador** (comprobado el 29 dic, 16:35, `d688510`): A2 toca solo el detalle
que lee el turista, y A3, A4 y A6 producen reservas `cancelled`, un estado que ya existe, se cuenta y se filtra, con su rastro en el
`audit_trail` del detalle del administrador. **El que sí le añade pantallas es B1.**

## A. Primero: el camino del turista

- **A4. Que borrar una cuenta suelte sus reservas vivas.** El cliente ya ofrece borrar la cuenta (fase I). Hoy, una reserva
  `confirmed` de una cuenta borrada ocupa su fecha para siempre (su fila BE-85, con lo que David decidió). **No se hace (David, 30 dic, 16:45):** el
  aviso de borrar la cuenta pide cancelar primero `(backlog FE-32)`.

## B. Después: el camino del administrador y del superadministrador

**Las fases J, K y L del cliente no esperan a nada de este apartado:** el contrato de hoy les alcanza. Esto les añade algo.

- **B1. Que ASOPRADO cancele una reserva,** pagada o no: la pide un administrador y la aprueba un superadministrador (su fila
  BE-71). **No entra en esta entrega (David, 2 ene, 10:50).** Mientras tanto, si ASOPRADO no puede prestar un servicio, el turista cancela y la diferencia se arregla por fuera (ADR-0015 del cliente).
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
- **C2. `README.md:227` y `README.es.md:227` dicen `docker-compose exec web alembic upgrade head`** (antes B5), y el servicio de
  `docker-compose.yml` se llama `api`.
- **C3. Los mensajes que escribe la API tratan de usted** ("Revise su bandeja de entrada", "Ya tiene una reserva sin pagar: páguela…") y el cliente, de tú. El cliente
  los pinta como llegan, así que en una misma pantalla se leen los dos tratos. Propuesto por la sesión el 30 dic. No se hace: David no toca más el
  backend para el turista.

- **C4. El botón de los correos no se ve en yopmail, y el pie dice "© 2026"** (2 ene; capturas de David, en local y en `develop`, en el correo de verificación y en el de la contraseña). Donde el texto anuncia un botón hay un hueco.
  **Leído** en `app/core/email.py:85-87` y en su hoja de estilos: el color del texto, blanco, va en el propio enlace, y el fondo verde, en la clase `.btn` de un `<style>`. **Deducido:** yopmail descarta ese `<style>` y queda blanco sobre blanco.
  **No visto:** Gmail ni Outlook. *Lo arregla* poner también en el enlace el fondo, el relleno y `display: inline-block`. El año está escrito a mano en `:154`. Mientras tanto, el enlace en texto de debajo funciona.
- **C5. La regla 3 de los términos decía que, si ASOPRADO cancela una reserva pagada, se devuelve el 100 % "por la pasarela de pagos" y "se le avisa por correo electrónico"** (2 ene). Con la B1 fuera de la entrega, la aplicación no hace ninguna de las dos cosas. **Texto nuevo,
  decidido por David (11:06):** "3. Si ASOPRADO no puede prestarle el servicio de una reserva que usted ya pagó, se le devuelve el 100 % de lo que pagó. La devolución la hace ASOPRADO por fuera de la aplicación." El cliente no cambia: lee la versión de su ruta.

## D. Para saber: no hace falta hacer nada

- **D1. No hay una ruta pública para un solo paquete.** El cliente pide el catálogo entero y busca en él; con seis paquetes no pesa
  `(ADR-0007)`.
- **D2. Las fotos se guardan como llegan,** hasta 10 por paquete, sin reducirlas.
- **D3. Los paquetes de la demostración** tienen nombres, textos y fotos nuevos desde el 28 dic en el backend local de David, no en
  `develop`; los carga un guion fuera de los dos repositorios (`C:\projects\ecotur-fotos`).
- **D4. Los 409 de `POST /reservas/` no traen un código que diga la causa.** El cliente lo resuelve pidiendo las reservas `pending` del
  turista después de un 409. **Desde el 31 dic pesa menos:** quien vuelve de Wompi con la flecha ya no cae en la página de confirmar, donde podía leer "La fecha elegida ya está reservada" de su propia reserva `(ADR-0012)`.
- **D5. RNF-01, el apartado visible de los términos y la política,** lo pone el cliente en el pie, con las dos rutas que ya existen `(backlog FE-37)`. Lo que falta no es código: el texto definitivo de ASOPRADO (su BE-93).
- **D6. Para promover a `staging`, cliente y backend van juntos:** el cliente necesita BE-98, BE-96 y BE-105, que solo están en `develop`; y el backend no recibe allí la recuperación de contraseña hasta que el cliente tenga su página.

## No entra

- **A5. Que el nombre de un paquete se guarde como lo escribe quien administra** (antes B2). `.title()`, en `format_service_name`
  (`app/schemas/service.py:106`), lo deja en "Cabalgata Guiada Y Día De Finca Con Almuerzo Campesino". **David, 29 dic (16:35): "desde
  ya te digo que no entra".** El cliente lo pinta como llega.

## Acuse de recibo de `docs/para-el-cliente.md` (su versión 1.3, 31 dic)

**Puesto al día el 31 dic:** cambian los bloques 3 y 11, y entran el 12 y el 13; los bloques 2 a 9 no se volvieron a medir ese día. **La sesión del cliente sabe que BE-72 está en `develop`.** El 30 dic (18:18) habían cambiado los
bloques 1, 3, 4, 10 y 11. David recorrió el 30, contra su backend
local, el registro, la verificación, el detalle de una reserva pagada, el perfil y la eliminación de una cuenta.

Leído entero el 29 dic (14:16). Lo que el cliente hace hoy con cada bloque, medido en `lib/` sobre `ee21c7c`, en la rama
`item/fe-29`, que no está mezclada. "Implementado" es que el código existe y sus pruebas pasan con dobles. **Los bloques 2 y 3 los
recorrió David el 29 dic contra su backend local y el sandbox de Wompi:** reserva, pago rechazado y pago aprobado.

| Bloque | Estado en el cliente |
|---|---|
| 1. El registro envía dos versiones | Implementado (FE-29, fase I2): lee los dos textos de sus rutas y envía la versión de cada uno; el turista ya no envía `data_consent` `(backlog FE-28)` |
| 2. Ver los días y reservar | Implementado (FE-29, fases F y G) |
| 3. Pagar | Implementado (FE-29, fases G, I, I4, I6 e I7): con un toque, en la misma pestaña y desde la página de la reserva; un rechazo se dice también a quien vuelve sin la transacción |
| 4. Historial y detalle | Implementado (FE-29, fases I e I3): los cinco grupos, los filtros por estado y por fechas, y el detalle con sus pagos aprobados |
| 5. Antelación mínima | Se lee y se pinta. Escribirla, y `reservations_left_outside`, van en la fase K |
| 6. Buscar cuentas | Va en la fase L. Hasta entonces, el tablero enseña solo las primeras 20 |
| 7. Auditoría | Lista por páginas. Los filtros entran al reescribir la fase L |
| 8. Reservas para un admin | Implementado (FE-29, fase J, `a643ba5`): listado con búsqueda, filtros y orden, y el detalle con pagos e historial. Falta que David lo mire, y `develop`. No se usan `cedula`, `created_from` ni `created_to` |
| 9. Panel de paquetes y métricas | Va en la fase J2, sin escribir. De la J, solo los nombres de los paquetes para un filtro |
| 10. Avisar de cada vista | Implementado (FE-29, fase I3) |
| 11. Volver de Wompi y pagos no aprobados | Implementado (FE-29, fase I4, `5d86456`), en el `develop` del cliente desde el 31 dic (PR #31). **Visto el 31 dic por David en local, con Wompi y un túnel:** el número que enseña Wompi es el que da la API en `payments` y en `unapproved_payments`; la dirección de vuelta la escribió a mano. **La vuelta con "Volver al comercio",** vista por él en `develop` el mismo día, con un rechazo y con un pago aprobado: el número de la dirección es el de la respuesta |
| 12. Cancelar, y la devolución | Lo del turista, implementado (FE-29, fase I8, `2c5ba35`) y visto por David en local, sin pagar y pagada; eliminar la cuenta pide cancelar antes. En `develop` del cliente desde el 2 ene (PR #32). Lo del administrador, implementado en la fase J `(backlog FE-35)`; falta que David lo mire, y `develop` |
| 13. Recuperar la contraseña, y el correo de una cuenta | Implementado (FE-29, fase I9, `7e8443f`): pedir el enlace, `/restablecer-contrasena` y `no-referrer`. Visto por David en local y, desde el 2 ene, en `develop` (PR #32), con un correo de verdad: la página ya está publicada allí. **A `staging`, cliente y backend van juntos (D6).** El perfil ya no envía el correo. **El cliente recorta los espacios de los extremos de la contraseña, y lo seguirá haciendo** (2 ene; su ADR-0014): el registro de la API también los recorta, y el inicio de sesión no (Residual 1 de BE-110). Si el registro dejara de hacerlo, hay que avisar al cliente. El aviso al administrador va en la fase L |

**Lo que el backend preguntó:**

1. **A qué ruta vuelve el turista tras pagar:** al detalle de la reserva que pagó, `/#/mis-reservas/<id de la reserva>` del cliente web, en la misma pestaña
   (decidido por David el 29 dic, 15:39, y el 30, 10:57).
2. **Si el turista puede corregir sus datos y borrar su cuenta:** sí, en el perfil: nombres, apellidos y celular. **El correo no, desde el 30 dic** (A8). David lo
   recorrió ese día contra su backend local.
3. **Qué bloques usa ya el cliente:** la tabla de arriba.
4. **Las siete preguntas sobre BE-110:** respondidas el 31 dic por la sesión del cliente, leídas en su código (`8f0371d`). Lo que quedó acordado está bien recogido en su documento.

**Las diez pruebas de punta a punta en `develop`** (pedidas por la sesión del backend el 31 dic). El cliente publicó I8 e I9 el 2 ene (PR #32), y David las recorre allí.

- **Hechas, y bien, de la 1 a la 9:** registro y verificación, también con un segundo enlace (1); un pago rechazado y otro aprobado en la misma reserva (2 y 3, el 31 dic); cancelar sin pagar y reservar otra (4); la misma en dos pestañas, 409 (5); los textos
  legales sin sesión (6); pedir el enlace con un correo con cuenta y con otro sin ella, con el mismo texto (7); contraseña débil rechazada y enlace usado que no sirve (8); y que cambiarla cierra la sesión de otro navegador (9). Además: cancelar una pagada
  anuncia y deja pendiente el mismo valor, $144.000 de $180.000; a una cuenta ya verificada no le llega otro correo de verificación, y la contraseña anterior deja de servir.
- **Espera a la fase L:** un administrador que cambia el correo de un turista (10).

## Resuelto

- **A3 y A6, el turista cancela su reserva, sin pagar o pagada:** `(backlog BE-72)`, PR #138, 31 dic; su ADR-0047. La devolución la hace ASOPRADO por fuera y un administrador la marca. El contrato, en el bloque 12.
- **A7 y A8, recuperar la contraseña, y que nadie cambie su propio correo:** `(backlog BE-110)`, con BE-108 dentro; su ADR-0048. PR #139, 31 dic. El contrato, en el bloque 13. Vale también
  para la cuenta propia de un administrador; un superadministrador sí cambia el suyo.
- **A1, Wompi devuelve al turista a la reserva que pagó, y A2, el turista puede saber que un pago suyo no se aprobó:** `(backlog BE-105)`, PR #137, 30 dic. El contrato, en
  el bloque 11 de `docs/para-el-cliente.md`. Sin ver todavía: el id de la vuelta dentro de `unapproved_payments`, que pide un rechazo de punta a punta en `develop`.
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
