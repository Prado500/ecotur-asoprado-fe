# PLAN — FE-12: Pintar las 12 pantallas con un solo tema, "Arrozal", y sus componentes base

## Resumen para aprobación
- **Qué se hará:** seis fases, un commit cada una. A empaqueta las fuentes y arregla la página web. B crea el tema y los
  componentes base, y repinta bienvenida, inicio de sesión y contraseña. **Ahí se para y miras.** C repinta las cuatro
  pantallas del turista; D, el panel, el tablero y la auditoría; E, los dos formularios; F borra las fuentes viejas.
- **Por qué:** hoy hay dos paletas, cuatro versiones del campo de texto y 18 estilos de botón escritos en las pantallas.
- **Riesgo principal:** ningún agente ve una pantalla. Entre B y E la aplicación se ve a medias (pantallas nuevas y viejas):
  en la parada solo se juzgan las tres de B. Y cinco pantallas no tienen prueba: un defecto en ellas lo encuentras tú.
- **Lo que haces tú antes de la fase A:** bajar dos familias de Google Fonts a `C:\projects\ecotur-fuentes`
  (sección "Fuentes"). Sin eso, A no arranca.
- **Lo que confirmas al aprobar:** el texto de la pantalla de contraseña, la lista de rótulos, qué ocupa el lugar de
  "DESTACADO" y "Disponible Hoy", y el recorte de la foto del inicio de sesión (sección "Lo que David confirma").
- **Qué NO se toca:** ViewModels, modelos, rutas de la API, navegación, reglas de validación, `max_capacity`, el registro,
  "Reservar ahora" ni los datos del perfil. Ningún control se oculta, ningún paquete nuevo.

## Objetivo y decisiones bloqueadas
Que las 12 pantallas salgan de un solo tema y de unos componentes que existen una vez, con las fuentes dentro de la
aplicación, sin cambiar lo que la aplicación hace.

1. Los valores son los de la skill `design-system`. Son constantes de `lib/theme/`; `lib/main.dart` arma con ellas su
   `ThemeData`. Ningún componente exige el tema para montarse (sin `ThemeExtension`): las pruebas no lo cargan.
2. El aspecto de botones, campos, hojas y diálogos vive en el `ThemeData`; el componente base añade lo que Material no da
   (carga, efecto al pasar el ratón, rótulo encima del campo). Una pantalla no usa un botón de Material directamente.
3. El botón naranja (`AppButton.primary`) es uno por pantalla o por diálogo. En una lista, los botones son secundarios.
4. El marcador de carga es un bloque gris quieto. La única rueda que queda es la de `AppButton` mientras dura su petición.
5. Donde una pantalla ya pinta carga, vacío o error, usa el componente base. **Los estados que hoy no existen no se añaden:**
   son de `(backlog FE-11)`. El auditor no los reclama.
6. `CustomInput` se borra: nadie lo usa y habría que reescribirlo entero. Lo que ofrecía (rótulo, icono, contraseña,
   validador) lo ofrece `AppTextField`, con el mismo prefijo que los demás componentes.
7. Los controles que hoy no hacen nada ("Reservas", "Mapa", "Ajustes", el menú, la lupa) se repintan y siguen igual.
8. Son 12 pruebas antes y después. Las 9 de pantalla buscan por `Key` o por tipo; ninguna se borra.
9. **Línea base** para todas las fases: formato 0, análisis 0, 12 pruebas. Si salen como modificados los siete archivos
   generados de `docs/CONTEXT.md` §6, no entran en ningún commit; se anotan.
10. El mensaje de commit es el de cada fase. Una línea final `Co-Authored-By` de la herramienta no cuenta como diferencia.

## Criterios de aceptación del ítem
Los siete vigentes, copiados de la segunda nota del 24 dic (11:39) de la fila. No falta ninguno por confirmar.

- (1) **un solo origen:** en `lib/screens/` y `lib/widgets/`, un `grep` de `Color(0x`, `fontSize:`, `fontFamily:`,
  `BorderRadius.circular(` y `Radius.circular(` da 0 líneas, no queda ningún color partido en dos líneas ni ningún
  `Colors.` (con límite de palabra; `AppColors.` no cuenta) que no sea `Colors.transparent`; medido por el verificador
  sobre `1b3a905`: 205, 72, 34, 42, 9, 1 y 76. **Fase: B, C, D y E (cada una, sus archivos); la "Verificación final"
  lo demuestra entero.**
- (2) **tema "Arrozal":** `lib/theme/` lleva los colores, la escala de letra, los radios y los espaciados de la skill
  `design-system`, `lib/main.dart` arma su tema con ellos, y `0xFF13678A` y `0xFF006875` no aparecen en `lib/`.
  **Fase: B; C, D y E quitan los últimos `0xFF006875` de las pantallas.**
- (3) **fuentes empaquetadas y ninguna petición (cierra FE-20):** `pubspec.yaml` declara Bricolage Grotesque (700 y
  800), DM Sans (400, 500 y 700) y una familia `Roboto` con su archivo, para que el motor web no la descargue; el
  código no pide ninguna otra familia ni peso; y al arrancar el cliente web no hace ninguna petición a
  `fonts.gstatic.com` (se mira en la pestaña de red del navegador). **Fase: A empaqueta y corta la petición; B deja de
  pedir las viejas; D quita la última familia sin declarar; la red la mira David en la parada.**
- (4) **componentes base, una vez (cierra FE-06 y el marcador de FE-11):** botón primario y secundario, campo,
  tarjeta, aviso, estado vacío, estado de error con reintento y marcador de carga viven en `lib/widgets/common/`,
  ninguna pantalla define el estilo de un botón o de un campo, el efecto al pasar el ratón sale del botón base, y
  donde una pantalla ya pinta carga, vacío o error usa el componente base. **Fase: B; C y D los estrenan en los
  estados que ya existen, y D añade el selector.**
- (5) **las 12 pantallas repintadas y miradas,** cada una a 375 px y a 1280 px: sin desbordes, con el contenido a 1120
  px como máximo en escritorio y sin nada de lo que la skill lista como delator de una interfaz genérica; la de
  contraseña pinta un aviso de que la recuperación todavía no está disponible, con cómo volver. **Fase: B (3
  pantallas), C (4), D (3) y E (2); las mira David.**
- (6) **iconos de un solo trazo:** todos en la variante `_outlined`. **Fase: B, C, D y E.**
- (7) **la aplicación hace lo mismo que antes:** la misma navegación y las mismas llamadas a la API, las 12 pruebas
  pasan y no se borra ninguna, y `dart tool/check.dart` da `COMPUERTA: PASS`. **Fase: todas; la prueba de cada
  pantalla se edita en su fase.**

**Excepciones a (7), todas decididas por David el 24 dic:** se quitan "DESTACADO" y "Disponible Hoy" (08:56); se quita
el porcentaje de "CARGANDO... N%"; la pantalla de contraseña deja de estar vacía; los rótulos pasan al tono de la
skill y las 9 pruebas de pantalla se editan para no depender del texto (`AGENTS.md` §6); los tres mensajes en inglés
de `catalog_service.dart:24` y `user_service.dart:72, 90` pasan a español, sin tocar nada más de esos servicios; y
`web/index.html` y `web/manifest.json` dejan el nombre, la descripción y los colores de la plantilla de Flutter
(11:39). "Próximamente" se conserva y ningún control se oculta.

Dónde se cubre cada excepción: `web/`, en A; el porcentaje, la contraseña y sus rótulos, en B; los dos textos que se van y el mensaje de
`catalog_service.dart`, en C; los de `user_service.dart`, en D; los demás rótulos, en C, D y E.

## Lo que David confirma al aprobar

### 1. La pantalla de contraseña
| Pieza | Texto propuesto |
|---|---|
| Barra superior | Recuperar contraseña |
| Título del aviso | Todavía no puedes recuperar tu contraseña aquí |
| Texto | Esta opción aún no está disponible. Si recuerdas tu contraseña, vuelve e inicia sesión. |
| Botón | Volver al inicio de sesión |

No da fecha ni contacto. La flecha de la barra y el botón hacen lo mismo: volver.

### 2. Qué ocupa el lugar de los dos textos que se van
| Se va | Queda | Por qué |
|---|---|---|
| "DESTACADO", sobre la foto de cada paquete activo | La **categoría** del paquete ("Agroturismo") en el mismo sitio, en todos los paquetes; si viene vacía, nada | Es un dato de la API y ayuda a elegir. "DESTACADO" salía en todos los activos: no informaba |
| "Disponible Hoy", en la tarjeta y el detalle | **"Disponible"** | Es lo que dice `is_available`. "Hoy" lo inventaba el cliente. "Próximamente" se conserva |

### 3. La foto del inicio de sesión
`prado_splash.jpeg` es un collage de cuatro fotos con franjas blancas (medido: 1200 × 800). A sangre se vería como un collage
cortado. **Propuesta:** el código enseña solo la foto de la cabaña junto al agua. Si tienes una foto única mejor, se reemplaza
el archivo en otro ítem.

### 4. Los rótulos que cambian
Regla: solo la primera letra en mayúscula. La marca "ECOTUR ASOPRADO" se queda en mayúsculas (dos palabras, permitido por la
skill). Lo que no está en la lista no cambia.

