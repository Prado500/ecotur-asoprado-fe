---
description: Ejecuta todas las fases pendientes de un plan aprobado, una tras otra y cada una con su auditoría, y se detiene en un bloqueante, en una parada visual o al terminar. Uso: /implementar-item FE-12
argument-hint: <ID>
---

Argumento: `$ARGUMENTS` (el ID). Precondiciones: `docs/deuda/<ID>/plan.md` existe y yo (David, el humano) lo
aprobé explícitamente en la sesión de `/deuda-planear`; y `git status --short` no muestra cambios sin
commitear. Si falta alguna, detente y dímelo.

Repite este ciclo, empezando por la fase que diga `current_target` en `docs/deuda/<ID>/progress.json`:

1. Usa el subagente `fase-ejecutor` con la instrucción: "Implementa la fase <Fase> del plan
   `docs/deuda/<ID>/plan.md` según tu protocolo completo (ritual de arranque, código y pruebas, compuerta,
   commit exacto, progress.json, handoff)". Si el ejecutor se detiene sin completar la fase, detente tú
   también y muéstrame por qué.
2. Usa el subagente `handoff-auditor` con la instrucción: "Audita la fase <Fase> del ítem <ID> según tu
   protocolo completo".
3. Lee el veredicto, la primera línea del último bloque de `docs/deuda/<ID>/gaps.md`:
   - `GAPS` (hay bloqueantes): **detente.** No relances la fase por tu cuenta.
   - `PASS`: si la fase lleva `Parada visual: sí` en el plan, **detente** para que yo mire las pantallas; si
     no, sigue con la fase siguiente.
4. Cuando no queden fases pendientes, detente.

Tú solo lanzas los subagentes, uno cada vez y nunca dos a la vez, y lees lo que dejan. No edites código, ni
el plan, ni `progress.json`, y no corrijas lo que un subagente dejó a medias.

Al detenerte, por la causa que sea, muéstrame: por qué te detuviste; una línea por fase ejecutada en esta
corrida (letra, hash de su commit y veredicto de su auditoría); la salida literal del último RESUMEN de la
compuerta; la lista completa de lo que tengo que mirar a mano (pantalla, estado, teléfono y escritorio) de
todas las fases de esta corrida; los hallazgos opcionales acumulados; y el comando con el que sigo
(`/implementar-item <ID>` otra vez tras una parada visual, o `/implementar <ID> <Fase>` si hay bloqueantes).
