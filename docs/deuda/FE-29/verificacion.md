# Verificación — FE-29: rediseño de todas las pantallas, con libertad de estructura

**Veredicto:** confirmada
**Fuente del ítem:** docs/backlog.md (línea 48, fila FE-29; lleva dentro FE-13, línea 32; FE-18, línea 37; FE-21, línea 40; FE-22, línea 41; FE-26, línea 45; y el contenido de FE-23, línea 42)
**Fecha:** 2026-12-25

## Qué describe el ítem
Las 12 pantallas que FE-12 repintó funcionan y no se ven profesionales; su diseño se rehace, con libertad para
cambiar la estructura, la navegación y los ViewModels, con la paleta y las fuentes de "Arrozal". El ítem alcanza
13 pantallas (7 del turista y 6 de administración; la de contraseña se conserva), quita lo que el backend no tiene
ni va a tener ("Mapa") y da pantalla a lo que la API ya permite: reservar, pagar, mis reservas, el perfil, el
reenvío de la verificación, el listado de reservas y las cuentas por estado. La fila trae trece criterios y una
regla de precedencia de David (mandan la coherencia visual y que funcione de punta a punta; ceden los de forma:
2, 3 y 5).

**Por qué "confirmada" y no "parcial":** ninguno de los trece criterios se cumple entero hoy. Hay dos piezas de
partida: del (11), el tema "Arrozal" y cero valores escritos a mano según el criterio (1) de FE-12; del (12), la
compuerta en `PASS`. Lo demás (la entrada pública, la navegación, "Experiencias", los datos reales, el mosaico,
reservar, pagar, mis reservas, el perfil, el reenvío, el listado, las cuentas) no existe en `lib/` ni en `test/`.

## Evidencia en el código

### A. Lo que la fila da por visto, contrastado
| Lo que dice la fila | Evidencia | Estado |
|---|---|---|
| Tras la bienvenida abre el inicio de sesión (`splash_screen.dart:55`) | `lib/screens/splash_screen.dart:64-71` (`_goToLogin` → `Navigator.pushReplacement(… const AuthScreen())`); la ruta por defecto es la bienvenida, `lib/main.dart:66-67` | Confirmado; la línea se movió de 55 a 67 |
| El catálogo solo se alcanza desde ahí | `lib/screens/auth_screen.dart:128-135` (tras un inicio de sesión válido) y `lib/screens/admin_kanban_screen.dart:136-141` ("Catálogo público") | Confirmado: son las dos únicas entradas |
| En escritorio, la barra inferior de teléfono | `lib/screens/catalog_screen.dart:107-109` la pone a cualquier ancho; `lib/widgets/common/app_nav_bar.dart:38-64` no mira el ancho (solo agrupa en 480 px, `:49`) | Confirmado |
| …y el menú de tres rayas | `lib/screens/catalog_screen.dart:82-89`: un `Icon(Icons.menu_outlined)` dentro de un `Tooltip`, sin acción | Confirmado; además no es un botón |
| La cabecera con el nombre en texto, sin logotipo | `lib/screens/catalog_screen.dart:90` (`'ECOTUR ASOPRADO'`); el logotipo solo se usa en `splash_screen.dart:141` y `auth_screen.dart:263` | Confirmado |
| La tarjeta del catálogo sin precio | `lib/widgets/catalog/tourist_card.dart:67-112`: nombre, descripción, disponibilidad y "Ver detalles"; ni `basePrice` ni personas | Confirmado |
| El nombre del paquete se corta a dos líneas | `lib/widgets/catalog/tourist_card.dart:73` (`maxLines: 2`) | Confirmado |
| El detalle con media página vacía | `lib/screens/details_screen.dart:144-166` (dos columnas iguales: foto 4/3 y datos) y `:92-109, 183-189` (el botón vive en una barra inferior, con un `Spacer` a su izquierda) | Estructura compatible; lo visual no se comprueba leyendo |
| "Máx. 0 personas" (FE-21) | `lib/screens/details_screen.dart:254` pinta `maxCapacity`; `lib/models/tourist_service_model.dart:39` lee `json['max_capacity'] ?? 0` | Confirmado |
| El precio sin separador (FE-13) | `lib/screens/details_screen.dart:240` (`basePrice.toStringAsFixed(0)`) | Confirmado |
| El perfil sin datos (FE-26) | `lib/view_models/profile_viewmodel.dart:19-28` (espera 500 ms, no llama a nada); `lib/screens/profile_screen.dart:91-103` ("Usuario del sistema", texto fijo) | Confirmado |
| La dirección conserva `#/usuarios/verificar-email?token=…` | `lib/main.dart:50-68` solo lee la dirección al arrancar; los 21 `MaterialPageRoute(` de `lib/` se crean sin `settings` (por ejemplo `verification_screen.dart:59-65` y `auth_screen.dart:132-135`), y no hay `RouteSettings`, `pushNamed` ni estrategia de URL | Compatible con el código; deducido, no observado en un navegador |
| El error del inicio de sesión y de la verificación sale flotando | `lib/screens/auth_screen.dart:101-110`, `lib/screens/verification_screen.dart:45-50`, vía `lib/utils/ui_helpers.dart:13-35` | Confirmado |
| …mientras el registro lo pinta sobre su botón | `lib/widgets/auth/register_form.dart:172-182` (`AppNotice` con `Key('register_error')`) | Confirmado |
| El título "Verificación de seguridad" | `lib/screens/verification_screen.dart:96` | Confirmado |
| La línea bajo la barra superior, pantalla a pantalla | Con línea: `catalog_screen.dart:92`, `details_screen.dart:74`. Sin línea: `profile_screen.dart:67`, `password_screen.dart:20`, `admin_kanban_screen.dart:270`, `admin_create_package_screen.dart:139`, `admin_user_form_screen.dart:107`, `audit_log_screen.dart:119` | Confirmado: 2 con y 6 sin |
| "Mapa" (`custom_bottom_nav_bar.dart:30`) | `lib/widgets/common/custom_bottom_nav_bar.dart:30` | Confirmado, en esa línea |
| "Reservar ahora" espera dos segundos y no hace nada | `lib/view_models/details_viewmodel.dart:17-26`; lo dispara `lib/screens/details_screen.dart:171-178` | Confirmado |
| El alta envía `max_capacity` | `lib/view_models/admin_create_package_viewmodel.dart:118-128` (`:125`); ni `party_size` ni `availability_mode` en `lib/` | Confirmado |
| La misma foto repetida y recuadros grises (FE-23) | Es contenido de la base de datos. En el código: sin dirección, `lib/widgets/common/app_photo.dart:25-27` pinta el marcador gris | No comprobable en el repositorio |

### B. Los trece criterios, uno por uno, contra el código de hoy
1. **Entrada pública: no existe.** `lib/main.dart:66-67` abre la bienvenida y esta, el inicio de sesión
   (`splash_screen.dart:64-71`). No hay portada. La sesión guardada no se restaura al arrancar:
   `checkExistingSession` solo se llama en `catalog_screen.dart:55` y `admin_user_form_viewmodel.dart:90`.
2. **Navegación: no existe.** Barra inferior a cualquier ancho en `catalog_screen.dart:107-109`,
   `admin_dashboard_screen.dart:149` y `admin_kanban_screen.dart:308`; ninguna barra superior con logotipo; "Mapa"
   está (`custom_bottom_nav_bar.dart:30`). La zona de toque de 48 px sí tiene constante (`AppSizes.touchTarget`,
   `lib/theme/app_dimens.dart:64`).
3. **"Experiencias": no existe.** Nada filtra por categoría: `lib/view_models/catalog_viewmodel.dart:26-39` solo
   carga la lista. Las cuatro categorías están escritas en `lib/utils/labels.dart:8-14` y en
   `lib/screens/admin_create_package_screen.dart:46-51`.
4. **Datos reales: no se cumple.** Tarjeta sin precio ni personas (`tourist_card.dart`); el detalle lee
   `max_capacity` (`tourist_service_model.dart:39`); el precio va sin separador (`details_screen.dart:240`). El
   modelo no tiene `party_size`, `availability_mode`, `availability_windows` ni `min_lead_days`
   (`tourist_service_model.dart:2-9`).
5. **Fotos del detalle: no existe.** Solo hay un carrusel (`lib/widgets/catalog/image_carousel.dart:94-101`) con
   puntos (`:113-143`) y avance automático cada 5 s (`:34, 56-69`); ni mosaico, ni "Mostrar todas las fotos", ni
   contador. Sin fotos pinta el marcador gris de carga (`image_carousel.dart:96-100`, `app_photo.dart:25-27`), no
   un estado propio.
6. **Reservar y pagar: no existe.** Ninguna llamada a `/disponibilidad`, `/reservas/` ni `/pagos` en `lib/` ni en
   `test/`. El detalle no pide nada a la API (`details_screen.dart:18-21`). `pubspec.yaml` no trae ningún paquete
   que abra una dirección externa (`checkout_url`).
7. **Mis reservas: no existe.** "Reservas" es un destino pintado sin acción (`custom_bottom_nav_bar.dart:26-29`).
8. **Cuenta: no se cumple.** El perfil no llama a `GET /usuarios/mi-perfil`, aunque el servicio ya tiene el método
   (`lib/services/user_service.dart:65-67`; hoy solo lo usa `admin_dashboard_viewmodel.dart:25`). Nada llama a
   `POST /usuarios/reenviar-verificacion`. Los errores del inicio de sesión y de la verificación flotan (tabla A).
9. **Administración: no se cumple.** El alta y la edición envían el contrato viejo
   (`admin_create_package_viewmodel.dart:118-128`). No hay listado de reservas ni cuentas por estado: el panel son
   un saludo y tres tarjetas (`lib/screens/admin_dashboard_screen.dart:157-179`).
10. **Nada muerto: no se cumple.** Controles que hoy no llevan a nada: el icono de menú (`catalog_screen.dart:86-89`);
    "Reservas" y "Mapa" (`custom_bottom_nav_bar.dart:26-30`); "Ajustes" (`admin_bottom_nav_bar.dart:74`); la lupa de
    cada columna del tablero, que responde "Módulo de búsqueda en construcción." (`admin_kanban_screen.dart:157-164,
    441-452`); "Reservar ahora" (`details_viewmodel.dart:17-26`). "Opciones adicionales" abre el perfil
    (`admin_dashboard_screen.dart:109-114, 172-178`). Se quedan por decisión de David: "¿Olvidaste tu contraseña?"
    (`auth_screen.dart:378-384`) y la casilla de la política de datos (`register_form.dart:162-170`).
11. **Sistema de diseño: cumplido en parte.** Los patrones del criterio (1) de FE-12 dan 0 líneas en
    `lib/screens/` y `lib/widgets/` (y 2 `Colors.transparent`); todos los iconos son `_outlined`. Los cuatro
    estados: solo el catálogo los pinta (`catalog_screen.dart:117-160`). El tablero y la auditoría pintan un error
    como lista vacía más un aviso flotante (`admin_kanban_viewmodel.dart:78-79`, `audit_log_screen.dart:69-74,
    220-227`); el panel cae a "Hola, ADMIN" (`admin_dashboard_viewmodel.dart:31-34`); el perfil no tiene estados.
    `AppErrorState` se usa en una sola pantalla (`catalog_screen.dart:130`) y en `register_form.dart:310`.
12. **Compuerta y pruebas: la compuerta pasa hoy** (línea base). No existe ninguna de las cuatro pruebas de
    pantalla que pide (reservar, pagar, el inicio de sesión al reservar, la sesión vencida) ni lo que probarían.
    Sesión vencida: `lib/abstractions/api_client.dart:191-241` devuelve el mensaje de un 401 y no hace nada más
    (ningún `401` ni `navigatorKey` en `lib/`).
13. **Mirado:** es de proceso; no se comprueba en el código.

### C. Rutas de la API
- **Las 22 que el cliente llama hoy** (`grep -rn "_apiClient\." lib/services`): `GET /auditoria/`
  (`audit_service.dart:25`); `POST /usuarios/login`, `GET /usuarios/verificar-email` (`auth_service.dart:14, 30`);
  `GET /servicios/`, `POST /servicios/`, `POST /servicios/upload-images/`, `GET /servicios/admin/inactivos`,
  `GET /servicios/admin/eliminados`, `PATCH /servicios/{id}/activar`, `…/desactivar`, `…/recuperar`,
  `DELETE /servicios/{id}`, `PUT /servicios/{id}` (`catalog_service.dart:14, 33, 41, 63, 79, 93, 98, 103, 108, 116`);
  `GET /usuarios/terminos`, `POST /usuarios/registro`, `GET /usuarios/mi-perfil`, `GET /usuarios/`,
  `GET /usuarios/admin/eliminados`, `PATCH /usuarios/{cedula}`, `DELETE /usuarios/{cedula}`,
  `PATCH /usuarios/{cedula}/recuperar`, `POST /usuarios/admin` (`user_service.dart:17, 41, 67, 83, 101, 120, 125,
  132, 142`).
- **Las 7 que la fila nombra y el cliente no llama** (0 líneas en `lib/` y en `test/`):
  `GET /servicios/{id}/disponibilidad`, `POST /reservas/`, `POST /reservas/{id}/pagos`, `GET /reservas/mias`,
  `GET /reservas/`, `GET /reservas/por-estado` y `POST /usuarios/reenviar-verificacion`.
- **La que el cliente llama y la pantalla que el criterio (8) nombra no usa:** `GET /usuarios/mi-perfil`.

### D. Pantalla por pantalla: ViewModel, servicio, rutas y medidas escritas en el archivo
Ninguna lleva un color, un tamaño de letra, un peso, una familia ni un radio escrito a mano (AGENTS §4; los
patrones dan 0). Lo que sí llevan son medidas de composición propias, como constantes con nombre; el rediseño las
mueve todas.

