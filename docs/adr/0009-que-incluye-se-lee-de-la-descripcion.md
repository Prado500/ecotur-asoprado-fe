# ADR-0009 — "Qué incluye" se lee de la descripción del paquete mientras la API no lo sirva

- **Estado:** aceptada (David, 28 dic 2026, 18:06, al aprobar la fase F4 del plan de FE-29; bitácora
  `2026-12-28`). Lo redactó la sesión Mentor. David eligió un marcador en el cliente el 28 dic a las 09:25
  ("elijo marcador en el cliente, para no depender que el backend acabe"), aceptó leerlo de la descripción a las
  09:56 con una condición ("si no me gusta como se ve, hacemos la que yo había dicho") y, al verlo en la parada
  visual, dijo a las 17:17: "que incluye luce bien para mí".
- **Ámbito:** de dónde saca el cliente las etiquetas de "Qué incluye" que pinta en el detalle de un paquete.

## Contexto

- David quiere que el detalle diga, a la vista y en etiquetas cortas, qué incluye un paquete (guía, refrigerio,
  transporte).
- La API da de un paquete un solo texto libre, `description`, de 1000 caracteres como mucho. No tiene un dato
  para lo que incluye: es trabajo del backend, que estaba ocupado con otro ítem (`docs/CONTEXT.md` §5, séptimo
  texto).
- El cliente no inventa datos: lo que pinta de un paquete sale de la API.

## Decisión

1. **Las etiquetas salen del último párrafo de `description`, cuando empieza por `Incluye:`.** Lo que sigue se
   parte por comas y cada trozo es una etiqueta. Ese párrafo deja de pintarse en "Sobre esta experiencia".
2. **Si no hay ese párrafo, no hay bloque:** ni título ni etiquetas. Un párrafo `Incluye:` que no es el último
   se queda como texto.
3. **El cliente pinta cada etiqueta como está escrita:** no la recorta ni le cambia las mayúsculas.
4. **Es provisional.** Cuando la API dé las etiquetas como dato del paquete, el detalle las lee de ahí, el
   formulario de paquete deja elegirlas y esta lectura se quita `(backlog FE-31)`.

## Consecuencias

- El dato sigue saliendo de la API: vale para cualquier paquete, también uno creado en la demostración, y quien
  administra ya puede escribirlo hoy, sin esperar al backend.
- Depende de una forma de escribir: si la descripción no termina con ese párrafo, el bloque no aparece, y nada
  avisa a quien la escribe. El formulario de paquete no lo explica todavía.
- La tarjeta del catálogo pinta el principio de `description` tal cual: en un paquete de descripción muy corta
  el párrafo `Incluye:` puede asomar en ella.
- La regla vive en una función pura, con sus pruebas (`lib/view_models/details_viewmodel.dart`).

## Alternativas descartadas

- **Una lista fija de etiquetas en el código,** por paquete. Era la primera idea de David. Serían datos que el
  cliente presenta como del paquete sin que la API los dé, y un paquete nuevo no tendría ninguna.
- **Esperar al dato del backend.** Es el destino; David no quiso depender de su calendario.

## Evidencia

- `docs/deuda/FE-29/verificacion.md`, segunda adenda, punto 12: A.8, B.1, D.2 y G.6.
- `docs/deuda/FE-29/plan.md`, fase F3, mínimo 4; `docs/backlog.md`, fila FE-31.
