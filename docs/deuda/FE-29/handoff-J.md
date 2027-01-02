# Handoff — FE-29, fase J: las reservas y las devoluciones para quien administra

**Estado: COMPLETA, en dos commits.** Fecha: 2027-01-02. Rama `item/fe-29`. La fase es la Enmienda 21 del plan; el ADR es el 0015.
- `0b0a53f` (`feat(admin): give the administration the shared frame`), 8 archivos: la regla de parada pedía 9 como mucho.
- `a643ba5` (`feat(admin): list the reservations and record their refunds`).

`current_target` pasa a `Fase_J2`, **que no se ejecuta: falta escribirla.** **Parada visual: SÍ, pendiente de David.**

## Arranque
- `git status --short`, limpio. `git fetch origin` terminó bien. `Base develop`, `origin/develop` y el `merge-base`: `434f9b7` los tres.
- Compuerta antes de tocar nada: formato 0, análisis 0, 525 pruebas. Es la línea base de la enmienda.
- Contrato leído en el clon local del backend (`origin/develop`, `92502db`, sin refrescar): bloques 8, 9 y 12, los dos esquemas y lo que cada servicio escribe en el historial. Coincide con el punto 1.
- Context7 no conectó. Ningún paquete nuevo.

## Archivos (24; previstos 23, tope 25)
`git show --stat 0b0a53f`:
```
 lib/app_router.dart                            |  18 +-
 lib/screens/admin_dashboard_screen.dart        | 343 +++++++++----------------
 lib/view_models/admin_dashboard_viewmodel.dart |  51 ++--
 lib/widgets/admin/admin_bottom_nav_bar.dart    |  19 +-
 lib/widgets/common/app_shell.dart              |  11 +-
 lib/widgets/common/app_top_bar.dart            | 201 ++++++++++++++-
 test/admin_flow_test.dart                      | 256 ++++++++++++++++++
 test/app_router_test.dart                      |  16 ++
 8 files changed, 654 insertions(+), 261 deletions(-)
```
`git show --stat a643ba5`:
```
 ...se-registra-desde-la-reserva-y-no-se-deshace.md |  29 ++
 lib/app_router.dart                                |  35 ++
 lib/models/reservation_model.dart                  | 211 +++++++-
 lib/screens/admin_reservation_detail_screen.dart   | 447 ++++++++++++++++
 lib/screens/admin_reservations_screen.dart         | 573 +++++++++++++++++++++
 lib/services/reservation_service.dart              |  60 ++-
 lib/utils/labels.dart                              |  20 +
 .../admin_reservation_detail_viewmodel.dart        | 275 ++++++++++
 lib/view_models/admin_reservations_viewmodel.dart  | 365 +++++++++++++
 lib/widgets/admin/admin_data_field.dart            |  56 ++
 lib/widgets/admin/refund_section.dart              | 170 ++++++
 lib/widgets/common/app_day_field.dart              | 208 ++++++++
 lib/widgets/reservations/reservation_filters.dart  | 234 +--------
 test/admin_flow_test.dart                          | 351 ++++++++++++-
 test/admin_reservation_detail_viewmodel_test.dart  | 447 ++++++++++++++++
 test/admin_reservations_viewmodel_test.dart        | 403 +++++++++++++++
 test/app_router_test.dart                          |  14 +-
 test/models_test.dart                              | 153 +++++-
 test/ui_render_test.mocks.dart                     |  31 ++
 19 files changed, 3848 insertions(+), 234 deletions(-)
```
**El archivo de más** es `lib/widgets/admin/admin_data_field.dart`: un rótulo con su valor debajo, que usan el listado y el detalle. Sin él habría dos copias. Lo permite la "Regla de alcance" del plan (widgets nuevos, declarados, sin pasar de 25).

## Compuerta al terminar (`dart tool/check.dart`, con el código de `a643ba5`)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (608 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Con el código del primer commit: PASS, 542 pruebas. Sobre los 18 archivos `.dart` del segundo: `dart format`, "0 changed"; `flutter analyze`, "No issues found!".

## Criterio de aceptación (salida real)
| Comprobación | Esperado | Salida |
|---|---|---|
| `Opciones adicionales\|'Ajustes'\|V 0\.2\.0\|'ADMIN'` en `lib` | 0 | 0 |
| `/devolucion` en `lib` | 1 | 1 |
| `por-paquete` en `lib/services` | 1 | 1 |
| `_apiClient\.` en `lib/services` | 38 | 38 |
| `showSnackBar` en `admin_dashboard_screen.dart` | 0 | 0 |
| ADR 0001 a 0014, `pubspec.yaml` y `pubspec.lock` | sin cambios | solo aparece el 0015 |
| Comprobación de interfaz sobre las pantallas y widgets de la fase, sin `lib/widgets/common/` | 0 | 0 |
| Capas (dos `grep` del auditor) | 0 | 0 y 0 |
| Pruebas; `testWidgets` | 550 y 114 como mínimo | 608; 131 |

## Qué prueba cubre cada criterio
| Criterio | Prueba |
|---|---|
| 2 (a), (b), (c) | `admin_flow_test.dart`, "the bar of the administration": 320, 375, 899, 900 y 1280 px con la letra a 1,0 y a 2,0, con las fuentes reales |
| 2 (d) | `admin_flow_test.dart`, "the home of the administration" |
| 2 (e), (f) | `app_router_test.dart`; que "Auditoría" abre la pantalla, en `admin_flow_test.dart`. "Reservas" en la barra inferior del tablero, sin prueba |
| 3 (a), (c) a (f) | `admin_reservations_viewmodel_test.dart` |
| 3 (b) | el modelo, en `models_test.dart`; los rótulos de la fila, sin prueba |
| 3 (g) | `admin_flow_test.dart`, "are searched and filtered, and one of them opens and closes…" |
| 4 (a), (c), (f), (g), (h) | `admin_reservation_detail_viewmodel_test.dart` |
| 4 (b) | el modelo, en `models_test.dart`; el aviso de `refund_due`, en `admin_flow_test.dart`; los demás rótulos del pago, sin prueba |
| 4 (d), (e), y de principio a fin | `admin_flow_test.dart`, "a reservation of the administration" |