| Pantalla de hoy | ViewModel | Servicios | Rutas que llama | Medidas propias |
|---|---|---|---|---|
| Bienvenida `splash_screen.dart` | ninguno | ninguno | ninguna | 200, 120 y 248 px (`:125-129`); 140 y 6 px (`:213-214`); trazo 2, 36 rayas, 0,55 (`:250-254`); 3800 y 2600 ms (`:22, 44`) |
| Inicio de sesión y registro `auth_screen.dart`, `widgets/auth/*` | `LoginViewModel`, `RegisterViewModel` | `AuthService`, `SessionService`, `UserService` | `POST /usuarios/login`, `GET /usuarios/terminos`, `POST /usuarios/registro` | 0,25 y 0,08 (`:68, 74`); 96 y 112 px (`:77-78`); 260 ms (`:80`); el recorte del collage, 1200×800 y 604-8-1192-540 (`:472-475`); `register_form.dart:43` (400 px); `terms_sheet.dart:19` (0,85) |
| Contraseña `password_screen.dart` | ninguno | ninguno | ninguna | ninguna |
| Verificación `verification_screen.dart` | `VerificationViewModel` | `AuthService` | `GET /usuarios/verificar-email` | ninguna |
| Catálogo `catalog_screen.dart`, `tourist_card.dart`, `availability_label.dart` | `CatalogViewModel` | `CatalogService`, `SessionService` | `GET /servicios/` | 420 px y 2 filas (`:40-43`); `tourist_card.dart:27` (3/2); `availability_label.dart:18` (8 px) |
| Detalle `details_screen.dart`, `image_carousel.dart` | `DetailsViewModel` | ninguno | ninguna | 350 px y 4/3 (`:35-38`); `image_carousel.dart:34-40` (5 s, 500 ms, 1/3, 8 y 24 px) |
| Perfil `profile_screen.dart` | `ProfileViewModel` | `SessionService` | ninguna | ninguna |
| Panel `admin_dashboard_screen.dart` | `AdminDashboardViewModel` | `UserService` | `GET /usuarios/mi-perfil` | 56 y 136 px (`:37-40`); 800 ms (`:43`); "V 0.2.0" escrito a mano (`:254`) |
| Tablero `admin_kanban_screen.dart` | `AdminKanbanViewModel` | `CatalogService`, `UserService` | las tres listas de paquetes y sus cuatro cambios de estado; `GET /usuarios/`, `GET /usuarios/admin/eliminados`, `PATCH`, `DELETE` y `…/recuperar` de usuario (`admin_kanban_viewmodel.dart:60-62, 69-70, 104-113, 139-152`) | 280 y 120 px (`:55-59`) |
| Formulario de paquete `admin_create_package_screen.dart` | `AdminCreatePackageViewModel` | `CatalogService` | `POST /servicios/upload-images/`, `POST /servicios/`, `PUT /servicios/{id}` | 300 y 48 px (`:58-61`) |
| Formulario de usuario `admin_user_form_screen.dart` | `AdminUserFormViewModel` | `UserService`, `SessionService` | `POST /usuarios/admin`, `PATCH /usuarios/{cedula}` | 240 px (`:55`) |
| Auditoría `audit_log_screen.dart` | `AuditViewModel` | `AuditService` | `GET /auditoria/` | 200 y 104 px, 5 bloques (`:38-44`) |

Compartido: `lib/widgets/common/hover_zoom_wrapper.dart:20-21` (1,03 y 150 ms) y `app_button.dart:71` (trazo 2).

## Ficheros afectados (mapa completo)
**Pantallas que existen y el ítem rehace (11 de 12; la de contraseña se conserva):**
- `lib/screens/splash_screen.dart` — hoy es la entrada y lleva al inicio de sesión; la fila no la cuenta entre las 13.
- `lib/screens/auth_screen.dart` y `lib/widgets/auth/` (`register_form.dart`, `register_success.dart`,
  `consent_checkbox.dart`, `password_requirements.dart`, `terms_sheet.dart`) — inicio de sesión y registro; el
  error flotante; hoy es una pantalla entera y el criterio (6) la pide "al reservar".
- `lib/screens/verification_screen.dart`, `lib/view_models/verification_viewmodel.dart` — título, error flotante,
  reenvío.
- `lib/screens/catalog_screen.dart`, `lib/view_models/catalog_viewmodel.dart`, `lib/widgets/catalog/tourist_card.dart`,
  `availability_label.dart` — portada, "Experiencias", tarjeta con precio y personas.
- `lib/screens/details_screen.dart`, `lib/view_models/details_viewmodel.dart`,
  `lib/widgets/catalog/image_carousel.dart` — fotos, fechas, reservar.
- `lib/screens/profile_screen.dart`, `lib/view_models/profile_viewmodel.dart` — datos de la cuenta.
- `lib/screens/admin_dashboard_screen.dart`, `lib/view_models/admin_dashboard_viewmodel.dart` — cuentas por estado.
- `lib/screens/admin_kanban_screen.dart`, `lib/view_models/admin_kanban_viewmodel.dart` — rediseño; la lupa.
- `lib/screens/admin_create_package_screen.dart`, `lib/view_models/admin_create_package_viewmodel.dart` — contrato
  actual.
- `lib/screens/admin_user_form_screen.dart`, `lib/view_models/admin_user_form_viewmodel.dart` — rediseño.
- `lib/screens/audit_log_screen.dart`, `lib/view_models/audit_viewmodel.dart` — rediseño.
- `lib/screens/password_screen.dart` — se conserva con su aviso; la alcanza la barra nueva solo si cambia el marco.

**Navegación y arranque:**
- `lib/main.dart` — ruta por defecto (`:66-67`), la única ruta con nombre (`:56-64`) y el tema, privado (`:87`).
- `lib/widgets/common/custom_bottom_nav_bar.dart`, `lib/widgets/admin/admin_bottom_nav_bar.dart`,
  `lib/widgets/common/app_nav_bar.dart` — las barras inferiores.
- `lib/utils/responsive_helper.dart` — los dos cortes de ancho (600 y 900).
- `lib/utils/ui_helpers.dart` — el aviso flotante, con 11 llamadas en 7 pantallas.

**Datos:**
- `lib/models/tourist_service_model.dart` — `max_capacity`; faltan los campos del contrato actual.
- `lib/models/user_model.dart` — ya tiene los campos del perfil (`:2-10`).
- `lib/services/catalog_service.dart` — falta la disponibilidad; `lib/services/user_service.dart` — falta el
  reenvío (o en `auth_service.dart`, junto a la verificación); `lib/services/session_service.dart` — sesión.
- `lib/abstractions/api_client.dart` — solo si entra la sesión vencida (FE-01).
- `lib/utils/labels.dart` — categorías; aquí cabrían los cuatro estados de una reserva.
- `lib/utils/currency_formatter.dart` — pone los puntos al escribir un precio; para mostrarlo no hay nada.

**No existen y el ítem los pide (nombres sin decidir; los pone el plan):** modelo y servicio de reservas (ninguno de
los 5 servicios ni de los 3 modelos trata reservas); pantallas y ViewModels de confirmar y pagar, de mis reservas
y del listado de reservas del administrador; la barra superior; el mosaico y la página de todas las fotos; el
selector de fecha.

**Tema y componentes base (se reutilizan; se amplían si falta un valor):** `lib/theme/app_colors.dart`,
`app_dimens.dart`, `app_text_style.dart`; los 14 archivos de `lib/widgets/common/`; `lib/widgets/admin/admin_section_card.dart`.

**Recursos:** `assets/images/asoprado_logo.jpeg` (920×525, JPEG, fondo blanco: sin transparencia);
`assets/images/prado_splash.jpeg` (collage 1200×800, recortado por código en `auth_screen.dart:463-510`; origen
sin aclarar, `docs/CONTEXT.md` §5); `pubspec.yaml` (recursos y paquetes).

**Pruebas que congelan lo que cambia:**
- `test/ui_render_test.dart:89` — exige `CustomBottomNavBar` en el catálogo del turista; `:58-61`, `:111-112`,
  `:135-136`, `:170-175`, `:201-206`, `:233-239`, `:256-259`, `:295-299` — claves de las pantallas que se rehacen;
  las 9 montan `MaterialApp` sin `theme:` (`:49, 79, 102, 130, 159, 190, 223, 250, 285`).
- `test/admin_create_package_viewmodel_test.dart:30` y `test/ui_render_test.dart:276` — construyen `TouristService`
  con `maxCapacity`.
- `test/ui_render_test.mocks.dart` — se regenera si cambia la forma de un servicio doblado.
- `test/register_viewmodel_test.dart`, `test/admin_user_form_viewmodel_test.dart`, `test/api_client_test.dart` —
  no tocan lo que cambia, salvo que cambie su ViewModel o `ApiClient`.

## Rincones no mencionados por la fuente
**De código:**
1. **La sesión no es una sola.** Cada pantalla crea su `SessionService()` (`auth_screen.dart:94`,
   `catalog_screen.dart:52`, `profile_screen.dart:36`, `admin_user_form_screen.dart:65`); `isAuthenticated` no lo
   lee nadie fuera del servicio; el vencimiento del token no se lee (`session_service.dart:51-65` solo saca el
   rol). Los criterios (1), (2) y (6) piden saber en cualquier pantalla si hay sesión y volver a la reserva tras
   iniciarla: es un cambio en cómo se guarda el estado (AGENTS §8).
