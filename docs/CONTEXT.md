# Ecotur-ASOPRADO · Cliente — Contexto de trabajo

> **Versión 4.0 — 2 ene 2027.** Nace el 23 dic; la 1.1 pone al día §2 a §5 al abrir FE-24, y la 1.2, al cerrarla; la 1.3 añade §6: bitácora `2026-12-23`. La 1.4 abre FE-12 (§2 a §5), la 1.5 la deja verificada (§3, §4 y §6), la 1.6, con el plan aprobado (§2, §3, §4 y §6), la 1.7, tras la parada visual de su fase B (§3, §4, §5 y §6), y la 1.8, tras la de B2 (§3 a §6): bitácora `2026-12-24`. La 1.9 pone al día §4 tras las fases C, D y E, la 2.0 cierra FE-12 (§2 a §6), la 2.1 anota su merge (§2, §4 y §6), y la 2.2 abre FE-29 (§2 a §5): bitácora `2026-12-25`. La 2.3 la deja verificada y con su adenda (§2 a §5), la 2.4, con su plan aprobado (§2 a §5), y la 2.5, tras la parada visual de su fase E (§4 y §5): bitácora `2026-12-26`. La 2.6, tras la parada visual de su fase F (§4 y §5), la 2.7, con las fases F2 y F3 aprobadas (§3 y §4), la 2.8, tras su parada visual (§3 y §4), y la 2.9, con la fase F4 aprobada (§3 y §4): bitácora `2026-12-28`. La 3.0 saca de §5 lo que va al backend, que pasa a `docs/para-el-backend.md`, y pone al día §3 y §4, y la 3.1, con las fases G, H e I hechas y el contrato nuevo del backend a la vista (§4), y la 3.2, tras la parada visual de la fase I (§0, §3 y §4): bitácora `2026-12-29`. La 3.3 junta lo que hay que hacer al cerrar FE-29 (§4) y notas que solo estaban en la conversación (§6), la 3.4, el orden de trabajo hasta la entrega (§3 a §5), la 3.5, las fases I2 e I3 aprobadas (§3, §4 y §6), la 3.6, con I2, I3 e I5 hechas y miradas, e I4 con lo que esperaba del backend (§3 a §6), y la 3.7, con I4 hecha y auditada, a falta de su parada visual (§3 a §6): bitácora `2026-12-30`. La 3.8, con I6 e I7 hechas y miradas, el PR decidido y el orden nuevo (§2 a §6), y la 3.9, con la fase I8 escrita (§4 y §5): bitácora `2026-12-31`. La 4.0, con la fase I8 mirada y la contraseña como lo siguiente (§4 y §6): bitácora `2027-01-02`.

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
| Con qué se encuentra la sesión Mentor que entra: el relevo del último cierre | `docs/sesiones/relevo.md` (se reescribe entero en cada cierre) |
| Lo que el cliente pide al backend y le contesta | `docs/para-el-backend.md` |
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

## 2. Estado técnico (medido el 25 dic sobre `ccc7df0`, al cerrar FE-12)

> **Esta lista es la foto de antes de FE-29. Lo que ya no vale, leído el 31 dic en `item/fe-29`:** `lib/` tiene 94 archivos Dart y 19 291 líneas, con 16 pantallas, 16 ViewModels y 7 servicios; la compuerta da 474 pruebas. De
> las 19 rutas que un turista puede usar, el cliente llama a 16: faltan cancelar una reserva y las dos de recuperar la contraseña. Reservar, pagar, "Mis reservas" y pedir otro enlace de verificación funcionan. Un 401 cierra la sesión
> `(ADR-0004)`. El detalle lee `party_size`; **el formulario de paquete todavía envía `max_capacity`** `(backlog FE-21)`. Lo demás de la lista no se volvió a medir.

- **Herramientas de David:** Flutter 3.38.9 (canal estable), Dart 3.10.8. Los dos pipelines instalan esa
  misma versión desde el 23 dic (`bbfa20a`), y David confirmó ese día que se queda fijada.
- **Compuerta:** `dart tool/check.dart` pasa: formato 0, análisis 0 y 44 pruebas (corrida del auditor de la fase F
  de FE-12 sobre `ba7830c`); eran 12 antes de FE-12. En Linux pasó en el CI del PR #28; la corrida del CI del PR #29,
  el de FE-12, no la vio la sesión (`develop` exige el CI para mezclar, y David lo mezcló).
- **CI y CD:** el CI de un PR corre solo la compuerta, y el APK se construye en el CD, en una etapa propia
  (`.azure-pipelines/`). Desde FE-12, el CD construye la web con `--no-web-resources-cdn`
  (`.azure-pipelines/cd-frontend.yml:50`); la corrida `#20261225.2`, del commit `5eaae73` (25 dic), terminó en
  verde con sus dos etapas (captura de David; su registro, no visto). Nadie ha instalado el APK.
- **Tamaño:** 65 archivos Dart y 9 132 líneas en `lib/`; 12 pantallas, 11 ViewModels, 5 servicios y 14 archivos
  de componentes base en `lib/widgets/common/`.
- **Arquitectura:** MVVM con inyección por constructor (`AGENTS.md` §3).
- **Interfaz: un solo tema, "Arrozal".** `lib/theme/` lleva los colores, la letra, los radios y los espaciados,
  y `lib/main.dart` arma el tema con ellos; en `lib/screens/` y `lib/widgets/` no queda ningún color, tamaño,
  familia, radio ni espaciado escrito a mano (verificación final de FE-12). FE-12 repintó las 12 pantallas **sin
  cambiar su estructura ni su navegación;** el juicio de David sobre el resultado, y lo que sigue, están en §4.
