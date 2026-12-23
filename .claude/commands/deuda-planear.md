---
description: Redacta el plan por fases de un ítem ya verificado y se detiene para mi aprobación. Uso: /deuda-planear FE-18
argument-hint: <ID>
---

Precondición: debe existir `docs/deuda/$ARGUMENTS/verificacion.md` con veredicto `confirmada` o `parcial`.
Si no existe, detente y pídeme correr `/deuda-verificar $ARGUMENTS` primero. Si el veredicto es
`desmentida`, no hay nada que planear: dímelo.

Usa el subagente `plan-redactor` para redactar `docs/deuda/$ARGUMENTS/plan.md` y `progress.json` según su
protocolo (fases por tramo: hasta 4 pantallas y 25 archivos, sin tope si la fase es mecánica; pruebas según
AGENTS §6; parada visual donde las fases siguientes construyen encima; criterios de aceptación de la fila,
mensajes de commit exactos, referencias vía Context7, ADR si hay decisión no trivial, revisión visual si toca
una pantalla).

Cuando termine, muéstrame el "Resumen para aprobación", los criterios de aceptación con la fase que cubre
cada uno y la lista de fases con sus mensajes de commit, y **pregúntame explícitamente si apruebo**. No
ejecutes ninguna fase en esta sesión.
