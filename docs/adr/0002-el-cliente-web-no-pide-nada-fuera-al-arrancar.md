# ADR-0002 — El cliente web no pide nada a servidores ajenos al arrancar

- **Estado:** aceptada (David, 24 dic 2026, 11:39 y 12:10; bitácora `2026-12-24`). Escrita al cerrar FE-12, el 25 dic.
- **Ámbito:** cómo se construye y se sirve el cliente web. No cambia el APK ni el backend.

## Contexto

- Medido el 24 dic en el cliente desplegado de `develop`, con las entradas de `performance` de la página: al
  arrancar salían tres peticiones fuera de su dominio. Dos a `www.gstatic.com/flutter-canvaskit/…`, que son el
  motor de dibujo de Flutter, y una a `fonts.gstatic.com`, por la fuente Roboto.
- Si la del motor falla, la aplicación no pinta nada. Si la de la fuente falla o tarda, los textos tardan en
  verse: David lo vio en una demostración con mala señal `(backlog FE-20)`.
- Leído en el código de Flutter 3.38.9: el motor web descarga Roboto salvo que la aplicación declare una
  familia con ese nombre (`canvaskit/fonts.dart:100-121`), y `flutter build web` toma el motor de esa red por
  defecto (`--web-resources-cdn`, activado; `flutter_command.dart:763-769`).
- Ningún texto de la aplicación usa Roboto.

## Decisión

1. **Las fuentes van dentro de la aplicación:** Bricolage Grotesque y DM Sans, que son las del sistema de
   diseño, y Roboto, declarada en `pubspec.yaml` solo para que el motor no la descargue. Cada una lleva su
   licencia en `assets/fonts/`.
2. **El motor de dibujo va dentro del build:** el CD construye con `flutter build web --no-web-resources-cdn`
   (`.azure-pipelines/cd-frontend.yml:50`).
3. **Cómo se comprueba un build:** `grep -c '"useLocalCanvasKit":true' build/web/flutter_bootstrap.js` da 1.
   Sin el indicador da 0. Buscar solo `useLocalCanvasKit` no distingue los dos builds (da 2 y 1).

## Consecuencias

- La aplicación arranca aunque Google no responda: solo depende de su propio servidor y de la API.
- El build lleva dentro el motor y las tres familias. Cuánto pesa de más no se midió.
- `flutter run`, en depuración, sigue trayendo el motor de `www.gstatic.com`: el indicador está solo en el CD.
  En local, lo que se puede comprobar es la fuente.
- **Medido:** con el cliente local del 24 dic, ninguna petición a `fonts.gstatic.com`; y un build hecho por el
  auditor de la fase F con el indicador da 1 en la comprobación del punto 3.
- **No medido todavía:** el cliente desplegado tras el merge de FE-12. Esa corrida del CD es la primera con el
  indicador.

## Alternativas descartadas

- **Dejarlo como estaba.** La demostración ante el jurado depende entonces de una red que no es del proyecto.
- **Empaquetar solo las fuentes del diseño.** El motor seguiría pidiendo Roboto, aunque ningún texto la use.
- **Quitar solo la petición de la fuente.** Queda la del motor, que es la que deja la pantalla en blanco.

## Evidencia

- `docs/deuda/FE-12/verificacion.md` (adenda) y `docs/deuda/FE-12/plan.md` (Fuentes, fase A y E1 y E2).
- `docs/deuda/FE-12/gaps.md`: auditoría de la fase A (el criterio que no distinguía) y verificación final.
- Bitácoras `2026-12-24` y `2026-12-25`.
