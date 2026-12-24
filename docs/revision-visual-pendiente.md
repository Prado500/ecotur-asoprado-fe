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
| 1 | Bienvenida | Abre, se ven el logotipo y su anillo, y pasa al inicio de sesión | B `b3d4bf7` | Nada: se puede ya | — |
| 2 | Inicio de sesión y registro | Abre; en el registro, enviar vacío, una cédula de 3 dígitos y una contraseña sin mayúscula muestran su mensaje; un inicio de sesión válido entra | D `7184c62` | Nada: los mensajes los pinta el cliente, sin llamar a la API | — |
| 3 | Detalle de un paquete | Abre desde el catálogo, las fotos se deslizan y se ve la barra inferior | B `b3d4bf7` | Nada: el catálogo carga (la capacidad sale en 0 hasta `(backlog FE-21)`) | — |
| 4 | Perfil | Abre, y "Cerrar Sesión" vuelve al inicio de sesión | D `7184c62` | Nada: se puede ya | — |
| 5 | Auditoría (administrador) | Carga la lista; elegir "Paquetes" y filtrar cambia la lista, y el selector conserva lo elegido; volver a "Todas" funciona. Estados de carga y de lista vacía (filtra por un ID que no exista) y de error (con la API apagada) | C `d3d3118` | Nada: se puede ya | — |
| 6 | Alta de paquete y de usuario (administrador) | Enviar el formulario vacío muestra los mensajes; al elegir una imagen PNG, su subida termina bien. Guardar el paquete contra `develop` puede responder 422 por `(backlog FE-21)`: no es de este ítem (E1 del plan) | C `d3d3118` | Nada: guardar el paquete no es parte de esta revisión | — |