- **Fuentes:** Bricolage Grotesque (700 y 800), DM Sans (400, 500 y 700) y Roboto (400), empaquetadas en
  `assets/fonts/` (seis archivos de fuente y sus tres licencias) y declaradas en `pubspec.yaml`. Por qué va Roboto: ADR-0002.
- **Iconos:** todos de Material, en su variante `_outlined`. Los de la aplicación (pestaña, web y Android) son
  propios desde `9e6433e`; el de Android no tiene versión adaptativa `(backlog FE-30)`.
- **Lo que el cliente web pide fuera de su dominio al arrancar:** antes de FE-12, dos archivos a
  `www.gstatic.com/flutter-canvaskit/…`, que son su motor de dibujo, y Roboto a `fonts.gstatic.com` (medido el
  24 dic en el cliente desplegado). FE-12 quita las tres en el build (ADR-0002). **Medido el 25 dic en el cliente
  desplegado** (`5eaae73`): 17 recursos al arrancar, los 17 del propio dominio.
- **Lo que el cliente usa de la API:** el 23 dic llamaba a 21 de sus 29 rutas; desde FE-12 llama además a
  `GET /usuarios/terminos`, y el recuento no se ha rehecho. No llama a
  `POST /usuarios/reenviar-verificacion`, `GET /servicios/{id}/disponibilidad`, `POST /reservas/`,
  `POST /reservas/{id}/pagos`, `GET /reservas/mias`, `GET /reservas/` ni `GET /reservas/por-estado`.
  "Reservar ahora" espera dos segundos y no hace nada (`lib/view_models/details_viewmodel.dart:22`).
- **El registro funciona con el contrato actual** (FE-25, dentro de FE-12): David lo vio de punta a punta el
  25 dic con el cliente y el backend locales (registro, correo, verificación e inicio de sesión). Contra
  `develop` desplegado no se ha probado.
- **Contrato viejo:** el alta de un paquete envía `max_capacity` (`lib/view_models/admin_create_package_viewmodel.dart:125`)
  y el modelo lo lee (`lib/models/tourist_service_model.dart:39`); la API lo llama `party_size` y exige además
  `availability_mode`. Por eso el detalle dice "Máx. 0 personas" `(backlog FE-21)`.
- **Quién crea cuentas:** solo un superadministrador, y nunca de turista (ADR-0003).
- **Sesión vencida:** una respuesta 401 devuelve su mensaje y la sesión sigue abierta
  (`lib/abstractions/api_client.dart`, `_handleApiError`).
- **Un fallo de red y un 500 sin manejar se leen igual:** "Falla de conexión a la red. Verifique su internet."
  (`lib/abstractions/api_client.dart:175-181`; `(backlog FE-01)`).