| Pantalla (fase) | Antes | Después |
|---|---|---|
| Nombre de la aplicación (B) | Ecotur Asoprado | Ecotur ASOPRADO |
| Bienvenida (B) | CARGANDO... N% | Cargando… |
| Inicio de sesión y registro (B) | INICIAR SESIÓN · REGISTRO | Iniciar sesión · Registro |
| | CORREO ELECTRÓNICO · CONTRASEÑA | Correo electrónico · Contraseña |
| | NOMBRE(S) · APELLIDO(S) | Nombres · Apellidos |
| | CÉDULA DE CIUDADANÍA · TELÉFONO | Cédula de ciudadanía · Teléfono |
| | Registrate para empezar a explorar Prado-Tolima | Regístrate para empezar a explorar Prado-Tolima |
| | ¡Cuenta creada exitosamente! Revise su correo electrónico e inicie sesión. | ¡Cuenta creada! Revisa tu correo electrónico e inicia sesión. |
| Verificación (C) | VERIFICACIÓN DE SEGURIDAD | Verificación de seguridad |
| | Estás a un paso de activar tu cuenta en Ecotur Asoprado. Haz clic en el botón inferior para validar tu identidad. | Estás a un paso de activar tu cuenta en Ecotur ASOPRADO. Toca el botón para confirmar tu correo. |
| | Verificar mi Cuenta | Verificar mi cuenta |
| | ¡CUENTA ACTIVADA! | ¡Cuenta activada! |
| | Tu correo electrónico ha sido verificado con éxito. Ya tienes acceso completo a nuestra plataforma. | Tu correo quedó verificado. Ya puedes iniciar sesión. |
| | Ir al Inicio de Sesión | Ir al inicio de sesión |
| Catálogo (C) | SERVICIOS TURÍSTICOS · CATÁLOGO PÚBLICO | Servicios turísticos · Catálogo público |
| | Explora nuestra selección de experiencias únicas y descubre la belleza natural y cultural de la región. | Elige una experiencia en Prado, Tolima, y mira sus detalles. |
| | Ver Detalles | Ver detalles |
| | Failed to load catalog. Please check your connection. | No pudimos cargar los paquetes. |
| Categorías (C y E) | AGROTURISMO · RECREACIONAL · METALMECANICO · OTRO | Agroturismo · Recreacional · Metalmecánico · Otro |
| Detalle (C) | Máx N pers. | Máx. N personas |
| | Reservar Ahora · No Disponible | Reservar ahora · No disponible |
| Barra del turista (C) | CATÁLOGO · RESERVAS · MAPA · PERFIL | Catálogo · Reservas · Mapa · Perfil |
| Perfil (C) | MI PERFIL | Mi perfil |
| | Usuario del Sistema · Configuración y Cuenta | Usuario del sistema · Configuración y cuenta |
| | Cerrar Sesión | Cerrar sesión |
| Panel (D) | HOLA NOMBRE, | Hola, Nombre |
| | Opciones Adicionales | Opciones adicionales |
| Barra del administrador (D) | INICIO · PAQUETES · USUARIOS · AJUSTES | Inicio · Paquetes · Usuarios · Ajustes |
| Tablero (D) | GESTIÓN DE PAQUETES · GESTIÓN DE USUARIOS | Gestión de paquetes · Gestión de usuarios |
| | Crear Paquete · Crear Usuario · Catálogo Público | Crear paquete · Crear usuario · Catálogo público |
| | Por Activar | Por activar |
| | Ver Historial Completo | Ver historial completo |
| | INSPECCIONAR | Inspeccionar |
| | ACCIONES DE PAQUETE · ACCIONES DE USUARIO | Acciones del paquete · Acciones del usuario |
| | Editar Detalles · Editar Perfil | Editar detalles · Editar perfil |
| | Desactivar (Mover a Por Activar) | Desactivar (pasa a Por activar) |
| | Activar (Publicar en Catálogo) | Activar (se publica en el catálogo) |
| | Borrado Lógico (Mover a Eliminados) | Eliminar (pasa a Eliminados) |
| | Suspender Acceso (Desactivar) · Activar Cuenta | Suspender acceso (desactivar) · Activar cuenta |
| | Recuperar Paquete · Recuperar Cuenta de Usuario | Recuperar paquete · Recuperar cuenta de usuario |
| | Failed to load the user directory. | No pudimos cargar los usuarios. |
| | Failed to load deleted users. | No pudimos cargar los usuarios eliminados. |
| Auditoría (D) | HISTORIAL DE AUDITORÍA | Historial de auditoría |
| | ID / Cédula (texto dentro del campo) | ID o cédula (rótulo encima) |
| | (la lupa sola) | Filtrar, con la lupa |
| | CREATE · UPDATE · SOFT_DELETE · RECOVER | Creación · Actualización · Eliminación · Recuperación |
| | User #N · TouristService #N | Usuario #N · Paquete #N |
| | PAYLOAD DEL EVENTO | Datos del cambio |
| | UPDATE sobre TouristService #N | Actualización: Paquete #N |
| | Ver Cambios | Ver cambios |
| Paquete (E) | CREAR NUEVO PAQUETE · EDITAR PAQUETE | Crear nuevo paquete · Editar paquete |
| | DATOS MAESTROS DEL PAQUETE | Datos del paquete |
| | PARÁMETROS DE CAPACIDAD Y SERVICIO | Capacidad y servicio |
| | FINANZAS Y RECURSOS MULTIMEDIA | Precio e imágenes |
| | NOMBRE DEL PAQUETE · CATEGORÍA · DESCRIPCIÓN DEL PAQUETE | Nombre del paquete · Categoría · Descripción del paquete |
| | CAPACIDAD MÁXIMA DE TURISTAS · PRECIO BASE (COP) · IMÁGENES DEL PAQUETE | Capacidad máxima de turistas · Precio base (COP) · Imágenes del paquete |
| | PORTADA PRINCIPAL · Nueva - Sin Guardar | Portada principal · Nueva, sin guardar |
| | SELECCIONAR IMÁGENES · CARGANDO... | Seleccionar imágenes · Cargando… |
| | CANCELAR · GUARDAR · ACTUALIZAR | Cancelar · Guardar · Actualizar |
| | Confirmar Actualización · SÍ, ACTUALIZAR | Confirmar actualización · Sí, actualizar |
| Usuario (E) | NUEVO USUARIO · EDITAR PERFIL | Nuevo usuario · Editar perfil |
| | INFORMACIÓN PERSONAL · SEGURIDAD Y ACCESO | Información personal · Seguridad y acceso |
| | Cédula, nombres, apellidos, teléfono y correo, en mayúsculas | Los mismos textos que en el registro |
| | CONTRASEÑA TEMPORAL | Contraseña temporal |
| | ROL DEL USUARIO (Exclusivo Superadmin) | Rol del usuario (solo superadministrador) |
| | SUPERADMIN · ADMIN · TOURIST | Superadministrador · Administrador · Turista |
| | CREAR CUENTA · ACTUALIZAR DATOS | Crear cuenta · Actualizar datos |
| | Cuenta de usuario aprovisionada con éxito | Cuenta de usuario creada con éxito |

**Textos nuevos,** que solo aparecen al dejar el ratón quieto o en un lector de pantalla: "Volver", "Mostrar contraseña",
"Ocultar contraseña", "Menú", "Cerrar", "Buscar", "Quitar imagen", "Mover imagen" y "Cargando".

## Fuentes
**Por qué archivos estáticos y no variables:** `pubspec.yaml` asocia un peso a un archivo; con uno por peso, el peso pedido es
el que se ve. Nombres comprobados el 24 dic en la lista de descarga de Google Fonts; no se descargó ninguno.

| Archivo exacto | Peso | De dónde sale | Licencia | Quién lo trae |
|---|---|---|---|---|
| `BricolageGrotesque_24pt-Bold.ttf` | 700 | `fonts.google.com/specimen/Bricolage+Grotesque`, carpeta `static/` | OFL 1.1 | David |
| `BricolageGrotesque_24pt-ExtraBold.ttf` | 800 | igual | OFL 1.1 | David |
| `DMSans_18pt-Regular.ttf` | 400 | `fonts.google.com/specimen/DM+Sans`, carpeta `static/` | OFL 1.1 | David |
| `DMSans_18pt-Medium.ttf` | 500 | igual | OFL 1.1 | David |
| `DMSans_18pt-Bold.ttf` | 700 | igual | OFL 1.1 | David |
| `Roboto-Regular.ttf` | 400 | El SDK de Flutter de este equipo: `bin/cache/artifacts/material_fonts/roboto-regular.ttf` | Apache 2.0 (`roboto_license.txt`, misma carpeta) | El ejecutor |

- El `24pt` y el `18pt` son el tamaño para el que está dibujado el archivo, no el tamaño al que se usa. No valen los que
  llevan `Condensed`, otro número o ninguno.
- **David, antes de la fase A:** en cada página, "Get font" → "Download all"; descomprime los dos zip en
  `C:\projects\ecotur-fuentes`, cada uno en su carpeta. Va fuera del repositorio porque el ejecutor se detiene si
  encuentra archivos sin commitear. Trae también el `OFL.txt` de cada familia, que viene en el zip.
- **Ningún texto de la aplicación usa Roboto.** Se declara para que el motor web no la pida a `fonts.gstatic.com`: la descarga
  siempre que ninguna familia declarada se llame así (`canvaskit/fonts.dart:98-115`, SDK 3.38.9).
- **Lo que hay hoy en `assets/fonts/`:** 82 archivos, 28 MB, de Inter, Montserrat y Space Grotesk, sin sus licencias. A no los
  toca; B deja de declararlos; F los borra. Hoy solo 4 viajan en el build.

## Análisis del redactor
**Contrastado en el código.** Las evidencias de la verificación se confirman. El plan no se ha ensayado: no hay medición de
cómo queda ninguna pantalla.

**Orden y dependencias.** A va primero: no repinta nada y B necesita las fuentes. B va antes que C, D y E porque crea lo que
usan; reescribe la paleta entera porque sus nombres viejos solo los usan ocho archivos, y los ocho están en B. D usa
la barra de navegación que crea C; E usa el selector que crea D. F va al final para que, si las fuentes nuevas no
convencen en la parada, las viejas sigan ahí.

**Qué congelan las pruebas.** Las 9 de pantalla afirman 33 textos; cada fase cambia las de sus pantallas. Bienvenida, detalle,
perfil, auditoría y contraseña no tienen prueba.

**Riesgos que el ejecutor tiene delante:**
- En las pruebas cada letra mide un cuadrado y la ventana es de 800 × 600: una fila con texto sin `Expanded`, `Flexible` o
  `Wrap` desborda y rompe la prueba. También protege el teléfono.
- El auditor busca `circular(` en las líneas añadidas a pantallas y widgets. Por eso `AppRadii` da `BorderRadius` completos.
- Una foto de red en las pruebas siempre falla: el sustituto de la foto no puede tener una animación infinita.
- El selector de Material guarda su valor (`initialValue`): sigue siendo él quien avisa al ViewModel, como hoy en la auditoría.

**Sin ADR.** La dirección visual ya tiene dueño (la skill) y la regla de los componentes base también (`AGENTS.md` §4). No
entra un paquete ni cambia cómo se navega o se guarda el estado.

## Regla de alcance
**Sí:** `lib/theme/`, `lib/main.dart` (solo el tema y el nombre), `lib/utils/`, las 12 pantallas, `lib/widgets/`, tres mensajes
de dos servicios, `web/index.html`, `web/manifest.json`, las fuentes y su declaración, y `test/ui_render_test.dart`.
**No:** `lib/view_models/`, `lib/models/`, `lib/abstractions/`, el resto de `lib/services/`, `tool/`, los pipelines,
`pubspec.lock`, el número de versión, `android/` ni los iconos de `web/`.

