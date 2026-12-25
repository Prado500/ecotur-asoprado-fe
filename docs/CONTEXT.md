# Ecotur-ASOPRADO · Cliente — Contexto de trabajo

> **Versión 1.9 — 25 dic 2026.** Nace el 23 dic; la 1.1 pone al día §2 a §5 al abrir FE-24, y la 1.2, al cerrarla; la 1.3 añade §6: bitácora `2026-12-23`. La 1.4 abre FE-12 (§2 a §5), la 1.5 la deja verificada (§3, §4 y §6), la 1.6, con el plan aprobado (§2, §3, §4 y §6), la 1.7, tras la parada visual de su fase B (§3, §4, §5 y §6), y la 1.8, tras la de B2 (§3 a §6): bitácora `2026-12-24`. La 1.9 pone al día §4 tras las fases C, D y E: bitácora `2026-12-25`.

Este archivo dice dónde está el cliente y qué sigue. Es corto a propósito: lo que explica una decisión vive en
su ADR, y lo que pasó un día, en su bitácora.

## 0. Quién es dueño de qué

Un hecho tiene un solo dueño; los demás documentos lo citan y no lo repiten.

| Hecho | Dueño |
|---|---|
| Reglas de código, arquitectura, interfaz, pruebas y git del cliente | `AGENTS.md` |
| Estado del cliente y próximo paso | este archivo |
| Ítems del cliente (`FE-nn`): qué son, su severidad, sus criterios de aceptación | `docs/backlog.md` de este repositorio (trasladadas del backend el 23 dic) |
| Estado de un ítem en curso | `docs/deuda/<ID>/` |
| Decisiones de diseño y de proceso del cliente | `docs/adr/` |
| Lo hecho, lo decidido y lo aprendido cada día | `docs/bitacora/AAAA-MM-DD.md` (solo se añade) |
| Sistema de diseño (dirección visual y sus reglas) | `.claude/skills/design-system/SKILL.md` |
| Qué se comprueba con código de salida | `tool/check.dart` |
| Revisiones visuales aplazadas: qué falta mirar, qué lo desbloquea y cuándo se hace | `docs/revision-visual-pendiente.md` |
| Fecha de entrega, lo que la propuesta compromete, plan y cronograma, contrato de la API | el repositorio del backend (`ecotur-asoprado`: `docs/CONTEXT.md`, `docs/PLAN.md`, `/openapi.json`) |

## 1. Dos repositorios, un escritor por repositorio

Decidido por David el 23 dic: el trabajo del cliente y el del backend pueden ir a la vez, cada uno con su
sesión Mentor, y **cada sesión escribe solo en su repositorio**. La sesión del cliente lee el repositorio del
backend y no escribe en él; lo que deba cambiar allí se le lleva a David como texto y se coloca cuando él lo
diga. El flujo de ítems del cliente (verificar, planear, implementar, auditar) corre en Claude Code, en la
raíz de este repositorio, con las mismas etapas y los mismos artefactos que el del backend (`AGENTS.md` §9).

## 2. Estado técnico (medido el 23 dic sobre `543598c`; la compuerta y los números de línea, vueltos a medir ese día sobre la rama de FE-24)

- **Herramientas de David:** Flutter 3.38.9 (canal estable), Dart 3.10.8. Los dos pipelines instalan esa
  misma versión desde el 23 dic (`bbfa20a`), y David confirmó ese día que se queda fijada.
- **Compuerta:** `dart tool/check.dart` pasa desde FE-24: formato 0, análisis 0 y 12 pruebas (corrida de `/pr` sobre
  `e5dc963`, en Windows). Antes de FE-24: 51 de 53 archivos por formatear y 38 problemas de análisis. En Linux pasó en
  el CI del PR #28 (corrida `#20261223.8`, 1 min 39 s; captura de David del 24 dic).
- **CI y CD:** desde FE-24, el CI de un PR corre solo la compuerta, y el APK se construye en el CD, en una etapa propia
  (`.azure-pipelines/`). Vistos el 24 dic, en capturas y un registro de David: el CI, en
  verde; y el CD de `1b3a905`, en verde en 11 min 5 s, con la dirección de la API de `develop` en el paso que compila el
  APK. Nadie ha instalado ese APK.