- **`.env`:** `pubspec.yaml` lo declara como recurso, así que viaja dentro de cada build; el CD lo crea vacío.
- **Contenido de la demostración:** seis paquetes con cinco fotos cada uno, cargados el 26 dic en el backend local
  de David (ids 83 a 88) y en `develop` (ids 8 a 13). Las fotos (de archivo, de Unsplash), sus créditos, los textos
  y el guion que los carga están en `C:\projects\ecotur-fotos`, fuera del repositorio. La foto de la portada,
  `assets/images/portada-01.jpg`, sale de esa carpeta: es de Marko Manojlovic, en Unsplash
  (https://unsplash.com/photos/b_rkfgRI4qA), vuelta a guardar a 1600 x 1067.
- **Mirado el 26 dic en el cliente desplegado, a ancho de escritorio:** las ocho filas de la entrada de FE-12 en
  `docs/revision-visual-pendiente.md`, la administración incluida. A ancho de teléfono, en lo desplegado, sin mirar.
- **La API de `develop` tiene BE-97 desde el 26 dic (11:49):** los dos listados de cuentas llegan de 20 en 20 si
  no se pide otra cosa, y el cliente los pide sin parámetros (`lib/services/user_service.dart:83` y `:101`): su
  tablero de usuarios enseña 20 cuentas como mucho hasta la fase L de FE-29.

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
| 24 dic | Solo un superadministrador crea cuentas desde el cliente; un administrador edita las que existen, y una cuenta de turista nace porque su dueño se registra o de los datos de prueba. El cliente no envía la aceptación de los términos en nombre de otra persona. La casilla de datos del registro conserva su texto, y la política que nombra se muestra cuando el backend la sirva `(backlog FE-28)` | `docs/deuda/FE-12/plan.md`, E3; ADR-0003; bitácora `2026-12-24` (16:56, 17:13 y 17:23) |
| 25 dic | FE-12 gana la fase Ebis: el arrastre táctil de las imágenes del paquete, el selector de rol sin "Turista" y las filas de imagen sin tarjeta dentro de tarjeta | `docs/deuda/FE-12/plan.md`, E4; bitácora `2026-12-25` (08:04) |
| 25 dic | El cliente local corre en el puerto 3000, que es el que admite el backend local | §6; bitácora `2026-12-25` |
| 25 dic | El cliente web no pide nada a servidores ajenos al arrancar: las fuentes, Roboto incluida, y el motor de dibujo van dentro del build | ADR-0002 |
| 25 dic | FE-12 se cierra como está, y el diseño se rehace en un ítem nuevo con libertad para cambiar la estructura: "quiero construir desde 0 si hace falta el palacio" | `(backlog FE-29)`; bitácora `2026-12-25` (10:31 y 10:37) |
| 25 dic | FE-29 se abre como un solo ítem que rehace todas las pantallas, empezando por el camino del turista, con la paleta y las fuentes de "Arrozal" y con tres sitios de referencia (Airbnb, FR Hotel y Santa Rita), de los que se toma la mecánica y no el aspecto; van dentro FE-13, FE-18, FE-21, FE-22 y FE-26 | `(backlog FE-29)`; bitácora `2026-12-25` (12:14 y 15:25) |
| 25 dic | Se quita del cliente lo que el backend no tiene ni va a tener ("Mapa"), y lo que el backend ya permite gana pantalla funcional; la pantalla de contraseña y su enlace se quedan | `(backlog FE-29)`; bitácora `2026-12-25` (12:14 y 15:25) |
| 25 dic | El diseño de FE-29 va como encargo directo al ejecutor, sin maqueta; las imágenes de la demostración las consigue la sesión Mentor | bitácora `2026-12-25` (15:25) |
| 25 dic | En FE-29 mandan dos criterios: coherencia visual y que funcione de punta a punta con el backend; si el ejecutor se aparta de otro criterio y el resultado se ve igual o mejor, y es coherente, vale | `(backlog FE-29)`; bitácora `2026-12-25` (15:34) |
| 26 dic | FE-29, tras su verificación: severidad Alta; la sesión vencida (FE-01) va dentro; la bienvenida se va; la lupa del tablero se quita; las pantallas públicas tienen dirección propia. Por consecuencia, el perfil deja editar y eliminar la propia cuenta y FE-16 va dentro. Entran el paquete `url_launcher` y una pantalla de carga en `web/index.html` (09:10) | `(backlog FE-29)`; `docs/deuda/FE-29/verificacion.md`, adenda; bitácora `2026-12-26` |
| 26 dic | El plan de FE-29, aprobado por David (11:59): doce fases, de la base al turista y luego la administración, con parada visual tras la portada (E) y tras el detalle (F). Una sola sesión compartida que un 401 cierra `(ADR-0004)`; direcciones con `go_router` 17.5.0, en lugar de rutas con nombre `(ADR-0005)`; el pago se abre fuera, en dos toques `(ADR-0006)`. Los paquetes nuevos son dos: `go_router` y `url_launcher` | `docs/deuda/FE-29/plan.md`, "Enmiendas aprobadas"; bitácora `2026-12-26` |
| 26 dic | Dentro de FE-29, decidido por David al leer el plan: el tablero de usuarios adopta el contrato de BE-97 (páginas, búsqueda por nombre o correo y filtro por rol, este solo para el superadministrador); "Crear usuario" solo se ofrece a quien puede crear; el cliente distingue "no llegó respuesta" de "llegó y no se pudo leer"; la auditoría traduce sus seis acciones; el pie no lleva datos de contacto (esto último cambió el 28 dic: los lleva) | `docs/deuda/FE-29/verificacion.md`, segunda adenda; bitácora `2026-12-26` |
| 28 dic | Tras la parada visual de la fase F de FE-29: la portada se reforma (foto del embalse de Prado, velo negro al 54 %, "VIVE TU TERRITORIO" centrado y animado, 84 % del alto) con una franja de fotos en movimiento debajo; el pie lleva los datos de ASOPRADO; el detalle gana flecha de volver, visor de fotos de fondo oscuro con dirección propia y "qué incluye", leído de la descripción mientras el backend no lo sirva. Mandan sobre la skill `design-system` ("esta por encima de la skill mi criterio") | `docs/deuda/FE-29/verificacion.md`, segunda adenda, punto 12; Enmienda 7 del plan; bitácora `2026-12-28` |
| 28 dic | Las páginas públicas comparten la petición del catálogo que está en curso `(ADR-0007)`, y "atrás" sale del visor de fotos de una vez `(ADR-0008)` | bitácora `2026-12-28` (11:28, 14:15 y 14:19) |
| 28 dic | Tras la parada visual de F2 y F3: el logo del cliente es el de ASOPRADO con "Ecotur" dentro, en verde (David cuenta con el permiso de ASOPRADO); el pie se ordena como el de FR Hotel, sin rótulos en lo obvio; sus datos son texto corriente; el inicio de sesión será un diálogo solo, sin foto; el velo de la portada se queda en el 54 %; y "qué incluye" se lee de la descripción `(ADR-0009)` | `docs/deuda/FE-29/verificacion.md`, segunda adenda, punto 12, apartados F y G; Enmienda 8 del plan; bitácora `2026-12-28` |
| 29 dic | El backend y el cliente trabajan a la par. Lo que el cliente necesita del backend se acumula en `docs/para-el-backend.md`, que David lleva a su sesión Mentor; cuando el backend cumpla con el documento de requisitos y el cliente tenga los caminos del turista y del administrador terminados y verificados contra él, cada uno recibe el traspaso del otro y David decide qué se hace | bitácora `2026-12-29` (08:25) |
| 29 dic | **Cambia el orden de la fila anterior:** al terminar el backend el ítem que tiene en curso, primero que el camino del turista funcione entero; después, lo que le falte para permitir todo lo que el backend permite a un turista; después, los del administrador y el superadministrador, los dos repositorios a la par; y al final, la validación contra el documento de requisitos. Todo el contrato nuevo del backend entra en FE-29. En el cliente: I2, I3, I4, J, K, L | bitácora `2026-12-29` (15:39 y 18:20) |
| 29 dic | El pago se abrirá en la misma pestaña, con un solo toque, y Wompi devolverá a "Mis reservas"; un rechazo solo se afirma de la transacción con la que el turista vuelve | `docs/deuda/FE-29/verificacion.md`, segunda adenda, punto 13; espera al backend (`docs/para-el-backend.md`, A1 y A2) |
| 29 dic | Una sesión Mentor por día de trabajo, con un cierre que no se recorta y un relevo que la sesión que entra comprueba antes de creerlo | `docs/sesiones/mentor.md` (versión 1.3) y `docs/sesiones/relevo.md`; bitácora `2026-12-29` (15:39) |
| 30 dic | **El orden de trabajo hasta la entrega, que sustituye al del 29 dic:** el cliente y el backend, en paralelo; I4 no espera al backend, y si A1 y A2 no están al terminar I3 se sigue con J, K y L; ningún ítem del backend se parte; un PR a `develop` al terminar I4 o, si I4 espera, al terminar I3, y otro al terminar L; y cancelar y recuperar la contraseña, solo si el tiempo alcanza | §4; bitácora `2026-12-30` (09:40 y 09:49) |
| 30 dic | FE-29, fases I2 e I3 aprobadas: el monto de una reserva se dice una sola vez, como "Total"; dos arreglos de la auditoría de la fase I van en I3; los filtros de "Mis reservas" salen solo en "Todas"; y el ejecutor de fases corre con Opus 5.6 | `docs/deuda/FE-29/plan.md`, Enmienda 12; bitácora `2026-12-30` (10:23) |
| 30 dic | Wompi devuelve al turista al detalle de la reserva que pagó, y no a la lista. Es para probar: David lo juzga en la parada visual de I4 | `docs/deuda/FE-29/plan.md`, Enmienda 14; bitácora `2026-12-30` (10:57) |
| 30 dic | **Un turista no cambia su propio correo:** lo pide a ASOPRADO, que lo cambia desde el panel. El perfil solo lo muestra, y al backend se le pide que rechace el cambio, antes de recuperar la contraseña | `docs/deuda/FE-29/plan.md`, Enmienda 15; `docs/para-el-backend.md`, A8; bitácora `2026-12-30` (14:05 a 14:48) |
| 30 dic | La página de verificación pide una sola cosa a la vez y su barra lleva solo el logo; y el aviso al eliminar una cuenta dice que no se podrá crear otra con ese correo o esa cédula, y a quién escribir para recuperarla | `docs/deuda/FE-29/plan.md`, Enmienda 15; bitácora `2026-12-30` (14:16 y 14:48) |
| 30 dic | **Pagar es un toque, en la misma pestaña, y se vuelve a la reserva que se pagó `(ADR-0010)`.** Quien vuelve sin sesión entra en esa misma página; el plazo se escribe con su número ("Tienes 30 minutos"), que se corrige a mano si el ajuste del backend cambia; la página pregunta sola tres veces si el pago ya se confirmó; y las dos pruebas de dinero entran | `docs/deuda/FE-29/plan.md`, Enmienda 16; bitácora `2026-12-30` (17:24 a 17:35) |
| 30 dic | La parada visual de I4 va en dos partes: cinco casos en el equipo de David, antes del PR, y la vuelta real de Wompi en `develop`, apenas entre y antes de J. Sin túnel | `docs/deuda/FE-29/plan.md`, Enmienda 16, punto 15; bitácora `2026-12-30` |
| 31 dic | **Un intento de pago rechazado se dice también a quien vuelve sin la transacción en la dirección `(ADR-0011)`;** una petición sin respuesta termina a los 30 segundos, menos la subida de fotos; y quien vuelve sin transacción lee "Tu reserva sigue pendiente de pago" | `docs/deuda/FE-29/plan.md`, Enmienda 17; bitácora `2026-12-31` (10:20 a 10:56) |
| 31 dic | **Al crear una reserva, la dirección pasa a ser la de esa reserva, y desde ahí se paga `(ADR-0012)`** | `docs/deuda/FE-29/plan.md`, Enmienda 18; bitácora `2026-12-31` (14:39) |
| 31 dic | **El PR con I2 a I7 va ya, sin esperar a cancelar (PR #31);** y después, cancelar y recuperar la contraseña, antes que la administración. Cambia el orden del 30 dic | §4; bitácora `2026-12-31` (15:41) |
| 31 dic | El pie lleva dos enlaces, a los términos y a la política de datos, para el "apartado visible" que pide RNF-01. Van en la misma tanda que cancelar | `(backlog FE-37)`; bitácora `2026-12-31` (15:44) |
| 31 dic | Decidido en la sesión del backend (BE-110): cambiar la contraseña cierra todas las sesiones de la cuenta; ni un turista ni un administrador cambian su propio correo; y si ASOPRADO cambia el de un turista, su cuenta queda inactiva hasta que abra el enlace del correo nuevo | ADR-0048 del backend; bloque 13 de su `docs/para-el-cliente.md`; bitácora `2026-12-31` |

## 4. Próximo paso

**FE-29 tiene su plan aprobado** (26 dic, 11:59; `docs/deuda/FE-29/plan.md`, doce fases, de A a L, con su sección
"Enmiendas aprobadas"; la verificación lleva dos adendas de la sesión Mentor: lo decidido, el contrato y el
encargo de diseño). FE-12 está hecha y mezclada (PR #29). **Hechas y auditadas el 26 dic, en la rama `item/fe-29`:** las fases A a E (0
bloqueantes). **Parada visual tras E, el mismo día:** David pidió que cada paquete destaque más; lo que decidió
está en el punto 11 de la segunda adenda de la verificación. **Hechas y auditadas el 27 dic:** el retoque E2 y la fase F
(0 bloqueantes). **Parada visual tras F, el 28 dic:** David pidió reformar la portada (foto nueva, velo negro,
textos centrados y animados), una franja de fotos en movimiento bajo ella, un botón de volver, un visor de fotos
de fondo oscuro, el pie centrado con los datos de ASOPRADO y "qué incluye" en el detalle; lo que decidió está en
el punto 12 de la segunda adenda. **Hechas y auditadas el 28 dic:** F2 (`179a0ed`; PASS, 10
opcionales) y F3 (`2cd436b` y su cierre `b5b92e1`; PASS, 8 opcionales, tras resolver dos bloqueantes: el pie de F2
lanzaba una excepción bajo una página tapada, y sus datos pasaron a texto corriente, Enmienda 8). **Parada visual de
F2 y F3, el mismo día:** David dio por buenos la portada con el velo al 54 %, la franja, la flecha de volver, la
página de fotos, el visor y "qué incluye" (ADR-0009, propuesta), y pidió un retoque: el logo como una sola pieza que
se lea "Ecotur ASOPRADO" (la forma A de la maqueta de la sesión), el pie ordenado como el de FR Hotel, una
separación entre la portada y la franja y un enlace "Más información" en el detalle; y que el inicio de sesión,
que es de la fase H, sea un diálogo solo. Lo que decidió está en el punto 12, apartado G, de la segunda adenda.
**Hechas y auditadas el 29 dic:** la F4
(`c689e0d`, de la víspera) pasó su parada visual (09:05), y G, H e I, el camino del turista, terminaron en PASS.
**Parada visual de G, H e I, el 29 dic:** David reservó y pagó de punta a punta contra su backend local y el sandbox de
Wompi, y pidió cinco retoques (punto 13 de la segunda adenda). **Mezclado en `develop` el 30 dic (PR #30):** las fases A a I.
**Hechas, auditadas y miradas el 30 dic:** I2 (el registro, ya sano, y la barra de "Reservar"), I3 ("Mis reservas" entera)
e I5, el retoque de su parada (Enmienda 15). Las tres en PASS, sin bloqueantes; 423 pruebas. David las dio por buenas a las 14:40 y a las 16:25.

**Hechas, auditadas y miradas el 31 dic:** la primera parte de la parada de I4; I6 (un rechazo se dice también sin transacción, `65f4432`, ADR-0011; y 30 segundos de espera como mucho, `384d842`); e I7 (al reservar, la
dirección pasa a ser la de la reserva, `d489126`, ADR-0012). Las dos en PASS, sin bloqueantes; 474 pruebas y 89 `testWidgets`. David las dio por buenas a las 15:33. **Mezclado en `develop` ese día (PR #31, `9e0912d`):** I2 a I7.
Ese mismo día David hizo la segunda parte de la parada de I4 en `develop`, con dos pagos rechazados y uno aprobado, y la dio por buena.

**Hecha y auditada el 31 dic, y mirada el 2 ene:** I8 (cancelar una reserva, `2c5ba35`, y los textos legales del pie, `72ba1b2`; ADR-0013). PASS, sin bloqueantes; 495 pruebas y 95 `testWidgets`. David la dio por buena a las 08:16. En `develop` desde el 2 ene (PR #32, `434f9b7`).

**Hecha, auditada y mirada el 2 ene:** I9 (recuperar la contraseña, `7e8443f`, y los dos arreglos de la parada de I8, `4d9253a`; ADR-0014). PASS, sin bloqueantes; 525 pruebas y 106 `testWidgets`. Lo que David no llegó a mirar, en la bitácora `2027-01-02` (09:58). En `develop` desde el mismo PR, y recorrida allí por David ese día.

**Lo que sigue, en el orden que David fijó el 31 dic (15:41 y 15:44).** Sustituye al del 30 dic (bitácora `2026-12-30`, 09:40): lo que falta del turista va antes que la administración.

1. **El PR con I2 a I7. Hecho el 31 dic (PR #31),** y la base, anotada. **La segunda parte de la parada de I4,** con "Volver al comercio" en `develop`, hecha el mismo día.
2. **Cancelar una reserva `(backlog FE-32)`,** con el aviso al eliminar la cuenta; y en la misma tanda, los dos enlaces del pie a los términos y a la política `(backlog FE-37)`. **Hecho: fase I8, mirada el 2 ene y en `develop` desde ese día.** David canceló allí la reserva 4, pagada, ese mismo día (10:54): su devolución, $144.000, queda pendiente y sirve para probar la J en `develop`. También cancelar sin pagar y los dos textos del pie (11:01): el camino del turista está recorrido entero allí. El contrato está en `develop` (bloque 12 de
   `docs/para-el-cliente.md` del backend).
3. **Recuperar la contraseña `(backlog FE-36)`,** con `(backlog FE-17)`. **Hecho: fase I9, en `develop` desde el 2 ene (PR #32) y vista allí por David.** Cuáles de las diez pruebas del backend faltan, en `docs/para-el-backend.md`. A `staging`, cliente y backend van juntos. El backend la tiene en `develop` desde el 31 dic (BE-110, PR #139); el contrato, en el bloque 13.
4. **J, J2, K y L,** la administración, cada una reescrita sobre el contrato de hoy antes de correrla. **Aquí estamos:** la J (el marco, las reservas y las devoluciones, `(backlog FE-35)`) está hecha y auditada el 2 ene (`0b0a53f` y `a643ba5`; PASS, 608 pruebas y 131 `testWidgets`; ADR-0015), a falta de la parada visual de David; la J2 es el panel con números, y lleva antes cuatro retoques de la J (bitácora `2027-01-02`).
   **J2, K y L no se corren hasta que se escriban.**
5. **Validar el cliente contra el documento de requisitos,** criterio por criterio y con su evidencia.

**Qué falta para dar por terminado el camino del turista** (revisión de lectura del 31 dic; bitácora `2026-12-31`): los puntos 1 a 3; la pantalla de las devoluciones, porque sin ella el turista nunca lee que la suya se hizo `(backlog FE-35)`; el texto
definitivo de ASOPRADO para los términos y la política, que hoy son borradores (BE-93 del backend); y ver el APK en un teléfono `(backlog FE-30)`.

**`progress.json` apunta a `Fase_J2`, que no está escrita: no se lanza `/implementar-item FE-29`.** Solo el ejecutor de fases nombra su modelo (`model: claude-opus-5-6`, desde el 30 dic); los demás agentes usan el de la sesión que
los lanza. **Pendiente aparte:** mirar el cliente desplegado a ancho de teléfono; y que David cambie en un PR la línea de `AGENTS.md` §2 que dice "navegación con `Navigator`" (Residual 10 del plan).

**Al cerrar FE-29, además del cierre de siempre:**

1. Cargar en `develop` los nombres, los textos y las fotos de la demostración, con `actualizar_textos.py` de
   `C:\projects\ecotur-fotos` (antes, `--revisar`; después, la dirección de la API y `--fotos`). En el backend local de David ya
   están; en `develop`, no. Lo corre David.
2. Quitar del catálogo de la demostración los paquetes de prueba ("Prueba …").
3. Un PR de David para lo que ningún agente edita: `AGENTS.md` §2 ("navegación con `Navigator`") y la skill `design-system`,
   vieja en la portada, la franja, el logo y los colores (Residuales 10, 12, 13 y 31 del plan).
4. Mirar el cliente desplegado, ya compilado, a 375 y a 1280 px, con atención al marcador de carga.
5. Revisar en ADR-0006, o en el ADR que lo cambie, la frase que dice que `launchUrl` responde `false` si el navegador bloquea la
   pestaña: en la web no lo hace (visto en la fase G).

**Por qué FE-29 va ahora (David, 25 dic, 10:31 y 10:37).** Vio el catálogo, el detalle y el perfil repintados,
funcionando y sin desbordes, y juzgó que "visualmente se ve horrible". FE-12 tenía prohibido cambiar la
estructura y la navegación. Decidió cerrar FE-12 como está y rehacer el diseño en un ítem nuevo, "desde 0 si
hace falta". Su vara: "que cualquiera lo vea y diga uy qe bien se ve, se nota que lo hicieron ingenieros de
verdad, no la IA". La fila FE-29 dice qué propone la sesión que lleve dentro (FE-22, FE-26, la lectura de FE-21
y el contenido de FE-23); David lo confirma al abrirla. **La entrega es el 11 de enero de 2027** (ADR-0001).

**Orden; David lo confirma al abrir cada ítem:**

1. `(backlog FE-24)`: la compuerta en verde. **Hecha el 23 dic.**
2. `(backlog FE-12)`, con FE-20, FE-06, el marcador de carga de FE-11 y FE-25: el tema único, las fuentes
   empaquetadas, los componentes base y el registro con los términos. **Hecha y mezclada el 25 dic (PR #29).**
3. `(backlog FE-29)`: el rediseño de todas las pantallas, con libertad de estructura, empezando por el camino
   del turista. **Abierta el 25 dic.** Lleva dentro `(backlog FE-22)`, `(backlog FE-26)` y los puntos 4 y 5 de
   esta lista, por decisión de David de ese día.
4. **Dentro de FE-29 desde el 25 dic:** `(backlog FE-13)`, camino del turista: el detalle con sus fechas,
   reservar (el inicio de sesión aparece ahí), pagar y "Mis reservas"; con FE-18 (pedir otro enlace de
   verificación). FE-01 (sesión vencida): dentro, por decisión de David del 26 dic.
5. **Dentro de FE-29 desde el 25 dic:** `(backlog FE-21)` y el camino del administrador de FE-13: el alta y la
   edición de un paquete con el contrato actual, el listado de reservas y las cuentas por estado.
6. Lo demás del kanban y de la auditoría (FE-10, FE-15, FE-16, FE-19 y las filas chicas), `(backlog FE-23)` si
   no entró en FE-29, y `(backlog FE-30)`.

7. **Cierre contra el documento de requisitos:** una pasada historia por historia, criterio por criterio,
   con su evidencia (pantalla, ruta y prueba), antes de dar el cliente por terminado.

**David aceptó el orden de 1 a 7 el 23 dic (09:31),** y con él cambió su decisión del 19 nov de que FE-18 iba
primero; el 25 dic puso FE-29 en el tercer lugar. Preguntó si cubre todo el documento de requisitos, y la
respuesta es que no: cubre lo que el cliente puede hacer con la API de hoy. **Lo que el orden no cubre:** lo
que cuatro historias piden y la API no hacía (el backend lo hizo del 26 al 29 dic: `docs/para-el-backend.md`, "Resuelto"); la antelación configurable de HU-07, que espera a la fila
BE-92 del backend; y el texto de la política de datos de RNF-01, que espera al backend `(backlog FE-28)` (los
términos ya se muestran en el registro). **Sin comprobar todavía contra el código:** los criterios de HU-01 y
de HU-02 en `lib/screens/auth_screen.dart`.

## 5. Sin decidir por David

- Los criterios de aceptación de cada fila, salvo los de FE-24 y los de FE-12 (§3); la sesión que abre un ítem
  se los lleva en tres grupos.
- La severidad de FE-22, FE-23, FE-25 (hecha dentro de FE-12), FE-26, FE-27, FE-28 y FE-30.
- **Lo que el cliente necesita decirle al backend vive en `docs/para-el-backend.md`** desde el 29 dic (decisión
  de David): lo que el documento de requisitos pide y la API no hace, los fallos vistos desde el cliente, lo que
  David quiere y pide un cambio en la API, y lo que conviene saber. Del camino del turista ya no queda nada por pedir (31 dic). Los textos "cuarto"
  a "séptimo" y los "tres textos" que este apartado traía están ahí.
- **La severidad y los criterios de FE-33, FE-34 y FE-35.** Los de FE-32, FE-36 y FE-37 los decidió David el 31 dic (16:50): fases nuevas de FE-29, con sus criterios en la enmienda de cada una.
- **Cuándo va el PR de la administración:** uno al terminar L, como decía el orden del 30 dic, o antes por partes. El de I8 e I9 fue aparte (PR #32, 2 ene).
- **Las fechas cerradas** (B3 de `docs/para-el-backend.md`): si basta con las franjas de cada paquete. La B1, que ASOPRADO cancele reservas, la decidió David el 2 ene (10:50): no entra en esta entrega.
- El origen y el permiso de uso de la foto `assets/images/prado_splash.jpeg`.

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
  **Límite medido el 25 dic:** en ese navegador, una página de `localhost:3000` no consigue llamar a otro puerto
  local (`localhost:8000`, el backend local de David), aunque el navegador sí abre esa dirección y en el
  navegador de David la misma página carga sus datos. Así que **el cliente local con el backend local no se
  puede revisar con datos desde la sesión;** lo que no pide datos, sí. El cliente desplegado de `develop` sí
  carga sus datos en ese navegador (medido: `GET /usuarios/terminos` responde 200 desde su origen). La API de
  `develop` no admite el origen `http://localhost:3000` ni el `:8123` (medido los días 24 y 25). David corre el
  cliente local en el puerto 3000, que es el que admite su backend local (`cors_origins`, por defecto).
  **Siempre `localhost:3000`, nunca `127.0.0.1:3000`:** para el navegador son dos sitios, y el backend local solo admite el primero; desde el otro no carga
  nada, ni el catálogo (medido el 30 dic, igual en Chrome y en Brave; el 25 dic se había tomado por un fallo de Brave). El enlace de los correos sale de `FRONTEND_URL`, en el `.env` del backend.
  Y el backend local necesita su PostgreSQL encendido
  (`docker-compose.yml` del backend, servicio `db`): sin él, los términos cargan y todo lo demás da 500.
- **Fin de línea.** El árbol de trabajo de David está en CRLF y su `git` normaliza (`core.autocrlf=true`); los
  archivos que escriben los agentes de Claude Code (`docs/deuda/…`) salen en LF. Cada archivo se edita
  conservando el fin de línea que ya tiene. Desde la consola de la sesión, que es Linux, `git status` puede
  marcar como modificados archivos que en el Windows de David salen limpios: se comprueba con
  `git archive HEAD <archivo>` y una comparación sin retornos de carro, nunca con `git diff` sobre el árbol de
  trabajo.
- **Pull o cambio de rama con el cliente corriendo.** El 25 dic, al traer el merge de FE-12, git preguntó una y
  otra vez "Deletion of directory 'assets/fonts' failed. Should I try again?". Responder `n` bastó: el árbol
  quedó limpio y con las fuentes nuevas. Algún programa tenía la carpeta abierta; cuál, no se midió
  (`flutter run` seguía corriendo). Antes de un pull o de cambiar de rama, detener `flutter run`.
- **Siete archivos generados** (`linux/flutter/generated_plugin*`,
  `macos/Flutter/GeneratedPluginRegistrant.swift` y `windows/flutter/generated_plugin*`): correr la compuerta
  puede dejarlos como modificados sin que cambie su contenido. Se limpian con `git add` de esos archivos, que
  no deja nada por commitear. Con el árbol sucio, `fase-ejecutor` se detiene y `/implementar-item` no arranca.
- **Mensajes de commit.** La sesión los deja en `.git/mentor-commit-msg.txt` y `.git/mentor-commit-msg-2.txt`
  (fuera del árbol de trabajo; se sobrescriben cada vez), para `git commit -F`.
- **Qué puede medir la sesión.** **Desde el 30 dic, compila y prueba el cliente en su contenedor:** clona Flutter de
  `https://github.com/flutter/flutter.git` en la etiqueta `3.38.9`, trae `lib/`, `test/`, `assets/`, `web/` y los `pubspec` con la herramienta de copia de archivos,
  escribe un `.env` propio con `API_URL=http://localhost:8000` y corre `flutter analyze`, `flutter test` y `flutter build web --release --no-web-resources-cdn`. Con
  una API falsa en Python en el puerto 8000, el build servido en `localhost:3000` y Chrome manejado con Playwright, mira cada pantalla a 375 y a 1280 px sin
  pedirle capturas a David. Son datos inventados: se dice, y no sustituye a su ronda contra el backend. El contenedor se pierde al acabar la sesión; los guiones
  del 31 dic los tiene David en `revision-visual.zip`. La
  compuerta oficial la siguen corriendo David y los agentes. En una página abierta en el navegador integrado, las peticiones que salen de su
  dominio se leen con las entradas de `performance` de la página; la lista de red de la herramienta no las muestra.
- **Claude Code.** Los agentes y los comandos de `.claude/` se cargan al abrir la sesión de Claude Code: tras
  cambiarlos hay que cerrarla y abrirla (solo la pestaña del cliente). Un subagente no hereda las skills de la
  sesión: se le nombran en el campo `skills:` de su definición; los cuatro de este repositorio no lo tienen.
  David ejecutó las fases de diseño con el modelo Fable (bitácora `2026-12-24`, 12:10 y 15:40) hasta la fase I; desde I2, con Opus 5.6.
  **Leído el 30 dic en su documentación** (`code.claude.com/docs/en/sub-agents`), sin probarlo aquí: un cambio en un archivo de `.claude/agents/` se
  detecta en unos segundos, sin reiniciar; y un subagente sin `effort` usa el nivel de esfuerzo de la sesión solo si los dos corren con el mismo modelo.
- **Imágenes y otros binarios.** La sesión los escribe en el repositorio con la herramienta de entrega de
  archivos, no con la consola. Para sobrescribir uno que ya existe, antes hay que traerlo a la sesión y pasar
  su fecha de modificación; si no, la herramienta lo rechaza (visto el 24 dic con los iconos).
- **El disco de la consola de la sesión en el equipo de David puede estar lleno** (30 dic: 2,7 MB libres de 9,8 GB): un `git archive` a un archivo sale cortado y sin que lo parezca. Los archivos se traen
  con la herramienta de copia, 50 por llamada. No es el disco de David; se libera en la aplicación de Claude: Help, Troubleshooting, Free Up Cowork Disk Space.
- **Datos de personas.** Las capturas y la base local de David llevan nombres y correos reales. No se copian a ningún documento ni a
  una respuesta; se dice "la cuenta de turista de David".
- **El enlace de verificación dura 15 minutos.** Abrirlo no verifica: hay que tocar el botón, a propósito, porque algunos correos abren los enlaces solos (BE-50, del
  backend). Vencido, sale "¿Problemas con el enlace?". David usa buzones de yopmail y pega el enlace a mano.
- **Mientras corre `/implementar-item`, la sesión no escribe en el repositorio:** ensucia el árbol y el ejecutor se detiene. Y no se le propone a David un cambio
  sin decirle si la corrida sigue: el 30 dic la detuvo por eso.
- **Pagos de prueba con Wompi** (sandbox, visto el 29 dic): la VISA que termina en 4242 se aprueba y la que termina en 1111 se
  rechaza. Wompi responde 403 si la vuelta es a `localhost`: la vuelta solo se prueba con el cliente en una dirección pública.
  La reserva vence a los 30 minutos, y tres vencidas sin pagar en 24 horas impiden reservar otra: una ronda de pruebas
  termina pagando o usa otra cuenta.
- **Volver de Wompi en local, con `--release`** (medido el 31 dic): `flutter run` a secas deja de servir la página si se pasa un rato en otra (a los 3 segundos vuelve bien; a los 60, se queda en la pantalla del logo y nada en
  `localhost:3000` abre hasta reiniciarlo). No es la aplicación: compilada no pasa. Para probar pagos: `flutter run --release -d web-server --web-port 3000`, que no recarga en caliente.
- **Después de añadir un paquete, `--release` puede compilar sin él** (medido el 2 ene): Flutter guarda en `.dart_tool/flutter_build/<carpeta>/` la lista de paquetes web y no la rehace. Se ve así: "No pudimos abrir la página de pago", y los teléfonos y correos
  del pie no abren. Se arregla con `flutter clean`; si no puede borrar `.dart_tool`, basta con vaciar el `main.dart` de cada una de esas carpetas y volver a compilar. En Azure no pasa: compila desde cero.
- **Que Wompi avise al backend local** (31 dic): David abre un túnel de ngrok a su API y pone esa dirección como URL de eventos en el panel de Wompi. Wompi guarda **una sola** por ambiente: mientras apunte al túnel, en `develop` no se
  confirma ningún pago; y con el túnel abajo, la API local no se entera ni de un rechazo.
- **La consola de la sesión** no puede borrar archivos en las carpetas de David: los guiones y las copias de trabajo van en `/tmp`,
  nunca dentro de un repositorio. `/tmp` se vacía de un día para otro.
- **Cómo le sirve a David.** Si un diseño se puede entender de dos formas, ve una maqueta o un montaje sobre su propia captura antes
  de decidir. Rechaza lo recargado, los rótulos en lo obvio y lo borroso. Una secuencia se le da sin excepciones, y un código (A1,
  I4) siempre va con lo que significa.