**Rutas de la API:** ninguna cambia. Ninguna fase añade, quita ni modifica una llamada: no hay contrato que transcribir.

**Comprobación de los archivos repintados** (la usan B, C, D y E; debe dar 0 líneas sobre las pantallas y widgets de la fase, sin
contar `lib/widgets/common/`):
```bash
grep -nE 'Color\(0x|\bColor\($|\bColors\.|fontSize:|fontFamily:|circular\(|FontWeight\.|styleFrom|ButtonStyle\(|InputDecoration\(|(Elevated|Filled|Outlined|Text)Button\b|BoxShadow|LinearGradient|ClipOval|broken_image' <archivos> | grep -v 'Colors\.transparent'
grep -nE 'EdgeInsets\.[a-zA-Z]+\([^)]*[1-9]|SizedBox\((height|width): *[0-9]|^ *(horizontal|vertical|top|bottom|left|right|size): *-?[1-9]' <archivos>
```
La segunda es la de los espaciados, que `AGENTS.md` §4 prohíbe. Una medida propia de una pieza (el diámetro del anillo, el alto de
la lista de imágenes) es una constante con nombre en su archivo, no un número suelto. Los componentes de `lib/widgets/common/`
cumplen lo mismo, salvo que ellos sí usan los botones y la decoración de Material.

## Fases

### Fase A — Empaquetar las fuentes y ponerle nombre a la página (la de menor riesgo)
- **Archivos (12):** `pubspec.yaml`, `web/index.html`, `web/manifest.json` y nueve en `assets/fonts/`: los 2 `.ttf` y el `OFL.txt` en
  `bricolage_grotesque/`; los 3 `.ttf` y el `OFL.txt` en `dm_sans/`; y `Roboto-Regular.ttf` y `LICENSE.txt` en `roboto/`.
- **Antes de empezar:** `find /c/projects/ecotur-fuentes -name '<archivo>'` encuentra los cinco `.ttf` y dos `OFL.txt`. Si falta
  uno, detente y dilo: no se descarga ni se sustituye por otro.
