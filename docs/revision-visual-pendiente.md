# Ecotur-ASOPRADO · Cliente — Revisión visual pendiente

> **Versión 1.0 — 23 dic 2026.** Nace este día, por decisión de David (16:26): bitácora `2026-12-23`.

Ningún agente ve una pantalla: lo que se ve lo revisa David, con la lista de "Revisión visual" del plan de
cada ítem. Este archivo guarda las revisiones que no se pudieron hacer al cerrar su ítem, con lo necesario
para hacerlas después sin abrir el plan.

## Regla

1. **Dos salidas** cuando, al cerrar un ítem, su revisión visual no se puede hacer: **(A)** hacer primero en
   el cliente lo que la bloquea, y revisar; o **(B)** seguir con el ítem siguiente y dejar la revisión anotada
   aquí.
2. **La salida B vale** cuando el cambio es mecánico y el auditor probó que el código es equivalente, o cuando
   lo que bloquea es un ítem con nombre que ya está en el orden de `docs/CONTEXT.md` §4.
3. **No se aplaza** la revisión de una fase que lleva `Parada visual: sí` en su plan: las fases siguientes se
   construyen sobre lo que esa deja a la vista. Si está bloqueada, la salida es la A.
4. **Lo aplazado se hace en la primera ocasión en que ya se pueda:** la próxima vez que David abra la
   aplicación para otra revisión, o el día que cierre el ítem que lo bloqueaba. No espera al final del
   proyecto.
5. **Cada entrada** copia las filas del plan (un plan cerrado ya no cambia), y dice qué hace falta para
   revisarlas, qué desbloquea cada fila y cómo debe verse. Al hacer una fila se anota la fecha y lo visto; no
   se borra. Mientras a un ítem le quede una fila, su fila de `docs/backlog.md` dice "revisión de humo
   pendiente".

## Pendientes

### FE-24 — La compuerta en verde (aplazada el 23 dic)

- **Por qué se aplazó:** decisión de David (23 dic, 16:09): "en este momento el frontend realmente esta muy
  desactualziado del backend, y no creo que yo pueda hacer la prueba de humo de este item en este instante".
- **Por qué se pudo aplazar:** los cambios son mecánicos (formato, `withOpacity` por `withValues`, llaves y
  código sin uso) y las seis auditorías probaron la equivalencia (`docs/deuda/FE-24/gaps.md`). Ninguna fase
  llevaba parada visual.
- **Qué hace falta:** `flutter run -d chrome` contra una API que responda, y una cuenta de administrador y una
  de turista que ya existan. Ninguna fila registra una cuenta; registrar una nueva desde el cliente no
  funciona hasta `(backlog FE-25)`. Cada fila se mira con la ventana a tamaño de escritorio y otra vez a ancho
  de teléfono.
- **Cómo debe verse:** igual que antes de FE-24. Es una revisión de humo: que todo abra y responda, sin
  comparar colores (la diferencia de `withValues` es menor que un paso de color de 8 bits).
- **Cuándo:** en la primera parada visual de `(backlog FE-12)`, o antes si David abre la aplicación.
  **Cambiado por David el 24 dic (15:40):** se hacen tras la fase F de FE-12, junto con la revisión de sus fases C a E:
  las pantallas de estas filas las reescriben esas fases. La fila 1 la vio la sesión Mentor ese día, ya repintada.

