# Relevo entre sesiones Mentor

> **Escrito el 29 dic 2026 a las 18:21** (hora de `date`) por la sesión Mentor que abrió el 25 dic. Se reescribe entero en cada
> cierre; los anteriores están en el historial de `git`. **Repasado el 30 dic a las 07:57,** antes de abrir la sesión nueva. Es un punto de partida, no una fuente de verdad: si algo de aquí
> contradice a otro archivo, manda el dueño del dato (`docs/CONTEXT.md` §0) y se le dice a David.

## 1. Dónde está el trabajo, y cómo comprobarlo

| Afirmación | Cómo se comprueba |
|---|---|
| Rama `item/fe-29`, con el commit "docs(item-fe29): record the visual stop after phase I…" (`c4a67a1`) y, encima, "docs(context): gather what only the conversation knew" | `git --no-optional-locks log --oneline -4` |
| Árbol limpio | `git --no-optional-locks status --short` |
| La rama está en el remoto y al día | `git --no-optional-locks status -sb` nombra `origin/item/fe-29`, sin `ahead` |
| FE-29: fases A a I hechas y auditadas en PASS. **I2, I3 e I4 están decididas y no existen en el plan:** el planificador no se ha corrido. J, K y L están escritas sobre un contrato viejo | `grep -n "### Fase" docs/deuda/FE-29/plan.md` y `gaps.md` |
| `progress.json` apunta todavía a `Fase_J`: **no se lanza `/implementar-item FE-29`** hasta que el planificador lo pase a `Fase_I2` | `docs/deuda/FE-29/progress.json`, línea 3 |
| Compuerta en verde, 356 pruebas (sobre `e8c04f2`) | la corre David: `dart tool/check.dart` |

## 2. Lo primero que hace la sesión que entra

1. Llevarle a David las preguntas del apartado 4, de una en una y en pocas líneas.
2. Darle el encargo al planificador (al final de este archivo), que él pega en Claude Code después de `/clear`.
3. Contrastar I2, I3 e I4 con el punto 13 de la segunda adenda de `docs/deuda/FE-29/verificacion.md` antes de que las apruebe.

**El camino, en este orden: I2, I3, I4, J, K, L.** Primero todo el turista y después todo el administrador. I4 necesita A1 y A2 del
backend. J, K y L se reescriben durante la parada visual de I4, con otro encargo, sobre los bloques 5 a 9 de
`docs/para-el-cliente.md` del backend y HU-07, HU-08, HU-10, HU-11 y HU-12.

## 3. Decidido por David y sin ejecutar

- Los cinco retoques de la parada visual de la fase I, y que todo el contrato nuevo del backend entra en FE-29: punto 13.A.
- El orden de arriba (18:20).
- En el backend entran A1 y A2, en cuanto acabe BE-102; A7, la contraseña, solo si el 6 de enero el trabajo de grado está
  terminado; A5, los nombres de paquetes, no entra (`docs/para-el-backend.md`).

## 4. Espera respuesta de David

1. **El modelo del ejecutor, antes de correr I2.** `.claude/agents/fase-ejecutor.md`, línea 5, dice `model: fable`, y David lleva gastado
   el 93 % de su cuota semanal de ese modelo. La sesión recomienda `model: opus`. Ese archivo solo lo edita él.
2. **Su prueba de la vuelta de Wompi, antes de que el backend haga A1:** ¿respeta el `#`?, ¿vuelve también tras un rechazo? Al final de la
   dirección de Wompi se añade `&redirect-url=http%3A%2F%2Flocalhost%3A3000%2F%23%2Fmis-reservas`; una vez con la tarjeta
   rechazada y otra con la aprobada.
3. **Cancelar reservas.** Recomendado: A3 (sin pagar) y la parte sin pagar de A4 entran; A6 (pagada) y B1 (la cancela ASOPRADO), solo si
   alcanza el tiempo el 6 de enero, como A7. B1 se decide antes de reescribir la J. Ya eran filas del backend (BE-71, BE-72, BE-85).
