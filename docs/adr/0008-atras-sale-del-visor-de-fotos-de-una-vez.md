# ADR-0008 — "Atrás" sale del visor de fotos de una vez

- **Estado:** aceptada (David, 28 dic 2026, 14:19, al aprobar las fases F2 y F3 del plan de FE-29; bitácora
  `2026-12-28`). La decisión es de David: que el visor tenga dirección propia y que recargar lleve a él (28 dic,
  11:23) y que "atrás" salga de una vez (14:15: "prefiero la otra forma que sugieres"). Lo redactó la sesión
  Mentor.
- **Ámbito:** qué hace el botón "atrás" del navegador mientras se pasan fotos en el visor.

## Contexto

- El visor de fotos tiene una dirección por foto, `/paquetes/<id>/fotos/<n>`, para que recargar vuelva a abrir
  la misma foto.
- Con `go_router`, una dirección que cambia con `go` añade una entrada al historial del navegador: quien pasa
  nueve fotos tendría que pulsar "atrás" nueve veces para salir (lo leyó el redactor del plan en `go_router`
  17.5.0; `docs/deuda/FE-29/plan.md`, fase F3, "Leído para esta fase").
- El ADR-0005 dice, entre sus consecuencias y a propósito del enlace de verificación, que quitar una dirección
  del historial con `Router.neglect` "no hace falta y no se hace".

## Decisión

1. **Cambiar de foto dentro del visor sustituye la dirección sin añadir una entrada al historial**
   (`Router.neglect`). La barra de direcciones sigue diciendo la foto que se ve.
2. **Abrir el visor y cerrarlo navegan como el resto del cliente:** cada uno es una entrada.
3. **Es el único uso de `Router.neglect` en `lib/`.** Lo que el ADR-0005 dice del enlace de verificación sigue
   en pie.

## Consecuencias

- "Atrás" desde el visor va a donde se estaba antes de abrirlo: la página de fotos, o fuera del cliente si el
  visor se abrió por su dirección en una pestaña nueva. "Cerrar" y Escape llevan siempre a la página de fotos.
- "Adelante" no recorre las fotos vistas.
- Recargar abre la foto que se estaba viendo, no la primera que se abrió.

## Alternativas descartadas

- **Que cada foto vista quede en el historial.** Es navegar como en el resto del cliente y no pide esta
  excepción; a cambio, salir con "atrás" cuesta un toque por foto.
- **Un visor sin dirección,** abierto sobre la página de fotos. Recargar volvía a la página de fotos; David lo
  descartó.

## Evidencia

- `docs/deuda/FE-29/verificacion.md`, segunda adenda, punto 12, apartados D.1 y E.
- `docs/deuda/FE-29/plan.md`, fase F3, mínimo 3 y propuesta (m).