| N.º | Pantalla | Qué mirar | Fase y commit | Qué la desbloquea | Hecha |
|---|---|---|---|---|---|
| 1 | Bienvenida | Abre, se ven el logotipo y su anillo, y pasa al inicio de sesión | B `b3d4bf7` | Nada: se puede ya | 24 dic: vista por la sesión Mentor, ya repintada por FE-12 (cliente local, a 1280 y a 375 px) |
| 2 | Inicio de sesión y registro | Abre; en el registro, enviar vacío, una cédula de 3 dígitos y una contraseña sin mayúscula muestran su mensaje; un inicio de sesión válido entra | D `7184c62` | Nada: los mensajes los pinta el cliente, sin llamar a la API | En parte. 24 dic: abre, a los dos anchos (sesión Mentor, cliente local). 25 dic: un inicio de sesión válido entra (David, cliente y backend locales). Los tres mensajes, sin anotar |
| 3 | Detalle de un paquete | Abre desde el catálogo, las fotos se deslizan y se ve la barra inferior | B `b3d4bf7` | Nada: el catálogo carga (la capacidad sale en 0 hasta `(backlog FE-21)`) | En parte. 25 dic: abre desde el catálogo y se ve la barra inferior, a escritorio y a 400 px (David, cliente y backend locales). Deslizar las fotos, sin anotar 26 dic: las fotos se deslizan al arrastrar (sesión Mentor, cliente desplegado, 1280 px) |
| 4 | Perfil | Abre, y "Cerrar Sesión" vuelve al inicio de sesión | D `7184c62` | Nada: se puede ya | En parte. 25 dic: abre, a 400 px (David, cliente y backend locales). "Cerrar sesión", sin anotar 26 dic: "Cerrar sesión" vuelve al inicio de sesión (sesión Mentor, cliente desplegado, 1280 px) |
| 5 | Auditoría (administrador) | Carga la lista; elegir "Paquetes" y filtrar cambia la lista, y el selector conserva lo elegido; volver a "Todas" funciona. Estados de carga y de lista vacía (filtra por un ID que no exista) y de error (con la API apagada) | C `d3d3118` | Nada: se puede ya | En parte. 26 dic: carga la lista; filtrar por un ID que no existe pinta la lista vacía con su texto (sesión Mentor, cliente desplegado, 1280 px, con David dentro como superadministrador). Elegir "Paquetes", volver a "Todas" y el estado de error, sin hacer |
| 6 | Alta de paquete y de usuario (administrador) | Enviar el formulario vacío muestra los mensajes; al elegir una imagen PNG, su subida termina bien. Guardar el paquete contra `develop` puede responder 422 por `(backlog FE-21)`: no es de este ítem (E1 del plan) | C `d3d3118` | Nada: guardar el paquete no es parte de esta revisión | En parte. 26 dic: el formulario de paquete vacío muestra sus mensajes bajo cada campo, sin llamar a la API (sesión Mentor, cliente desplegado, 1280 px, con David dentro como superadministrador). Elegir y subir una imagen, y el formulario de usuario vacío, sin hacer |

Lo que le queda a esta tabla (lo que falta de las filas 2 a 4, y las filas 5 y 6) se hace con la entrada de
FE-12, que mira las mismas pantallas.

### FE-12 — Las pantallas de administración y las medidas en el cliente desplegado (aplazadas el 25 dic)

- **Por qué se aplazó:** decisión de David (25 dic, 10:37): "hacemos pr ya". La revisión de las fases C, D y E
  iba al terminar la fase F (`docs/deuda/FE-12/plan.md`). David hizo ese día la del turista en su navegador,
  con el cliente y el backend locales; la de administración no se hizo.
- **Por qué la sesión Mentor no la hizo en local:** su navegador no deja que la página local llame al backend
  local (`docs/CONTEXT.md` §6). El cliente desplegado sí le carga datos.
- **Encaje en la regla:** no es el caso de su punto 2, porque el cambio no es mecánico. Vale por decisión de
  David y porque tiene fecha: se hace el día del merge, sobre `develop` desplegado.
- **Qué hace falta:** el PR de FE-12 mezclado y su CD en verde. David inicia sesión él mismo en el navegador
  integrado de la aplicación de Claude, una vez como turista y otra como superadministrador; la sesión Mentor
  recorre y mira, a 1280 px y a 375 px.
- **Cómo debe verse:** sin desbordes ni textos cortados, con un solo botón naranja por pantalla, y lo que dice
  cada fila. Lo que se vea feo sin estar roto se anota en `(backlog FE-29)`, que rehace el diseño.