2. **El cliente HTTP lee el token por su cuenta** (`api_client.dart:11, 40-41, 131-132`), contra AGENTS §3 ("la
   sesión es de un servicio"). Pesa si entra FE-01.
3. **El tema es privado de `lib/main.dart`** (`_buildTheme`, `:87`): una prueba de pantalla no puede montarlo sin
   montar la aplicación entera. La nota del 24 dic de la fila FE-13 exige que las pruebas de reservar y pagar lo
   monten.
4. **El detalle recibe el paquete en memoria** (`details_screen.dart:24`, `tourist_card.dart:103-108`) y la API no
   tiene ruta pública de un solo paquete (fila FE-29): recargar la página en el detalle vuelve a la entrada, y
   volver "a la reserva" tras el inicio de sesión, o desde la pasarela, no tiene dirección a la que volver.
5. **"Disponible" y "Próximamente" salen de `is_available`** (`availability_label.dart:36`,
   `details_screen.dart:174-177`), y la fila FE-13 dice que "PRÓXIMAMENTE" es un calendario vacío (`[]`).
6. **La verificación promete acceso ante cualquier 200** (`verification_screen.dart:83-86`): es FE-16, que no está
   dentro de FE-29, en una pantalla que FE-29 rehace.
7. **Errores flotantes también en administración:** `admin_create_package_screen.dart:78`,
   `admin_user_form_screen.dart:74`, `admin_dashboard_screen.dart:78`, `admin_kanban_screen.dart:80`,
   `audit_log_screen.dart:71`. El criterio (8) habla de "su formulario" dentro de "cuenta".
8. **Mensajes en inglés:** `auth_service.dart:22, 35`, `user_service.dart:72`, `login_viewmodel.dart:29, 35` (los
   dos últimos están en FE-01).
9. **Dos ViewModels avisan tras cerrarse su pantalla** (`details_viewmodel.dart:22-25`,
   `profile_viewmodel.dart:24-27`; ningún ViewModel guarda si fue desechado). Ya anotado en FE-13 y FE-26.
10. **El formulario de paquete limita por su cuenta** lo que la API ya valida (`admin_create_package_screen.dart:460-501`:
    nombre 20-65, capacidad 1-30, precio desde 40.000) y parte de "metalmecanico" como categoría inicial
    (`admin_create_package_viewmodel.dart:24`).
11. **Mientras corría esta verificación entró un commit de documentos que no es de este agente** (un tramo nuevo de
    `docs/bitacora/2026-12-25.md`, de las 16:10: las 31 fotos de la demostración, bajadas a `C:\projects\ecotur-fotos`,
    fuera del repositorio). No toca `lib/`, `test/`, `tool/` ni `pubspec.yaml`: la línea base sigue valiendo.

**Contrato: lo que las filas transcriben y lo que no.** El planificador transcribe el contrato de la fila
(`.claude/agents/plan-redactor.md`, paso 5) y no inventa campos. Faltan en las filas FE-29, FE-13, FE-18, FE-21 y
FE-26: el nombre del campo con el identificador de la reserva (hace falta para `/reservas/{id}/pagos`); la forma de
cada día de la disponibilidad; los campos de una fila de `GET /reservas/mias` y de `GET /reservas/`; los nombres de
los dos rangos del listado y del período de las cuentas; la forma de la respuesta de `GET /reservas/por-estado`; los
valores de `availability_mode`; y cómo se llaman y qué forma tienen las franjas (la fila FE-21 dice "en
`date_ranges`, las franjas"). **Leído por este agente en el backend local, solo lectura** (`C:\projects\ecotur-asoprado`,
rama `item/be97`; `git diff --name-only origin/develop` no lista ni `app/schemas/reservation.py` ni
`app/schemas/service.py`; su `origin/develop` local no se refrescó), para medir el hueco y no para sustituir a la
fila: `ReservationResponse` lleva `id`, `service_id`, `cedula`, `reservation_date`, `status`, `total_amount`,
`party_size_snapshot`, `expires_at` (`app/schemas/reservation.py:60-67`); la disponibilidad responde
`list[date]` (`app/api/routers/service.py:64`); `OwnReservationResponse` añade `service_name` y `created_at`
(`reservation.py:140-148`) y la del administrador, `cedula` y `tourist_deleted_at` (`:196-197`); los filtros son
`cedula`, `service_id`, `status`, `date_from`, `date_to`, `created_from`, `created_to` (`:167-173`); las cuentas
responden `pending`, `confirmed`, `cancelled`, `expired` (`:235-238`) con `created_from` y `created_to` (`:211-212`);
`availability_mode` vale `always` o `date_ranges` (`app/models/service.py:34-35`); las franjas se llaman
`availability_windows`, con `start_date` y `end_date` (`app/schemas/service.py:32-44, 138`), y `min_lead_days` es
opcional al crear (`:146-151`); el pago responde además `reference` y `status` (`app/schemas/payment.py:26-30`).
El listado de paquetes sigue trayendo `is_available` (`app/schemas/service.py:175`).

**Lo que el backend permite, el cliente no ofrece y los trece criterios no nombran** (la regla de David del 25 dic,
12:14, es que eso gana pantalla): un turista puede editar su propia cuenta (`PATCH /usuarios/{cedula}`) y borrarla
(`DELETE /usuarios/{cedula}`), según `app/api/routers/user.py:214-243` de su `origin/develop` local; el cliente solo
las usa desde el tablero (`user_service.dart:120, 125`). Y el formulario de paquete no tiene dónde elegir el modo
de disponibilidad, las franjas ni la antelación.

**Lo que la fila deja ambiguo o sin decidir** (no lo completa este agente):
- **(12) supone la sesión vencida,** y la fila dice que FE-01 está sin decidir. Hoy no hay comportamiento que
  probar.
- **(6) "ir a la pasarela":** no hay paquete que abra una dirección externa; añadir uno lo decide David (AGENTS §2).
  La fila FE-13 pide además decir a qué ruta vuelve el turista y "estamos confirmando tu pago"; el criterio no lo
  nombra.
- **Qué obliga de las filas que van dentro.** FE-13, FE-18, FE-21, FE-22 y FE-26 no traen criterios propios
  confirmados; sus notas piden cosas que los trece no nombran (el 409 y el 404 de "Pagar", `expires_at` en hora
  local, `reservations_left_outside` tras editar, el reenvío también desde el inicio de sesión de una cuenta por
  verificar). No consta si son criterio o contexto.
- **(9) "sin 422":** se cumple enviando `availability_mode` fijo; no dice si el administrador elige el modo, las
  franjas y la antelación.
- **(8) "junto a su formulario":** no dice si alcanza a los formularios de administración.
- **(10):** la lupa del tablero es FE-10, que no está dentro; no dice si se quita o se hace. Tampoco qué pasa con
  "Ajustes" y "Opciones adicionales".
- **(3):** no hay ruta de categorías; "las de la API que tienen algún paquete activo" solo sale de `GET /servicios/`.
- **(4) "personas":** `party_size` es lo que cubre el paquete; el texto ("Máx.", "para N") no está dicho.
- **La bienvenida:** no está entre las 13 ni entre las conservadas.
- **Con sesión abierta al arrancar:** el (1) solo habla de "sin sesión".
- **La severidad,** sin confirmar.

## Patrones de detección (copiables)
Desde la raíz del repositorio. Entre corchetes, lo que da hoy.
```bash
# (1) la bienvenida lleva al inicio de sesión [1]
grep -n "AuthScreen()" lib/screens/splash_screen.dart
# (2) barras inferiores y menú [13: 12 en lib y 1 en test]
grep -rnE "bottomNavigationBar|CustomBottomNavBar|AdminBottomNavBar|Icons\.menu" lib test --include=*.dart | grep -v "\.mocks\.dart"
# (2) "Mapa" [1]
grep -rnE "Mapa|map_outlined" lib test
# (2) el logotipo fuera de la bienvenida y del inicio de sesión [2 líneas, las dos ahí]
grep -rn "asoprado_logo" lib
# (4) contrato viejo [8: 6 en lib y 2 en test]  y contrato actual [0]
grep -rnE "max_capacity|maxCapacity" lib test
grep -rnE "party_size|partySize|availability_mode|availability_windows|min_lead_days" lib test
# (4) precio y personas en la tarjeta [0]; precio sin separador [1]
grep -nE "basePrice|maxCapacity|partySize" lib/widgets/catalog/tourist_card.dart
grep -rn "toStringAsFixed" lib/screens lib/widgets
# (5) mosaico y todas las fotos [0]
grep -rnE "Mosaic|Gallery|Mostrar todas" lib
# (6) (7) (8) (9) rutas sin consumir [0]
grep -rnEi "/reservas|disponibilidad|/pagos|checkout_url|reenviar-verificacion|por-estado" lib test
# (6) (8) esperas que hacen de petición [2]
grep -rn "Future.delayed" lib
# (8) perfil con texto fijo y quién llama a mi-perfil [4]
grep -rnE "Usuario del sistema|fetchMyProfile\(\)" lib
# (8) avisos flotantes [12: 11 llamadas en 7 pantallas y 1 comentario en app_notice.dart]
grep -rn "UIHelpers.showSnackBar" lib/screens lib/widgets
grep -rn "Verificación de seguridad" lib   # [1]
# (10) destinos pintados sin acción [4: Ajustes, Catálogo, Reservas, Mapa]
grep -rnE "const AppNavItem\(icon|const AppNavItem\($" lib
# (10) [4]
grep -rnE "en construcción|Opciones adicionales|'Ajustes'|'Reservas'" lib
# (11) criterio (1) de FE-12 [0, 0 y 0]
grep -rnE "Color\(0x|fontSize:|fontFamily:|BorderRadius\.circular\(|Radius\.circular\(" lib/screens lib/widgets
grep -rnE "\bColors\." lib/screens lib/widgets | grep -v "Colors\.transparent"
grep -rnoE "Icons\.[a-z_0-9]+" lib | grep -v "_outlined"
# (11) estado de error con reintento en pantallas [1]
grep -rn "AppErrorState(" lib/screens
# (11) medidas de composición propias [39]
grep -rnE "static const (double|int) _[a-zA-Z]+ = [0-9]" lib/screens lib/widgets
# (12) pruebas [44]; pruebas de pantalla sin tema [9 MaterialApp y 0 theme:]
grep -rnE "^\s*(test|testWidgets)\(" test | grep -v mocks
grep -rnE "MaterialApp\(|theme:" test | grep -v mocks
# (12) sesión vencida [0]
grep -rnE "\b401\b|navigatorKey" lib
# sesión: instancias sueltas [4] y lectores de isAuthenticated fuera del servicio [0]
grep -rnE "\bSessionService\(\)" lib
grep -rn "isAuthenticated" lib | grep -v "lib/services/session_service.dart"
# navegación: rutas creadas sin settings [21, 2 de ellas en main.dart] y con nombre [0]
grep -rn "MaterialPageRoute(" lib
grep -rnE "RouteSettings\(|pushNamed|UrlStrategy" lib
# paquetes para abrir una dirección o dar formato [0]
grep -nE "url_launcher|intl:" pubspec.yaml
# mensajes en inglés [5]
grep -rnE "'(Unexpected|Please)[^']*'" lib
# rutas que el cliente llama [22]
grep -rn "_apiClient\." lib/services
```

## Línea base (`dart tool/check.dart`, AGENTS §7)
- Base develop: `5eaae73` (refrescado: `git fetch origin` terminó bien)
- Precondición cumplida: `git merge-base HEAD origin/develop` es igual a `git rev-parse origin/develop`. La rama
  `develop` local lleva además tres commits que solo tocan `docs/` (el tercero entró durante la verificación).
- Comando: `dart tool/check.dart`, desde la raíz, con el árbol limpio; código de salida 0.
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (44 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
- La compuerta pasa antes de tocar nada. Tras correrla, `git status` no marcó ninguno de los siete archivos
  generados.
- Medido además: 65 archivos Dart y 9 132 líneas en `lib/`; 12 pantallas, 11 ViewModels, 5 servicios, 3 modelos y
  14 archivos en `lib/widgets/common/`.

## Conclusión para el planificador
- **Qué resuelve el plan:** los trece criterios de la fila, empezando por el camino del turista, sobre una base que
  hoy no existe y que casi todos comparten: una sesión única y consultable, el marco de navegación (barra superior
  en escritorio), el modelo de paquete con el contrato actual, y un servicio y un modelo de reservas. Sin esa base,
  (1), (2), (4) y (6) no se pueden montar; conviene que vaya antes de la primera fase de pantallas.
- **Qué no debe tocar:** la paleta y las fuentes de "Arrozal" (un valor que falte se añade a `lib/theme/`, una vez);
  la pantalla de contraseña y su enlace; la casilla de la política de datos (FE-28); FE-10, FE-15, FE-16, FE-19 y
  FE-27, que no están dentro aunque sus pantallas se rehagan; el número de versión de `pubspec.yaml`.
- **Riesgos:** (a) el tamaño: 13 pantallas, 7 rutas nuevas y tres pantallas que no existen, con fases de 4 pantallas
  y 25 archivos (ADR-0001) y la entrega el 11 de enero; (b) el orden: la parada visual de la primera fase del
  turista necesita paquetes con cinco fotos o más, y el formulario que los crea responde 422 contra `develop` hasta
  que se haga el camino del administrador; (c) las 9 pruebas de pantalla congelan claves y la barra inferior
  (`test/ui_render_test.dart:89`): el plan dice cuáles se editan, y ninguna se borra sin decirlo (AGENTS §6);
  (d) el logotipo es un JPEG de fondo blanco: sobre `canvas` o `forest` se ve su caja.
- **Decisiones que el plan necesita y no puede tomar solo (ADR o respuesta de David):** cómo se comparte la sesión;
  un paquete para abrir `checkout_url`; a qué dirección vuelve el turista desde la pasarela con el `Navigator` de
  hoy; y cómo declara el plan una desviación de los criterios de forma (2), (3) y (5) para que el auditor la anote
  como opcional.
- **Criterios por confirmar antes de planear:** los trece están en la fila. David no los confirmó uno a uno:
  respondió con su regla de precedencia (15:34) y confirmó cómo la leyó la sesión Mentor (15:43). Faltan la
  severidad y si entra FE-01, que el (12) supone. Además quedan ambiguos los puntos de "Lo que la fila deja
  ambiguo o sin decidir" (qué obliga de las filas que van dentro, el alcance de (8), (9) y (10), la bienvenida,
  y si editar y borrar la propia cuenta ganan pantalla). Este agente no los completa.
- **Contrato:** el plan transcribe de la fila; hoy a las filas les faltan campos y nombres que el plan va a
  necesitar (lista en "Contrato"). Que la sesión Mentor los lleve a la fila, o a la adenda de esta verificación,
  antes de `/deuda-planear`.

---

## Adenda de la sesión Mentor (26 dic 2026)

Escrita con las respuestas de David del 26 dic (09:03; bitácora `2026-12-26`). Dice qué quedó decidido sobre lo que
esta verificación dejó abierto, transcribe el contrato que a las filas les falta y lleva el encargo de diseño. Donde
esta adenda y el cuerpo de la verificación no coincidan, vale la adenda. Lo marcado **(propuesta)** es de la sesión
Mentor: el plan puede contradecirlo, diciendo por qué.

### 1. Decidido por David

Del 25 dic, ya en la fila FE-29: un solo ítem, que empieza por el camino del turista; la paleta y las fuentes de
"Arrozal"; se va lo que el backend no tiene ni va a tener, y lo que el backend ya permite gana pantalla funcional;
la pantalla de contraseña y su enlace se quedan; el diseño va como encargo directo, sin maqueta; mandan dos
criterios, (I) coherencia visual y (II) que funcione de punta a punta con el backend, y ceden los de forma, (2),
(3) y (5).

Del 26 dic (09:03), sobre lo que esta verificación dejó sin decidir:

1. **Severidad: Alta.**
2. **La sesión vencida `(backlog FE-01)` va dentro.** Una respuesta 401 cierra la sesión y lleva a la entrada con un
   aviso. Con ello, el criterio (12) conserva sus cuatro pruebas de pantalla.
3. **La bienvenida se va.** El cliente abre directo en la portada.
4. **La lupa del tablero se quita.** `(backlog FE-10)` sigue con su fila y no entra.
5. **Las pantallas públicas tienen dirección propia** ("si, con dirección"): la portada, el paquete y mis reservas
   se pueden recargar y enlazar. Con el `Navigator` que hay, sin paquete nuevo. Lleva ADR (`AGENTS.md` §8).

Del 26 dic (09:10), tras la respuesta de la sesión a sus dos preguntas ("doy mi si al punto 5, y tambien mi si al
punto 7"):

6. **Entra el paquete `url_launcher`,** para abrir `checkout_url` (`AGENTS.md` §2). Es el único paquete nuevo del
   ítem. Lo que queda pendiente es del backend y no frena al cliente: que la pasarela devuelva al turista a la
   aplicación (punto 3, "Volver de la pasarela").
7. **`web/index.html` lleva una pantalla de carga.** Antes del primer cuadro de Flutter el navegador muestra una
   página en blanco. Medido el 26 dic en el cliente desplegado: `web/index.html` solo lleva el `<script>` de arranque
   (38 líneas), el fondo de `body` es transparente, y antes de pintar se descargan `canvaskit.wasm` (5 575 KB) y
   `main.dart.js` (2 768 KB en el build local del 25 dic). Son unas líneas de HTML y CSS en ese archivo, con el fondo
   `canvas`, el icono de `web/icons/` y un indicador, que se retiran con el primer cuadro; sin código Dart. No
   acorta la descarga: cambia lo que se ve mientras dura. Sustituye a la bienvenida, que se va (punto 3 de arriba).

### 2. Consecuencias de lo decidido (no se preguntan)

- **De "lo que el backend ya permite gana pantalla":** el perfil deja editar los propios datos
  (`PATCH /usuarios/{cedula}`) y eliminar la propia cuenta (`DELETE /usuarios/{cedula}`), esta con confirmación. Y el
  formulario de paquete deja elegir el modo de disponibilidad, las franjas y la antelación mínima.
- **De (I), coherencia:** un error se pinta junto a su formulario en todas las pantallas, también en las de
  administración (los 11 avisos flotantes de hoy). El criterio (8) no se limita a "cuenta".
- **De "nada muerto":** "Ajustes" se va (`lib/widgets/admin/admin_bottom_nav_bar.dart:74`). "Opciones adicionales"
  se nombra por lo que abre **(propuesta:** "Mi cuenta").
- **De la skill, regla 9 (los textos dicen lo que el sistema sabe):** los cinco mensajes en inglés pasan a español;
  el mensaje de red deja de tratar de usted; la verificación muestra el `message` de la API en lugar de prometer
  acceso ante cualquier 200, que es lo que pide `(backlog FE-16)`: su pantalla se rehace aquí y ese texto va dentro.
- **"Disponible" deja de salir de `is_available`.** Ese campo es la marca de paquete activo
  (backend, `app/services/tourist_services_service.py:180-190`), y en `GET /servicios/` vale siempre `true`.
  "Próximamente" es un calendario vacío (David, 7 dic; fila FE-13): lo dice la disponibilidad, no ese campo.
- **De FE-01 y del perfil juntos:** cambiar el propio correo deja sin valor el token en uso (fila FE-01). Tras
  guardar un correo nuevo, el cliente cierra la sesión y pide iniciarla otra vez, diciéndolo.
- **Con sesión abierta al arrancar (propuesta):** un turista ve la portada con su cuenta en la barra; un
  administrador, su panel.

### 3. Qué obliga de las filas que van dentro

Las notas de función de FE-13, FE-18 y FE-21 obligan, porque son (II); las demás son contexto.

- **Reservar** (`POST /reservas/`): 400 y 422 piden corregir lo enviado; 409 dice que el estado no lo permite ahora,
  y el texto no promete cuándo se podrá. `expires_at` llega en UTC y se muestra en hora local.
- **Pagar** (`POST /reservas/{id}/pagos`): un botón "Pagar" en cada reserva `pending` viva propia; muestra `amount`
  y la hora local de `expires_at`; el 201 y el 200 se tratan igual; lleva a `checkout_url` tal como viene, sin
  leerla ni cambiarla; 409 es que ya no se puede pagar, y 404, que no es suya.
- **Volver de la pasarela:** la página de Wompi no vuelve sola a la aplicación, porque la dirección no lleva
  `redirect-url` (fila FE-13; `grep -rn redirect app` en el backend no halla nada). **(propuesta)** `checkout_url`
  se abre en una pestaña nueva (en Android, en el navegador); la aplicación se queda en la reserva diciendo
  "Estamos confirmando tu pago" y lee su estado de `GET /reservas/mias`. Nunca se da por pagada una reserva por
  volver. Tras un rechazo se vuelve a ofrecer "Pagar" mientras la reserva no venza. Que Wompi devuelva al turista
  a la aplicación es del backend: David se lo lleva como texto.
- **Mis reservas** (`GET /reservas/mias`): cuatro grupos, `upcoming` (el de por defecto), `past`, `cancelled` y
  `expired`; el estado que llega es el real.
- **El listado del administrador** (`GET /reservas/`): un filtro que no se usa no se envía (vacío responde 422, y
  `cedula` vacía responde `[]`). Cada fila dice si la cuenta del turista está en la papelera.
- **Tras editar un paquete** (`PUT /servicios/{id}`), el administrador puede leer `reservations_left_outside`.
- **Pedir otro enlace de verificación** (`POST /usuarios/reenviar-verificacion`): en la pantalla que abre el enlace,
  cuando caducó, y en el inicio de sesión de una cuenta por verificar. Pide el correo y muestra el `message`, que
  es el mismo en todos los casos.
- **Las pruebas de pantalla de reservar, pagar, el inicio de sesión al reservar y la sesión vencida montan la
  aplicación con su tema** (David, 24 dic; fila FE-13). Hoy el tema es privado de `lib/main.dart:87`.

### 4. Lo que el plan necesita y cómo queda

- **Una sola sesión (propuesta; ADR).** Una instancia de `SessionService` creada al arrancar, pasada por constructor
  como ya se pasan los servicios (`AGENTS.md` §3), y que avisa de sus cambios para que la barra la escuche. El
  cliente HTTP deja de leer el token por su cuenta (`lib/abstractions/api_client.dart:11, 40-41, 131-132`). No se
  añade un gestor de estado.
- **Direcciones (decidido; ADR).** Rutas con nombre sobre el `Navigator` de hoy. Como mínimo: la portada, un paquete
  por su `id`, mis reservas y la verificación, que ya tiene la suya. No hay ruta pública de un solo paquete: al
  abrir un paquete por su dirección, el cliente carga `GET /servicios/` y busca el `id`; si no está, lo dice. Tras
  verificar o iniciar sesión, la dirección deja de llevar el token.
- **Cómo se declara una desviación de forma (decidido por David, 25 dic, 15:43).** El plan lleva este texto: "Los
  criterios (2), (3) y (5) son de forma. Si una fase se aparta de uno, su handoff lo declara bajo el título
  'Desviaciones de forma': qué hizo en su lugar y por qué. El auditor la anota como [OPCIONAL] y David la juzga en
  la parada visual. Una desviación sin declarar es un punto del plan omitido."
- **Una base antes de las pantallas** (conclusión de esta verificación, que la sesión comparte): la sesión única,
  el marco de navegación con sus direcciones, el modelo de paquete con el contrato de hoy, y el modelo y el servicio
  de reservas. Después, el camino del turista; después, el del administrador.
- **Parada visual:** la primera fase de pantallas, que la sesión propone que sea la portada con el catálogo y el
  detalle de un paquete, lleva `Parada visual: sí`. Las siguientes esperan a que David apruebe la dirección.
- **Pruebas que congelan lo que cambia:** el plan dice cuáles de `test/ui_render_test.dart` se editan; ninguna se
  borra sin decirlo (`AGENTS.md` §6).
- **Sin paquete para dar formato (propuesta):** el separador de miles se escribe en `lib/utils/currency_formatter.dart`.

### 5. Contrato (leído en el backend el 25 y el 26 dic, solo lectura)

Árbol local del backend en la rama `item/be97`; `app/schemas/service.py`, `app/schemas/user.py` y los dos routers
citados son iguales a los de su `origin/develop` local (`767b47b`). `app/schemas/reservation.py` y
`app/schemas/payment.py` no se compararon contra `origin/develop`. Las fechas son `AAAA-MM-DD`; las horas, UTC.

| Ruta | Envía | Responde |
|---|---|---|
| `GET /servicios/` (pública) | — | lista de `id`, `name`, `description`, `category`, `base_price`, `party_size`, `is_available`, `availability_mode` (`always` o `date_ranges`), `availability_windows` (`start_date`, `end_date`), `min_lead_days`, `images` (`id`, `image_url`, `is_primary`) |
| `GET /servicios/{id}/disponibilidad` (pública) | `date_from` y `date_to`, los dos obligatorios | lista de fechas reservables; `[]` si no hay ninguna |
| `POST /reservas/` (turista) | `service_id`, `reservation_date` | 201: `id`, `service_id`, `cedula`, `reservation_date`, `status`, `total_amount`, `party_size_snapshot`, `expires_at` |
| `POST /reservas/{id}/pagos` (turista) | — | 201 o 200, el mismo cuerpo: `reference`, `status`, `amount`, `expires_at`, `checkout_url` |
| `GET /reservas/mias` (turista) | `group` (`upcoming`, `past`, `cancelled`, `expired`), `limit` (20; de 1 a 100), `offset` | lista de `id`, `service_id`, `service_name`, `reservation_date`, `status`, `total_amount`, `party_size_snapshot`, `expires_at`, `created_at` |
| `GET /reservas/` (administrador) | `cedula`, `service_id`, `status` (`pending`, `confirmed`, `cancelled`, `expired`, `live`), `date_from`, `date_to`, `created_from`, `created_to`, `limit`, `offset`; todos opcionales | las filas de `mias` más `cedula` y `tourist_deleted_at` |
| `GET /reservas/por-estado` (administrador) | `created_from`, `created_to`, opcionales | `pending`, `confirmed`, `cancelled`, `expired` (cuatro enteros) |
| `GET /usuarios/mi-perfil` (con sesión) | — | `cedula`, `email`, `first_name`, `last_name`, `phone`, `id`, `role`, `is_active`, `created_at` |
| `PATCH /usuarios/{cedula}` (con sesión) | los campos que cambian: `email`, `first_name`, `last_name`, `phone` | la cuenta, como `mi-perfil` |
| `DELETE /usuarios/{cedula}` (con sesión) | — | `success`, `message` |
| `POST /usuarios/reenviar-verificacion` (pública) | `email` | siempre 200: `success`, `message` |
| `POST /servicios/` y `PUT /servicios/{id}` (administrador) | además de lo de hoy: `party_size` (de 1 a 30) en lugar de `max_capacity`, `availability_mode` (obligatorio al crear), `availability_windows` (al menos una con `date_ranges`, ninguna con `always`), `min_lead_days` (de 1 a 365; 1 si no se envía) | el paquete; `PUT` añade `reservations_left_outside` (`id`, `cedula`, `reservation_date`, `status`) |

Líneas: `app/schemas/service.py:72-158, 160-180, 207-237`; `app/schemas/reservation.py:26-38, 60-67, 82-83, 102-113,
140-148, 167-173, 196-197, 211-212, 235-238`; `app/schemas/payment.py:26-30`; `app/schemas/user.py:170-187, 201-218`;
`app/api/routers/service.py:51-90`; `app/api/routers/reservation.py:45-200`; `app/api/routers/user.py:144-150, 201-243`;
`app/models/service.py:18-21, 34-35`; `app/models/reservation.py:53-56, 73-77`. El plan no inventa un campo: lo que
no esté aquí ni en las filas, lo pregunta.

### 6. Encargo de diseño

**La vara, en palabras de David (25 dic):** "que cualquiera lo vea y diga uy qe bien se ve, se nota que lo hicieron
ingenieros de verdad, no la IA"; "no me importa preservar las paredes de una casa mal hecha"; "si fable rompe un
criterio y se ve bien o mejor de lo que permitia el criterio, gana la creatividad de fable, siempre que haya
consistencia y coherencia visual para que todo no parezca un bunch de legos".

Esto es un encargo, no un dictado: fija lo que la persona tiene que poder hacer, los datos y los límites, y deja
libre la composición. El ejecutor es quien diseña.

**Las tres referencias de David y qué le gusta de cada una.** Se toma su mecánica y su composición; no su letra,
sus colores, sus fotos ni sus textos.

- `https://www.airbnb.com/` (un anuncio cualquiera): el mosaico de fotos de cada paquete, una grande y cuatro
  chicas, con "Mostrar todas las fotos" y una página que las enseña todas ("ese me lo quiero copiar entero"); en
  teléfono, un carrusel con contador. La tarjeta de reserva fija al lado del contenido y, en teléfono, una barra
  inferior con el precio y el botón. Y la sencillez de confirmar y pagar: el resumen de lo que se reserva a un lado
  y un solo camino al pago.
- `https://frhotel.co/habitacionesysuits/` y el detalle de una habitación: limpieza, fotos grandes a sangre con el
  texto encima, tarjetas que son una foto con su nombre, dos datos y "Ver detalles"; un carrusel con flechas y
  miniaturas; un pie oscuro con el contacto.
- `https://www.santaritareservanatural.com/en/pages/camping.html`: la barra superior con el logotipo sobre una placa
  clara y el menú "Experiencias", que despliega las categorías y lleva a cada una; la tarjeta "planea tu visita"
  con el precio y la fecha.

**Lo que no se toma de ellas:** letra manuscrita, emoji, fotos inclinadas, botones flotantes de redes, mayúsculas
sostenidas con mucho espacio entre letras, reseñas, favoritos, buscador por destino o selector de personas (la API
no los tiene: una reserva es un paquete y una fecha, y las personas las fija el paquete).

**Marco común (lo que hace que no parezca "legos").**

- Una sola barra en toda la aplicación, pública y con sesión: el logotipo de ASOPRADO, "Experiencias" y la cuenta
  ("Iniciar sesión" sin sesión; con sesión, el acceso a "Mis reservas", al perfil y a cerrar sesión). En escritorio
  va arriba; en teléfono, lo que el ejecutor resuelva, sin "Mapa" y sin destinos pintados que no hacen nada. El
  administrador navega con el mismo marco, con sus propios destinos.
- El logotipo es un JPEG con fondo blanco (920×525): sobre `canvas` o sobre `forest` se le ve la caja.
  **(propuesta)** va sobre una placa blanca, como en Santa Rita; nunca recortado.
- Un mismo ancho máximo, una misma escala de títulos, los mismos componentes base (`lib/widgets/common/`) y un mismo
  pie. Lo que una pantalla necesita y no existe se crea una vez, como componente.
- Cada pantalla que carga datos pinta cargando, vacío, error con reintento y con datos (`AGENTS.md` §4).

**Pantalla por pantalla: qué tiene que poder hacer la persona.**

1. **Portada con el catálogo** (pública): entender en la primera vista qué es Ecotur-ASOPRADO y ver los paquetes.
   Tarjeta: foto, nombre completo, precio con separador de miles y para cuántas personas es. "Experiencias" filtra
   por las categorías que tengan paquetes activos. "Próximamente" solo donde no hay fechas.
2. **Detalle de un paquete** (público, con dirección propia): ver todas sus fotos (mosaico y página de fotos con
   cinco o más; otra composición digna con una a cuatro; un estado propio sin ninguna), su descripción entera, el
   precio y las personas; elegir una fecha entre las que da la disponibilidad; reservar.
3. **Iniciar sesión y registrarse:** aparecen al pulsar "Reservar" o "Iniciar sesión", sin sacar a la persona de
   donde estaba, y al terminar la devuelven a su reserva. El registro conserva lo que ya hace (términos, casilla de
   datos, requisitos de la contraseña). El enlace a la pantalla de contraseña se queda.
4. **Verificación del correo:** confirmar la cuenta, leer lo que la API responde y pedir otro enlace si caducó.
5. **Confirmar y pagar:** ver el resumen (paquete, fecha, personas, total), confirmar, ir a la pasarela y, al
   volver, saber en qué estado está su pago.
6. **Mis reservas:** ver las próximas, las pasadas, las canceladas y las vencidas, cada una con su estado ("Pendiente
   de pago", "Confirmada", "Cancelada", "Vencida"), y pagar una pendiente antes de que venza.
7. **Perfil:** ver sus datos, editarlos, cerrar sesión y eliminar su cuenta.
8. **Panel del administrador:** ver cuántas reservas hay en cada estado y llegar a paquetes, usuarios, reservas y
   auditoría.
9. **Tablero** de paquetes y de usuarios: lo que hoy hace, sin la lupa.
10. **Formulario de paquete:** crear y editar con el contrato de hoy, eligiendo cuándo se puede reservar; ordenar
    las fotos; tras editar, ver qué reservas quedaron fuera.
11. **Formulario de usuario:** lo que hoy hace (ADR-0003).
12. **Listado de reservas:** filtrar por turista, paquete, estado y fechas, y ver de quién es cada una.
13. **Auditoría:** lo que hoy hace, con sus cuatro estados.

La pantalla de contraseña se conserva con su aviso; solo cambia el marco que la rodea.

**Lo que no cede.** La paleta y las fuentes de "Arrozal" y las reglas de la skill `design-system`; cero valores
escritos a mano en `lib/screens/` y `lib/widgets/` (un valor que falte se añade a `lib/theme/`, una vez); el naranja
`action` es de la acción principal, una por pantalla; el contraste de un par nuevo se mide; las leyes de capas de
`AGENTS.md` §3; ningún texto promete lo que la API no afirma; ningún control lleva a algo que no existe; teléfono y
escritorio, los dos (375 y 1280 px).

**Lo que es libre.** La composición de cada pantalla, la estructura de widgets, la navegación, los ViewModels, las
animaciones con motivo y los textos, dentro del tono de la skill. Si el ejecutor ve una solución mejor que la que
piden los criterios (2), (3) o (5), la hace y la declara (punto 4).

**Contenido para juzgarlo.** Seis paquetes de demostración, cada uno con cinco fotos, están cargados en el backend
local de David (ids 83 a 88) y en `develop` (ids 8 a 13), desde `C:\projects\ecotur-fotos` (fuera del repositorio;
fotos de archivo de Unsplash con sus créditos, y textos inventados por la sesión Mentor). Dos categorías tienen
paquetes: agroturismo y recreacional. En el backend local quedan además los paquetes de prueba anteriores, con una
foto o ninguna: sirven para mirar esos estados. Para la portada hay una foto apaisada en esa misma carpeta
(`portada-01.jpg`, 1600×1067); si el plan la usa, la sesión Mentor la deja en `assets/images/` en un commit propio
antes de la fase. `assets/images/prado_splash.jpeg`, cuyo origen no está aclarado, se retira si deja de usarse.

## Segunda adenda de la sesión Mentor (26 dic 2026, 10:06): lo que David decidió al leer el primer plan

El primer plan (`plan.md` del 26 dic, 09:35, doce fases) y los ADR 0004, 0005 y 0006 se escribieron sin esto. **Donde
esta adenda y la primera no coincidan, manda esta.** El ADR-0005 que hay en disco (rutas con nombre) es una
propuesta de ese plan y no rige: se reescribe.

### 1. Decidido por David (10:02)

1. **Las direcciones van con `go_router`** ("va go_router"). Sustituye a las rutas con nombre del punto 4 de la
   primera adenda. Lo decidió conociendo sus límites: con rutas con nombre el botón "adelante" del navegador no
   funciona y una dirección escrita a mano apila una pantalla (https://docs.flutter.dev/ui/navigation, leída el
   26 dic), y esa página propone un paquete de rutas.
2. **Los paquetes nuevos son dos:** `url_launcher` y `go_router`. Ningún otro.
3. **Pagar son dos toques** ("vamos con 2 (no se si choque con el backend, al conectar verificamos)"). Al
   confirmar la reserva, la aplicación pide el pago sin otro toque; la página muestra el importe, la hora límite y
   un solo botón, que abre `checkout_url`. Si pedir el pago falla, la reserva ya existe: se dice y se puede
   reintentar. En "Mis reservas", pagar una pendiente sigue siendo pedir el pago y abrirlo.
4. **El pie no lleva teléfono, correo ni dirección** ("esque no hay correo, ni direccion ni telefono todavia").
5. **La auditoría traduce las seis acciones de la API** ("traducir ACTIVATE y DEACTIVATE con sus 6 acciones
   completas, va"). Quién hizo la acción sigue siendo su cédula: el nombre lo tiene que dar el backend (punto 3).
6. **Tres mínimos más** ("si, de acuerdo"; "3 y4 (dy e) de acuerdo"):
   - en el tablero de usuarios, ningún nombre ni correo se corta sin señal: o cabe entero o lleva puntos
     suspensivos;
   - en el formulario de paquete, la lista de fotos se ve entera hasta las 10 que admite la API;
   - una prueba de pantalla no depende de lo que otra dejó en la sesión: la aplicación que monta recibe la suya.

### 2. Lo que la sesión midió para esas decisiones

- **`go_router`** (pub.dev, 26 dic): la última versión es la 18.2.1 y pide Dart 3.12; este repositorio está en
  Dart 3.10.8 (Flutter 3.38.9). La más nueva que admite Dart 3.10, según la lista de versiones (leída en parte),
  es la 17.5.0. **La versión la resuelve `flutter pub add go_router`; el plan la anota y lee la documentación de
  esa versión, no la de la última.** Lo publica flutter.dev y se declara completo: recibe correcciones, no
  funciones nuevas.
- **Lo que la navegación tiene que seguir cumpliendo, sea cual sea el paquete:**
  - las direcciones llevan `#`: el correo de verificación ya enlaza a `/#/usuarios/verificar-email?token=…`;
  - al salir de la verificación o del inicio de sesión, la dirección deja de llevar el token;
  - una dirección que pide sesión, o un rol que la persona no tiene, abre la entrada;
  - el inicio de sesión se abre sobre la página en la que estaba la persona y, desde "Reservar", continúa a la
    confirmación con la fecha elegida;
  - un 401 a una petición con token lleva a la entrada con su aviso (ADR-0004), sin que un ViewModel navegue;
  - qué pantalla corresponde a una dirección según la sesión se prueba sin montar pantallas.
- **El pago:** una reserva tiene como mucho un intento sin resultado; pedirlo otra vez devuelve el mismo, con 200
  (`app/api/routers/reservation.py:81-82`; `app/services/payment_service.py:161-181`). Pedirlo nada más crear la
  reserva no deja nada de más. `payment_service.py` no se leyó entero. El punto 3 del ADR-0006 propuesto ("pagar
  son dos pasos") se ajusta: la página se sigue abriendo con un toque, con la dirección ya conocida.
- **La auditoría:** la API tiene seis acciones (`app/models/audit.py:16-21`: `CREATE`, `UPDATE`, `SOFT_DELETE`,
  `RECOVER`, `ACTIVATE`, `DEACTIVATE`) y `auditActionLabel` traduce cuatro (`lib/utils/labels.dart:17-23`): las
  otras dos salen en inglés y en mayúsculas. Rótulos que propone la sesión: "Activación" y "Desactivación".
- **Las tarjetas de usuario:** `SelectableText` con `maxLines: 1` (`lib/screens/admin_kanban_screen.dart:631-633`),
  que corta sin puntos suspensivos. **La lista de fotos:** un `ReorderableListView` dentro de un alto fijo
  (`lib/screens/admin_create_package_screen.dart:261`); con cinco fotos, la quinta sale cortada.
- **Las pruebas:** deducido del texto del primer plan, no medido. `SessionService.shared` es una sola para todas
  las pruebas de un archivo, y el plan no decía qué sesión recibe la aplicación que montan.

### 3. Para el backend (texto que lleva David; no bloquea este ítem)

- **El nombre de quien hizo una acción auditada.** `AuditLogResponse` (`app/schemas/audit.py`) trae `performed_by`
  (la cédula, o el actor del sistema) y no un nombre. El cliente no puede resolverlo por su cuenta: un
  administrador corriente solo lista turistas (`app/services/user_service.py:317-325`, ADR-0039), y casi todas las
  acciones auditadas las hace un administrador. Mientras tanto, el cliente muestra la cédula.

### 4. Contrato: los seis datos que el primer plan dio por faltantes (backend local, 26 dic, solo lectura)

| Dato | Qué responde la API | Dónde |
|---|---|---|
| Cuenta sin verificar en `POST /usuarios/login` | 403, "Debe verificar su cuenta. Revise su correo electrónico." Una contraseña equivocada es 401 | `app/services/user_service.py:265-266`, `app/main.py:149-150` |
| Enlace caducado en `GET /usuarios/verificar-email` | 400, "El enlace de verificación ha expirado. Por favor solicite uno nuevo."; uno roto, 400 con otro texto | `app/services/user_service.py:179-192`, `app/main.py:151` |
| `status` en la respuesta de `POST /reservas/{id}/pagos` | `pending`, `approved`, `declined`, `voided` o `error`. El cliente no lo lee | `app/models/payment.py:43-47` |
| El filtro `status=live` | Confirmada, o pendiente dentro de su plazo de pago | `app/repositories/reservation_repository.py:69-71` |
| El rango de la disponibilidad | Sin tope; los días más allá de hoy más 365 se dejan fuera, sin rechazar. Un rango al revés, 422 | `app/schemas/reservation.py:71-74`, `app/services/availability_rules.py:18` |
| Un administrador elimina su propia cuenta | 403, "Una cuenta administrativa no puede eliminarse a sí misma. Solicítelo a un superadministrador." | `app/services/user_access_policy.py:50-54` |

### 5. Visto por David y medido por la sesión: el cliente llama "falla de red" a lo que puede no serlo

- **Visto por David** (25 dic, cliente y backend locales, Brave): la verificación respondió 400 y el cliente dijo
  que era un error de red. En el cliente desplegado, desde Brave, no se repite (26 dic, 09:46).
- **Medido:** un solo `try` envuelve leer el token, hacer la petición y leer una respuesta correcta
  (`lib/abstractions/api_client.dart:130-181`); cualquier excepción termina en "Falla de conexión a la red.
  Verifique su internet.". Un 400 que llega al código no pasa por ahí: `_handleApiError` (`:190-241`) muestra su
  `detail`. Otros cuatro textos atribuyen un fallo a la red o a la conexión sin saberlo
  (`lib/services/auth_service.dart:22` y `:35`, `lib/services/user_service.dart:56` y `:72`).
- **Deducido, no visto:** si el cliente dijo "falla de conexión", ninguna respuesta llegó al código; el navegador
  se quedó con ese 400, que es lo que hace cuando la respuesta no trae permiso de CORS. Qué petición recibió el
  400 y con qué cuerpo, sin ver.
- **Propuesta de la sesión, sin confirmar por David:** donde el plan reescribe esos textos, que el de "no llegó
  respuesta" no afirme una causa, y que una respuesta que llegó y no se pudo leer tenga el suyo, con su código.

### 6. Lo que queda en pie del primer plan y lo que David no ha confirmado

- En pie, si el plan nuevo lo mantiene: el orden (la base antes que las pantallas, el turista antes que la
  administración), las dos paradas visuales (tras la portada y tras el detalle), la sesión compartida del ADR-0004
  y el pago en pestaña nueva del ADR-0006.
- **Sin confirmar por David:** los tres ADR, que con sesión abierta el turista vea la portada y el administrador
  su panel, que se vayan los 11 avisos flotantes (también los de éxito), que "Opciones adicionales" pase a "Mi
  cuenta" y "V 0.2.0" se vaya, y el borrado de archivos. El plan los vuelve a preguntar.

### 7. BE-97: el contrato nuevo de los listados de cuentas, y lo que David decidió (10:43)

**Decidido por David (10:42):** el tablero de usuarios adopta el contrato de BE-97 entero ("ok, va entero"): pide
las cuentas por páginas, con "Ver más", y tiene una búsqueda real por nombre o correo. Antes de planear, David
mezcla BE-97 en `develop` ("voy a mezclar be-97 en develop y vuelvo a ti").

**Contrato** (backend, solo lectura: `docs/deuda/BE-97/plan.md:398-406` y `app/schemas/user.py:228-242`; ADR-0039
del backend). El 26 dic a las 10:36 `develop` todavía no lo tenía: estaba en la rama `item/be97`.

| Ruta | Envía | Responde |
|---|---|---|
| `GET /usuarios/` y `GET /usuarios/admin/eliminados` (administrador) | `search` (un fragmento del nombre completo o del correo, sin mirar mayúsculas ni acentos; hasta 150 caracteres; vacío no filtra), `role` (un solo rol), `limit` (20 si no se envía; 100 como mucho) y `offset`; todos opcionales y combinables | la lista de cuentas, como hoy (`cedula`, `email`, `first_name`, `last_name`, `phone`, `id`, `role`, `is_active`, `created_at`). **No trae el total:** si llegan menos de `limit`, no hay más. 422 si el rol no existe, si `search` pasa de 150 caracteres o si la página está fuera de rango |

- **"Todos los roles" es no enviar `role`:** `role=` vacío responde 422. `search` vacío sí se admite.
- **Un administrador ya no recibe administradores, superadministradores ni su propia cuenta;** con `role=admin`
  recibe 200 y `[]`. Un superadministrador recibe todas.
- La búsqueda se vuelve a pedir al escribir, tras una pausa corta, con `offset` otra vez en 0.

**Consecuencias (no se preguntan):**
- El cliente pide hoy los dos listados sin parámetros (`lib/services/user_service.dart:83` y `:101`): con BE-97
  recibiría 20 cuentas y callaría las demás.
- **Las columnas "Por activar" y "Activos" salen de una sola lista,** repartida en el cliente por `is_active`; la
  API no filtra por ese campo. Una página trae cuentas de las dos columnas, y sin total ningún contador puede
  afirmar cuántas hay: solo cuántas se han cargado.
- La búsqueda de **usuarios** que `(backlog FE-10)` dejaba para después entra en este ítem. La de paquetes sigue en
  esa fila: no se miró si la API la ofrece.
- La comprobación contra `develop` del tablero de usuarios pide que BE-97 esté desplegada.

**Propuesto por la sesión, sin confirmar por David:**
- el filtro por rol en el tablero de usuarios, que la API ofrece y la historia HU-11 pide (fila FE-10);
- que "Crear usuario" no se ofrezca a quien no puede crear: hoy un administrador que no es superadministrador ve
  el botón naranja y, al pulsarlo, el aviso "Solo un superadministrador puede crear cuentas" (visto en el cliente
  desplegado, 26 dic, 10:36).

### 8. Decidido por David al leer el plan revisado (11:18)

1. **Los mensajes de red: sí** ("tienes el si"). Se aplica el punto 5 de esta adenda como lo desarrolla el plan
   revisado en su punto 6 de "Lo que David confirma al aprobar", en la fase B y nada más: el `try` del cliente
   HTTP se parte en pedir y leer; si no llegó respuesta, "No recibimos respuesta del servidor. Inténtalo de nuevo
   en un momento."; si llegó y no se pudo leer, "El servidor respondió (código 502), pero no pudimos leer su
   respuesta.", con el código que llegue; y el registro deja de decir "Revisa tu conexión". Son los textos que
   propuso el redactor y que David vio antes de decir que sí.
2. **Los rótulos de la auditoría: "Activación" y "Desactivación"** ("si, quiero que se traduzcan activacion y
   desactivacion").
3. **El nombre del paquete en su tarjeta del tablero entra en la misma regla que las tarjetas de usuario**
   ("va tu recomendacion"): o cabe entero o lleva puntos suspensivos (`lib/screens/admin_kanban_screen.dart:581-585`).
   **El nombre de archivo de una foto en el formulario de paquete no entra:** es lo que `(backlog FE-07)` quita.
4. David borró `docs/adr/0005-direcciones-con-rutas-con-nombre.md`, la primera redacción del ADR-0005.

### 9. BE-97: dos datos del contrato que el plan preguntó (leídos en el backend el 26 dic, 11:37, solo lectura)

- **Un `offset` igual o mayor que el número de cuentas responde 200 y `[]`,** no 422. El 422 de "página fuera de
  rango" es solo para lo que el esquema rechaza: `limit` menor que 1 o mayor que 100, y `offset` negativo o mayor
  que 2^63 - 1 (`app/schemas/reservation.py:102-103`, de donde hereda `UserDirectoryQuery`;
  `docs/deuda/BE-97/plan.md:182` y `:251-252`, que lo prueba: el `offset` más grande que se admite responde 200 y
  `[]`). Con 20 cuentas justas, la página llega llena, "Ver más" pide `offset` 20, llega `[]` y "Ver más" se retira.
- **Las cuentas llegan de la más nueva a la más antigua** (`User.id.desc()`,
  `app/repositories/user_repository.py:137`; `docs/deuda/BE-97/plan.md:184`).
- **Sin leer:** qué hace con `search`, `limit` y `offset` una API que todavía no tiene BE-97. El 26 dic a las 11:36
  la API desplegada de `develop` seguía sin declarar esos parámetros en `GET /usuarios/`, 44 minutos después del
  merge; el pipeline de despliegue del backend se dispara con `develop` (`.azure-pipelines/cd-pipeline.yml:1-6`) y
  no se miró cómo terminó.

### 10. Decidido por David sobre el plan con BE-97 dentro (11:48), y BE-97 ya desplegada

1. **El filtro por rol en el tablero de usuarios: sí** ("1.) si"). Se aplica como lo describe el punto 6 de "Lo
   que David confirma al aprobar" del plan, con lo que la sesión recomendó y David aceptó: se ofrece solo a un
   superadministrador.
2. **"Crear usuario" no se ofrece a quien no puede crear: sí** ("2.) si"). Se aplica como lo describe el punto 7
   de esa misma sección.
3. **BE-97 ya está en la API desplegada de `develop`** (medido el 26 dic a las 11:49 y a las 11:50, después de que
   David la detuviera y la volviera a arrancar): `GET /usuarios/` y `GET /usuarios/admin/eliminados` declaran
   `limit` (20; 100 como mucho), `offset`, `search` y `role`. Lo que el punto 9 dejaba "sin leer" ya no hace falta
   para probar contra `develop`.

### 11. Parada visual tras la fase E: lo que David decidió (26 dic, 14:44 y 14:54)

David miró la portada y el catálogo con datos (cliente y backend locales; 14 capturas) y la sesión Mentor, lo que
no pide datos (navegador integrado, a 1280 y a 375 px). Su juicio: "ya no se ve hecho con IA, pero alguien podria
decir que se ve muy pobrecito"; Airbnb tiene miles de paquetes y Ecotur seis, "y por eso es necesario que destqaque
mas cada paquete". **De ahí sale una fase de retoque antes de la F, con su propia parada visual.**

1. **El catálogo pasa a una composición editorial** ("vamos con editorial"): el primer paquete de la lista, ancho,
   con su foto grande y un par de líneas de su descripción; los demás, de a dos por fila en escritorio, con fotos
   más altas que las de hoy y una línea de su descripción. En teléfono, uno por fila. "El primero" es el primero
   de lo que se está mostrando, en el orden en que la API lo da (con una categoría elegida, el primero de esa).
2. **La foto de la portada respira** ("dejala respirar un poco"): un degradado solo detrás del texto en lugar del
   velo parejo sobre toda la foto (`AppColors.photoScrim`, `lib/screens/catalog_screen.dart:236`). El contraste
   del título y de la frase sobre la foto se vuelve a medir como lo midió la auditoría de E (el píxel más claro
   bajo el texto, en varios tamaños de ventana): 4,5:1 como mínimo.
3. **El marcador de carga se anima y "sin foto" tiene su propio aspecto** ("de acuerdo con tu propuesta"): un
   brillo que lo recorre, quieto si el sistema pide menos movimiento y sin impedir que una prueba de pantalla
   termine; y una tarjeta de un paquete sin fotos se distingue a la vista de una que está cargando, sin icono de
   imagen rota. Hoy `AppSkeleton` es un bloque quieto a propósito (`lib/widgets/common/app_skeleton.dart`), y una
   tarjeta sin foto pinta ese mismo bloque. La skill `design-system` (tabla de colores y su línea 55) dice que el
   marcador no se mueve: esa línea la pone al día David en un PR.
4. **La frase de la portada** pasa a "Conoce los paquetes turísticos de ASOPRADO y elige tu experiencia."
   ("apruebo tu corrrección"); la anterior repetía "ASOPRADO".
5. **En teléfono, sin sesión, el icono de la cuenta es el de persona** ("si, vamos por el icono de persona"), el
   mismo que con sesión; sigue abriendo el inicio de sesión y sigue llamándose "Iniciar sesión" para el lector de
   pantalla. Cierra la desviación de forma 1 de la fase E.
6. **El contenido del detalle va con el backend** ("con el backend"). David echa en falta qué incluye el paquete,
   a dónde llegar, preguntas frecuentes y un recorrido "como un road map con fotos". La API da de un paquete un
   solo texto, `description`, de 1000 caracteres como mucho (`app/schemas/service.py:81`), y de cada foto, su
   dirección y si es la principal: esos campos no existen (texto para el backend, en `docs/CONTEXT.md` §5).
   Mientras tanto, **la fase F presenta bien lo que hay:** la descripción por párrafos, sin un solo bloque de
   texto, y una franja de datos que la API sí da (el precio, para cuántas personas es, la categoría y con cuántos
   días de antelación se reserva, `min_lead_days`). La sesión Mentor reescribe los seis textos de la demostración
   con más narrativa, dentro de los 1000 caracteres.

**Visto y no decidido:** los nombres de los paquetes salen con cada palabra en mayúscula ("Ruta Del Arroz Por El
Distrito De Riego"); lo hace el backend al guardar (`app/schemas/service.py:101-106`) y ya es texto para él. La
desviación de forma 2 de E ("Experiencias" despliega las categorías solo en la portada y con el catálogo cargado)
no la objetó.

### 12. Parada visual tras la fase F: lo que David decidió (28 dic, 08:43, 09:25 y 09:43)

David miró el detalle, la página de fotos y la portada con su backend local (20 capturas, escritorio y 375 px) y
trajo once observaciones. La sesión midió `https://frhotel.co/` en el navegador integrado, a 1280 × 800, porque
David la puso de modelo. Todo lo de este punto va en **una fase de retoque antes de la G**, con su parada visual.

**A. Decidido por David (sus palabras, entre comillas).**

1. **La portada se reforma entera** ("vamos a reformarlo todo"):
   - **fuera el velo verde y fuera la foto.** En su lugar, un velo negro parejo sobre toda la foto, "el mismo
     velo negro que el de ellos": FR Hotel declara `rgba(0, 0, 0, 0.58)` en su portada. **Al ver la foto nueva
     con ese velo, David lo deja en el 54 % (10:15):** "vamos con el velo al 54% y miramos; si no me convence,
     bajamos a tu recomendación del 40%". Se juzga en la parada visual de la fase;
   - **foto nueva, nítida aun ampliada** ("no negociable"). La actual, `assets/images/portada-01.jpg`, mide
     1600 × 1067 px y pesa 161 kB, y el monitor de David mide 2560 px de ancho: se estira 1,6 veces. David no
     quiere que se ahorre peso a costa de la nitidez ("quiero que se vea bien");
   - **textos nuevos, sin botón:** título "VIVE TU TERRITORIO" y subtítulo "CONOCE TU PAÍS", los dos en
     mayúsculas, **centrados a lo ancho y a lo alto** de la foto, con "el tamaño y disposición de letra" de FR
     Hotel. Se van "Prado, Tolima, te espera", la frase y el botón "Ver experiencias";
   - **aparecen con una animación suave, de abajo hacia arriba** ("es de abajo hacia arriba"), como en FR Hotel.
2. **Una franja de fotos en movimiento justo debajo de la portada**, como las de FR Hotel: el texto centrado y,
   en cada cambio, el título y el subtítulo se deslizan a la izquierda junto con la foto. Título "DISFRUTA NUEVAS
   EXPERIENCIAS", subtítulo "QUE ASOPRADO TIENE PARA TI" ("ti" no lleva tilde: corrección de la sesión). **Sin
   botón** ("400 px no amerita, así que no lo coloquemos"): el catálogo empieza debajo. Las fotos son las de los
   paquetes, las que da la API; David las da por buenas como están ("no hace falta resubirlas").
3. **Un botón de volver arriba a la izquierda**, una flecha, en el detalle y en la página de fotos, en
   escritorio y en teléfono, "para no depender de la flecha del navegador".
4. **El pie, centrado** (hoy el logo y el texto van a la izquierda), **y con los datos de ASOPRADO.** Los dio
   David en una captura que dice tomada de la página de ASOPRADO; la sesión no vio esa página:
   - Dirección: Km 1 vía Prado - Purificación
   - Correo electrónico: asoprado2008@yahoo.es
   - Celular: 318 390 25 25 - 318 415 20 37
   - Horario de atención: 7:00 am - 12:30 pm y 2:00 pm - 6:00 pm
   - Quejas y reclamos: atencionalciudadanoasoprado@gmail.com
5. **"Ecotur ASOPRADO" dentro de la placa blanca del logo:** "dentro de esa misma caja blanca en donde está el
   logo de ASOPRADO, que diga Ecotur ASOPRADO". No se dibuja un logotipo nuevo: son las palabras, junto al logo.
6. **En la página de fotos se quita el rótulo "5 fotos"** (`lib/screens/photo_gallery_screen.dart:27`).
7. **Un visor de fondo oscuro**, como el de Airbnb: al pulsar una foto de la página de fotos se abre esa foto
   grande sobre negro, ajustada a la ventana (sin tamaño fijo), con un contador arriba ("2 / 5"), una flecha a
   cada lado y "Cerrar" con su equis arriba a la izquierda, que devuelve a la página de fotos.
8. **"Qué incluye", a la vista en el detalle, con un marcador en el cliente** mientras el backend no sirva ese
   dato: "elijo marcador en el cliente, para no depender que el backend acabe"; "cuando el backend ya pueda
   servir la información, entonces se tome de allí". Quiere etiquetas cortas (hasta cinco palabras: refrigerio,
   transporte, guía) y verlas sin un toque de más. La sesión había recomendado esperar al backend; decide David.
9. **Los festivos cerrados en el calendario** (24, 25 y 31 de diciembre, 1 al 6 de enero) **son del backend** y
   esperan: los días reservables los da `GET /servicios/{id}/disponibilidad`. No entra en este ítem.
10. **Las fotos de archivo no llevan ningún rótulo** ("no hagas eso"): David las declara de palabra en la
    demostración. Los nombres de los paquetes pasan a decir lo que se paga y a usar sitios reales del embalse.
    **Los seis nombres, vistos por David (09:56):** "los textos están bien", con un cambio: la ruta del arroz
    pasa a "ruta gastronómica del arroz", un recorrido guiado y cómodo, en vehículo, por una finca arrocera, que
    termina en una degustación de platos de arroz ("nadie quiere pagar un peso por irse a que lo piquen los
    zancudos en un pastizal lleno de barro"). Están en `paquetes.json`, fuera del repositorio.

**B. Propuesto por la sesión; David lo confirma al aprobar la fase.**

1. **De dónde sale "qué incluye":** del último párrafo de la descripción, cuando empieza por `Incluye:`. Lo
   que sigue se parte por comas y cada trozo es una etiqueta; ese párrafo deja de pintarse en "Sobre esta
   experiencia". Una descripción sin ese párrafo no muestra el bloque. Así el dato sale de la API y no de una
   lista fija en el código, vale para un paquete que cree el jurado y el administrador ya lo puede escribir. Es
   provisional: cuando el backend sirva las etiquetas, el cliente las lee de allí (fila en `docs/backlog.md` y
   texto para el backend, `(backlog FE-31)`). Los seis textos de la demostración ya lo traen (`paquetes.json`,
   28 dic). **Confirmado por David (09:56), con una condición:** "de acuerdo con tu propuesta para qué incluye,
   pero si no me gusta como se ve, hacemos la que yo había dicho" (las etiquetas fijas en el código). Se juzga
   en la parada visual de la fase.
2. **La foto de la portada:** la sesión deja en `assets/images/` dos archivos antes de la corrida,
   `portada-02.jpg` (3840 px de ancho) y `portada-02-movil.jpg` (1600 px), de un original de 7360 × 4912 px:
   una foto del embalse en Prado, Tolima, de Patricia Hoyos, con licencia de Pexels
   (`https://www.pexels.com/es-es/foto/paisaje-montanas-naturaleza-lago-13822293/`). `portada-01.jpg` sale del
   repositorio. **Aprobada por David (10:09):** "si, baja la foto original de la portada desde Pexels". **Ya
   están en el repositorio (28 dic):** `portada-02.jpg`, 3840 × 2563 px y 1,94 MB, y `portada-02-movil.jpg`,
   1600 × 1068 px y 349 kB (JPEG de calidad 92 y 90, sin submuestreo de color, solo píxeles; el original no
   trae perfil de color). El original, de 3,1 MB, queda fuera del repositorio.
3. **Las medidas de FR Hotel que se copian** (a 1280 × 800): la portada ocupa el 84 % del alto de la ventana
   (675 de 800 px), sin el tope de 560 px de hoy; título a 60 px, seminegrita; subtítulo a 17 px, con las letras
   separadas; el bloque sube desde abajo mientras se aclara, 1,25 s, una vez. La franja mide 400 px de alto;
   título a 35 px, negrita, y subtítulo a 17 px; cambia sola cada 5 s con un deslizamiento de 0,5 s, se detiene
   con el puntero encima y declara un velo negro de `rgba(0, 0, 0, 0.49)`. En teléfono las letras se reducen
   para caber. **Las fuentes son las del cliente**, no la de FR Hotel: David pidió su tamaño y su disposición.
4. **La franja:** una foto por paquete, la principal, en el orden del catálogo; si el catálogo no cargó o no
   hay ninguna foto, la franja no se pinta. Con "menos movimiento" en el sistema no cambia sola ni se desliza, y
   la portada aparece sin animación. Quien no usa puntero también puede detenerla.
5. **El visor:** además de las flechas, cambia con las teclas de flecha, se cierra con Escape y, en teléfono, se
   pasa con el dedo. El plan dice si tiene dirección propia (ADR-0005).
6. **Contraste:** con el velo del 54 %, el texto blanco da 4,6:1 incluso sobre una foto blanca (cuenta de la
   sesión, no medida en pantalla); la fase lo mide en la foto nueva, y en la franja, con el del 49 %.
   **Medido por la sesión sobre `portada-02.jpg` (28 dic), recortada como en una ventana de 2560 × 1210 px:**
   la foto ya es oscura (el centro, de media, 70 sobre 255), y con el 58 % casi no se distingue. El píxel más
   claro bajo el bloque de texto da, con texto blanco, 1,9:1 sin velo, 3,8:1 con el 30 %, **4,9:1 con el 40 %**,
   5,7:1 con el 45 % y 8,2:1 con el 58 %; con el 54 %, por la misma cuenta, 7,3:1. La sesión recomendó el
   40 %; **David decidió el 54 %** (A.1) y bajar al 40 % si no le convence al verlo. El velo es un solo número:
   la fase lo deja en una constante.

**C. Dicho a David y aceptado:** con la portada al 84 % del alto y la franja de 400 px, el primer paquete queda
a pantalla y media de desplazamiento; "Experiencias" sigue en la barra.

**Para el backend (textos que lleva David; no bloquean):** las fechas cerradas para todos los paquetes; y las
etiquetas de "qué incluye" como dato del paquete, con su selector en el formulario.

**Sin juzgar todavía por David:** cuatro hallazgos opcionales de la auditoría de F (`gaps.md`): la semana del
calendario empieza en domingo y no marca hoy; por debajo de 368 px los días miden menos de 48 px; "Experiencias"
en el detalle lleva a la portada; y abrir un paquete por su dirección pide el catálogo dos veces.

**D. Decidido por David al leer la fase F2 que escribió el planificador (28 dic, 11:23).** La sesión le llevó la
fase (`plan.md`, "Fase F2", y los puntos 17 a 21 de "Lo que David confirma al aprobar") con su recomendación en
cada punto por decidir. Su respuesta: "acepto todo como esta excepto por lo siguiente".

1. **El visor de fotos tiene dirección propia** ("el visor ha de tener direccion propia y refrescar debe llevar a
   el"). Deja sin efecto la lectura (f) del redactor y la línea del mínimo 7 que dice que no la tiene. Recargar
   la página con el visor abierto vuelve a abrir el visor, en la misma foto.
2. **"Qué incluye" va debajo de la franja de datos y antes de "Sobre esta experiencia"** ("si, escribe a donde
   debe ir el que incluye"): a la vista, sin un toque. El plan lo dejaba al ejecutor.
3. **Aceptado como lo llevó la sesión:**
   - las lecturas (a) a (e) y (g) a (j) del redactor: el título en negrita (700); la foto pequeña, solo donde no
     se estira; el velo de la franja, al 54 %; la franja guarda su sitio mientras carga y enseña todos los
     paquetes; la flecha sustituye a "Volver al paquete" y lleva a la página madre; los bordes de `Incluye:`;
     los datos del pie, texto que se copia; y el "Ecotur ASOPRADO" suelto del pie se va, porque lo dice la placa,
     también en la barra;
   - **el calendario** sigue empezando en domingo y sin marcar hoy; **"Experiencias" en el detalle** sigue
     llevando a la portada;
   - **los días del calendario de menos de 48 px por debajo de 368 px de ancho se arreglan en la fase G,** que
     vuelve a tocar el detalle;
   - **el correo y los celulares del pie pasan a ser enlaces en la fase G,** cuando entre `url_launcher`;
   - **no hay foto de portada vertical para teléfono por ahora;** si en la parada se ve mal, la sesión la hace;
   - **un ADR corto para "qué incluye", después de la parada,** cuando David confirme que se queda con leerlo de
     la descripción.
4. **Las peticiones repetidas se arreglan** (11:28, tras explicárselo la sesión con un ejemplo: "decido que se
   arregle eso de los multiples llamados a la api tal y como sugieres"). Abrir por su dirección un paquete, su
   página de fotos o el visor no repite la petición del catálogo ni la de disponibilidad: la que ya está en
   curso se comparte entre las páginas. Hoy son 2 peticiones del catálogo con el detalle y 3 con la página de
   fotos (auditoría de F, `gaps.md`), y el ADR-0005 cuenta una (`docs/adr/0005-direcciones-con-go-router.md:79-80`).
   Cómo y en qué fase lo dice el plan, tras medirlo; la sesión no lo midió a fondo.
5. **Sobre la skill `design-system`:** "esta por encima de la skill mi criterio; si me gusta como se ve, se
   queda". La portada y la franja se apartan de ella por decisión suya; ponerla al día sigue siendo de David.

**Consecuencia que ve la sesión:** el visor con dirección propia suma una ruta, su pantalla y sus pruebas de
ruta (`lib/app_router.dart` y `test/app_router_test.dart`, que la fase F2 decía no tocar), y lleva la fase a los
25 archivos en los que ella misma se detiene. La sesión propone que el planificador la parta por la línea que la
fase ya nombra (la portada y el marco por un lado; las dos páginas del paquete por otro), con una sola parada
visual al final.

**E. Decidido por David al leer las fases F2 y F3 que escribió el planificador (28 dic, 14:15).** El plan partió el
retoque en F2 (la portada y el marco, sin parada) y F3 (las dos páginas del paquete, con la parada), y dejó una
elección a David dentro de su propuesta (m).

1. **"Atrás" del navegador sale del visor de una vez** ("sobre el comportamiento al usar la flecha, prefiero la
   otra forma que sugieres"): cambiar de foto no añade entradas al historial. Es la forma alternativa que la fase
   F3 trae escrita en su propuesta (m) (`Router.neglect`); queda en el ADR-0008.
2. **Los dos mínimos nuevos de la fase G se quedan en la fase G** ("que los dos minimos vayan en la misma fase de
   g"): los días del calendario de 48 px y los enlaces del pie. Si la fase llega a 25 archivos se detiene antes de
   los enlaces, como está escrita.
3. **Escritos por la sesión, como propuesta:** el ADR-0007 (las páginas públicas comparten la petición en curso;
   lo pedía la propuesta (p)) y el ADR-0008 (el punto 1).
4. **David aprobó las fases F2 y F3 a las 14:19** ("si aprueo"), a la pregunta "¿Apruebas las fases F2 y F3 como
   quedaron?". Con ello confirma las propuestas (k), (l), (n), (o), (q) y (r) del redactor, que los días del
   calendario queden en 45,7 px en un teléfono de 320 px y que la página de confirmar la reserva comparta también
   las peticiones. Queda en la Enmienda 7 del plan, y los ADR 0007 y 0008 pasan a aceptados.

**F. Decidido por David tras la corrida de F2 y F3 (28 dic, 15:58).** F3 quedó parcial por un fallo del pie de F2
(`handoff-F3.md`, "Por qué se detuvo"). **Los datos de contacto del pie pasan a texto corriente** ("ok, nos vamos
con la primera"): ya no se pueden seleccionar ni copiar, lo que deja sin efecto la lectura (i) del apartado D.3 en
ese punto. El correo y los celulares serán enlaces en la fase G. Queda en la Enmienda 8 del plan.

**G. Parada visual de F2 y F3, primera mirada: lo que David decidió (28 dic, 16:23 y 16:39).** David miró la
portada, la franja y el pie en su navegador, a 2560 px, y la sesión le llevó una maqueta (una hoja con cuatro
formas del logo, la barra a tamaño real, el pie y la separación; compuesta con el archivo del logo y las fuentes
del repositorio, fuera de él). Nada de esto entra en el cierre de F3, que solo resuelve sus bloqueantes
(Enmienda 8): va en un retoque propio, con lo demás que David anote en la parada.

1. **El logo pasa a ser una sola pieza que se lee "Ecotur ASOPRADO"** (16:23: "un logo entero, compuesto por lo
   que el logo ya trae y justo arriba un texto ecotur"; 16:39: "sobre el logo, nos vamos con A"). El "Ecotur
   ASOPRADO" al lado del logo, que dejó F2, no le sirve. **La forma A de la maqueta:** el logo de ASOPRADO entero,
   sin tocar, y la palabra "Ecotur" (la E en mayúscula) dentro de él, en el hueco blanco que queda sobre
   "SOPRADO", en la letra de los títulos del cliente (Bricolage Grotesque, 800) y en el verde del campo del logo
   (en la maqueta, `#009614`). **Medidas de la maqueta, sobre el archivo del logo (920 × 525 px):** la palabra va
   del 43,2 % al 96,1 % del ancho, alineada por la derecha con el final de "ASOPRADO"; su línea base está al
   55,6 % del alto; y el tamaño de letra es el 28,6 % del alto del logo (150 px sobre 525; la "E" mide 98 px).
   **David cuenta con el permiso de ASOPRADO** para que su logo lleve la palabra ("cuento con el permiso de
   asoprado"), y que la letra no sea la del logo "no importa".
2. **En teléfono la barra gana alto para que "Ecotur" se lea** ("prefiero que se le de mas altura en la
   barra"). Cuenta de la sesión sobre la maqueta: con el logo a 64 px de alto la "E" mide 11,9 px y el logo, 112
   px de ancho; a 44 px, 8,2; a 32 px (el alto que F2 dejó por debajo de 900 px), 6,0.
3. **El pie, ordenado como el de FR Hotel** ("así tal cual como tú lo propones estoy de acuerdo"; antes: "se ve
   horriblemente desordenado", "minimalista, sin ponerle nombre a lo obvio"). De izquierda a derecha: la placa
   blanca con el logo nuevo; una columna con el contacto **sin rótulos** (los dos celulares en un renglón, la
   dirección y el correo); y otra con lo único que lleva una palabra delante, "Atención" (el horario) y "Quejas
   y reclamos" (su correo). Debajo, pequeña y centrada, la frase "Paquetes turísticos de ASOPRADO en Prado,
   Tolima.". Ya no va centrado en una columna con cinco datos rotulados. Los datos siguen siendo los cinco del
   apartado A.4, letra a letra.
4. **Una separación entre la portada y la franja de fotos:** una banda del color de la página, de 48 px, para
   probar ("probemos con ese número de pixeles a ver que tal va"). Debajo de la franja ya hay espacio.

5. **El inicio de sesión es un diálogo solo, sin foto** (16:56 y 17:02: "ok, dialogo solo"). David miró la
   pantalla vieja de `#/ingresar` y pidió tres cosas: el logo nuevo, una forma de volver y quitar "ECOTUR
   ASOPRADO" sobre la foto de la cabaña. La fase H, aprobada el 26 dic, ya la convierte en un diálogo sobre la
   página en la que estaba la persona y saca `prado_splash.jpeg` del repositorio. **Lo que la fase H no dice y
   David confirma:** el diálogo lleva el logo nuevo (el del punto 1); se cierra con una equis a la vista, con
   Escape y pulsando fuera, y deja a la persona donde estaba; y no lleva foto, ni carrusel, ni el nombre sobre
   una imagen. Va a la fase H, no al retoque.

6. **Lo demás de F2 y F3, visto por David y dado por bueno (17:17; ocho capturas, a 2560 px y a 375 px):**
   - **"Qué incluye":** "luce bien para mí". Con ello se queda la lectura desde la descripción (apartado B.1; su
     condición era que le gustara cómo se ve). Queda en el ADR-0009, como propuesta;
   - **la flecha de volver:** "luce bien para mí, no tengo nada que decir";
   - **la página de fotos y el visor,** en escritorio ("es lo que yo quería") y a 375 px ("tampoco encuentro nada
     que decir"): con ello acepta el visor sin flechas en teléfono, que el ejecutor declaró como desviación;
   - **el velo de la portada al 54 %:** "me gusta". No baja al 40 %;
   - **la ruta gastronómica del arroz con sus fotos:** "me gusta también".
7. **Un enlace "Más información" junto a las etiquetas de "Qué incluye"** (17:17: "tal vez agregaría un más
   información subrayado justo a la derecha del último ítem"), que abre un diálogo con un texto como "si quieres
   saber más información sobre este paquete, escríbenos a <correo de asoprado> y te responderemos". **Confirmado
   por David a las 17:20:** "que más información entre y de acuerdo con lo que propones para el enlace y el
   subrayado". Lo que la sesión propuso y él aceptó:
   el enlace va subrayado, después de la última etiqueta, y solo donde hay bloque; el diálogo se titula "Más
   información", dice "¿Quieres saber más sobre este paquete? Escríbenos a asoprado2008@yahoo.es y te
   responderemos." y tiene un botón "Cerrar"; el correo es el mismo dato del pie, escrito una sola vez en el
   código (hoy, `lib/widgets/common/app_footer.dart:30`); y pasa a ser enlace con los del pie, en la fase G.
8. **La franja se detiene con el puntero encima, y eso es lo que David notó** ("me da la impresión que cuando
   hago hover sobre el botón de pausa dejan de moverse las imágenes", "depende de a dónde dejo de hacer scroll").
   Leído en el código: toda la franja está dentro de un `MouseRegion` que la pausa al entrar el puntero y la
   reanuda al salir (`lib/widgets/catalog/photo_strip.dart:139-141`); así lo pedía el punto 12 B.3, como en FR
   Hotel. Si el puntero queda sobre la franja al terminar de desplazar la página, se detiene. **Deducido de ese
   código; no medido en su navegador.** **Se queda así (David, 17:20: "que el carrousel se quede así").**
9. **Lo que las auditorías de F, F2 y F3 dejaron para esta parada y David no señaló, a Residuales:** la tarjeta de
   reserva que se queda a la vista (`_PinnedInColumn`) y que empieza 36 px más abajo; el precio con "Para N
   personas" debajo; que la tarjeta del catálogo pinte el párrafo `Incluye:` en una descripción muy corta; y que
   la franja desborde con la letra del sistema al doble a 360 y 375 px. **El pie nuevo (punto 3) no debe
   desbordar con la letra del sistema al doble,** como hacía el que se sustituye (auditoría de F2).

10. **David aprobó la fase F4 y lo añadido a la fase H a las 18:06** ("apruebo la fase f4 y lo añadido a la H,
    con las 3 recoemdacionnes"): en teléfono, el logo a 64 px y la barra de 88; la prueba 2 de
    `test/ui_render_test.dart` gana una ventana más alta; y el inicio de sesión en teléfono lo compone el
    ejecutor. Queda en la Enmienda 9 del plan, y el ADR-0009 pasa a aceptado.

**Visto por la sesión en el navegador integrado (16:24, cliente local de David, 1280 × 800, sin datos):** la portada
nueva, con sus textos subiendo al aparecer; y, al recargar en `#/paquetes/83`, el error "RenderBox was not laid
out" en la consola, con `MultiSelectableSelectionContainerDelegate` en la traza: el fallo del pie de la Enmienda
8, reproducido fuera del motor de pruebas.

**H. Parada visual de F4: David la da por buena (29 dic, 09:05).** Miró el cliente local, reiniciado, a 2560 px y a
375 px, y mandó ocho capturas: la portada con el logo nuevo en la barra, en escritorio y en teléfono; el pie,
ordenado en tres columnas en escritorio y apilado en teléfono; la banda de 48 px entre la portada y la franja;
"Más información" bajo las etiquetas de "Qué incluye"; y su diálogo, en los dos anchos. **"La verdad no tengo nada
que decir."** Con ello quedan como están el logo en una pieza, la barra de 88 px en teléfono, el pie, la separación
de 48 px (que David dejó "para probar") y "Más información". Lo que la auditoría de F4 anotó como opcional no lo
señaló: va a Residuales.

### 13. Parada visual tras la fase I y contrato nuevo del backend: lo que David decidió (29 dic, 15:03, 15:15 y 15:39)

David recorrió con su backend local y el sandbox de Wompi la reserva, un pago rechazado y uno aprobado, y mandó 17
capturas; después, tres del detalle a 375 px. "En general, me gusto el trabajo". **No reportó el perfil ni las demás
pantallas a 375 px:** se miran en la parada siguiente.

**A. Decidido por David.**

1. **El logo del diálogo de ingreso** se quita en escritorio y se queda en teléfono, donde el diálogo ocupa toda la
   pantalla y tapa la barra (`lib/screens/auth_screen.dart:184` y `:192`). "De acuerdo, quitemoslo de escritorio y
   dejémoslo en teléfono". Cambia el mínimo G.5 del punto 12 solo en escritorio.
2. **Con una reserva sin pagar, el rechazo de otra lleva a ella.** "De acuerdo con ese boton, pero sin que se vea
   atiborrado". Forma que lo cumple, propuesta por la sesión: el botón **sustituye** a los que hay, no se suma. Con ese
   aviso, "Ver mi reserva" ocupa el sitio de "Confirmar reserva" y "Elegir otra fecha" se va, porque ninguna fecha
   serviría. Quedan un aviso y un botón.
   - **Cómo se sabe que es ese caso:** la API responde 409 también por otras causas (fecha ocupada, tres reservas
     vencidas en 24 horas) y no manda un código que las distinga. No se compara el texto: tras un 409, el cliente pide
     sus reservas `pending`; si hay una, es esta; si no, queda como hoy.
   - Al crear la reserva, una línea dice que, si sale de ahí, la encuentra en "Mis reservas".
3. **Un pago rechazado se avisa, "siempre y cuando no se preste para falsos positivos".** **La señal que propuso la
   sesión a las 15:10 (pedir otra vez el pago y ver si cambia `reference`) no cumple esa condición y se retira:** Wompi
   deja pagar otra vez en la misma página después de un rechazo, con la misma referencia, y David lo hizo ese día
   (rechazado 14:55, aprobado 14:57; es el caso de ADR-0036 del backend). Mientras el aviso de ese segundo pago viaja,
   la referencia ya cambió y la reserva sigue pendiente: el cliente diría "rechazado" a quien acaba de pagar.
   - **La regla que sí la cumple:** el cliente solo afirma un rechazo de **la transacción con la que el turista vuelve**
     (Wompi añade su `id` a la dirección de vuelta) y solo si la API dice que esa transacción terminó sin aprobarse.
     Si la API todavía no la conoce, "Estamos confirmando tu pago". Si el turista vuelve sin `id`, no se afirma nada.
     Una reserva `confirmed` manda sobre todo lo demás.
   - Necesita un dato que la API no da al turista: `docs/para-el-backend.md`, A2.
4. **El pago se abre en la misma pestaña y Wompi devuelve a "Mis reservas".** Su razón: con el primer toque sale un aviso
   "pero no pasa nada hasta el siguiente clic/toque despues del aviso, y se siente poco fluido". **Consecuencia: pagar
   pasa a ser un solo toque.** Los dos toques de ADR-0006 (punto 3) existían porque los navegadores bloquean una pestaña
   nueva abierta sin un toque; en la misma pestaña esa razón no existe. HU-04 pide que, tras crear la reserva, el
   sistema dirija al turista al pago. El total y el plazo de 30 minutos se dicen antes de ese toque. Cambia ADR-0006
   (puntos 2, 3 y 4) con un ADR nuevo.
   - Necesita `redirect-url` en la dirección de Wompi: `docs/para-el-backend.md`, A1. **Sin eso no se hace:** en la misma
     pestaña y sin vuelta, el turista se queda en Wompi.
   - En Android la página se abre en el navegador, y la vuelta cae en el cliente web de ese navegador, no en la
     aplicación. La aplicación relee la reserva al volver a primer plano, como hoy.
5. **La barra con el precio y "Reservar", en menos de 900 px, se detiene encima del pie.** "hagamos que se quede sobre el
   pie: de alguna forma siempre esta cerquita". Acompaña mientras hay contenido por leer y, al llegar el pie, sube con él.
   Hoy es el `bottomNavigationBar` del `Scaffold` (`lib/widgets/common/app_shell.dart:113`). David vio un montaje.
6. **Todo el contrato nuevo del backend entra en FE-29,** y en este orden, que sustituye al del 29 dic a las 08:25:
   (1) que lo que ya hay del camino del turista funcione entero, de punta a punta; (2) lo que le falte a ese camino para
   permitir todo lo que el backend permite a un turista; (3) los caminos del administrador y del superadministrador, con
   el backend y el cliente a la par, hasta lo mismo; (4) la validación contra el documento de requisitos.
   **El orden del cliente, fijado por David a las 18:20:** todo el turista y después todo el administrador, para saltar lo menos
   posible de un camino al otro ("conviene hacer todo lo de los turistas primero, y despues todo lo de los admins super
   admins"): **I2, I3, I4, J, K, L.** Sustituye al que había salido a las 16:14, con J antes de I4.

**B. Lo que permite hoy el backend a un visitante y a un turista, y lo que usa el cliente** (medido el 29 dic a las 15:41,
backend `6e3251c` en `item/be-102`, cliente `ee21c7c`): 16 rutas. Once en uso; una en uso y rota; una a medias; tres sin usar.

| Ruta | Cliente |
|---|---|
| `GET /usuarios/terminos`, `GET /usuarios/verificar-email`, `POST /usuarios/reenviar-verificacion`, `POST /usuarios/login`, `GET /usuarios/mi-perfil`, `PATCH` y `DELETE /usuarios/{cedula}`, `GET /servicios/`, `GET /servicios/{id}/disponibilidad`, `POST /reservas/`, `POST /reservas/{id}/pagos` | En uso |
| `POST /usuarios/registro` | **Rota:** 422 siempre, falta `accepted_privacy_policy_version` |
| `GET /usuarios/politica-de-datos` | Sin usar |
| `GET /reservas/mias` | A medias: los cuatro grupos; sin `group=all`, `status`, `date_from` ni `date_to` |
| `GET /reservas/mias/{id}` | Sin usar |
| `POST /servicios/{id}/vistas` | Sin usar |

**C. Fases nuevas que se encargan al planificador.** Van después de I y antes de J. Contrato de cada una:
`docs/para-el-cliente.md` del backend, el bloque que se cita.

- **I2 — La cuenta y la barra.** El registro con las dos versiones leídas de sus dos rutas, dos casillas y sin
  `data_consent` (bloque 1; `(backlog FE-28)`), con el trato que el bloque da a 409, 422 y 400; A.1; A.5. Se ejecuta ya.
- **I3 — "Mis reservas" completa.** Los filtros por estado y por rango de fechas, y el detalle de una reserva con
  dirección propia y la fecha y la referencia del pago (bloque 4; HU-09, con su mensaje y su acceso al catálogo cuando no
  hay resultados); A.2; y el aviso de cada vista de un paquete (bloque 10). Se ejecuta ya. **Parada visual: sí,** y
  recoge también I2, el perfil y los 375 px.
- **I4 — Pagar en la misma pestaña y volver.** A.3 y A.4, con su ADR. **No se ejecuta hasta que A1 y A2 estén en el
  backend de David** y hasta tener el resultado de la prueba de la vuelta (apartado D). **Parada visual: sí.**
- **J, K y L van después de I4.** Antes de correrlas se reescriben sobre el contrato de hoy (bloques 5 a 9), con un encargo
  aparte: J dice que la API no da el nombre, el correo ni la búsqueda, y L excluye los filtros de la auditoría. Ningún punto del
  backend las frena. Si al terminar I3 el backend no tuviera A1 y A2, David elige entre esperar o adelantar J.
- **Dentro del cliente, una fase a la vez.** I2 y L cambian `lib/services/user_service.dart`; I4 y J, `lib/app_router.dart` y
  `test/ui_render_test.dart`: dos ejecutores a la vez en la misma rama se pisan.

**D. Propuesto por la sesión y sin decidir por David.**

1. **Un PR a `develop` al terminar el camino del turista,** antes de J: el cliente desplegado tampoco puede crear cuentas
   (bloque 1). A cambio, el administrador se ve unos días con su aspecto anterior.
2. **"Precio" pasa a "Total"** al confirmar la reserva, y el total sale una sola vez en una reserva sin pagar.
3. **La prueba de la vuelta de Wompi,** a mano y sin código: la firma no cubre `redirect-url`, así que se añade al final de
   la dirección. Falta saber si Wompi respeta el `#` y si también vuelve tras un rechazo. Pedida a David a las 15:10; sin
   resultado. El cliente abre la misma ruta con `?id=…` antes o después del `#` (probado a las 15:07).

**E. Decidido por David el 30 dic (09:40), y lo medido ese día. Donde A.6, C o D digan otra cosa, manda esto.** El orden entero, en
`docs/CONTEXT.md` §4; sus palabras, en la bitácora `2026-12-30`.

1. **I2, I3 e I4 se escriben en un solo encargo.** I4 no lleva cancelar una reserva.
2. **I4 no frena a nadie.** Si al terminar I3 el backend tiene A1 y A2, sigue I4. Si no los tiene, no se espera: se reescriben J, K y L, se
   empieza por J, e I4 va después de L. Sustituye a la elección que C le dejaba a David.
3. **J, K y L se reescriben cuando les toque el turno,** después de I4 o, si I4 espera, después de I3.
4. **El PR a `develop` (responde D.1):** al terminar I4, o al terminar I3 si I4 espera. El de J, K y L va al terminar L, con su revisión hecha; si
   I4 llegó tarde, va en ese mismo PR.
5. **La prueba de la vuelta de Wompi (D.3) la hace David antes de que el backend empiece A1.** D.2 sigue sin decidir.
6. **Cancelar una reserva y recuperar la contraseña no van en este encargo.** Sus fases se planean cuando el backend las tenga.

Para el encargo de I2 (medido, backend `4a19778`): **`data_consent` sale del registro del turista y se queda al crear una cuenta de
administración.** `TouristRegistration` ya no la lleva; `UserCreateByAdmin` la exige (`app/schemas/user.py:151`), y el cliente la envía en
`lib/view_models/admin_user_form_viewmodel.dart:124`: esa línea no se toca.

Para el encargo de J, K y L (dato de David, comprobado sobre `4a19778` y `038d4a3`): de las 20 rutas de administración, **el cliente no tiene código
para dos:** `GET /reservas/por-paquete` y `GET /reservas/{id}`. Al backend no le falta nada para estas tres fases. Además, cuatro rutas que el
cliente ya llama no envían todo lo que hoy admiten:

| Ruta | Lo que el cliente no envía |
|---|---|
| `GET /reservas/` | `search` y `sort` (`lib/models/reservation_model.dart:165-222`) |
| `GET /usuarios/` y `GET /usuarios/admin/eliminados` | `search`, `role`, `limit` y `offset` (`lib/services/user_service.dart:78` y `:96`) |
| `GET /auditoria/` | `performed_by`, `action`, `date_from` y `date_to` (`lib/services/audit_service.dart:10-25`) |

**F. Decidido por David el 30 dic (10:57): Wompi devuelve al detalle de la reserva que se pagó,** `/#/mis-reservas/<id de la reserva>`, y no a la lista.
Cambia el destino de A.4. Es para probar: lo juzga en la parada visual de I4. Con esto D.3 queda respondido: la prueba de la vuelta la hizo David ese día con la
sesión del backend. El detalle, en la Enmienda 14 del plan.

## Base de `develop`, vuelta a anotar (30 dic 2026)

El PR #30 mezcló en `develop` las fases A a I y movió la base. **No es una verificación nueva del ítem:** solo se anota la base y se repite la
compuerta, porque el merge no cambió ningún archivo.

- Base develop: `038d4a3`
- `git merge-base HEAD origin/develop` es ese mismo commit: `git log origin/develop..HEAD`, en `item/fe-29`, solo da `0be1a30`, que toca `docs/`.
  Leído por la sesión Mentor sobre la referencia local, después del `git push` de David.
- `git diff --stat a93c102 038d4a3`, vacío: el merge no cambió nada. `git diff --stat e8c04f2 HEAD -- lib test pubspec.yaml pubspec.lock web tool`,
  vacío: el código es el que auditó la fase I.
- `dart tool/check.dart`, corrida por David en su equipo (salida pegada a las 09:55):
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (356 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
- **La línea base para I2 es esta:** formato 0, análisis 0 y 356 pruebas. Cada PR que se mezcle en `develop` obliga a anotarla otra vez.

## Base de `develop`, vuelta a anotar (31 dic 2026)

El PR #31 mezcló en `develop` las fases I2 a I7 y movió la base. **No es una verificación nueva del ítem:** solo se anota la base.

- Base develop: `9e0912d`
- `git merge-base HEAD origin/develop` es ese mismo commit: David llevó `item/fe-29` hasta él con `git merge --ff-only origin/develop` (16:17). Encima solo va el commit del cierre del día, que toca `docs/`.
- `git diff --stat 467400e 9e0912d`, vacío: el merge no cambió nada. `git diff --stat b854dbb 9e0912d -- lib test pubspec.yaml pubspec.lock web tool`, vacío: el código es el que auditó la fase I7.
- La compuerta no se volvió a correr: vale la del auditor de I7 sobre `b854dbb`, con ese mismo código (`gaps.md`): formato 0, análisis 0, 474 pruebas, COMPUERTA: PASS.
- **La línea base para la fase siguiente es esta:** formato 0, análisis 0, 474 pruebas y 89 `testWidgets`. Cada PR que se mezcle en `develop` obliga a anotarla otra vez.

## Base de `develop`, vuelta a anotar (2 ene 2027)

El PR #32 mezcló en `develop` las fases I8 e I9 y movió la base. **No es una verificación nueva del ítem:** solo se anota la base.

- Base develop: `434f9b7`
- `git merge-base HEAD origin/develop` es ese mismo commit: David llevó `item/fe-29` hasta él con `git merge --ff-only origin/develop`. Leído por la sesión Mentor sobre las referencias locales (10:50): `HEAD`, `origin/item/fe-29` y `origin/develop` coinciden.
- `git diff --stat f8e7495 434f9b7`, vacío: el merge no cambió nada. `git diff --stat 4d9253a 434f9b7 -- lib test web tool pubspec.yaml pubspec.lock`, vacío: el código es el que auditó la fase I9.
- La compuerta no se volvió a correr: vale la del auditor de I9, con ese mismo código (`gaps.md`): formato 0, análisis 0, 525 pruebas, COMPUERTA: PASS.
- **La línea base para la fase J es esta:** formato 0, análisis 0, 525 pruebas y 106 `testWidgets`. Cada PR que se mezcle en `develop` obliga a anotarla otra vez.