- **Tamaño:** 49 archivos Dart y 7 413 líneas en `lib/` (5 877 antes del formato de FE-24); 12 pantallas, 11 ViewModels, 5 servicios.
- **Arquitectura:** MVVM con inyección por constructor (`AGENTS.md` §3). Deuda vista: dos pantallas usan
  `SessionService` directamente (`lib/screens/catalog_screen.dart:30` y `:46-50`,
  `lib/screens/admin_user_form_screen.dart:38`).
- **Interfaz: dos sistemas visuales a la vez.** `lib/theme/` (azul `0xFF13678A`, acento naranja, Montserrat)
  lo usan la bienvenida y el inicio de sesión; `lib/main.dart:42-93` (verde azulado `0xFF006875`, Inter y
  Space Grotesk) lo copian a mano las otras 10 pantallas. Fuera de `lib/theme/` y de `lib/main.dart` hay 207
  colores escritos como `Color(0x…)`, 20 tamaños de letra distintos y 11 radios distintos.
- **Fuentes:** el código pide `'Space Grotesk'` 26 veces y `pubspec.yaml` no la declara (solo Montserrat, en
  400 y 700, e Inter, en 400 y 600); los estilos de `lib/theme/app_text_style.dart` piden pesos 500, 600 y 800
  de Montserrat, que no están empaquetados.
- **Iconos:** 44 de Material, en tres estilos mezclados.
- **Lo que el cliente web pide fuera de su dominio al arrancar** (medido el 24 dic en el cliente desplegado): dos
  archivos a `www.gstatic.com/flutter-canvaskit/…`, que son su motor de dibujo, y Roboto a `fonts.gstatic.com`. FE-12
  quita las tres peticiones.
- **Lo que el cliente no usa de la API:** llama a 21 de sus 29 rutas. No llama a
  `POST /usuarios/reenviar-verificacion`, `GET /servicios/{id}/disponibilidad`, `POST /reservas/`,
  `POST /reservas/{id}/pagos`, `GET /reservas/mias`, `GET /reservas/` ni `GET /reservas/por-estado` (la que
  falta es de la pasarela al servidor). "Reservar Ahora" espera dos segundos y no hace nada
  (`lib/view_models/details_viewmodel.dart:22`).
- **Contrato viejo:** el alta de un paquete envía `max_capacity` (`lib/view_models/admin_create_package_viewmodel.dart:125`)
  y el modelo lo lee (`lib/models/tourist_service_model.dart:39`); la API lo llama `party_size` y exige además
  `availability_mode`.
- **Sesión vencida:** una respuesta 401 devuelve su mensaje y la sesión sigue abierta
  (`lib/abstractions/api_client.dart:167-201`).
- **Textos que la API no respalda:** "Disponible Hoy" (`lib/screens/details_screen.dart:96`,
  `lib/widgets/catalog/tourist_card.dart:117`) y la insignia "DESTACADO" (`lib/widgets/catalog/tourist_card.dart:65`).
- **`.env`:** `pubspec.yaml` lo declara como recurso, así que viaja dentro de cada build; el CD lo crea vacío.
- **Sin leer todavía:** `lib/screens/auth_screen.dart` y las pantallas de administración, línea a línea (se
  midieron con `grep`); la sesión Mentor las lee al abrir el ítem que las toque.

## 3. Decisiones (índice)