- **Cambios exactos:**
  1. Copiar los archivos con el nombre de la tabla "Fuentes". Cada `OFL.txt` se reconoce por su primera línea ("Bricolage
     Grotesque" o "DM Sans"). Los de Roboto salen de la carpeta de `flutter` (`dirname "$(dirname "$(which flutter)")"`).
  2. `pubspec.yaml`: tres familias nuevas, `Bricolage Grotesque` (700, 800), `DM Sans` (400, 500, 700) y `Roboto` (400), cada archivo
     con su `weight:`. Montserrat e Inter siguen hasta B: las pantallas aún las piden.
  3. `web/index.html`: `description` → `Paquetes turísticos de ASOPRADO en Prado, Tolima.`; `apple-mobile-web-app-title` y `<title>` →
     `Ecotur ASOPRADO`.
  4. `web/manifest.json`: `name` y `short_name` → `Ecotur ASOPRADO`; la misma descripción; `background_color` → `#FFFFFF` (el fondo de
     la bienvenida); `theme_color` → `#123524`.
- **Pruebas:** ninguna: las existentes siguen pasando.
- **Parada visual:** no.
- **Criterio de aceptación:** tras el commit, `git ls-files assets/fonts/bricolage_grotesque assets/fonts/dm_sans assets/fonts/roboto | wc -l` da 9; cada
  `.ttf` empieza por `00 01 00 00` (`head -c4 <archivo> | od -An -tx1`); `grep -c "family:" pubspec.yaml` da 5;
  `grep -cE 'ecotur_app|A new Flutter project|0175C2'` da 0 en los dos archivos de `web/`; `flutter build web` termina bien y su
  `build/web/assets/FontManifest.json` nombra `Roboto`; compuerta en PASS.
- **Fuera de alcance de esta fase:** usar las fuentes nuevas, borrar las viejas y cambiar los iconos de `web/`.
- **Commit:**
  ```text
  fix(web): bundle the fonts and name the page after the product

  The web engine downloads Roboto from fonts.gstatic.com whenever no declared
  family has that name, and the first texts wait for it: with a bad connection
  the client starts without letters.
  - pubspec.yaml declares Roboto, copied from the Flutter SDK, so the engine
    stops asking for it, plus Bricolage Grotesque and DM Sans for the new theme.
    Each family travels with its license.
  - web/index.html and web/manifest.json still had the name, the description and
    the blue of the Flutter template.

  Montserrat and Inter stay declared until the theme stops using them.
  ```

### Fase B — Crear el tema y los componentes base, y estrenarlos en las tres pantallas sin cuenta
- **Archivos (24; 3 pantallas):**
  - Tema y arranque (5): `lib/theme/app_colors.dart`, `lib/theme/app_text_style.dart`, `lib/theme/app_dimens.dart` (nuevo), `lib/main.dart`,
    `pubspec.yaml`.
  - `lib/utils/` (2): `ui_helpers.dart`, `responsive_helper.dart`.
  - `lib/widgets/common/` (13): nuevos `app_button`, `app_text_field`, `app_card`, `app_notice`, `app_empty_state`, `app_error_state`,
    `app_skeleton`, `app_content` y `app_back_button`; cambian `hover_zoom_wrapper`, `grid_pattern_painter` y `diagonal_painter`;
    se borra `custom_input`.
  - Pantallas y prueba (4): `splash_screen.dart`, `auth_screen.dart`, `password_screen.dart`, `test/ui_render_test.dart`.
- **Cambios exactos, tema:**
  1. `AppColors`: los 17 colores de la skill, con sus nombres y valores, y dos cosas más: `onForest` `#FFFFFF` (texto sobre
     `forest`, `info`, `positive` y `danger`; contraste mínimo medido, 5,4:1) y `photoVeil`, el velo de `forest` de abajo hacia
     arriba. Todo lo viejo se borra.
  2. `AppTextStyles`, sin pedir otro peso ni familia:

     | Estilo | Familia | Tamaño / peso / interlineado |
     |---|---|---|
     | `displayLarge` · `displaySmall` | Bricolage Grotesque | 64 / 800 / 1,05 · 36 / 800 / 1,1 |
     | `h1` · `h2` · `h3` | Bricolage Grotesque | 32 / 800 / 1,1 · 24 / 700 / 1,15 · 20 / 700 / 1,15 |
     | `body` · `bodyStrong` | DM Sans | 16 / 400 / 1,5 · 16 / 700 / 1,5 |
     | `bodySmall` · `bodySmallStrong` | DM Sans | 14 / 400 / 1,5 · 14 / 700 / 1,5 |
     | `label` · `labelStrong` | DM Sans | 13 / 500 / 1,5 · 13 / 700 / 1,5 |

  3. `app_dimens.dart`: `AppRadii` (`card` 6, `field` 12, `sheet` 24 solo arriba, `pill`), cada uno un `BorderRadius` constante;
     `AppSpacing` (`xxs` 4, `xs` 8, `sm` 12, `md` 16, `lg` 20, `xl` 24, `xxl` 32, `section` 48, `page` 64); `AppSizes`
     (`contentMaxWidth` 1120, `formMaxWidth` 480, `touchTarget` 48, `iconSmall` 16, `icon` 20, `iconLarge` 48).
  4. `main.dart`: el `ThemeData` se arma solo con esas constantes: esquema de color (`primary` = `info`, `secondary` = `forest`, `error` =
     `danger`), textos, barra superior (`surface`, título `h3`, sin sombra ni tinte al desplazar), botones (píldora, 48 px de
     alto mínimo), campos (`surface`, borde `line`, foco `info`, error `danger`), hojas, diálogos, avisos, casilla y divisores.
  5. `pubspec.yaml`: se quitan las declaraciones de Montserrat e Inter.
- **Cambios exactos, componentes** (cada uno con su comentario `///`):

  | Componente | Qué ofrece |
  |---|---|
  | `AppButton.primary`, `.secondary`, `.text` | Rótulo, icono opcional, `isLoading` (se deshabilita y muestra la rueda), `isDanger` en el secundario, `expand`. Lleva dentro `HoverZoomWrapper`, que no actúa si está deshabilitado: el efecto se define aquí y en ningún otro botón |
  | `AppTextField` | Rótulo encima, pista, icono opcional, contraseña con ojo y su `tooltip`, validador, líneas, teclado y formateadores; valida al escribir |
  | `AppCard` | `surface`, borde `line`, radio de tarjeta, sin sombra; con `onTap`, efecto del ratón y foco de teclado |
  | `AppNotice` | Aviso en la página, informativo, de éxito o de error, con título opcional. `UIHelpers.showSnackBar` conserva su firma y pinta con él |
  | `AppEmptyState` · `AppErrorState` | Icono, texto · texto del error y botón "Reintentar" |
  | `AppSkeleton` · `AppSkeletonList` | Bloque gris quieto con alto y ancho · varios seguidos. Con la etiqueta "Cargando" para lectores de pantalla |
  | `AppContent` | Centra y limita a 1120 px (o al ancho de formulario), con margen `md` en teléfono y `xl` en escritorio |
  | `AppBackButton` | Flecha `_outlined`, 48 px, `tooltip` "Volver", vuelve a la pantalla anterior |

  `ResponsiveHelper` se queda con `isMobile` (menos de 600) e `isDesktop` (900 o más): lo demás no lo usa nadie. En los dos dibujos
  de fondo solo cambia el color, a `AppColors.line`; C los borra.
- **Cambios exactos, pantallas:**
  - **Bienvenida:** fondo `surface`; el logotipo entero (`BoxFit.contain`) dentro del anillo, que crece lo necesario; avión
    `flight_outlined`; sin halo, sombras ni degradado; la marca en `h1`; la barra de avance en `forest`, y debajo "Cargando…", sin número. La duración, la
    órbita y el movimiento reducido no cambian. *Teléfono y escritorio:* el mismo bloque centrado. Sin vacío ni error: no
    pide datos.
  - **Inicio de sesión y registro:** *Teléfono:* foto con velo arriba (un cuarto del alto) y la marca en `displaySmall` sobre ella;
    debajo, hoja `surface` con radio `sheet`, el logotipo entero (96 px de alto) y el formulario. *Desde 600 px:* foto con velo en la
    mitad izquierda, con la marca en `displayLarge`; a la derecha, el logotipo y el formulario, a 480 px como máximo. La foto enseña solo la región de
    la cabaña del collage (x de 604 a 1192, y de 8 a 540); si falla, `forest` liso. Selector de píldoras: elegido en `info`, el otro en
    `inkMuted`, 48 px de alto. Campos: `AppTextField`. "¿Olvidaste tu contraseña?": `AppButton.text`. Enviar: `AppButton.primary` con
    `isLoading`. La casilla de datos mide 48 px de toque. Se borran `_PrimaryButton` y `_PillInput`. Los validadores no cambian.
  - **Contraseña:** sin estado; barra con `AppBackButton`, `AppContent` de formulario, `AppNotice` informativo con el texto confirmado
    y `AppButton.primary` que vuelve con `Navigator.pop`. *Teléfono:* ancho completo; *escritorio:* columna centrada de 480 px.
- **Pruebas:** ninguna nueva. La prueba 1 (inicio de sesión) deja los textos y busca `Key('auth_tab_login')`, `Key('login_email')`,
  `Key('login_password')` y `Key('login_submit')`, que la pantalla añade. Las demás no cambian.
- **Parada visual: sí.** Se miran las tres pantallas de B y se hacen las seis filas de `docs/revision-visual-pendiente.md`.
- **Criterio de aceptación:** la comprobación de archivos repintados da 0 en las tres pantallas; `grep -rnE '0xFF13678A|0xFF006875' lib/theme
  lib/main.dart` da 0; `grep -rnE "Montserrat|'Inter'" lib pubspec.yaml` da 0; `grep -rn "CustomInput" lib` da 0; compuerta en PASS con 12
  pruebas.
- **Fuera de alcance de esta fase:** las otras nueve pantallas. Se verán a medias (letra nueva, colores viejos) hasta E: no es un
  hallazgo. El selector (D) y la foto de red (C) nacen donde se usan.
- **Commit:**
  ```text
  feat(ui): add the Arrozal theme and the base components

  The client had two palettes, four text fields and eighteen button styles
  written inside the screens. Every value now lives once in lib/theme and
  main.dart builds the ThemeData from it, so the base components stay thin: they
  only add loading, hover and labels to what Material already does.
  - Button, field, card, notice, empty, error and loading placeholder exist once
    in lib/widgets/common. The hover effect belongs to the base button.
  - Splash, sign-in and password are the first screens built with them. The
    password screen was blank: it now says that recovery is not available yet.
  - CustomInput goes away: no screen used it and AppTextField covers it.
  - The sign-in test looks for keys instead of labels.

  The other nine screens keep their old colours until the next commits.
  ```

### Fase C — Repintar las pantallas del turista y la verificación
- **Archivos (15; 4 pantallas):** `verification_screen.dart`, `catalog_screen.dart`, `details_screen.dart` y `profile_screen.dart`;
  `lib/widgets/catalog/`: `tourist_card.dart`, `image_carousel.dart` y `availability_label.dart` (nuevo); `lib/widgets/common/`: `app_photo.dart` (nuevo),
  `app_nav_bar.dart` (nuevo), `custom_bottom_nav_bar.dart`, y se borran `grid_pattern_painter.dart` y `diagonal_painter.dart`; `lib/utils/labels.dart` (nuevo),
  `lib/services/catalog_service.dart` y `test/ui_render_test.dart`.
- **Cambios exactos:**
  1. `AppPhoto`: foto de red que mientras carga, si falla o si no hay dirección pinta `AppSkeleton`. `AppNavBar`: la barra inferior
     (icono y rótulo, elegido en `info`, 48 px de toque); `CustomBottomNavBar` conserva sus cuatro destinos y la usa. `AvailabilityLabel`: punto y
     "Disponible" en `positive`, o "Próximamente" en `inkMuted`. `labels.dart`: `categoryLabel`, que devuelve el rótulo o, si no conoce el
     valor, el valor tal cual.
  2. **Verificación:** `AppContent` de formulario con una `AppCard`; icono, título `h2`, texto y `AppButton.primary` con `isLoading`; igual en el estado
     de éxito. Sin líneas decorativas. *Teléfono:* ancho completo con margen; *escritorio:* tarjeta centrada de 480 px.
  3. **Catálogo:** barra superior y barra inferior como partes del `Scaffold`, no superpuestas; título `h1`; todo dentro de `AppContent`. Carga:
     `AppSkeletonList` con la forma de las tarjetas. Vacío: `AppEmptyState`. Error: `AppErrorState`. *Teléfono:* una tarjeta por fila; *desde 600 px,*
     dos; *desde 900,* tres. La lista sigue creando sus filas al desplazarse.
  4. **Tarjeta:** `AppCard`; foto 3:2 con la categoría encima (fondo `surface`, texto `ink`); nombre `h3`, dos líneas de descripción,
     `AvailabilityLabel` y "Ver detalles", secundario y a todo el ancho.
  5. **Detalle:** `ImageCarousel` con `AppPhoto`, el velo del tema y puntos en `onForest`; categoría, `AvailabilityLabel`, nombre `h1`, precio `h2`, capacidad y
     descripción; "Reservar ahora" es el `AppButton.primary` de la barra inferior y hace lo mismo que hoy. No pide datos: sin carga, vacío ni error. *Teléfono:* foto a
     sangre y hoja con radio `sheet` encima, como hoy; *escritorio:* dos columnas, foto a la izquierda y datos a la derecha, a 1120 px.
  6. **Perfil:** `AppContent` de formulario, `AppCard` con el icono y los textos, y "Cerrar sesión" como secundario con `isDanger`. Al constructor
     se le añade `/// Creates the profile screen; a test may pass its own [sessionService].` Tampoco pide datos hoy.
     *Teléfono:* ancho completo; *escritorio:* columna de 480 px.
  7. `catalog_service.dart:24`: solo el texto, a `No pudimos cargar los paquetes.`
- **Pruebas:** ninguna nueva. Prueba 2 (catálogo): `Key('catalog_title')`, `find.byType(CustomBottomNavBar)`, `find.byType(AppEmptyState)` y el
  `verify` que ya tiene. Prueba 3 (verificación): `Key('verification_title')` y `Key('verification_submit')`.
- **Parada visual:** no.
- **Criterio de aceptación:** la comprobación da 0 en las cuatro pantallas y los dos archivos de `widgets/catalog` que cambian, en el nuevo y en
  `custom_bottom_nav_bar.dart`; `grep -rnE 'DESTACADO|Disponible Hoy' lib test` da 0; `git show --numstat <hash> -- lib/services` da `1 1`;
  compuerta en PASS con 12 pruebas.
- **Fuera de alcance de esta fase:** reservar de verdad (FE-13), la capacidad en 0 (FE-21), los datos del perfil (FE-26) y ver el catálogo sin
  sesión (FE-22).
- **Commit:**
  ```text
  feat(ui): repaint the tourist screens with the base components

  Catalog, details, profile and verification drop their hand-written styles.
  - The catalog uses the shared loading, empty and error states, and shows two
    or three cards per row when the window allows it.
  - A photo that is loading, missing or broken shows the grey placeholder
    instead of a broken-image icon.
  - The badge that marked every active package as featured gives its place to the
    category, and the availability text no longer mentions a day: the API states
    neither of those things.
  - The catalog error reached the user in English; only its text changes.
  - The two background painters go away with the screens that used them.
  ```

### Fase D — Repintar el panel, el tablero y la auditoría
- **Archivos (9; 3 pantallas):** `admin_dashboard_screen.dart`, `admin_kanban_screen.dart`, `audit_log_screen.dart`,
  `lib/widgets/admin/admin_bottom_nav_bar.dart`, `lib/widgets/admin/stat_card.dart` (se borra), `lib/widgets/common/app_dropdown.dart` (nuevo),
  `lib/utils/labels.dart`, `lib/services/user_service.dart` y `test/ui_render_test.dart`.
- **Cambios exactos:**
  1. `AppDropdown`: selector con el rótulo encima y la misma decoración que el campo, sobre `DropdownButtonFormField` con `initialValue`.
     `AdminBottomNavBar` conserva sus destinos y usa `AppNavBar`. `StatCard` se borra: nadie la usa y lleva 8 colores a mano. `labels.dart` gana
     `auditActionLabel` y `auditEntityLabel`; un valor desconocido se muestra tal cual.
  2. **Panel:** saludo en `h1` sin resplandor; "¿Qué haremos hoy?" sin cursiva y con su entrada animada de hoy; tres `AppCard` con `onTap`; "V 0.2.0" se queda. Carga:
     `AppSkeletonList`. *Teléfono:* tarjetas en columna, a todo el ancho; *escritorio:* tres en fila, dentro de 1120 px.
  3. **Tablero:** "Crear …" es el primario; "Catálogo público" y "Ver historial completo", secundarios; "Inspeccionar", de texto, con 48 px. Las columnas
     pierden fondo y borde: cabecera con su cuenta y tarjetas `AppCard` sobre `canvas`. Las dos hojas de acciones toman su forma del
     tema. Carga: columnas de `AppSkeleton`. Los textos que hoy se pueden seleccionar siguen siéndolo (FE-08). *Teléfono:* columnas de
     280 px con desplazamiento lateral, y se ve asomar la siguiente; *desde 900 px:* las cuatro a la vez, a 1120 px.
  4. **Auditoría:** `AppDropdown` "Entidad", `AppTextField` "ID o cédula" y "Filtrar", secundario; el aviso de error pasa a
     `UIHelpers.showSnackBar`; carga con `AppSkeletonList`, también al pie; vacío con `AppEmptyState`. Colores: creación `positive`, actualización `info`, eliminación `danger`,
     recuperación `forest`, otra `inkMuted`. El JSON va en `bodySmall`, sin `'monospace'`: no se pide una familia sin empaquetar. *Teléfono:* filtros uno
     debajo de otro; *escritorio:* en una fila, a 1120 px.
  5. `user_service.dart:72, 90`: solo los textos, a `No pudimos cargar los usuarios.` y `No pudimos cargar los usuarios eliminados.`
- **Pruebas:** ninguna nueva. Prueba 4 (panel): `Key('dashboard_packages')`, `Key('dashboard_users')` y su `verify`. Pruebas 5 y 6 (tablero):
  `Key('kanban_column_auditar')`, `_eliminados`, `_inactivos` y `_activos`; en paquetes `Key('kanban_public_catalog')` aparece, y en
  usuarios no.
- **Parada visual:** no.
- **Criterio de aceptación:** la comprobación da 0 en las tres pantallas y en `admin_bottom_nav_bar.dart`; `grep -rnE 'StatCard|monospace' lib` da 0;
  `git show --numstat <hash> -- lib/services` da `2 2`; compuerta en PASS con 12 pruebas.
- **Fuera de alcance de esta fase:** los estados que el tablero y la auditoría no tienen (FE-11), la búsqueda (FE-10), el orden del JSON (FE-15) y los avisos
  tras una acción (FE-19).
- **Commit:**
  ```text
  feat(admin): repaint the dashboard, the board and the audit log

  The three screens now use the theme and the base components.
  - The board shows its four columns at once on a desktop and drops the
    bordered box around each one: cards inside boxes were hard to scan.
  - The audit log says what happened in Spanish instead of printing the raw
    action and entity names; an unknown value is still shown as it arrives.
  - The error shown when the users cannot be loaded was in English; only the two
    texts change in the service.
  - StatCard goes away: no screen used it.

  States that these screens never had are still missing: they belong to FE-11.
  ```

### Fase E — Repintar los dos formularios de administración
- **Archivos (6; 2 pantallas):** `admin_create_package_screen.dart`, `admin_user_form_screen.dart`, `lib/widgets/admin/admin_section_card.dart`,
  `lib/widgets/admin/admin_form_field.dart` (se borra), `lib/utils/labels.dart` y `test/ui_render_test.dart`.
- **Cambios exactos:**
  1. `AdminFormField` se borra: lo sustituye `AppTextField`, con los mismos validadores, teclados y formateadores. `AdminSectionCard` se construye sobre `AppCard`,
     con título `h3`, y pierde el punto de color y `dotColor`. `labels.dart` gana `roleLabel`.
  2. **Paquete:** `AppDropdown` para la categoría (cambia el rótulo, no el valor que se envía); cada imagen es una `AppCard` con `AppPhoto` y sus dos
     controles con `tooltip`; "Seleccionar imágenes" y "Cancelar", secundarios; "Guardar" o "Actualizar", primario; el diálogo, con `AppButton.primary` y `.text`.
  3. **Usuario:** `AppDropdown` para el rol, con la misma condición de hoy. La contraseña temporal sigue a la vista, como hoy.
  4. Las dos: `AppContent`; `isLoading` en el botón que envía. Vacío y error de carga no aplican: no piden datos al abrir.
     *Teléfono:* un campo por fila, también nombres y apellidos; *escritorio:* columna centrada, a 1120 px como máximo.
- **Pruebas:** ninguna nueva. Prueba 7 (usuario): `Key('user_form_cedula')`, `user_form_password`, `user_form_role` y `user_form_submit`. Prueba 8 (crear):
  `Key('package_form_upload')` y `package_form_submit`, y ninguna `Key('package_image_label_0')`. Prueba 9 (editar): `package_image_label_0` y `_1`, y
  los dos botones. Su comentario dice que el botón de subir no se pinta al editar, y la prueba afirma lo contrario: se corrige el comentario.
- **Parada visual:** no; la revisión de C, D y E se hace al terminar F.
- **Criterio de aceptación:** la comprobación da 0 en las dos pantallas y en `admin_section_card.dart`; `grep -rnE 'AdminFormField|dotColor' lib` da 0;
  `grep -c "find.text(" test/ui_render_test.dart` da 0; compuerta en PASS con 12 pruebas.
- **Fuera de alcance de esta fase:** `party_size` (FE-21), los nombres de archivo del CDN (FE-07) y las imágenes huérfanas (FE-14).
- **Commit:**
  ```text
  feat(admin): repaint the package and user forms

  Both forms use the shared field, selector, card and button, so AdminFormField
  and the coloured dots of the section cards go away. The selectors show a
  readable name for each category and role and still send the same value.

  Validators, requests and the image staging flow do not change. With this commit
  no screen writes a colour, a size, a weight or a radius by hand, and the screen
  tests no longer depend on any label.
  ```

### Fase F — Borrar las fuentes viejas (mecánica: `git rm -r`)
- **Archivos (82):** los de `assets/fonts/Inter`, `assets/fonts/Montserrat` y `assets/fonts/Space_Grotesk`. Sin tope por ser mecánica.
- **Cambios exactos:** `git rm -r --quiet assets/fonts/Inter assets/fonts/Montserrat assets/fonts/Space_Grotesk`. Nada más.
- **Pruebas:** ninguna: las existentes siguen pasando.
- **Parada visual:** no; aquí termina el plan y se hace la revisión visual de C, D y E.
- **Criterio de aceptación:** `git show --stat <hash>` da 82 archivos, todos borrados; la "Verificación final" da sus números; compuerta en PASS.
- **Fuera de alcance de esta fase:** el historial de git, que conserva esos 28 MB.
- **Commit:**
  ```text
  chore(assets): remove the font files that nothing declares

  Inter, Montserrat and Space Grotesk were 82 files and 28 MB without their
  licenses. The theme uses Bricolage Grotesque and DM Sans, and pubspec.yaml no
  longer declares the old families, so the built client does not change.
  ```

## Verificación final
Base: `1b3a905`. Tras la fase F. Los números cuentan el texto que este plan dicta: ningún comentario dictado contiene los patrones que dan 0.
```bash
dart tool/check.dart                                   # COMPUERTA: PASS, código 0, 0 issues, 12 passed
D="lib/screens lib/widgets"
# (1) un solo origen
grep -rnE 'Color\(0x|\bColor\($|fontSize:|fontFamily:|circular\(' $D | wc -l            # 0
grep -rnE '\bColors\.' $D | grep -v 'Colors\.transparent' | wc -l                       # 0
grep -rn 'FontWeight\.' $D | wc -l                                                      # 0
grep -rnE 'EdgeInsets\.[a-zA-Z]+\([^)]*[1-9]|SizedBox\((height|width): *[0-9]|^ *(horizontal|vertical|top|bottom|left|right|size): *-?[1-9]' $D | wc -l   # 0 (hoy, 192)
# (2) y (3) tema y fuentes
grep -rnE '0xFF13678A|0xFF006875' lib | wc -l                                           # 0
grep -rnE "Montserrat|Space Grotesk|'Inter'|monospace" lib pubspec.yaml | wc -l         # 0
grep -c 'family:' pubspec.yaml ; grep -c 'asset: assets/fonts/' pubspec.yaml            # 3 y 6
grep -rhoE 'FontWeight\.\w+' lib | sort -u                                              # solo w400, w500, w700 y w800
git ls-files assets/fonts | wc -l                                                       # 9
flutter build web && grep -c '"Roboto"' build/web/assets/FontManifest.json              # 1 o más
# (4) componentes base
grep -rnE 'styleFrom|ButtonStyle\(|InputDecoration\(|(Elevated|Filled|Outlined|Text)Button\b' $D | grep -v 'lib/widgets/common/' | wc -l   # 0
grep -rl 'HoverZoomWrapper' lib | wc -l                                                 # 3 (él, app_button y app_card)
grep -rl 'CircularProgressIndicator' lib                                                # solo lib/widgets/common/app_button.dart
# (5) y (6) lo genérico y los iconos
grep -rnE 'BoxShadow|LinearGradient|ClipOval|broken_image' $D | wc -l                   # 0
grep -rnoE '\bIcons\.[a-zA-Z0-9_]+' lib | grep -v '_outlined$' | wc -l                  # 0
# (7) lo mismo que antes, y sus excepciones
grep -rhoE 'Navigator\.push[a-zA-Z]*' lib | sort | uniq -c                              # 11 push, 2 pushAndRemoveUntil, 6 pushReplacement, como hoy
git diff --stat 1b3a905 HEAD -- lib/view_models lib/models lib/abstractions pubspec.lock tool .azure-pipelines android   # sin salida
git diff --numstat 1b3a905 HEAD -- lib/services                                         # catalog_service 1 1; user_service 2 2
grep -c 'testWidgets(' test/ui_render_test.dart ; grep -c 'find.text(' test/ui_render_test.dart   # 9 y 0
grep -rnE 'DESTACADO|Disponible Hoy|Failed to load' lib test | wc -l                    # 0
grep -rl 'Próximamente' lib                                                            # solo lib/widgets/catalog/availability_label.dart
grep -cE 'ecotur_app|A new Flutter project|0175C2' web/index.html web/manifest.json     # 0 en los dos
```
**A mano, el criterio (3):** `flutter run -d chrome`, F12 → Network, "Disable cache", recargar y filtrar por `fonts.gstatic.com`: ninguna
petición. Otras a `www.gstatic.com` (sin `fonts.`) son el motor de dibujo, no una fuente: ver Residual 1. Un carácter que ninguna fuente empaquetada
tenga, como un emoji en el nombre de un paquete, sí puede pedir una fuente de reserva: es un límite conocido.

## Revisión visual
Con `flutter run -d chrome`, a **375 px** y a **1280 px** (F12 → barra de dispositivos). En todas: ningún desborde (franja amarilla y
negra), nada pasa de 1120 px, una sola acción naranja y ningún texto cortado.

**En la parada, tras B** (el resto de la aplicación se ve a medias: no lo juzgues)

| Pantalla | A 375 px | A 1280 px | Estados |
|---|---|---|---|
| Bienvenida | Logotipo entero dentro del anillo | Igual, centrado | "Cargando…" sin número; pasa sola al inicio de sesión |
| Inicio de sesión | Foto con velo arriba, hoja con el logotipo entero | Foto a la izquierda, sin franjas blancas del collage; formulario a la derecha | Vacío: mensajes; clave errónea: aviso; al enviar, el botón se bloquea |
| Registro | Los seis campos y la casilla se alcanzan al desplazarse | Igual que el inicio de sesión | Cédula de 3 dígitos y contraseña sin mayúscula: su mensaje |
| Contraseña | El aviso y el botón | Columna centrada | La flecha y el botón vuelven |

Además: la red (criterio 3), el efecto del ratón en los botones, el nombre de la pestaña del navegador y las **seis filas de
`docs/revision-visual-pendiente.md`** (necesitan la API y una cuenta de cada tipo), donde se anota la fecha y lo visto.

**Al terminar, tras F**

| Pantalla | A 375 px | A 1280 px | Estados |
|---|---|---|---|
| Verificación | Tarjeta a lo ancho | Tarjeta centrada de 480 px | Abre `/#/usuarios/verificar-email?token=x`: con un token falso, el aviso de error; con uno real, el éxito |
| Catálogo | Una tarjeta por fila | Tres por fila | Bloques grises al cargar; vacío; con la API apagada, error y "Reintentar"; paquete sin foto: bloque gris |
| Detalle | Foto a sangre y hoja encima | Dos columnas | Disponible y "Próximamente"; varias fotos y ninguna |
| Perfil | Tarjeta y "Cerrar sesión" | Columna de 480 px | Cerrar sesión vuelve al inicio |
| Panel | Tres tarjetas en columna | Tres en fila | Bloques grises al cargar |
| Tablero de paquetes y de usuarios | Columnas que se deslizan de lado | Las cuatro a la vez | Carga; columna vacía; las dos hojas de acciones |
| Auditoría | Filtros en columna | Filtros en una fila | Carga; vacío con un ID que no existe; error con la API apagada; "Ver cambios" |
| Paquete, crear y editar | Un campo por fila; los botones no tapan el último campo | Centrado | Enviar vacío; subir una imagen; el diálogo de confirmar |
| Usuario, crear y editar | Un campo por fila | Nombres y apellidos en una fila | Enviar vacío; el rol, solo con superadministrador |

## Residuales
1. **El motor de dibujo se descarga de `www.gstatic.com` al arrancar.** `flutter build web` lo pide a esa red por defecto
   (`--web-resources-cdn`, activado; `.azure-pipelines/cd-frontend.yml` no lo cambia). Si esa descarga falla, la aplicación no puede pintar nada, aunque las fuentes
   vayan dentro. Se arregla con `--no-web-resources-cdn`. Destino: fila nueva; severidad propuesta, media, antes de la demostración.
2. **Dos mensajes en inglés en `lib/view_models/login_viewmodel.dart:29, 35`.** El formulario valida antes, así que hoy no llegan a verse. Destino: FE-01 o el
   próximo ítem que toque ese archivo.
3. **Si el perfil no carga, el panel saluda "Hola, ADMIN"** (`admin_dashboard_viewmodel.dart`, valor de reserva). Destino: FE-26.
4. **Los iconos de `web/icons/`, el `favicon.png` y el nombre de Android (`android:label="ecotur_app"`) son de la plantilla.** Destino: fila nueva, baja.
5. **El precio sale sin separador de miles** (`$85000 COP`, `details_screen.dart`). Destino: FE-13, que rehace el detalle.
6. **Un error se pinta como lista vacía** en el tablero y en la auditoría (Rincones, punto 1). Destino: FE-11, como decidió David.
7. **La foto del inicio de sesión es un collage** recortado por código. Una foto única se vería mejor. Destino: FE-22, que hace la portada.

## Referencias
Flutter 3.38.9 (canal estable). Consultadas el 24 dic con Context7, salvo donde se dice.
- Fuentes propias y su `weight` · https://docs.flutter.dev/cookbook/design/fonts
- `ThemeData` y los temas de componentes · https://api.flutter.dev/flutter/material/ThemeData/ThemeData.html
- `DropdownButtonFormField.initialValue` (`value` está obsoleto desde 3.33) · https://api.flutter.dev/flutter/material/DropdownButtonFormField-class.html
- `Image.loadingBuilder` y `errorBuilder` · https://api.flutter.dev/flutter/widgets/Image/loadingBuilder.html
- Fuente de reserva y motor web desde la red · https://docs.flutter.dev/platform-integration/web/initialization y https://docs.flutter.dev/deployment/web
- Roboto en el motor web · leído en el SDK local, `flutter_web_sdk/lib/_engine/engine/canvaskit/fonts.dart:98-115`
- Licencias OFL y archivos de las dos familias · leído en `github.com/google/fonts` (`ofl/bricolagegrotesque`, `ofl/dmsans`) y en la lista de descarga de Google Fonts

## Enmiendas aprobadas

**Aprobación de David (24 dic).** A las 12:10: "p1: de acuerdo con tu recomendacion y la acepto" (y lo mismo para p2,
p3, p4 y p5), "p6: dibujate un icono bien bacano" y "E1: de acuerdo." A las 14:12: "ook, sobre la lámina, nos vamos con
la B. y ok, de acuerdo, entonces dicho eso descargare las fuentes y que el ejecutor empiece a trabajar". La sesión Mentor
lee esa segunda frase como la aprobación del plan con E1, y se lo dijo a David.

Con ella quedan confirmadas, tal como el plan las propone, las cuatro cosas de "Lo que David confirma al aprobar": (1) el
texto de la pantalla de contraseña; (2) la categoría en el lugar de "DESTACADO", y "Disponible"; (3) la foto del inicio de
sesión, recortada por código, que se juzga en la parada; y (4) la lista de rótulos.

### E1 — Cuatro puntos (propuesta de la sesión Mentor; aprobada por David el 24 dic, 12:10 y 14:12)
No cambia ninguna fase salvo la A (punto 3), ni ninguna cifra salvo las que se recalculan al final.

1. **Borrar archivos está autorizado para las rutas que este plan nombra, y solo para ellas:**
   `lib/widgets/common/custom_input.dart` (B); `lib/widgets/common/grid_pattern_painter.dart` y
   `lib/widgets/common/diagonal_painter.dart` (C); `lib/widgets/admin/stat_card.dart` (D);
   `lib/widgets/admin/admin_form_field.dart` (E); y las tres carpetas de la fase F. Se hace con `git rm` de esas rutas
   (`git rm -r` en F). `AGENTS.md` §10 no nombra `git rm` entre lo permitido: para este ítem lo autoriza David, y el auditor
   no lo marca.
2. **La licencia de Roboto.** Si en la carpeta del SDK, junto a la fuente, no hay un archivo con su licencia, la fase A se
   detiene y lo dice. No se redacta, no se descarga y no se sigue sin ella.
3. **El motor de dibujo deja de venir de `www.gstatic.com`** (el Residual 1 entra en la fase A; David, 12:10). Medido por la
   sesión el 24 dic en el cliente desplegado de `develop`: al arrancar pide dos archivos a
   `www.gstatic.com/flutter-canvaskit/…` y Roboto a `fonts.gstatic.com`. Leído en Flutter `3.38.9`: `--web-resources-cdn`
   viene activado (`flutter_tools/lib/src/runner/flutter_command.dart:763-769`), y sin él la configuración del build lleva
   `'useLocalCanvasKit': true` (`build_system/targets/web.dart:600-611`). Parches a la **fase A**:
   - **Archivos:** son 13; se añade `.azure-pipelines/cd-frontend.yml`.
   - **Cambio exacto 5 (nuevo):** en `.azure-pipelines/cd-frontend.yml:50`, `flutter build web --release` pasa a
     `flutter build web --release --no-web-resources-cdn`. El resto de la línea y del archivo no cambia.
   - **Criterio de aceptación:** donde dice "`flutter build web` termina bien", se lee "`flutter build web
     --no-web-resources-cdn` termina bien y `grep -c 'useLocalCanvasKit' build/web/flutter_bootstrap.js` da 1 o más"; y se
     añade: `grep -c -- '--no-web-resources-cdn' .azure-pipelines/cd-frontend.yml` da 1.
   - **Commit:** al mensaje de la fase A se le añade esta viñeta, después de la de `web/index.html`:
     ```text
     - The CD builds the web client with --no-web-resources-cdn, so the drawing
       engine travels with the app instead of being fetched from www.gstatic.com.
     ```
   - **Regla de alcance:** de los pipelines entra esa línea y ninguna otra.
   - El **Residual 1** se retira: ya no es residual.
4. **El icono** (Residual 4; David, 12:10 y 14:12). David le encargó el icono a la sesión Mentor y eligió entre tres la
   opción "B · Sol y embalse". La sesión colocó diez PNG (`web/favicon.png`, los cuatro de `web/icons/` y los cinco
   `android/app/src/main/res/mipmap-*/ic_launcher.png`) y cambió `android:label` a `Ecotur ASOPRADO`
   (`android/app/src/main/AndroidManifest.xml:6`). Van en un commit propio de David, **anterior a la fase A**. Ninguna fase
   toca esos once archivos. Del Residual 4 queda sin hacer el icono adaptable de Android: el que hay es el clásico, y un
   lanzador reciente puede enmarcarlo.

**Verificación final, comandos recalculados por E1:**
```bash
# sustituye a "flutter build web && grep -c '"Roboto"' …"
flutter build web --no-web-resources-cdn && grep -c '"Roboto"' build/web/assets/FontManifest.json   # 1 o más
grep -c 'useLocalCanvasKit' build/web/flutter_bootstrap.js                                          # 1 o más
# sustituyen a "git diff --stat 1b3a905 HEAD -- lib/view_models … .azure-pipelines android   # sin salida"
git diff --stat 1b3a905 HEAD -- lib/view_models lib/models lib/abstractions pubspec.lock tool       # sin salida
git diff --numstat 1b3a905 HEAD -- .azure-pipelines        # 1 1 .azure-pipelines/cd-frontend.yml
git diff --stat 1b3a905 HEAD -- android | tail -1          # 6 files changed, 1 insertion(+), 1 deletion(-)
```
**A mano, se añade:** tras el merge, en el cliente desplegado de `develop`, ninguna petición al arrancar a
`www.gstatic.com` ni a `fonts.gstatic.com` (el 24 dic eran dos y una). La mira la sesión Mentor.

**En la parada, tras B, se mira además** el icono de la pestaña del navegador.

### E2 — La fase B2: el registro rehecho, con los términos, y lo que dejó la parada de B (aprobada por David el 24 dic, 15:40 y 15:47)

**Aprobación de David (24 dic).** A las 15:40, tras la parada visual de B: "ok, acepto todas tus recomendaciones pero hay
detalles que necesito que se vayan corrijiendo ya"; "el registro necesita que fable le pase por encima […] y le ponga sentido
comun, mejor ui ux, y que parezca el registro de un grande como airbnb o facebook, o que por lo menos tenga mucho mas sentido
que un campo de contraseña unico que no verifica que coincidan y encima al final"; "en el splash screen hay un texto de
recorriendo prado un sendero a la vez. quitalo"; "no me interesa lo que digan los adrs ni los criterios de aceptracion, desde
que consuma bien el backend, funcione, y se vea profesional, y digno de un trabaj de grado […] la unica limitante real es el
tiempo". A las 15:47, a la propuesta de la sesión Mentor de hacerlo como fase B2 y con los términos dentro: "dale, con
terminos y vale el substitulo. eso es lo que necesito".

**Lo que David decidió en la parada de B** (15:40; lo vio la sesión Mentor en `http://localhost:8123`, a 1280 y a 375 px):
1. El bloqueante de la auditoría de B (la casilla del registro mide 40 px en escritorio) **se corrige, y se corrige en B2**: la
   fase B no se relanza. El auditor de B2 lo marca `RESUELTO (<hash>)` en `gaps.md`.
2. **El botón base no crece al pasar el ratón:** un botón de ancho completo sobresalía de su columna. Conserva el cambio de
   tono que ya da el tema. El zoom queda en `AppCard`.
3. Los tres cambios de aspecto que el plan no dictaba (sin flecha en el botón de enviar, sin brújula junto a la marca, el ojo
   que muestra la acción) **se aceptan**.
4. Las seis filas de `docs/revision-visual-pendiente.md` **no se hacen en una parada intermedia:** se hacen tras la fase F,
   con la revisión de C a E.
5. Que ninguna prueba monte el tema de la aplicación (opcional de B) va como nota a la fila FE-13.

**Orden de las fases desde ahora:** A, B, **B2**, C, D, E y F. `progress.json` gana `Fase_B2` y su `current_target` pasa a
`Fase_B2`; lo edita la sesión Mentor, con esta aprobación. Al terminar B2, `current_target` pasa a `Fase_C`.

**`(backlog FE-25)` entra en B2** y se cierra con este ítem. Su contrato es el bloque de su fila, contrastado por la sesión
Mentor contra el backend (`origin/develop` en `2353859`): `app/api/routers/user.py:69-79`, `app/schemas/terms.py:4-16`,
`app/schemas/user.py` (`UserBase`, `UserCreate` y `TouristRegistration`), `app/services/user_service.py:99-109` y
`app/main.py:38-190`.

### Fase B2 — Rehacer el registro con los términos y pulir las tres pantallas sin cuenta
**Esta fase es un encargo de diseño, no un dictado.** Dentro del tema y de los componentes base (se les pueden añadir
parámetros, y se pueden crear componentes nuevos), el ejecutor decide la composición, el orden fino, los textos de ayuda y el
movimiento, con la skill `design-system` delante y con el criterio de un formulario de registro de un producto grande. Lo que
sigue son los mínimos y los límites. Donde un mínimo estorbe a un resultado mejor, el ejecutor hace lo mejor, y lo declara en
el handoff con su razón.

- **Archivos (25 como mucho; 3 pantallas):** `lib/screens/auth_screen.dart`, `lib/screens/splash_screen.dart` y
  `lib/screens/password_screen.dart`; `lib/view_models/register_viewmodel.dart`; `lib/services/user_service.dart`;
  `lib/abstractions/api_client.dart`; `lib/main.dart`; lo que haga falta de `lib/theme/`, `lib/utils/` y
  `lib/widgets/common/`; widgets nuevos del registro en `lib/widgets/auth/`; y en `test/`, las pruebas nuevas, sus dobles
  generados y `ui_render_test.dart`. **No:** las otras nueve pantallas, los demás ViewModels y servicios, `lib/models/`,
  `pubspec.yaml`, `web/`, `android/` ni los pipelines. Ningún paquete nuevo.
- **Contrato de la API** (no se inventa ningún campo):
  - `GET /usuarios/terminos`, pública, sin token → 200 `{"version": "borrador-1", "text": "1. …\n\n2. …"}`. `text` es texto
    plano, con una línea en blanco entre párrafos. La versión no se escribe fija en el cliente ni se le enseña al turista.
  - `POST /usuarios/registro` → 201. Cuerpo: `cedula` (6 a 10 dígitos), `email`, `first_name` y `last_name` (2 a 65, letras y
    un espacio entre palabras), `phone` (**opcional**; si va, `^3\d{9}$`; si el turista lo deja vacío, la clave no se envía o
    va en `null`, nunca `""`), `password` (8 o más, con mayúscula, minúscula y número), `data_consent` (`true`) y
    `accepted_terms_version` (la `version` del texto que el cliente mostró).
  - Rechazos: **422** `{"detalle": [{"raw_field": "<campo>", "message": "…"}]}` (un campo que falta o no cumple; también
    `accepted_terms_version` o `data_consent` ausentes o falsos); **409** `{"detail": "…"}` si la versión enviada ya no es la
    vigente: no se creó la cuenta; el cliente vuelve a pedir los términos, desmarca su casilla y lo dice. Si tras pedirlos la
    versión es la misma que envió, ese 409 es otro (dos registros a la vez) y se trata como el 400; **400** `{"detail": "…"}`
    si el correo o la cédula ya están registrados.
- **Mínimos, registro:**
  1. Título "Crea tu cuenta" y subtítulo "La necesitas para reservar y pagar tu experiencia." (textos confirmados por David).
  2. Primero quién es la persona (nombres y apellidos, en una fila desde 600 px; cédula; teléfono, marcado como opcional) y
     después su acceso (correo, contraseña y **confirmar contraseña**, que comprueba que coinciden).
  3. Los requisitos de la contraseña se ven mientras se escribe y se van cumpliendo a la vista; no son un error al final.
  4. Dos casillas, de 48 px de toque **también en escritorio**: "Acepto los términos y condiciones", donde "términos y
     condiciones" abre el texto que dio la API (hoja o diálogo con desplazamiento y su forma de cerrar; abrirlo no marca la
     casilla), y la del tratamiento de datos personales, que ya existe. Sin las dos marcadas no se envía.
  5. Los términos se piden al abrir el registro. Mientras cargan, su marcador; si fallan, el error con "Reintentar" en ese
     sitio, y no se puede enviar.
  6. Tras un registro correcto, la pantalla dice que revise su correo y a qué dirección se envió el enlace, con la forma de ir
     a iniciar sesión; no es un aviso que desaparece. Sin rutas nuevas: es un estado de la misma pantalla.
  7. Un 422 se pinta en el campo que lo causó (`raw_field`); lo demás, en un aviso junto al botón.
  8. Autocompletado del navegador en cada campo, pasar al campo siguiente y enviar con Enter, y el botón bloqueado mientras
     dura la petición.
  9. El mensaje de `lib/services/user_service.dart:38`, que está en inglés y llega al turista, pasa a español.