## Comprobado aparte
- **16 roturas hechas a propósito** en el código de la fase, una por vez y deshechas: las 16 ponen en rojo alguna prueba. Una más no compiló y no cuenta.
- **Imágenes de las tres páginas** hechas con una prueba desechable, que no se commiteó: panel y listado a 1280 y 375 px, listado a 900, y detalle a 1280, 375 y 375 con la letra al doble, con datos inventados. Miré las ocho. En el listado, un correo largo acaba en puntos suspensivos (a 375, 900 y 1280 px), y un nombre largo también a 900: lo admite el criterio 3 (a), y el detalle no los recorta. No vi otros textos cortados. En la del panel a 1280 el logo salió incompleto; en las otras siete, entero: lo atribuyo a que fue la primera y la imagen no había cargado, sin comprobarlo. No es un navegador y no reemplaza la parada visual.

## Lo que la enmienda no dictaba
- **Las rutas de las reservas entran en el segundo commit,** no en el primero: sus pantallas nacen ahí. Con solo `0b0a53f`, "Reservas" lleva a la portada.
- **El botón de menú lleva "Administración" escrito donde cabe;** donde no (320 px, o letra grande), es un icono con ese nombre.
- **Un pago que nace ya con resultado** (la segunda transacción de un mismo intento) dice "Pago: Rechazado", y no "Pago iniciado": nadie lo inició aquí. Un cambio que el cliente no conoce dice, por ejemplo, "Reserva: Actualización".
- **"Quitar filtros" quita también el texto buscado y vuelve al orden de siempre.** El grupo se queda.
- **Un 200 cuyo cuerpo no se puede leer** cuenta como devolución hecha: nunca se ofrece otra vez.
- **El comprobante no tiene tope al escribir:** uno de más de 100 caracteres lo rechaza la API bajo el campo. Cortarlo en silencio sería peor, porque no se corrige.
- **La fecha de un pago** es la de su resultado o, si no lo hay, la de cuando se inició. El medio de pago sale como lo nombra la pasarela ("NEQUI").
- **Una reserva sin ningún pago** no pinta la tarjeta de pagos.
- **El panel** deja de animar "¿Qué haremos hoy?", y sus accesos son cuatro, en dos filas en escritorio.
- **Con la letra a más de 1,3,** las filas del listado en escritorio pasan a tarjetas: en columnas, un valor largo se partiría.
- **Textos nuevos que no están en la tabla,** para que David los confirme: "Datos de la reserva", "Turista", "Correo", "Cédula", "Fecha de la visita", "Grupo", "Total", "Reservada el", "Pago"/"Pagos", "Valor", "Fecha", "Referencia", "Medio de pago", "Número de la pasarela", "Historial" y "Reserva" (si la API no da el nombre del paquete).

## Lo que David tiene que mirar (parada visual, punto 10 de la enmienda)
En su equipo con su backend, a 1280 y a 375 px:

| Qué hacer | Qué mirar |
|---|---|
| Entrar como administrador | El panel con su nombre; los cinco destinos, con "Panel" subrayado; en teléfono, "Administración" con los cinco y una marca en el actual |
| Ir a la portada tocando el logo | La barra de siempre, con "Experiencias" |
| En "Paquetes" o "Usuarios" | La barra inferior lleva a "Reservas" donde estaba "Ajustes" |
| En "Reservas", buscar por parte de un nombre y de un correo | Busca al dejar de escribir; se combina con paquete, estado, fechas y orden; "Quitar filtros" lo quita todo |
| Abrir una reserva y volver | La búsqueda y los filtros siguen puestos |
| Elegir un paquete de nombre largo, inactivo o en la papelera | Cómo se lee en el filtro cerrado (residual 1) |
| El detalle de una con un pago rechazado y otro aprobado | Los dos pagos; el historial en palabras; "Ver todo" |
| "Devoluciones pendientes", la que se canceló esta mañana: enviar en blanco, "Volver", y registrar | El mensaje bajo el campo; lo escrito sigue ahí tras "Volver"; "Devolución hecha" con fecha y comprobante. **No se puede deshacer** |
| La misma, desde la cuenta del turista | También la lee como hecha |
| La misma abierta antes en otra pestaña, y registrar ahí | El mensaje del 409, y la página pasa a "Devolución hecha" |

## Residuales
1. **Un nombre de paquete largo puede no verse entero en el filtro cerrado.** `AppDropdown` no pone puntos suspensivos, así que lo que se perdería es el final: "(inactivo)" o "(en la papelera)". Lo deduje del código, no lo medí. `app_dropdown.dart` no es de esta fase.
2. **`AdminDataField` se parece a `_DataField`,** privado en `reservation_detail_screen.dart`, que tampoco es de esta fase. Unirlos es una limpieza aparte.
3. **El tablero sigue abriendo la auditoría** apilada, sin su dirección, hasta la L.

## Qué no pude comprobar
Nada contra el backend, en un navegador ni en Android.

## Para seguir
Línea base de lo que venga: formato 0, análisis 0, 608 pruebas, 131 `testWidgets`. J2, K y L no se corren hasta que se escriban.