| Fecha | Decisión | Dónde |
|---|---|---|
| 23 dic | El flujo de ítems corre también en este repositorio, calcado del backend, con skills de cliente | bitácora `2026-12-23` |
| 23 dic | Un escritor por repositorio; el cliente y el backend pueden avanzar a la vez | bitácora `2026-12-23` |
| 23 dic | Las filas `FE-nn` viven en `docs/backlog.md` de este repositorio | bitácora `2026-12-23` |
| 23 dic | Cualquiera mira los paquetes sin iniciar sesión; el inicio de sesión y el registro aparecen al reservar `(backlog FE-22)` | bitácora `2026-12-23` |
| 23 dic | Los paquetes de la demostración llevan imágenes de aspecto profesional, que pueden ser generadas con IA, autorizadas por el tutor y aclarándolo en la demostración `(backlog FE-23)` | bitácora `2026-12-23` |
| 23 dic | Dirección visual: "B · Arrozal", con la paleta alineada con el logotipo de ASOPRADO | skill `design-system`; bitácora `2026-12-23` |
| 23 dic | Lo que muestra el cliente lo manda la API: los cuatro estados de una reserva; el catálogo no se pagina y carga sus imágenes de forma diferida; la papelera de paquetes se queda (lo que no existe es el borrado físico); FE-10 vuelve a entrar | bitácora `2026-12-23` |
| 23 dic | Prioridad del cliente: que se vea bien y coherente, y que cumpla los requisitos; la compuerta y las pruebas, las justas y defendibles; el MVVM que hay se respeta, con los ajustes mínimos | bitácora `2026-12-23` |
| 23 dic | Flutter queda fijado en 3.38.9 en los dos pipelines | bitácora `2026-12-23` |
| 23 dic | FE-24: criterios (1) a (3) confirmados; el arreglo del APK va dentro del ítem y su prueba queda para después | `(backlog FE-24)`; bitácora `2026-12-23` |
| 23 dic | Una fase es un tramo de hasta 4 pantallas y 25 archivos; las fases se encadenan con paradas (`/implementar-item`); se prueba donde hay lógica, sin TDD | ADR-0001; `AGENTS.md` §6 y §9 |
| 23 dic | FE-24: severidad Alta y sus cuatro criterios, confirmados | `(backlog FE-24)`; bitácora `2026-12-23` |
| 23 dic | Las skills externas de Flutter se instalan a demanda: cuando una fase necesite una, se instala y se sigue. Lo leído de las cinco que David propuso está en la bitácora | bitácora `2026-12-23` (14:40 y 14:54) |
| 23 dic | Una revisión visual que no se puede hacer al cerrar un ítem se anota y se hace en la primera ocasión; la de una fase con parada visual no se aplaza. La de FE-24 queda aplazada | `docs/revision-visual-pendiente.md`; `AGENTS.md` §9 |
| 23 dic | El comentario que le falta al constructor de `ProfileScreen` (opcional de la auditoría D de FE-24) se deja para FE-12 | bitácora `2026-12-23` |
| 23 dic | Tras FE-24 va FE-12 y, pegado a él y antes de FE-22, FE-25 (los términos en el registro) | §4; bitácora `2026-12-23` |
| 23 dic | El APK sale del CI y se construye en el CD; el CI de un PR corre solo la compuerta. Sin fila: si falla, se resuelve en el ítem siguiente | `docs/deuda/FE-24/plan.md`, E2; bitácora `2026-12-23` |
| 23 dic | `develop` sigue exigiendo el CI para mezclar: David lo decidió a las 17:40, con el CI ya solo con la compuerta (a las 16:47 había decidido no esperarlo) | bitácora `2026-12-23` (16:47 y 17:40) |
| 24 dic | FE-12 se abre con FE-20, FE-06 y el marcador de carga de FE-11 dentro, y repinta las 12 pantallas; la "versión delgada" de su fila se refiere a las pruebas | `(backlog FE-12)`; bitácora `2026-12-24` |
| 24 dic | FE-12: severidad Alta y sus siete criterios, confirmados; el ítem quita además los textos "DESTACADO" y "Disponible Hoy" | `(backlog FE-12)`; bitácora `2026-12-24` |
| 24 dic | La sesión Mentor mira ella misma cada pantalla que necesite, y le pide capturas a David solo de la que no pueda ver | bitácora `2026-12-24` |
| 24 dic | Para lo que hay detrás del inicio de sesión, David inicia sesión él mismo en el navegador integrado de la aplicación de Claude y la sesión recorre las pantallas; la sesión no puede preferir que la captura la tome él | §6; bitácora `2026-12-24` (11:24) |
| 24 dic | FE-12, tras su verificación: ninguna petición a `fonts.gstatic.com` (se empaqueta también Roboto); aviso honesto en la pantalla de contraseña; rótulos según la skill, con las pruebas de pantalla editadas; el porcentaje de la bienvenida se va y "Próximamente" se queda; los componentes de estado se estrenan donde ya hay un estado; entran `web/` y los tres mensajes en inglés; no se oculta ningún control | `(backlog FE-12)`; `docs/deuda/FE-12/verificacion.md`, adenda |
| 24 dic | FE-12: plan de seis fases aprobado, con E1; el motor de dibujo deja de venir de `www.gstatic.com` dentro de este ítem; y el icono de la aplicación lo dibuja la sesión Mentor (David eligió la opción "Sol y embalse") | `docs/deuda/FE-12/plan.md`, "Enmiendas aprobadas"; bitácora `2026-12-24` |
| 24 dic | FE-12 gana la fase B2: el registro se rehace con libertad de diseño y con los términos de FE-25 dentro, que se cierra con este ítem; el botón base no crece al pasar el ratón; las seis filas de humo de FE-24 pasan al final | `docs/deuda/FE-12/plan.md`, E2; bitácora `2026-12-24` (15:40 y 15:47) |
| 24 dic | Prioridad de David para el cliente, por encima de los criterios de aceptación y de los ADR: que consuma bien el backend, funcione y se vea profesional; el límite es el tiempo | bitácora `2026-12-24` (15:40) |
| 24 dic | Solo un superadministrador crea cuentas desde el cliente; un administrador edita las que existen, y una cuenta de turista nace porque su dueño se registra o de los datos de prueba. El cliente no envía la aceptación de los términos en nombre de otra persona. La casilla de datos del registro conserva su texto, y la política que nombra se muestra cuando el backend la sirva `(backlog FE-28)` | `docs/deuda/FE-12/plan.md`, E3; bitácora `2026-12-24` (16:56, 17:13 y 17:23) |

