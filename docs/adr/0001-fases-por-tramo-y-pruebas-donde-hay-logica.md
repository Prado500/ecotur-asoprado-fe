# ADR-0001 — Fases por tramo, corrida encadenada y pruebas donde hay lógica

- **Estado:** aceptada (David, 23 dic 2026, 12:25 y 12:35; bitácora `2026-12-23`).
- **Ámbito:** cómo se planea, se ejecuta y se prueba un ítem del cliente. No cambia nada del backend.

## Contexto

El flujo de ítems de este repositorio se calcó del backend el 23 dic, con tres reglas suyas: una fase toca 5
archivos como mucho; David lanza y audita cada fase a mano; y las pruebas se escriben antes que el código
(TDD), con una prueba de widget por pantalla. Cuatro hechos de ese día:

- El cliente tiene 12 pantallas, 11 ViewModels, 11 widgets, 5 servicios y 3 modelos: 42 archivos, unos 3,5 por
  pantalla. El ítem del sistema de diseño `(backlog FE-12)` los toca casi todos: con 5 archivos por fase son 9
  fases o más, cada una con dos comandos de David.
- La entrega es el 11 de enero de 2027 y el código lo lleva una sola persona.
- David pidió que el trabajo avance "en usabilidad real mas que en 10.000 pruebas" (12:25), y había fijado
  como prioridad del cliente que se vea bien y coherente y que cumpla los requisitos, con las pruebas "justas
  y defendibles" (`docs/CONTEXT.md` §3).
- Ningún agente ve una pantalla: lo que se ve lo revisa una persona.

## Decisión

1. **Una fase es un tramo que se puede mirar de una vez:** hasta 4 pantallas con sus ViewModels, widgets,
   servicios, modelos y pruebas, y 25 archivos como mucho. Una fase mecánica (un solo comando, como
   `dart format`, o un solo patrón de reemplazo, sin líneas escritas a mano) no tiene tope.
2. **Las fases se pueden encadenar:** `/implementar-item <ID>` ejecuta fase, auditoría y fase siguiente, y se
   detiene ante un bloqueante, tras una fase que el plan marque como parada visual o al terminar. Cada fase
   conserva su commit y su auditoría.
3. **Se prueba donde hay lógica:** los ViewModels y el cliente HTTP llevan pruebas unitarias (el camino feliz,
   un fallo de la API y un borde), escritas en la misma fase, después del código. Una pantalla lleva prueba de
   widget solo donde un error cuesta dinero o deja a alguien fuera: reservar, pagar, el inicio de sesión que
   aparece al reservar y la sesión vencida. Una fase que solo cambia el aspecto no añade pruebas.

## Consecuencias

- Menos comandos y menos esperas: FE-12 pasa de 9 fases o más a unas 4.
- **El cliente no se hizo con TDD, y no toda pantalla tiene prueba automática.** El documento de grado lo dice
  así: la lógica de los ViewModels tiene pruebas unitarias, y la interfaz se revisó a mano, pantalla por
  pantalla, contra la lista de "Revisión visual" de cada plan. El backend sí se hizo con TDD: son dos
  repositorios y dos reglas.
- Un defecto en una pantalla sin prueba de widget lo encuentra una persona al mirarla, o no se encuentra.
- Con la corrida encadenada David ve las pantallas más tarde: un error de maquetación repetido en varias
  pantallas se corrige en varias. Lo acota la parada visual tras la fase del tema y de los componentes base.
- Una fase más grande que no pasa su auditoría obliga a rehacer más.
- El tope de 4 pantallas lo fija lo que una persona puede mirar de una sentada (cada pantalla, en teléfono y
  en escritorio), no lo que un agente puede escribir.
- Por qué se sostiene con MVVM: el ViewModel existe para poder probar la lógica sin montar la pantalla, y las
  pruebas se concentran donde ese patrón las hace baratas y estables.
- **No medido:** `/implementar-item` no se ha corrido todavía; lo dice su primer uso.

## Alternativas descartadas

- **Mantener los 5 archivos y el TDD estricto.** Es lo más riguroso y lo que hace el backend; a juicio de
  David no cabe en el tiempo que queda.
- **Una fase por ítem, sin tope.** Si la auditoría halla un bloqueante se rehace el ítem entero, y una corrida
  que muere a la mitad no deja nada commiteado.
- **Pruebas después del código, con una prueba de widget por pantalla.** Esas pruebas se rompen con cada
  cambio de aspecto, y el cliente va a cambiar de aspecto entero.
- **Ninguna prueba nueva.** Deja sin red los caminos donde un error cuesta dinero.