- **Mínimos, lo demás:** la bienvenida pierde "Explorando Prado-Tolima, un sendero a la vez"; el inicio de sesión gana
  presencia del logotipo y ritmo vertical (`assets/images/asoprado_logo.jpeg` ya no trae margen blanco: lo recortó la sesión
  Mentor en un commit anterior a esta fase, y mide 920 × 525); el bloque de la pantalla de contraseña no queda pegado arriba
  con la página vacía; `AppButton` deja de envolver su botón en `HoverZoomWrapper`; y el tema hace que la casilla mida 48 × 48
  con plataforma de escritorio, con los dos comentarios que hoy afirman lo contrario (`lib/main.dart:95-96` y
  `lib/screens/auth_screen.dart:423-424`) corregidos.
- **Límites:** ningún valor escrito a mano (la "Comprobación de los archivos repintados" del plan sigue rigiendo); las reglas
  de validación, al menos tan estrictas como hoy; `lib/abstractions/api_client.dart` solo gana datos en la respuesta de error
  (el código de estado y el campo), sin cambiar lo que ya devuelve; MVVM (`AGENTS.md` §3): la pantalla no llama al servicio.
- **Pruebas (`AGENTS.md` §6; esta fase sí tiene lógica):** unitarias de `RegisterViewModel`: los términos cargan y fallan;
  registro correcto (envía la versión cargada, y no envía el teléfono si está vacío); sin las dos aceptaciones no llama al
  servicio; 409 con versión cambiada (vuelve a pedir los términos y desmarca); 422 con campo. Y del cliente HTTP: un 422 con
  `detalle` y un 409 con `detail` devuelven mensaje, código y campo. Si probar el cliente HTTP pide reestructurarlo, el
  ejecutor no lo fuerza: lo declara en el handoff. Ninguna prueba se borra.
