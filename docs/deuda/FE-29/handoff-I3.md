# Handoff — FE-29, fase I3: "Mis reservas" completa y la vista de un paquete

**Estado: COMPLETA, en dos commits.** Fecha: 2026-12-30. Rama `item/fe-29`. Ejecutada con la Enmienda 12.
- `ea59eda` (`feat(reservations): search my reservations and open one with its payment`): mínimos 1 a 6 y los puntos 1 a 3 de la enmienda.
- `94ec8ff` (`feat(catalog): tell the API when the page of a package is opened`): mínimo 7.

`current_target` pasa a `Fase_I4`, que sigue bloqueada y sin aprobar. **Parada visual: SÍ, pendiente de David.**
**Ningún agente vio estas pantallas en un navegador.**

## Arranque
- `git status --short`: solo `gaps.md` (la auditoría de I2, avisada). No se tocó ni va en ningún commit.
- `git fetch origin`, bien. `Base develop`, `origin/develop` y el `merge-base`: `038d4a3` los tres.
- Compuerta antes de tocar nada: formato 0, análisis 0, 365 pruebas: la línea base de I3.

## Leído, y no leído
- **Leído:** `AGENTS.md`; del plan, el resumen, los criterios, la regla de alcance, la fase I, el apartado previo a I2, la fase I3 y las
  enmiendas 12 a 14; `progress.json`; `handoff-I2.md`; de `verificacion.md`, "Encargo de diseño", el punto 13 y la última línea base; las dos skills.
- **No leído:** el resto del plan (las demás fases, "Lo que David confirma", la verificación final y los residuales) y de la verificación. Lo digo
  porque el protocolo pide el plan completo. `docs/para-el-cliente.md` del backend tampoco: el contrato es el que transcribe el plan.
- Context7 no conectó. `DropdownButtonFormField` se leyó en el SDK local.

## Archivos (24; el tope es 25)
`git show --stat --format= ea59eda` (20, el límite antes de la regla de parada, que salta con 21):
```
 lib/app_router.dart                               |  51 ++-
 lib/models/reservation_model.dart                 |  58 +++-
 lib/screens/checkout_screen.dart                  |  65 ++--
 lib/screens/my_reservations_screen.dart           |  75 ++++-
 lib/screens/reservation_detail_screen.dart        | 371 ++++++++++++++++++++++
 lib/services/reservation_service.dart             |  36 ++-
 lib/utils/labels.dart                             |  11 +
 lib/view_models/checkout_viewmodel.dart           |  41 ++-
 lib/view_models/my_reservations_viewmodel.dart    | 153 ++++++++-
 lib/view_models/reservation_detail_viewmodel.dart | 123 +++++++
 lib/widgets/reservations/payment_panel.dart       |  88 ++---
 lib/widgets/reservations/reservation_card.dart    |  98 ++++--
 lib/widgets/reservations/reservation_filters.dart | 301 ++++++++++++++++++
 test/app_router_test.dart                         |  28 ++
 test/booking_flow_test.dart                       | 224 ++++++++++++-
 test/checkout_viewmodel_test.dart                 |  80 +++++
 test/models_test.dart                             |  51 +++
 test/my_reservations_viewmodel_test.dart          | 274 ++++++++++++++++
 test/reservation_detail_viewmodel_test.dart       | 285 +++++++++++++++++
 test/ui_render_test.mocks.dart                    |  14 +
 20 files changed, 2272 insertions(+), 155 deletions(-)
```
`git show --stat --format= 94ec8ff`:
```
 lib/services/catalog_service.dart      |   9 +++
 lib/view_models/details_viewmodel.dart |  29 +++++++-
 test/catalog_service_test.dart         |  27 ++++++++
 test/details_viewmodel_test.dart       | 123 +++++++++++++++++++++++++++++++++
 test/ui_render_test.mocks.dart         |   9 +++
 5 files changed, 194 insertions(+), 3 deletions(-)
```
`lib/screens/details_screen.dart` no hizo falta: solo esa página llama a `load()`; las fotos, el visor y la confirmación llaman a `loadPackage()`.