4. **Las fechas cerradas** (B3): ¿basta con las franjas de cada paquete, sin código?
5. **Dos textos del pago** (13.D.2): "Precio" pasa a "Total", y el total sale una sola vez en una reserva sin pagar.
6. **Un PR a `develop`** al terminar el camino del turista, antes de J (13.D.1).
7. La severidad y los criterios de `(backlog FE-32)`, cancelar una reserva.

## 5. Propuesto por la sesión y sin decidir: no presentarlo como decidido

- Las recomendaciones del apartado 4 y todo el punto 13.D.
- Que el botón "Ver mi reserva" sustituya a los otros dos (13.A.2): David pidió que no se vea atiborrado; la forma es de la sesión.
- El orden dentro de cada apartado de `docs/para-el-backend.md`. El orden entre apartados sí es de David.
- Que A3 quepa en I4 si el backend la tiene para entonces; que A6 y A7 abran cada una una fase propia, al final.

## 6. Dónde se equivocó la sesión que sale, para no repetirlo

- **Explicó el orden de las fases con demasiadas condiciones y códigos.** David preguntó lo mismo cinco veces en una tarde. Una
  secuencia, sin excepciones a la vista, y los códigos (A1, I4) siempre con lo que significan al lado.
- **Escribió que al backend le faltaban cinco cosas que ya tenía,** copiadas de un documento sin abrir el repositorio. Antes
  de decir qué hace o no hace la API, se abre `docs/para-el-cliente.md` del backend y el código que cita.
- **Propuso detectar un pago rechazado por el cambio de `reference`.** Daba un falso rechazo a quien paga por segunda vez en
  la misma página de Wompi (13.A.3). No recuperar esa idea.
- **Probó en el navegador una ruta que no existe:** `/paquetes`, sin número, lleva al inicio. Se prueba con una que esté en
  `lib/app_router.dart`.

## 7. No comprobado

- El perfil y las pantallas de G, H e I a 375 px con datos, salvo el detalle del paquete: David no las ha reportado. Se miran en la
  parada visual de I3.
- **A dónde avisa hoy el entorno de pruebas de Wompi.** Guarda una sola URL de eventos, y David probó el 29 dic por un túnel hacia
  su equipo: si no la devolvió a `develop`, los pagos hechos en el cliente desplegado no se confirman.
- Android: nadie ha instalado el APK `(backlog FE-30)`.
- En qué va BE-102 en el backend: el 30 dic a las 07:56, con su fase D auditada en PASS (`8578cf1`).

**Comprobado, para que nadie lo repita:** el registro responde 422 contra el backend de hoy, hasta la fase I2; y ningún punto de A
cambia lo que lee el camino del administrador.

## Encargo al planificador

```text
Usa el subagente plan-redactor con esta instrucción:

Lee entero el punto 13 de la segunda adenda de docs/deuda/FE-29/verificacion.md. En docs/deuda/FE-29/plan.md escribe tres
fases nuevas, I2, I3 e I4, después de la I y antes de la J, con lo que 13.C dice de cada una y lo decidido en 13.A. Lo de
13.D no está decidido: no lo des por hecho, y trae 13.D.2 como una decisión mía. El contrato se lee, en solo lectura, en
C:\projects\ecotur-asoprado\docs\para-el-cliente.md (bloques 1, 3, 4 y 10) y en los routers y schemas de esas rutas; su
.env no se lee. I3 e I4 llevan "Parada visual: sí". I4 queda escrita y marcada como bloqueada hasta que A1 y A2 de
docs/para-el-backend.md estén en el backend, y propone un ADR nuevo que cambie los puntos 2, 3 y 4 de ADR-0006. J, K y L
no se reescriben en este encargo: solo ganan una línea al principio que diga que no se ejecutan hasta que otro encargo las
reescriba sobre el contrato de hoy. Añade las tres fases a progress.json, pendientes, con current_target en Fase_I2 y este
orden de ejecución: I2, I3, I4, J, K, L. No escribas código de lib/ ni de
test/. Al terminar, dime primero qué tengo que decidir yo.
```