| N.º | Qué | Qué mirar | Fase y commit | Hecha |
|---|---|---|---|---|
| 1 | Red al arrancar | Ninguna petición a `www.gstatic.com` ni a `fonts.gstatic.com` (entradas de `performance` de la página) | A `1fd606e` y E1 del plan | 25 dic: hecha por la sesión Mentor en el cliente desplegado (`5eaae73`): 17 recursos al arrancar, todos del propio dominio; ninguna petición a `www.gstatic.com` ni a `fonts.gstatic.com` |
| 2 | Pestaña del navegador | El icono propio y el título "Ecotur ASOPRADO" | `9e6433e` | 25 dic: el título es "Ecotur ASOPRADO" y los enlaces de icono apuntan a `/favicon.png` y `/icons/Icon-192.png` del propio dominio (sesión Mentor, cliente desplegado). El icono pintado en la pestaña, sin ver en lo desplegado |
| 3 | Registro y verificación contra `develop` | Los términos cargan; una cuenta de prueba se registra y se verifica. Una vez más desde Brave: el 25 dic, en local, la verificación falló en Brave y funcionó en Chrome | B2 `0298e28` | 25 dic: los términos cargan (`GET /usuarios/terminos`, 200) y su hoja se abre (sesión Mentor, cliente desplegado). 26 dic: una cuenta de prueba se registra y se verifica desde Brave en el cliente desplegado, de "Revisa tu correo" a "¡Cuenta activada!" (David; tres capturas de las 09:46, vistas por la sesión Mentor). El fallo del 25 dic en Brave fue en local y no se repite en lo desplegado |
| 4 | Catálogo, detalle y perfil | Lo que David vio en local el 25 dic, ahora desplegado: tres tarjetas por fila en escritorio y una en teléfono; las fotos del detalle se deslizan; "Cerrar sesión" vuelve al inicio | C `0e5fcd6` | 26 dic: hecha a 1280 px por la sesión Mentor, con David dentro como turista: tres tarjetas por fila, con los seis paquetes de la demostración y sus fotos; el detalle abre, sus cinco fotos se deslizan al arrastrar; el perfil abre y "Cerrar sesión" vuelve al inicio. Sin desbordes. A ancho de teléfono no se miró en lo desplegado (David lo vio en local el 25 dic) |
| 5 | Panel y tablero (superadministrador) | Las cuatro columnas a la vez en escritorio, las hojas de acciones y el saludo | D `1905d98` | 26 dic: el saludo lleva el nombre de la cuenta; el tablero de paquetes y el de usuarios pintan sus cuatro columnas a la vez; la hoja de acciones de un paquete abre con "Editar detalles", "Desactivar" y "Eliminar" (sesión Mentor, cliente desplegado, 1280 px, con David dentro como superadministrador). 26 dic, 10:36: la hoja de acciones de un usuario abre con "Editar perfil", "Suspender acceso (desactivar)" y "Eliminar (pasa a Eliminados)" (sesión Mentor, con David dentro como administrador) |
| 6 | Auditoría | Los filtros, "Ver cambios", y los estados de carga y de lista vacía | D `1905d98` | 26 dic: la lista carga; "Ver cambios" abre el JSON del cambio; un ID que no existe pinta la lista vacía (sesión Mentor, cliente desplegado, 1280 px, con David dentro como superadministrador). El filtro por entidad y el estado de carga, sin mirar |
| 7 | Formulario de paquete | Las imágenes van como filas, sin tarjeta dentro de tarjeta; arrastrar una la reordena; enviar vacío muestra los mensajes. Guardar puede responder 422 por `(backlog FE-21)` | E `c76096a` y Ebis `c670c9e` | 26 dic: las imágenes van como filas, sin tarjeta dentro de tarjeta; arrastrar la segunda sobre la primera la deja como "Portada principal"; enviar vacío muestra los mensajes (sesión Mentor, cliente desplegado, 1280 px, con David dentro como superadministrador). No se guardó nada |
| 8 | Formulario de usuario | Al crear, el selector de rol no ofrece "Turista"; con un administrador que no es superadministrador, sale el aviso en lugar del formulario | E `c76096a` y Ebis `c670c9e` | 26 dic: al crear, el selector de rol ofrece "Superadministrador" y "Administrador", y no "Turista" (sesión Mentor, cliente desplegado, 1280 px, con David dentro como superadministrador). 26 dic, 10:36: a un administrador que no es superadministrador, "Crear usuario" le muestra el aviso "Solo un superadministrador puede crear cuentas" y el botón "Volver", sin formulario (sesión Mentor, con David dentro como administrador) |