## Compuerta al terminar (`dart tool/check.dart`, con el código de `94ec8ff`, justo antes de su commit)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (418 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Con el código de `ea59eda`, antes de su commit: PASS, 408 pruebas. Sobre los 24 archivos: `dart format`, "0 changed"; `flutter analyze`, "No issues found!".

## Criterio de aceptación (salida real)
| Comprobación | Esperado | Salida |
|---|---|---|
| `_apiClient\.` en `lib/services`, tras el primer commit y tras el segundo | 31 y 32 | 31 y 32 |
| `/vistas` en `lib/services`; en pantallas, ViewModels y widgets | 1 o más; 0 | 1; 0 |
| `'Ver experiencias'` en `lib` | 0 | 0 |
| `'Total a pagar'` en `lib` | 0 | 0 |
| `caption: 'Precio'` en `checkout_screen.dart` | 0 | 0 |
| `payment_amount` en `lib` y `test` | 0 | 0 |
| Archivos de los dos commits (`git diff --stat 3dbbd38 94ec8ff`) | 25 como mucho | 24 |
| Comprobación de interfaz (tres `grep`) sobre las tres pantallas y `lib/widgets/reservations/` | 0 | 0, 0 y 0 |

## Cómo se resolvió lo que el plan dejaba abierto
- **La lista se entera de que volvió:** bastó `state.uri` en el constructor de la ruta madre. Le dice a la pantalla si es la que se ve
  (`isInFront`), y al volver a serlo pide la lista otra vez. Al abrir un detalle por su dirección, la lista de debajo no pide nada hasta que se vuelve.
- **Qué abre la tarjeta:** sus datos, con "Ver detalles →"; el panel de pago queda fuera. Un botón deshabilitado deja pasar el toque a lo que tiene
  debajo: con la tarjeta entera, un segundo toque en "Pagar" habría sacado al turista de ahí.
- **Una reserva repetida:** el `offset` cuenta las filas que dio la API (40), no las que se ven (39).
- **Los filtros** se recuerdan al cambiar de grupo y volver a "Todas"; en los otros grupos no viajan.

## Añadido que el plan no pide (para juzgar)
Cuando el pago de una `pending` se confirma dentro del detalle, la página pide esa reserva **una vez más**, sin avisar si falla: el estado llega
por la lista, que no trae los pagos, y sin eso la referencia solo saldría al recargar.

## Desviaciones de forma
Ninguna. Los dos mensajes son los del plan, más la línea `Co-Authored-By`.

## Pruebas
- 365 → 418; `testWidgets`, 59 → 67. Ninguna se borró. La que leía `payment_amount` comprueba el mismo monto en el resumen y cambió "amount" por
  "total" en su nombre.
- **Fallan cuando deben** (11 cambios en una copia fuera del repositorio, los 11 en rojo): no recargar al volver; pedir la lista bajo un detalle; pintar la
  repetida; enviar los filtros en otro grupo; contar el `offset` por lo que se ve; un 422 como error; buscar la pendiente tras un 400 o 422; la guarda sin
  el detalle; contar dos veces una vista; contarla con un administrador; esperar su respuesta.
- `test/auth_flow_test.dart` no se tocó: pasa sin preparar `reportView`.

## Medido en el motor de pruebas (temporal, fuera del repositorio; no es un navegador)
De 320 a 1280 px, con la letra a 1,0 y, en tres tamaños, a 2,0 (10 casos): lista con filtros, calendario, sin resultados, los tres estados del detalle y la
confirmación con una reserva sin pagar. Ningún desborde. Los días del calendario miden 48 px de ancho o más desde 360 px, y 42 a 320.