## 4. Próximo paso

**FE-12 está en ejecución** (`docs/deuda/FE-12/`): las fases A, B, B2, C, D y E están hechas (la última,
`c76096a`); la auditoría de E dejó un bloqueante (en táctil, el arrastre de las imágenes del formulario de paquete)
y la fase F no se ha ejecutado. El plan lleva cuatro enmiendas: E4, propuesta por la sesión Mentor el 25 dic,
añade la fase Ebis, que corrige ese bloqueante. **Lo que sigue:** que David apruebe E4 y lance `/implementar-item
FE-12`, que ejecuta Ebis y F; después, la revisión visual final, con las seis filas de FE-24, y el PR. Para esa
revisión hace falta una API que responda al cliente local (§6). Los opcionales de las auditorías de C, D y E se
reparten al cerrar el ítem.
FE-24 está cerrada y mezclada (PR #28; `develop` está en `1b3a905`): su CI y su CD se vieron en verde el 24 dic
(§2), y su revisión de humo sigue aplazada hasta la primera parada visual de FE-12
(`docs/revision-visual-pendiente.md`).

**Orden propuesto por la sesión Mentor del 23 dic; David lo confirma al abrir cada ítem:**

1. `(backlog FE-24)`: la compuerta en verde. Es mecánico y estrena el flujo en este repositorio. **Hecha el 23 dic.**
2. `(backlog FE-12)`, con FE-20, FE-06 y el marcador de carga de FE-11: el tema único con la dirección
   "Arrozal", las fuentes empaquetadas y los componentes base. **Abierta el 24 dic.**
   **Dentro de FE-12, en su fase B2 (David, 24 dic, 15:47; antes, pegado a FE-12):** `(backlog FE-25)`, los términos y condiciones en el
   registro, como primera pantalla construida con los componentes base. Mientras tanto, el registro desde el
   cliente no funciona contra `develop`.
3. `(backlog FE-22)`: la portada pública y el catálogo sin iniciar sesión.
4. `(backlog FE-13)`, camino del turista: el detalle con sus fechas, reservar (el inicio de sesión aparece
   ahí), pagar y "Mis reservas"; con FE-01 (sesión vencida) y FE-18 (pedir otro enlace de verificación).
5. `(backlog FE-21)` y el camino del administrador de FE-13: el alta y la edición de un paquete con el
   contrato actual, el listado de reservas y las cuentas por estado.
6. Lo demás del kanban y de la auditoría (FE-10, FE-15, FE-16, FE-19 y las filas chicas), y `(backlog FE-23)`.

7. **Cierre contra el documento de requisitos:** una pasada historia por historia, criterio por criterio,
   con su evidencia (pantalla, ruta y prueba), antes de dar el cliente por terminado.

**David aceptó este orden el 23 dic (09:31),** y con él cambia su decisión del 19 nov de que FE-18 iba primero.
Preguntó si cubre todo el documento de requisitos, y la respuesta es que no: cubre lo que el cliente puede
hacer con la API de hoy. **Lo que el orden no cubre:** lo que cuatro historias piden y la API no hace (§5);
la antelación configurable de HU-07, que espera a la fila BE-92 del backend; y el apartado visible de términos
y tratamiento de datos de RNF-01, que espera a la fila BE-74 del backend y no tiene fila aquí. **Sin
comprobar todavía contra el código:** los criterios de HU-01 y de HU-02 en `lib/screens/auth_screen.dart`.

## 5. Sin decidir por David

- Los criterios de aceptación de cada fila, salvo los de FE-24 y los de FE-12 (§3); la sesión que abre un ítem
  se los lleva en tres grupos.
- La severidad de FE-22, FE-23, FE-25 (que se hace dentro de FE-12), FE-26, FE-27 y FE-28.
- **Lo que el documento de requisitos pide y la API no hace hoy** (David, 23 dic: se deja anotado y todavía
  no recibe filas en el backend): el detalle de una reserva con la fecha y la referencia de su pago, y el
  filtro del historial por fechas (HU-09); las visualizaciones por paquete, las cuentas por paquete y el valor
  total de lo confirmado (HU-08); el nombre y el correo del turista en el listado del administrador, y la
  búsqueda por ellos (HU-10); y los filtros de la auditoría por usuario, acción y fechas (HU-12). Hasta que
  él lo decida, el cliente muestra lo que la API da.

## 6. Notas de entorno para la sesión Mentor

Lo que una sesión nueva no puede deducir de los demás documentos y le hace falta desde el primer minuto.

- **El cliente desplegado de `develop`:** `https://nice-tree-0c72d630f.7.azurestaticapps.net`. La sesión lo
  abre en el navegador integrado de la aplicación de Claude del equipo de David y mira ella las pantallas, a
  1280 px y a 375 px (así vio la bienvenida y el inicio de sesión el 24 dic). Para lo que hay detrás, David
  inicia sesión él mismo en ese navegador, una vez por cuenta: la sesión no escribe contraseñas, y David no se
  las pasa por la conversación. Una captura suya se pide solo si no hay otra forma de ver la pantalla. La
  tarjeta de inicio de sesión de la herramienta no sirve con esta página, que Flutter pinta sobre un lienzo. Lo
  de `item/fe-12` no está desplegado: en una parada visual, David corre `flutter run -d web-server --web-port 8123`
  en la raíz del repositorio y la sesión abre `http://localhost:8123` en ese mismo navegador (probado el 24 dic).
  **La API de `develop` no admite peticiones desde ese origen** (medido el 24 dic: CORS): con el cliente local
  apuntando a ella no carga nada que venga de la API. Qué API usa el `.env` local de David y desde qué origen
  le responde, la sesión no lo sabe: se le pregunta antes de una revisión que necesite datos.
- **Fin de línea.** El árbol de trabajo de David está en CRLF y su `git` normaliza (`core.autocrlf=true`); los
  archivos que escriben los agentes de Claude Code (`docs/deuda/…`) salen en LF. Cada archivo se edita
  conservando el fin de línea que ya tiene. Desde la consola de la sesión, que es Linux, `git status` puede
  marcar como modificados archivos que en el Windows de David salen limpios: se comprueba con
  `git archive HEAD <archivo>` y una comparación sin retornos de carro, nunca con `git diff` sobre el árbol de
  trabajo.
- **Siete archivos generados** (`linux/flutter/generated_plugin*`,
  `macos/Flutter/GeneratedPluginRegistrant.swift` y `windows/flutter/generated_plugin*`): correr la compuerta
  puede dejarlos como modificados sin que cambie su contenido. Se limpian con `git add` de esos archivos, que
  no deja nada por commitear. Con el árbol sucio, `fase-ejecutor` se detiene y `/implementar-item` no arranca.
- **Mensajes de commit.** La sesión los deja en `.git/mentor-commit-msg.txt` y `.git/mentor-commit-msg-2.txt`
  (fuera del árbol de trabajo; se sobrescriben cada vez), para `git commit -F`.
- **Qué puede medir la sesión.** Con el SDK de Dart 3.10.8, que puede descargar en su contenedor,
  `dart format` y `dart analyze` de archivos sueltos; y un YAML, con PyYAML. No tiene Flutter: la compuerta la
  corren David y los agentes. En una página abierta en el navegador integrado, las peticiones que salen de su
  dominio se leen con las entradas de `performance` de la página; la lista de red de la herramienta no las muestra.
- **Claude Code.** Los agentes y los comandos de `.claude/` se cargan al abrir la sesión de Claude Code: tras
  cambiarlos hay que cerrarla y abrirla (solo la pestaña del cliente). Un subagente no hereda las skills de la
  sesión: se le nombran en el campo `skills:` de su definición; los cuatro de este repositorio no lo tienen.