- **Parada visual: sí.** La sesión Mentor y David miran bienvenida, inicio de sesión, registro (sus estados: términos cargando,
  con error y cargados; contraseñas que no coinciden; un rechazo de la API; registro correcto) y contraseña, a 375 y a 1280 px.
- **Criterio de aceptación:** la comprobación de archivos repintados da 0 en las tres pantallas y en `lib/widgets/auth/`;
  `grep -rn 'un sendero a la vez' lib` y `grep -rn 'Unexpected network error during registration' lib`, 0 líneas;
  `grep -rn '/usuarios/terminos' lib/services | wc -l` da 1; `grep -c 'accepted_terms_version' lib/services/user_service.dart`
  da 1 o más; `grep -c 'HoverZoomWrapper' lib/widgets/common/app_button.dart` da 0; una prueba desechable, fuera del
  repositorio, mide la casilla en 48 × 48 con `TargetPlatform.windows` a 375 y a 1280 px; `Navigator.push*` en `lib/` sigue
  en 11, 2 y 6; compuerta en PASS, con las 12 pruebas de antes y las nuevas. **El handoff lista cada texto nuevo que lee el
  usuario,** para que David lo confirme en la parada, y cada mínimo del que se apartó.
- **Fuera de alcance de esta fase:** pedir otro enlace de verificación (FE-18), la sesión vencida (FE-01), convertir el inicio
  de sesión en una ventana sobre la portada (FE-22) y las otras nueve pantallas.
