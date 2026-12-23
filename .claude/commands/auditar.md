---
description: Audita con contexto fresco la fase ejecutada de un plan (plan ↔ diff ↔ compuerta). Uso: /auditar FE-18 A
argument-hint: <ID> [Fase]
---

Usa el subagente `handoff-auditor` para auditar `$ARGUMENTS` según su protocolo: re-ejecutar la compuerta,
contrastar el commit contra el plan, comprobar las reglas de capas y de interfaz sobre las líneas añadidas,
verificar `progress.json`, y escribir `docs/deuda/<ID>/gaps.md`.

Cuando termine, muéstrame el veredicto (PASS o GAPS), la salida literal del RESUMEN de la compuerta, la
lista de hallazgos y, si la fase cambia lo que se ve, la lista de revisión visual. Si hay bloqueantes,
recuérdame que el siguiente paso es `/implementar <ID> <Fase>` con `gaps.md` como alcance. No corrijas código
en esta sesión.
