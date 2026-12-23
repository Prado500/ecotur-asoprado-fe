---
description: Verifica o desmiente un ítem del backlog contra todo el repo y deja docs/deuda/<ID>/verificacion.md. Uso: /deuda-verificar FE-18
argument-hint: <ID>
---

Usa el subagente `deuda-verificador` para verificar el ítem `$ARGUMENTS` según su protocolo: lee su fila en
`docs/backlog.md`, busca el patrón en TODO el repo antes de emitir veredicto, corre `dart tool/check.dart`
(AGENTS §7) como línea base y escribe `docs/deuda/$ARGUMENTS/verificacion.md`.

Cuando termine, muéstrame: veredicto, mapa de ficheros, línea base y "Conclusión para el planificador".
No planifiques ni modifiques código en esta sesión.