- **Commit:**
  ```text
  feat(auth): rebuild the sign-up form and send the accepted terms

  Sign-up could not create accounts: the API requires the version of the terms
  the tourist accepted and the client never sent it. The form is rebuilt
  around what a person expects from one.
  - It asks who you are first and your access last, confirms the password and
    shows its rules while you type. The phone is optional, as in the API.
  - It loads the terms from GET /usuarios/terminos, shows them on request and
    sends their version; a 409 loads them again and asks once more.
  - After signing up, the screen says which inbox to check.
  - API errors carry their status code and field, so a rejected value is
    flagged where it was typed.
  - The checkboxes keep their 48 px on a desktop too, the base button no
    longer grows on hover, and the splash drops its tagline.
  ```

**Lo que E2 cambia en el resto del plan:**
- **Criterio (7) y decisión bloqueada 8:** en las tres pantallas de B2 la aplicación ya no "hace lo mismo que antes": el registro
  cambia por decisión de David. Las pruebas son las 12 de antes más las de B2; desde C, la línea base de pruebas es la que
  declare el handoff de B2.
- **Fase D:** `AppDropdown` escribe en `AppTextStyles.body`, como `AppTextField` (opcional de la auditoría de B: un selector
  de Material hereda la negrita de `titleMedium`).