## Textos nuevos que lee la persona (para confirmar)
| Dónde | Texto |
|---|---|
| Mis reservas, grupo y filtros | Todas · Estado · Todos los estados · Desde · Hasta · Cualquier fecha · Quitar filtros · Cancelar |
| "Todas" sin reservas | Todavía no tienes reservas. |
| Sin resultados | Ninguna de tus reservas coincide con estos filtros. |
| Sin reservas o sin resultados, botón | Ver todas las experiencias (lo fija el plan) |
| Tarjeta | Ver detalles |
| Detalle | Fecha de la visita · Grupo · Total · Reservada el · Pago (o Pagos) · Referencia · Fecha del pago · Tu reserva (si la API no da el nombre) |
| Detalle, devolución | Recibimos este pago y está pendiente de devolución. La devolución la hace ASOPRADO por fuera de esta aplicación. (lo fija el plan) |
| Detalle, no encontrada | No encontramos esta reserva en tu cuenta. (lo fija el plan) · Ir a Mis reservas |
| Confirmar | Tu reserva está creada. Si sales de aquí, la encuentras en Mis reservas. · Ver mi reserva (los fija el plan) |

## Qué mirar a mano (parada visual; a 375 y a 1280 px, contra el backend local)
| Pantalla | Qué mirar | Estados |
|---|---|---|
| Crear cuenta (I2) | Las dos casillas y sus dos textos; crear una cuenta de verdad | Cargando; sin conexión, con "Reintentar"; una casilla sin marcar; correo ya registrado |
| Diálogo de ingreso (I2) | Logo en teléfono, sin logo en escritorio; la equis en su sitio | — |
| Paquete (I2) | A 375 px, la barra se detiene encima del pie; tocar la fecha deja los días a la vista | Con y sin día; con un administrador, sin barra |
| Mis reservas | Los cinco grupos; los filtros en "Todas"; el calendario de "Desde" y de "Hasta"; "Quitar filtros" | Cargando, vacía, sin resultados, error, "Ver más" |
| Detalle de una reserva | Abrirlo desde la tarjeta, recargar y volver; pagar ahí y volver a la lista | Pendiente, confirmada con su pago, vencida, cancelada; una de otra cuenta |
| Confirmar | "Total" antes de confirmar; con una reserva sin pagar, reservar otra: un aviso y "Ver mi reserva" | Fecha ocupada sin ninguna pendiente: como antes |
| Perfil y las demás del turista | Lo que no se reportó en la parada de I, a 375 px | — |

Además, con las herramientas del navegador: `POST /servicios/<id>/vistas`, una vez al abrir un paquete como visitante, ninguna como administrador.

## Residuales y dudas
1. **`lib/view_models/payment_viewmodel.dart` (es de I4) quedó atrás:** su comentario dice que la API no tiene ruta para una reserva, la busca grupo por
   grupo, y su `amount` ya solo lo leen sus pruebas.
2. **No se puede quitar una sola fecha:** se cambia por otra, o "Quitar filtros" quita todo. Es lo que pide el plan.
3. **Al volver del detalle la lista empieza por la primera página:** quien había pulsado "Ver más" lo pulsa otra vez.
4. **`POST …/vistas` envía `{}`** como cuerpo, igual que ya hace el de pagos: `ApiClient.post` exige uno.
5. **`test/package_addresses_test.dart` escribe en la consola** que falta preparar el `POST` de las vistas: pasa, y no es de esta fase.
6. **La lista abierta del selector de estado sobresale 16 px por lado** de su campo, como en Material. Es de `AppDropdown`, que no es de esta fase.

## Qué no pude comprobar
Nada en un navegador, en Android ni contra un backend: tampoco la forma real de `payments`, ni que un 409 real por una reserva sin pagar la traiga con
`group=all` y `status=pending`.

## Para seguir
Línea base de lo que venga: formato 0, análisis 0, 418 pruebas, 67 `testWidgets`.
