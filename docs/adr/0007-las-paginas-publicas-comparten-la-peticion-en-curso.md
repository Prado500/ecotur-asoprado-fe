# ADR-0007 — Las páginas públicas comparten la petición que está en curso

- **Estado:** aceptada (David, 28 dic 2026, 14:19, al aprobar las fases F2 y F3 del plan de FE-29; bitácora
  `2026-12-28`). Que las peticiones repetidas se arreglen lo decidió David ese día a las 11:28 ("decido que se
  arregle eso de los multiples llamados a la api tal y como sugieres"); cómo, es propuesta del redactor del plan
  (fase F3, propuestas (n), (o) y (p)), que es quien lo midió. Lo redactó la sesión Mentor.
- **Ámbito:** cuántas veces pide el cliente el catálogo y la disponibilidad cuando una página de un paquete se
  abre por su dirección.

## Contexto

- El paquete, su página de fotos y el visor de fotos son rutas hijas de la portada, una dentro de otra
  (ADR-0005, punto 4): abrir una por su dirección deja montadas a sus madres.
- Cada una pide el catálogo por su cuenta cuando no recibe el paquete de quien navegó, porque la API no tiene
  una ruta pública para un solo paquete. La auditoría de la fase F midió, con dobles, 2 peticiones del catálogo
  y 2 de la disponibilidad de ese paquete al abrir `/paquetes/1`, y 3 del catálogo con `/paquetes/1/fotos`
  (`docs/deuda/FE-29/gaps.md`, auditoría de la fase F). Con el visor serían 4.
- En la aplicación real, `AppServices.catalogService` es nulo y cada pantalla crea su propio `CatalogService`
  (`lib/main.dart:47`, `lib/app_router.dart:133`, `lib/screens/catalog_screen.dart:70`): son servicios
  distintos, uno por página.
- El ADR-0005 decía, entre sus consecuencias, que "cada apertura directa de un paquete cuesta una petición del
  catálogo entero". No era cierto.

## Decisión

1. **`CatalogService` puede compartir la petición que todavía no ha terminado.** Con un parámetro de su
   constructor, `fetchServices` devuelve la petición en curso, si la hay, y `fetchAvailability` hace lo mismo
   para el mismo paquete y el mismo rango. Sin ese parámetro hace lo de siempre.
2. **No se guarda ninguna respuesta.** Cuando la petición termina, con respuesta o con fallo, se olvida: un
   reintento o volver a entrar piden otra vez a la API.
3. **La tabla de rutas crea ese servicio una vez y lo entrega a las páginas públicas:** la portada, el paquete,
   sus fotos y el visor; y a la página de confirmar la reserva cuando nazca, en la fase G. Si una prueba pasa
   el suyo en `AppServices`, se usa ese.
4. **La administración no comparte.** Su tablero escribe y vuelve a leer enseguida: una lectura compartida
   podría ser la de antes de la acción.

## Consecuencias

- Abrir por su dirección un paquete, sus fotos o el visor cuesta una petición del catálogo y una de la
  disponibilidad de ese paquete. La frase del ADR-0005 pasa a ser cierta.
- Cambia el punto 11 del ADR-0005: sin `AppServices`, las páginas públicas ya no usan cada una su servicio por
  defecto, sino el que crea la tabla.
- Un fallo de esa petición llega a todas las páginas que la compartían; cada una ofrece su reintento.
- **Lo que no cubre:** "atrás" o "adelante" del navegador hacia una página que ya se cerró la monta de nuevo sin
  el paquete, y pide el catálogo una vez.
- `CatalogService` sigue sin guardar estado de pantalla: lo único que recuerda es una petición mientras dura.

## Alternativas descartadas

- **Guardar el catálogo en memoria un rato.** Ahorraría también la petición de "atrás" y "adelante", pero
  podría enseñar un catálogo viejo después de que un administrador cambie un paquete, y obliga a decidir cuánto
  dura.
- **Un solo ViewModel del catálogo para todas las páginas.** Cambia cómo se construyen tres pantallas hechas y
  sus pruebas.
- **Dejarlo como estaba y corregir la frase del ADR-0005.** Es lo que David descartó.

## Evidencia

- `docs/deuda/FE-29/verificacion.md`, segunda adenda, punto 12, apartado D.4.
- `docs/deuda/FE-29/plan.md`, fase F3, mínimo 5 y propuestas (n), (o) y (p); `docs/deuda/FE-29/gaps.md`,
  auditoría de la fase F.