- **Parada tras B:** hecha el 24 dic por la sesión Mentor; sus seis filas de humo pasan al final (punto 4 de arriba).
- **Verificación final, comandos recalculados** (sustituyen a los de E1 y a los del plan que nombran lo mismo):
  ```bash
  grep -c '"useLocalCanvasKit":true' build/web/flutter_bootstrap.js   # 1 (la forma de E1 no distinguía: opcional de la auditoría de A)
  grep -rl 'HoverZoomWrapper' lib | wc -l                               # 2 (él y app_card)
  git diff --stat 1b3a905 HEAD -- lib/models pubspec.lock tool          # sin salida
  git diff --name-only 1b3a905 HEAD -- lib/view_models lib/abstractions # register_viewmodel.dart y api_client.dart, y ninguno más
  git diff --name-only 1b3a905 HEAD -- lib/services                     # catalog_service.dart y user_service.dart, y ninguno más
  grep -rnE 'DESTACADO|Disponible Hoy|Failed to load|un sendero a la vez' lib test | wc -l   # 0
  dart tool/check.dart                                                  # COMPUERTA: PASS; pruebas: las 12 de antes más las de B2
  ```
  La línea `git diff --numstat 1b3a905 HEAD -- lib/services  # catalog_service 1 1; user_service 2 2` deja de regir.

### E3 — Tras la parada visual de B2: quién crea cuentas (aprobada por David el 24 dic, 17:13 y 17:23)

**Aprobación de David (24 dic).** A las 17:13: "sobre O2, ok, solo el admin crea y necesitaré fila en el backend para lo de la
politica d etratamientos". A las 17:23, al aclarar dos frases que la sesión Mentor había leído mal o a medias: "sobre solo el
admin crea, si, me referia a solo el superdmin crea; el admin sigue pudiendo editar info de los clientes, pero los clientes solo
nacen registrandose o de seeds para pruebas (no hay adr con eso, eso lo acabo de dcir yo)"; y, sobre la casilla de datos del
registro: "no dejes "autoriza el tratamiento de mis datos" porque no me veo corrijiendo maricaditas a puertas de la entrega
final, que vaya quedando lo que debe quedar como debe quedar".

**Lo decidido:**
1. **Solo un superadministrador crea cuentas desde el cliente.** Un administrador edita las que existen. Una cuenta de turista
   nace porque su dueño se registra, o de los datos de prueba.
2. **La casilla de datos del registro conserva su texto,** "Acepto la política de privacidad y el tratamiento de mis datos
   personales.": es el que debe quedar. La política que nombra todavía no la sirve la API; mostrarla es `(backlog FE-28)`, que
   espera a una fila del backend. Ninguna fase toca esa cadena.

**Por qué el punto 1** (opcional 2 de la auditoría de B2; leído por la sesión en el backend, `origin/develop` en `2353859`): un
administrador que no es superadministrador creaba cuentas por el registro público, que desde BE-74 exige la versión de los
términos que el dueño de la cuenta aceptó. El cliente no la envía en nombre de otro: "nobody accepts the terms for someone
else" (`ADR-0037` del backend, citado en `app/schemas/user.py`). `POST /usuarios/admin` es solo de superadministrador y no pide
esa aceptación.

**Parches a la fase E:**
- **Archivos:** se añaden `lib/view_models/admin_user_form_viewmodel.dart` y una prueba unitaria nueva de ese ViewModel, con sus
  dobles si hacen falta. Son 8.
- **Cambio exacto 5 (nuevo): solo un superadministrador crea cuentas.** En `AdminUserFormScreen`, al crear (no al editar),
  quien no es superadministrador no ve el formulario: ve un `AppNotice` informativo, con el título "Solo un superadministrador
  puede crear cuentas" y el texto "Un turista crea la suya desde el registro. Tú puedes editar las cuentas que ya existen.", y
  la forma de volver. `AdminUserFormViewModel.saveUser` deja de llamar a `registerTourist`: si quien guarda no es
  superadministrador, no llama a ningún servicio. Editar una cuenta no cambia. El botón "Crear usuario" del tablero se queda
  donde está (David, 11:39: no se oculta ningún control).
- **Pruebas:** donde decía "ninguna nueva", ahora: unitarias de `AdminUserFormViewModel.saveUser`: con superadministrador llama
  a `createAdminUser`; sin serlo, no llama a `createAdminUser` ni a `registerTourist`.
- **Criterio de aceptación, se añade:** `grep -c 'registerTourist' lib/view_models/admin_user_form_viewmodel.dart` da 0.
- **Commit:** al mensaje de la fase E se le añade, tras su primer párrafo:
  ```text
  - Only a superadmin creates accounts: the form no longer sends an admin
    through the public sign-up, which would accept the terms in someone
    else's name.
  ```

**Parada visual de B2, hecha por la sesión Mentor** (24 dic, 17:14, en `http://localhost:8123`, a 1280 y a 375 px). Visto: la
bienvenida sin su lema y con el logotipo más grande; el inicio de sesión; y el registro con sus dos grupos, nombres y apellidos
en fila a 1280 px y en columna a 375, los requisitos de la contraseña a la vista, el error de los términos con "Reintentar" y
el botón apagado mientras no cargan. **No visto, y queda para la revisión final:** los términos cargados y su hoja, las
contraseñas que no coinciden, un rechazo de la API y el registro correcto. La API de `develop` no admite peticiones desde
`http://localhost:8123` (medido: la misma petición a `GET /usuarios/terminos` responde sin CORS y falla con él), y la sesión
no escribe en una casilla de contraseña.

**Verificación final, comandos recalculados por E3:**
```bash
git diff --name-only 1b3a905 HEAD -- lib/view_models lib/abstractions   # admin_user_form_viewmodel.dart, register_viewmodel.dart y api_client.dart, y ninguno más
grep -c 'registerTourist' lib/view_models/admin_user_form_viewmodel.dart   # 0
dart tool/check.dart                                                       # COMPUERTA: PASS; pruebas: las 34 de B2 más las de E
```

### E4 — La fase Ebis: lo que dejó la auditoría de la fase E (aprobada por David el 25 dic, 08:04)

**Aprobación de David (25 dic).** A las 07:59: "ok, E tiene un bloqueante y F no se ha ejecutado". La sesión Mentor le
propuso esta enmienda, con sus tres cambios, y a las 08:04 respondió: "apruebo e4".

**Qué pasó.** C, D y E están ejecutadas (`0e5fcd6`, `1905d98` y `c76096a`); las auditorías de C y de D, en PASS; la de E, en
GAPS, con un bloqueante y seis opcionales. F no se ha ejecutado. Como en E2, el bloqueante no se corrige relanzando la fase:
se corrige en una fase nueva, y el auditor de esa fase lo marca `RESUELTO (<hash>)` en `gaps.md`.

**Orden de las fases desde ahora:** A, B, B2, C, D, E, **Ebis** y F. `progress.json` gana `Fase_Ebis` y su `current_target`
pasa a `Fase_Ebis`; lo edita la sesión Mentor. Al terminar Ebis, `current_target` pasa a `Fase_F`.

### Fase Ebis — Devolver el arrastre de las imágenes en táctil y cerrar dos costuras de la fase E
- **Archivos (5 como mucho; 2 pantallas):** `lib/screens/admin_create_package_screen.dart`,
  `lib/screens/admin_user_form_screen.dart`, `lib/view_models/admin_user_form_viewmodel.dart`, la prueba unitaria de ese
  ViewModel y, solo si hace falta, `test/ui_render_test.dart`. Nada más.
- **Cambios exactos:**
  1. **El bloqueante de E.** En una pantalla táctil, apoyar el dedo en el asa de una imagen y arrastrar después vuelve a
     reordenar, como antes de la fase E (hoy sale el texto "Mover imagen" y la fila no se mueve, porque el `Tooltip` del asa
     se queda con la pulsación larga). "Mover imagen" se conserva al dejar el ratón quieto y para el lector de pantalla. Solo
     `admin_create_package_screen.dart`.
  2. **Un superadministrador no crea cuentas de turista** (opcional 2 de la auditoría de E; consecuencia de E3, punto 1: "los
     clientes solo nacen registrandose o de seeds para pruebas"). Al crear una cuenta, el selector de rol ofrece
     "Superadministrador" y "Administrador", no "Turista", y empieza en "Administrador". Al editar una cuenta no cambia nada:
     una cuenta de turista sigue mostrando su rol.
  3. **Las imágenes del formulario de paquete dejan de ser tarjetas dentro de una tarjeta** (opcional 5 de la auditoría de E;
     criterio (5) del ítem y lista de "lo que delata una interfaz genérica" de la skill): cada imagen es una fila, con su
     foto, su texto y sus dos controles, separada de la siguiente por una línea `line`, dentro de la tarjeta de su sección.
- **Pruebas (`AGENTS.md` §6):** una unitaria más de `AdminUserFormViewModel`: un superadministrador que crea sin tocar el
  selector envía `role: admin`. Ninguna se borra.
- **Parada visual:** no; va con la revisión final, tras F.
- **Criterio de aceptación:** una prueba desechable, fuera del repositorio, como la del auditor de E: con tres imágenes y el
  asa de la primera arrastrada 1,6 filas hacia abajo, el orden final es el mismo con el dedo apoyado 20, 300, 700 y 1500 ms
  antes de arrastrar, y con el ratón; "Mover imagen" sigue en la pantalla como texto de ayuda del asa; al crear como
  superadministrador, el menú del rol no tiene "Turista"; la comprobación de archivos repintados da 0 en las dos pantallas;
  compuerta en PASS, con las pruebas de la fase E y la nueva.
- **Fuera de alcance de esta fase:** todo lo demás de los opcionales de C, D y E, que se reparte al cerrar el ítem.
- **Commit:**
  ```text
  fix(admin): keep the image drag on touch and stop offering tourist accounts

  - Resting a finger on the drag handle and then dragging showed a tooltip
    instead of reordering the images. It reorders again, and the tooltip stays
    for the mouse and for screen readers.
  - A superadmin no longer creates tourist accounts: when creating, the role
    selector starts on administrator and does not offer tourist. A tourist
    account is born when its owner signs up.
  - The image rows of the package form are plain rows inside their section
    card instead of cards inside a card.
  ```

**Verificación final, lo que E4 cambia:** `dart tool/check.dart` da `COMPUERTA: PASS` con las pruebas de la fase E más la de
Ebis. Los demás comandos no cambian: Ebis no toca ningún archivo que no estuviera ya en la lista de los cambiados.
