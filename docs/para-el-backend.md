# Para el backend: lo que el cliente necesita decirle

> **Qué es.** La lista, en un solo sitio, de lo que las sesiones Mentor del cliente han visto que toca al backend
> (`C:\projects\ecotur-asoprado`). Este repositorio no escribe allí: **David lleva este documento a la sesión Mentor
> del backend** cuando toque. Nace el 29 dic 2026 por decisión suya; antes, estos textos vivían en `docs/CONTEXT.md` §5.
>
> **Cómo se usa.** El backend y el cliente trabajan a la par. Cuando el backend cumpla con el documento de
> requisitos y el cliente tenga terminados el camino del turista y el del administrador, y verificado que cumple
> con él, cada uno recibe el traspaso del otro y David decide qué merece el tiempo y qué no. Hasta entonces esto se
> acumula; nada de aquí bloquea al cliente, que en cada punto dice qué hace mientras tanto.
>
> **Cómo se mantiene.** Lo escribe la sesión Mentor del cliente. Cada punto dice qué se vio, con qué evidencia,
> qué hace el cliente mientras tanto y qué se pide. Un punto resuelto no se borra: pasa a "Resuelto", con su fecha.
> **Estado de todos los puntos abiertos al 29 dic: sin llevar,** salvo donde se dice otra cosa.

## A. Lo que el documento de requisitos pide y la API no hace hoy

Anotado por decisión de David del 23 dic; el backend todavía no tiene filas para ello. El cliente muestra lo que la
API da.

| # | Historia | Qué falta en la API |
|---|---|---|
| A1 | HU-09 | El detalle de una reserva con la fecha y la referencia de su pago; y el filtro del historial por fechas |
| A2 | HU-08 | Las visualizaciones por paquete, las cuentas por paquete y el valor total de lo confirmado |
| A3 | HU-10 | El nombre y el correo del turista en el listado de reservas del administrador, y la búsqueda por ellos |
| A4 | HU-12 | Los filtros de la auditoría por usuario, por acción y por fechas |
| A5 | RNF-01 | La política de tratamiento de datos: una ruta pública que responda versión y texto, como `GET /usuarios/terminos`; y decidir si se guarda qué versión autorizó cada cuenta `(backlog FE-28)`. La sesión se lo dio a David el 24 dic; si lo llevó, no consta |

**La recuperación de contraseña.** David dijo el 25 dic que "sí se tendrá", y el cliente conserva su pantalla. El
backend no tiene una fila que la haga entrar (su backlog, BE-11 y BE-52). Con qué ruta y cuándo, sin decidir.

## B. Fallos e incoherencias vistos desde el cliente

- **B1. Un 500 por una excepción sin manejar sale sin cabeceras CORS.** El cliente web lo recibe como un fallo de
  red y no puede distinguirlo de que la API esté caída `(backlog FE-01)`. *Mientras tanto:* el cliente dice "no
  llegó respuesta" sin afirmar una causa. Dado a David el 25 dic; si lo llevó, no consta.
- **B2. El nombre de un paquete se guarda con cada palabra en mayúscula.** "Ruta Gastronómica Del Arroz: Finca En
  Vehículo Y Degustación". Lo hace el validador del nombre con `.title()` (`app/schemas/service.py`, validador
  `format_service_name`; leído el 28 dic, solo lectura). *Mientras tanto:* el cliente lo pinta como llega. *Se
  pide:* guardar el nombre como lo escribe quien administra, quitando solo los espacios de más.
- **B3. La dirección de pago de Wompi no lleva `redirect-url`.** La pasarela no devuelve al turista a la aplicación
  `(backlog FE-13)`. *Mientras tanto:* el pago se abre en otra pestaña y el cliente se queda en la reserva, que
  lee su estado de `GET /reservas/mias` `(ADR-0006)`.
- **B4. En Brave, verificar el correo falla contra el backend local.** La petición previa recibe un 400 de la capa
  de CORS; el mismo enlace, en Chrome, verifica (visto por David el 25 dic). La causa no se conoce.
- **B5. `README.es.md:224` dice `docker-compose exec web alembic upgrade head`,** y el servicio de
  `docker-compose.yml` se llama `api`. Dado a David el 25 dic; si lo llevó, no consta.

## C. Lo que David quiere y pide un cambio en la API

- **C1. Lo que incluye un paquete, como dato.** Etiquetas cortas, de hasta cinco palabras (refrigerio, transporte,
  guía), que quien administra elige al crear y al editar un paquete. *Mientras tanto:* el cliente las lee del
  último párrafo de `description` cuando empieza por `Incluye:` `(ADR-0009; backlog FE-31)`. Cuando la API las dé,
  el cliente las toma de ahí y quita esa lectura.
- **C2. Más contenido del paquete:** dónde empieza (el punto de encuentro), sus paradas, cada una con su foto y
  unas líneas, y preguntas frecuentes. La API da un solo texto, `description`, de 1000 caracteres como mucho, y de
  cada foto solo su dirección. *Mientras tanto:* el cliente pinta la descripción por párrafos.
- **C3. Fechas cerradas para todos los paquetes:** el 24, el 25 y el 31 de diciembre, y del 1 al 6 de enero,
  tengan la disponibilidad que tengan. Los días reservables los da `GET /servicios/{id}/disponibilidad` y el
  cliente solo deja elegir esos: si el cliente las ocultara por su cuenta, la API seguiría aceptando la reserva.
- **C4. El nombre de quien hizo cada acción en la auditoría.** La API responde `performed_by` con la cédula, y el
  cliente no puede resolverla: un administrador corriente solo lista turistas. *Mientras tanto:* se muestra la
  cédula.

## D. Para saber, sin pedir nada todavía

- **D1. No hay una ruta pública para un solo paquete.** Para abrir `/paquetes/<id>` por su dirección, el cliente
  pide el catálogo entero y busca el paquete en él (`GET /servicios/`; leído en `app/api/routers/service.py` el 28
  dic). Con seis paquetes no pesa; el catálogo no se pagina. El cliente comparte esa petición entre sus páginas
  `(ADR-0007)`.
- **D2. Las fotos se guardan como llegan,** hasta 10 por paquete, sin reducirlas
  (`app/services/tourist_services_service.py`, `app/core/storage.py`; leído el 28 dic). El cliente pinta la misma
  foto en una tarjeta pequeña y a toda la ventana en el visor.
- **D3. Los paquetes de la demostración** tienen nombres, textos y fotos nuevos desde el 28 dic en el backend local
  de David, no en `develop`; los carga un guion fuera de los dos repositorios (`C:\projects\ecotur-fotos`).

## Resuelto

- **BE-97, los listados de cuentas con páginas, búsqueda y filtro por rol:** mezclada y desplegada en `develop` el
  26 dic (11:49). El tablero de usuarios del cliente la usa en la fase L de FE-29.
