# PLAN — FE-29: Rehacer las trece pantallas sobre una base común, del turista al administrador

## Resumen para aprobación
- **Qué es esto:** el plan del 26 dic (09:35), revisado dos veces con la segunda adenda de la verificación: con sus puntos 1 a 6
  y, ahora, con el 7 y el 8. Siguen sus doce fases, su orden, sus dos paradas visuales y sus textos; cambiaron las direcciones
  (`go_router`), el pago (dos toques), cuatro mínimos y el contrato, y en esta revisión, el tablero de usuarios (BE-97, fase L) y
  los mensajes de red (fase B). **Tercera revisión (26 dic, tras la parada visual de E; segunda adenda, punto 11):** entra la
  fase E2, de retoque de la portada y del catálogo, con su propia parada, y la fase F gana dos mínimos. Las fases A a E, ya
  hechas, no cambian. Con ella son trece fases y tres paradas. **Cuarta revisión (28 dic, tras la parada visual de F;
  segunda adenda, punto 12):** entra un retoque antes de la G, que reforma la portada y retoca el marco, el detalle y la
  página de fotos. **Quinta revisión (28 dic, con lo que David decidió al leer ese retoque; punto 12, apartado D):** el
  retoque son dos fases, F2 (la portada y el marco) y F3 (las dos páginas del paquete, con el visor de fotos, que pasa a
  tener dirección propia, y con las peticiones repetidas arregladas), y una sola parada, al final de F3. Las fases A a F,
  ya hechas, no cambian; de G a L cambian una frase de la H y dos mínimos que gana la G. Con ellas son quince fases y
  cuatro paradas.
  **Sexta revisión (28 dic, tras la parada visual de F2 y F3; segunda adenda, punto 12, apartado G):** entra la fase
  F4, un retoque del marco con su parada: el logo como una sola pieza con "Ecotur" dentro, la barra del teléfono más
  alta, el pie ordenado, 48 px entre la portada y la franja y el enlace "Más información" del detalle. La fase H gana
  tres líneas (el inicio de sesión es un diálogo solo) y la G escribe sus enlaces sobre el pie nuevo y suma el correo
  de ese diálogo. Las fases A a F3, ya hechas, no cambian. Con ella son dieciséis fases y cinco paradas.
- **Qué se hará:** dieciséis fases, un commit cada una. A pone una pantalla de carga en `web/index.html`. B, C y D son la base, sin
  pantallas nuevas: una sola sesión que un 401 cierra, los datos con el contrato de hoy (paquete, reservas, disponibilidad) y
  direcciones propias con `go_router`, sin bienvenida. E hace el marco común y la portada con el catálogo; E2 las retoca tras
  la parada de E; F, el detalle con sus fotos y fechas; tras la parada de F, F2 reforma la portada y retoca el marco, y F3
  retoca el detalle y las fotos; tras la parada de F3, F4 compone el logo en una pieza y ordena el marco. **Tras E,
  tras E2, tras F, tras F3 y tras F4 se para y miras** (F2 no para: lo suyo se mira con F3). G confirma y paga en dos toques; H trae el inicio de sesión sobre la página, la verificación y la sesión vencida;
  I, mis reservas y el perfil. J, K y L son la administración: marco, panel y listado; formulario de paquete; tablero,
  formulario de usuario y auditoría.
- **Por qué:** las pantallas funcionan y no se ven profesionales, y el cliente no reserva, no paga ni muestra una reserva.
- **Riesgo principal:** el tamaño (13 pantallas, 7 rutas nuevas, entrega el 11 de enero) y que ningún agente ve una pantalla. Lo
  acotan las cinco paradas, que fijan la dirección visual antes de las otras diez pantallas. Se suma un enrutador nuevo, sin ensayar:
  desde D conviven pantallas con dirección y pantallas viejas que se apilan como hoy, hasta que cada una pasa por su fase.
- **Entre fases la aplicación queda a medias** (pantallas nuevas junto a viejas; en F, "Reservar" pintado y sin acción hasta G).
- **Lo que haces antes de E:** la sesión Mentor deja `assets/images/portada-01.jpg` en un commit propio. Sin ella, E no arranca.
- **BE-97 ya está dentro, en la fase L:** el tablero de usuarios pide las cuentas de 20 en 20, con "Ver más", y busca por nombre
  o correo contra la API. "Por activar" y "Activos" salen de una sola lista y ningún número pasa por total; un administrador ya
  no recibe administradores ni su propia cuenta. L sigue siendo una fase (3 pantallas, 20 archivos previstos). Mirarlo contra
  `develop` pide que BE-97 esté desplegada.
- **Lo que confirmas al aprobar:** tres ADR (0004 a 0006; el 0005 se reescribió para `go_router`), dos propuestas de la primera
  adenda, dos del punto 7 de la segunda que el plan no aplica mientras no las confirmes (el filtro por rol; no ofrecer "Crear
  usuario" a quien no puede crear), seis lecturas del redactor, una pregunta de contrato sobre BE-97 y dos avisos (sección "Lo
  que David confirma al aprobar"). Los mensajes de red y los rótulos "Activación" y "Desactivación" ya los confirmaste (segunda
  adenda, punto 8): están aplicados en B y en L.
- **Lo que confirmas al aprobar las fases F2 y F3** (puntos 17 a 20 de esa sección): casi todo lo decidiste ya, en la
  parada de F y al leer el retoque (punto 12 A, C y D), y se aplica sin volver a preguntarlo. Confirmas ocho propuestas
  del redactor, que dicen cómo se cumple lo que decidiste en el apartado D: la dirección del visor y qué pasa con una
  foto que no existe y con "atrás"; cómo se comparten las peticiones y qué no arreglan; y lo que arrastran los dos
  mínimos que llevaste a la fase G. Quedan cuatro cosas por decidir, y ninguna bloquea F2 ni F3. Las dos fotos nuevas ya
  están en el repositorio (`178cef3`); los textos nuevos de los seis paquetes los cargas tú antes de la parada.
- **Lo que confirmas al aprobar la fase F4** (puntos 21 a 24 de esa sección): lo que decidiste en la parada de F2 y
  F3 (punto 12 G) se aplica sin volver a preguntarlo. Confirmas doce propuestas del redactor, que dicen cómo: el logo
  se compone en el código, no con un archivo nuevo; cuánto crece la barra del teléfono, que el punto 12 G.2 no dice;
  el tamaño del logo del pie y su orden en teléfono; y cómo llega a ser enlace, en G, el correo del diálogo. Quedan
  tres cosas por decidir, y solo la primera condiciona F4: el alto de la barra en teléfono. **Las medidas del logo son
  de una maqueta de la sesión Mentor,** no de una pantalla: se juzgan en la parada de F4.
- **Qué NO se toca:** la paleta y las fuentes (la fase F2 añade al tema, por decisión de David, dos velos negros y los
  tamaños de letra de la portada y de la franja; la F3, el negro del visor; y la F4, el verde y la letra de la palabra del logo), la pantalla de contraseña (solo su marco),
  la casilla de la política de datos, el número de versión, `AGENTS.md`, los pipelines, ni las filas FE-10 (se queda con
  la búsqueda de paquetes), FE-15, FE-19, FE-27 y FE-28.

## Objetivo y decisiones bloqueadas
Que las trece pantallas se vean de una misma aplicación y que el cliente funcione de punta a punta con la API: ver paquetes sin
sesión, reservar, pagar, ver las propias reservas y la cuenta, y administrar paquetes, usuarios y reservas.

1. **Mandan dos criterios:** (I) coherencia visual y (II) que funcione de punta a punta. **Texto fijado por David (25 dic, 15:43):**
   "Los criterios (2), (3) y (5) son de forma. Si una fase se aparta de uno, su handoff lo declara bajo el título 'Desviaciones de
   forma': qué hizo en su lugar y por qué. El auditor la anota como [OPCIONAL] y David la juzga en la parada visual. Una desviación
   sin declarar es un punto del plan omitido."
2. **Las fases E a L son encargos de diseño, no dictados.** Antes de empezar, su ejecutor lee entero el punto 6 de la adenda de
   `docs/deuda/FE-29/verificacion.md` ("Encargo de diseño") y `.claude/skills/design-system/SKILL.md`. La composición, los widgets,
   los ViewModels, las animaciones con motivo y los textos son suyos. **No son suyos:** los "Mínimos" y los "Límites" de su fase, el
   contrato, las capas de `AGENTS.md` §3 y lo que la adenda lista como "Lo que no cede".
3. **Paleta y fuentes de "Arrozal".** Ningún valor escrito a mano en `lib/screens/` ni en `lib/widgets/`; lo que falte se añade a
   `lib/theme/`, una vez, y el contraste de un par nuevo se mide. El naranja `action` es de la acción principal, una por pantalla.
4. **Una sola sesión** (ADR-0004), **direcciones con `go_router`** (ADR-0005) y **el pago fuera de la aplicación** (ADR-0006). La
   navegación cumple la lista "Lo que la navegación tiene que seguir cumpliendo" de la segunda adenda: "Análisis del redactor"
   dice cómo y en qué fase.
5. **Los paquetes nuevos son dos: `url_launcher` y `go_router`** (David, 26 dic, 09:10 y 10:02). `go_router` entra en la 17.5.0,
   la más nueva que admite Dart 3.10.8 (la 18 pide Dart 3.12). Ningún otro entra: tampoco `intl` ni `flutter_localizations`; el
   formato de precios y de fechas se escribe en `lib/utils/`, y el calendario es un componente propio.
6. **El contrato es el de la sección "Contrato de la API".** No se inventa un campo, un código ni una ruta; un valor que el cliente
   no conoce se muestra tal como llega. Lo que falte se pregunta: el ejecutor se detiene y lo dice.
7. **Un error se pinta junto a su formulario o dentro de su página** (`AppNotice`, `AppErrorState`), en todas las pantallas. Al
   terminar el plan no queda ningún aviso flotante.
8. **Toda pantalla que carga datos pinta cargando, vacío, error con reintento y con datos;** todo botón que dispara una petición se
   deshabilita mientras dura. Ningún ViewModel avisa a quien lo escucha después de cerrarse su pantalla.
9. **Textos:** de tú, lo que la API afirma y nada más. Los estados de una reserva son "Pendiente de pago", "Confirmada",
   "Cancelada" y "Vencida". El handoff de cada fase lista cada texto nuevo que lee la persona, para que David lo confirme.
10. **Pruebas** (`AGENTS.md` §6): ninguna se borra; cada fase dice cuáles edita. Las cuatro de pantalla del criterio (12) montan la
    aplicación con su tema (`buildAppTheme()`) y **con su propia sesión:** cada prueba crea una `SessionService()` real sobre
    `SharedPreferences.setMockInitialValues` y se la entrega a la aplicación en `AppServices`, que la pasa a todo lo que monta.
    Ninguna usa `SessionService.shared`, que es una sola para todas las pruebas de un archivo; y un doble de mockito no avisa a
    quien lo escucha. Se busca por `Key` o por tipo; un texto se afirma solo si viene de la API.
11. **Borrar archivos está autorizado para las rutas que este plan nombra, y solo para ellas,** con `git rm` (lo confirma David al
    aprobar: `AGENTS.md` §10 no lo nombra entre lo permitido).
12. **Línea base:** `5eaae73`; formato 0, análisis 0, 44 pruebas. Desde B, la línea base de pruebas de cada fase es la que declare
    el handoff anterior. Los siete archivos generados de `docs/CONTEXT.md` §6 solo entran en un commit en la fase G
    (`go_router` no trae código nativo: la fase D no los cambia).
13. El mensaje de commit es el de cada fase. Una línea final `Co-Authored-By` de la herramienta no cuenta como diferencia.

## Criterios de aceptación del ítem
Los trece de la fila FE-29 ("Los trece, como quedan"), tal cual. David respondió con su regla de precedencia (25 dic, 15:34) y
confirmó cómo se aplica (15:43); el 26 dic (09:03) decidió lo que el (12) suponía. No falta ninguno por confirmar. Las notas de
la fila del 26 dic (10:02 y 10:42) no cambian los trece: dicen cómo se cumplen (segunda adenda de la verificación).

- (1) **entrada pública:** sin sesión, el cliente abre en una portada con el catálogo; el inicio de sesión y el registro aparecen
  al pulsar "Reservar" o "Iniciar sesión", no antes. **Fase: D (sin bienvenida, direcciones), E (la portada es la entrada),
  F2 (la portada reformada) y H (el inicio de sesión aparece sobre la página).**
- (2) **navegación:** en escritorio, barra superior con el logotipo, "Experiencias" y la cuenta, sin barra inferior ni menú de
  tres rayas; en teléfono, sin desbordes y con zonas de toque de 48 px; "Mapa" no aparece. **Fase: E, E2, F2, F3 y F4 (turista;
  F2, la placa del logo; F3, la flecha de volver; F4, el logo en una pieza y la barra del teléfono), G (los días del calendario en un teléfono estrecho), J (administración)
  y L (se van las últimas barras inferiores). De forma.**
- (3) **"Experiencias":** lista las categorías de la API que tienen algún paquete activo, y elegir una deja solo sus paquetes.
  **Fase: E. De forma.**
- (4) **catálogo y detalle con datos reales:** la tarjeta muestra foto, nombre, precio con separador de miles y personas, y el
  detalle deja de decir "Máx. 0 personas". **Fase: C (modelo y formato), E y E2 (tarjeta) y F (detalle).**
- (5) **fotos del detalle:** mosaico con cinco fotos o más y "Mostrar todas las fotos"; carrusel con menos; un estado propio sin
  fotos; en teléfono, carrusel con contador. **Fase: F y F3 (el visor de la página de fotos). De forma.**
- (6) **reservar y pagar:** elegir una fecha de las que da `GET /servicios/{id}/disponibilidad`, confirmar (`POST /reservas/`) e
  ir a la pasarela (`checkout_url` de `POST /reservas/{id}/pagos`); sin sesión, aparece el inicio de sesión y después vuelve a la
  reserva. **Fase: C (servicios), F (la fecha), G (confirmar y pagar) y H (el inicio de sesión que vuelve a la reserva).**
- (7) **mis reservas:** `GET /reservas/mias`, con los cuatro estados de la API, y pagar una pendiente desde ahí. **Fase: I.**
- (8) **cuenta:** el perfil muestra los datos de `GET /usuarios/mi-perfil`; la verificación permite pedir otro enlace
  (`POST /usuarios/reenviar-verificacion`); los errores se pintan junto a su formulario. **Fase: I (perfil), H (el reenvío y los
  errores del inicio de sesión y de la verificación) y G, I, J, K y L (los errores de sus pantallas).**
- (9) **administración:** crear y editar un paquete contra `develop` sin 422; el listado de reservas (`GET /reservas/`) con sus
  filtros; las cuentas por estado (`GET /reservas/por-estado`) en el panel; el tablero, el formulario de usuario y la auditoría,
  rediseñados. **Fase: J (panel y listado), K (paquete) y L (tablero, usuario y auditoría).**
- (10) **nada muerto:** ningún control lleva a algo que la API no hace, salvo la recuperación de contraseña y la política de
  datos. **Fase: E (el menú, "Reservas" y "Mapa"), G ("Reservar"), J ("Ajustes" y "Opciones adicionales") y L (la lupa).**
- (11) **sistema de diseño:** la paleta y las fuentes de "Arrozal", el criterio (1) de `(backlog FE-12)` (cero valores escritos a
  mano en `lib/screens/` y `lib/widgets/`) y cuatro estados en cada pantalla con datos. **Fase: E a L, cada una en lo suyo.**
- (12) **compuerta y pruebas:** `dart tool/check.dart` da `COMPUERTA: PASS`; pruebas unitarias de los ViewModels nuevos, y de
  pantalla en reservar, pagar, el inicio de sesión al reservar y la sesión vencida (`AGENTS.md` §6). **Fase: todas; reservar y
  pagar en G; el inicio de sesión al reservar y la sesión vencida en H.**
- (13) **mirado:** cada pantalla, a 375 px y a 1280 px, por la sesión Mentor y por David; la primera fase de pantallas lleva
  parada visual. **Fase: paradas tras E, tras E2, tras F, tras F3 y tras F4; lo demás, al terminar L ("Revisión visual"). Ningún agente lo cumple.**

**Lo que el plan cubre a medias o no puede demostrar:**
- **(9), "contra `develop` sin 422":** el plan lo demuestra con pruebas del cuerpo que se envía; contra `develop` lo prueba David
  a mano (revisión final).
- **(5), "carrusel con menos":** la adenda (punto 6) pide "otra composición digna con una a cuatro". Los dos textos no dicen lo
  mismo; el criterio es de forma y la fase F lo trata como encargo: si no es un carrusel, lo declara.
- **(6), "ir a la pasarela":** el criterio no dice cómo se vuelve. Se aplica la propuesta de la adenda (ADR-0006), sin confirmar.
- **(6), pagar en dos toques:** lo decidió David (26 dic, 10:02) con una reserva: "no se si choque con el backend, al conectar
  verificamos". Lo medido en la segunda adenda dice que no choca (pedir el pago otra vez devuelve el mismo intento, con 200;
  `payment_service.py` no se leyó entero). Se comprueba en la revisión final.
- **(9), el tablero de usuarios por páginas y con búsqueda** (nota de la fila de las 10:42, BE-97): el plan lo demuestra con
  pruebas de lo que el ViewModel pide a la API. Contra `develop` lo mira David, y pide que BE-97 esté desplegada (aviso 16 de
  "Lo que David confirma al aprobar").
- **(1), con sesión abierta al arrancar:** el criterio solo habla de "sin sesión". Se aplica la propuesta de la adenda, sin
  confirmar.
- **(13):** con el cliente y el backend locales, la sesión Mentor no puede mirar pantallas con datos (`docs/CONTEXT.md` §6). En las
  cinco paradas mira David; la sesión Mentor, lo que no pide datos y, tras el merge, el cliente desplegado.
- **(1), tras la fase F2:** el criterio dice "una portada con el catálogo". Con la portada al 84 % del alto y la franja de
  400 px, el primer paquete queda a pantalla y media de desplazamiento; David lo aceptó (segunda adenda, punto 12 C), y
  "Experiencias" sigue en la barra.
- **(11), tras la fase F2:** el criterio pide "la paleta y las fuentes de 'Arrozal'". Lo que David decidió en la parada de
  F (punto 12 A) añade un velo negro que no está en esa paleta, textos en mayúsculas sostenidas y tamaños de letra fuera
  de la escala. Manda su decisión; los valores van al tema, una vez, y la skill la pone al día él (Residual 13).
- **Lo que las fases F2 y F3 añaden y ningún criterio de la fila nombra:** la franja de fotos y el pie con los datos de
  contacto (F2); y el visor con su dirección, "qué incluye" y que abrir una página por su dirección no repita peticiones
  (F3). Salen de la parada visual de F y de lo que David decidió al leer el retoque (punto 12 A, B y D), y se comprueban
  con el criterio de cada fase. Lo mismo los dos mínimos que gana la G (punto 12 D.3).
- **Lo que la fase F4 añade y ningún criterio de la fila nombra:** el logo en una pieza con "Ecotur" dentro, el pie
  ordenado, la separación bajo la portada y el enlace "Más información". Salen de la parada visual de F2 y F3 (punto
  12 G) y se comprueban con el criterio de la fase. Lo mismo el mínimo 7 de H (el inicio de sesión es un diálogo solo)
  y, en G, el correo del diálogo "Más información" como enlace.
- **(11), tras la fase F4:** el verde de la palabra del logo no es de la paleta "Arrozal" y da 3,9:1 sobre blanco
  (cuenta del redactor). Manda la decisión de David (punto 12 G.1); el valor va al tema, una vez (Residual 31).

## Lo que David confirma al aprobar

**Tres ADR, escritos como propuesta** (`docs/adr/`; se pueden borrar si no se aceptan):
1. **ADR-0004, una sola sesión.** Se aparta de la propuesta de la adenda (pasar la instancia por constructor a todo): usa una
   instancia compartida, `SessionService.shared`, que cada clase sigue aceptando por constructor. Razón: la otra forma cambia el
   constructor de 5 servicios y 12 pantallas en una fase, antes de rediseñar ninguna.
2. **ADR-0005, direcciones con `go_router`** (`docs/adr/0005-direcciones-con-go-router.md`, reescrito). La decisión es tuya
   (10:02); el ADR dice cómo se usa, y hay tres cosas que conviene que conozcas. La versión es la 17.5.0: la 18 pide Dart 3.12 y
   Flutter 3.44, y Flutter está fijado en 3.38.9. Lo que se abre encima de una página (el inicio de sesión, un formulario desde su
   tablero) no cambia la barra de direcciones. Y `AGENTS.md` §2 sigue diciendo "navegación con `Navigator`": esa línea queda
   vieja y la cambias tú en un PR (Residual 10).
3. **ADR-0006, el pago.** `url_launcher`, pestaña nueva, "Estamos confirmando tu pago". Su punto 3 ya dice dos toques.

**Dos propuestas de la primera adenda que el plan aplica:**
4. Con sesión abierta al arrancar: un turista ve la portada con su cuenta en la barra; un administrador, su panel.
5. Volver de la pasarela: pestaña nueva, la aplicación se queda en la reserva y lee su estado de `GET /reservas/mias`.

**Dos propuestas de la segunda adenda (punto 7) que el plan NO aplica mientras no las confirmes:**
6. **El filtro por rol en el tablero de usuarios.** La API lo ofrece (`role`) y la historia HU-11 lo pide (fila FE-10). **Si
   dices que sí, la fase L cambia así, y nada más del plan:** el tablero de usuarios gana un selector de rol; "Todos" no envía
   `role` (vacío responde 422) y un rol lo envía a los dos listados, con `offset` otra vez en 0; `UserService` gana ese
   parámetro; dos pruebas más del ViewModel (con "Todos" no pasa `role`; con un rol lo pasa y vuelve a la primera página); y en
   el criterio, `grep -cE "['\"]role['\"]" lib/services/user_service.dart` pasa de 0 a 1 o más. Dos cosas que decides con ello:
   a un administrador que no es superadministrador el filtro no le sirve (solo recibe turistas, y con `role=admin`, `[]`), así
   que propongo ofrecerlo solo a un superadministrador; y el punto 7 dice "un solo rol" sin listar los valores: serían los que
   la API ya devuelve en `role` y `labels.dart` traduce (`superadmin`, `admin` y `tourist`). Si dices que no, L queda como está
   escrita y el filtro sigue en la fila FE-10.
7. **No ofrecer "Crear usuario" a quien no puede crear.** Hoy un administrador que no es superadministrador ve el botón naranja
   y, al pulsarlo, el aviso "Solo un superadministrador puede crear cuentas" (visto en el cliente desplegado, 26 dic, 10:36).
   **Si dices que sí, la fase L cambia así, y nada más del plan:** el tablero de usuarios pinta "Crear usuario" solo a un
   superadministrador (su ViewModel recibe la sesión por constructor y lee el rol, como ya hace `AdminUserFormViewModel`); a un
   administrador ese tablero le queda sin botón naranja; el aviso se queda para quien abra `/admin/usuarios/nuevo` por su
   dirección, que es lo que dice el punto 2 del ADR-0003 (no hace falta otro ADR); dos pruebas más del ViewModel (a un
   superadministrador se le ofrece; a un administrador, no); y en la revisión visual, la fila "Formulario de usuario" pasa a
   decir "abierto por su dirección". Si dices que no, L queda como está escrita.

**Seis lecturas del redactor:**
8. **Los 11 avisos flotantes se van todos,** también los de éxito: el resultado de una acción se pinta en la página. La adenda
   habla de errores; el plan lo extiende por coherencia (un solo modo de avisar).
9. **Dos paradas visuales** (tras E y tras F) en lugar de una: la portada fija el marco, y el detalle es la pantalla que más
   señalaste; así la dirección se aprueba sobre menos trabajo hecho. La segunda adenda las da por en pie.
10. **"Opciones adicionales" pasa a "Mi cuenta"** (propuesta de la adenda) y **"V 0.2.0" se va del panel:** es un número escrito
    a mano que nadie actualiza.
11. **`git rm` de estas rutas:** `lib/screens/splash_screen.dart` (D); `lib/widgets/common/custom_bottom_nav_bar.dart` (E);
    `lib/widgets/catalog/availability_label.dart` (F); `assets/images/prado_splash.jpeg` (H);
    `lib/widgets/admin/admin_bottom_nav_bar.dart`, `lib/widgets/common/app_nav_bar.dart` y `lib/utils/ui_helpers.dart` (L).
12. **La foto de la portada** es `portada-01.jpg` (1600×1067, de `C:\projects\ecotur-fotos`), a sangre y con el velo del tema.
13. **BE-97, dos lecturas.** Las cuentas se piden de 20 en 20, como las reservas (fases I y J): es el tamaño que la API usa si
    no se le dice otro. Y tras una acción correcta (activar, desactivar, eliminar o recuperar) el tablero de usuarios vuelve a
    pedir la primera página con la búsqueda puesta: lo que se había traído con "Ver más" se vuelve a pedir. Es lo más simple
    que deja el tablero igual a lo que dice la API; mover la tarjeta en memoria obliga a adivinar dónde cae en una lista cuyo
    orden el punto 7 no dice.

**Una pregunta de contrato sobre BE-97 (no bloquea la aprobación):**
14. **Qué responde la API cuando `offset` llega justo al final.** El punto 7 dice "si llegan menos de `limit`, no hay más" y
    que hay 422 "si la página está fuera de rango", sin decir qué rango. Si las cuentas son justo 20 (o 40), la página llega
    llena, el tablero ofrece "Ver más" y pide `offset` 20: el plan no sabe si llega `[]` o un 422. L está escrita para los dos
    (con `[]`, "Ver más" se retira; con un error, lo cargado se queda y el mensaje sale junto al botón), pero con un 422 la
    persona leería un error donde solo se acabó la lista. Si me dices cuál es, L lo fija.

**Dos avisos:**
15. **Pagar en dos toques** se comprueba contra el backend al conectar, como dijiste (revisión final, fila "Confirmar y pagar").
16. **El tablero de usuarios de este plan pide que BE-97 esté desplegada** (segunda adenda, punto 7). No se leyó qué hace una
    API sin BE-97 con `limit`, `offset` y `search`: si los ignora y devuelve la lista entera, "Ver más" repetiría cuentas.
    Conviene que la API de `develop` sirva BE-97 antes de mezclar este ítem.

**Cuarta y quinta revisión (28 dic): las fases F2 y F3, tras la parada visual de F** (segunda adenda de la verificación,
punto 12, apartados A a D). El retoque que la cuarta revisión traía en una fase son ahora dos: F2, la portada y el marco;
F3, las dos páginas del paquete. Aprobarlas es confirmar el punto 18. El 17 ya lo decidiste; lo del 19 no entra en
ninguna fase mientras no lo digas.

17. **Ya decidido por ti: las fases lo aplican y no lo vuelven a preguntar.**
    - **En la parada de F (punto 12 A y C):**
      - **A.1, la portada entera:** foto nueva y nítida, velo negro parejo al 54 % (si no te convence al verlo, el 40 %),
        "VIVE TU TERRITORIO" y "CONOCE TU PAÍS" centrados, sin botón, y aparición de abajo hacia arriba. F2, mínimo 1.
      - **A.2, la franja de fotos** bajo la portada, con "DISFRUTA NUEVAS EXPERIENCIAS" y "QUE ASOPRADO TIENE PARA TI", sin
        botón y con las fotos de los paquetes. F2, mínimo 2.
      - **A.4, el pie centrado** y con los cinco datos de ASOPRADO. F2, mínimo 3.
      - **A.5, "Ecotur ASOPRADO"** dentro de la placa del logo. F2, mínimo 4.
      - **A.3, la flecha de volver** en el detalle y en la página de fotos. F3, mínimo 1.
      - **A.6, fuera el rótulo "5 fotos".** F3, mínimo 2.
      - **A.7, el visor de fondo oscuro.** F3, mínimo 3.
      - **A.8, "qué incluye"** con un marcador en el cliente. F3, mínimo 4.
      - **A.9 y A.10, fuera de las dos fases:** los festivos son del backend; los nombres y los textos de los seis
        paquetes son contenido, fuera del repositorio, y las fotos de archivo no llevan rótulo.
      - **C, el primer paquete queda a pantalla y media:** aceptado. Por eso la fase H gana una frase: el aviso de la
        sesión terminada va arriba, donde se ve sin bajar.
      - **`git rm assets/images/portada-01.jpg`** (F2) se suma a las rutas del punto 11: la foto que la sustituye la
        aprobaste a las 10:09.
    - **Al leer el retoque (punto 12 D, 11:23 y 11:28: "acepto todo como esta excepto por lo siguiente"):**
      - **D.1, el visor de fotos tiene dirección propia** ("el visor ha de tener direccion propia y refrescar debe
        llevar a el"): recargar con el visor abierto lo vuelve a abrir, en la misma foto. Deja sin efecto la lectura (f)
        de la cuarta revisión. F3, mínimo 3.
      - **D.2, "qué incluye" va debajo de la franja de datos y antes de "Sobre esta experiencia".** F3, mínimo 4.
      - **D.4, las peticiones repetidas se arreglan** ("decido que se arregle eso de los multiples llamados a la api tal
        y como sugieres"): abrir por su dirección un paquete, su página de fotos o el visor no repite la petición del
        catálogo ni la de disponibilidad. F3, mínimo 5.
      - **D.3, aceptado como lo llevó la sesión:**
        - **las lecturas (a) a (e) y (g) a (j) de la cuarta revisión:** (a) el título en negrita, 700; (b) la foto
          pequeña, solo donde no se estira; (c) el velo de la franja, al 54 %; (d) la franja guarda su sitio mientras
          carga; (e) la franja enseña todos los paquetes; (g) la flecha sustituye a "Volver al paquete" y lleva a la
          página madre; (h) los bordes de `Incluye:`; (i) los datos del pie, texto que se copia; y (j) el "Ecotur
          ASOPRADO" suelto del pie se va. Están escritas dentro de los mínimos de F2 y de F3;
        - **lo que la sesión Mentor propuso en el punto 12 B,** como las fases lo aplican: de dónde sale "qué incluye"
          (B.1; con tu condición: si no te gusta cómo se ve, etiquetas fijas en el código, que sería otro retoque); las
          dos fotos (B.2); las medidas de FR Hotel (B.3); la franja (B.4); las teclas y el dedo en el visor (B.5); y el
          contraste medido sobre la foto nueva, con el 54 % y con el 40 % (B.6);
        - **el calendario** sigue empezando en domingo y sin marcar hoy, y **"Experiencias" en el detalle** sigue
          llevando a la portada;
        - **los días del calendario de menos de 48 px, por debajo de 368 px de ancho, se arreglan en la fase G;**
        - **el correo y los celulares del pie pasan a ser enlaces en la fase G,** cuando entre `url_launcher`;
        - **no hay foto de portada vertical para teléfono por ahora;** si en la parada se ve mal, la hace la sesión;
        - **un ADR corto para "qué incluye", después de la parada,** cuando confirmes que se queda con leerlo de la
          descripción.
      - **D.5, sobre la skill `design-system`:** "esta por encima de la skill mi criterio; si me gusta como se ve, se
        queda". Ponerla al día sigue siendo tuyo (Residual 13).
18. **Propuesto por el redactor: lo confirmas al aprobar F2 y F3.** El apartado D dice qué quieres; esto es cómo, y en
    cada una va lo que cuesta.
    - **(k) La dirección del visor es `/paquetes/<id>/fotos/<n>`,** y `n` es el número que enseña el contador (la
      primera foto es la 1). Sigue la forma de las otras dos direcciones del paquete; a cambio, el visor es una página
      más encima de la de fotos.
    - **(l) Un número de foto que no existe se dice, con el camino a la página de fotos;** no se redirige solo. Es lo
      que ya hace un paquete que no existe (`/paquetes/999999`). Cuesta un estado más que pintar, y un texto nuevo que
      verás en el handoff.
    - **(m) Cada foto vista queda en el historial del navegador:** "atrás" vuelve a la foto anterior; "Cerrar" y Escape
      salen de una vez. Es navegar como en el resto del cliente. **La otra forma,** que "atrás" salga del visor de una
      vez, es una línea más (`Router.neglect`) y una nota en un ADR, porque el ADR-0005 dice que esa llamada "no se
      hace". Si la prefieres, dilo: la fase F3 dice qué cambia.
    - **(n) Se comparte la petición que está en curso, sin guardar ninguna respuesta, y solo entre las cuatro páginas
      públicas** (la portada, el paquete, sus fotos y el visor). Va en F3, que es la que crea la cuarta página. Es el
      cambio más chico: un parámetro en `CatalogService` y una línea en la tabla de rutas. La administración no cambia.
    - **(o) Lo que (n) no arregla:** "atrás" o "adelante" del navegador hacia una página que ya se había cerrado vuelve
      a pedir el catálogo, una vez. Arreglarlo es guardar el catálogo en memoria un rato, con el riesgo de enseñar uno
      viejo después de que un administrador cambie un paquete. El redactor recomienda aceptarlo.
    - **(p) Un ADR corto para (n),** antes de ejecutar F3 o junto al de "qué incluye": el servicio pasa a recordar una
      petición mientras dura, y la tabla crea un servicio que el punto 11 del ADR-0005 no preveía. El redactor no lo
      escribió, porque este encargo solo le dejaba escribir en `docs/deuda/FE-29/`.
    - **(q) En la fase G, los enlaces del pie:** son enlace las dos direcciones de correo (la de "Correo electrónico"
      y la de "Quejas y reclamos"; dijiste "el correo") y cada uno de los dos celulares, sin prefijo de país, que no
      diste. Para cumplir las capas (`AGENTS.md` §3), el pie no abre nada por su cuenta: lo pide a `ShellViewModel`, y
      este al servicio que abre direcciones. Son 4 archivos más en G.
    - **(r) En la fase G, los días del calendario:** de 336 a 367 px de ancho, el bloque de las fechas cede margen y
      cada día mide 48 px. No cuesta archivos.
19. **Por decidir. Nada de esto entra en una fase mientras no lo digas:**
    - **El calendario por debajo de 336 px de ancho** (un teléfono de 320 px). Siete días de 48 px son 336 px: no caben
      en la ventana. La fase G los deja de borde a borde (45,7 px cada uno a 320 px) y lo declara. Si quieres otra cosa
      ahí (que el calendario se desplace de lado, por ejemplo), dilo.
    - **Si la fase G se queda con sus dos mínimos nuevos o si van a una fase propia.** Con ellos G pasa de 20-23
      archivos a 24-28, y el tope es 25 (ADR-0001). Tal como queda escrita, si llega a 25 se detiene antes de los
      enlaces del pie, que saldrían a un commit propio después de G. La otra forma es decidirlo ya: una fase corta tras
      G, con el calendario y los enlaces.
    - **Lo que la auditoría de F dejó para la parada y el apartado D no nombra:** si `_PinnedInColumn` (la tarjeta de
      reserva que se queda a la vista, y que con los textos de hoy nunca llega a actuar) se queda o se quita; "$85.000"
      con "Para 4 personas" debajo; la tabla de textos nuevos de `handoff-F.md`; y si la tarjeta del catálogo debe
      saltarse el párrafo `Incluye:` cuando la descripción es tan corta que asoma en sus renglones
      (`lib/widgets/catalog/tourist_card.dart:235-241`). El apartado D dice "acepto todo como esta", pero no recoge qué
      te recomendó la sesión en estos cuatro: el redactor no los da por decididos. F2 y F3 no los tocan.
    - **Si la página de confirmar la reserva, que nace en G, entra en lo que decidiste sobre las peticiones.** Será
      otra hija del paquete (`/paquetes/<id>/reservar`); abierta por su dirección, repetiría la petición del catálogo si
      la pide y no recibe el servicio que F3 deja en la tabla. El punto 12 D.4 nombra el paquete, sus fotos y el visor.
      Si dices que sí, es un renglón en el mínimo 2 de G (Residual 26).
20. **Cuatro avisos.**
    - **Lo que decidiste en el punto 12 A se aparta de la skill `design-system` y de la primera adenda en cuatro cosas:**
      mayúsculas sostenidas con las letras separadas (skill, línea 58 y regla 9; primera adenda, "lo que no se toma de
      ellas", `verificacion.md:535-536`); un velo negro que no está en la paleta "Arrozal" (skill, línea 54); tres tamaños
      de letra fuera de la escala (regla 6); y movimiento que no explica un cambio de estado (regla 10). Manda tu
      decisión (D.5); la skill la pones al día tú, en un PR (Residual 13).
    - **Para la parada hacen falta los textos nuevos cargados en tu backend local** (`actualizar_textos.py`, fuera del
      repositorio): sin el párrafo `Incluye:`, ningún paquete enseña "Qué incluye".
    - **En la web, "reducir movimiento" no detiene nada** (Flutter web no lee esa preferencia; lo aceptaste en la enmienda
      6): ahí la franja se detiene con el puntero o con su control.
    - **F2 no para:** `/implementar-item` sigue de F2 a F3 y se detiene tras F3. Lo que F2 cambia (la portada, la
      franja, el pie y la placa) lo miras entonces, con lo de F3. F3 no construye sobre la portada ni sobre el pie.

**Sexta revisión (28 dic): la fase F4, tras la parada visual de F2 y F3** (segunda adenda de la verificación, punto 12,
apartado G, entero). David miró la portada, la franja y el pie en su navegador, a 2560 px, y la sesión Mentor le
llevó una maqueta del logo, de la barra, del pie y de la separación. Aprobar la fase es confirmar el punto 22. El 21 ya
lo decidiste; del 23, solo el primer renglón condiciona F4.

21. **Ya decidido por ti: las fases lo aplican y no lo vuelven a preguntar.**
    - **G.1, el logo es una sola pieza que se lee "Ecotur ASOPRADO"** ("un logo entero, compuesto por lo que el logo
      ya trae y justo arriba un texto ecotur"; "sobre el logo, nos vamos con A"): el logo de ASOPRADO entero, sin
      tocar, y "Ecotur" dentro, en el hueco blanco sobre "SOPRADO", en Bricolage Grotesque 800 y en el verde del
      campo del logo. Sustituye al "Ecotur ASOPRADO" que F2 puso al lado. Cuentas con el permiso de ASOPRADO. F4,
      mínimo 1.
    - **G.2, en teléfono la barra gana alto** para que "Ecotur" se lea ("prefiero que se le de mas altura en la
      barra"). F4, mínimo 2. Cuánto, el punto no lo dice (punto 23).
    - **G.3, el pie, ordenado** ("así tal cual como tú lo propones estoy de acuerdo"): de izquierda a derecha, la
      placa con el logo nuevo; el contacto sin rótulos (los dos celulares en un renglón, la dirección y el correo); y
      "Atención" (el horario) y "Quejas y reclamos" (su correo); debajo, pequeña y centrada, la frase. Los cinco
      datos, letra a letra. F4, mínimo 3.
    - **G.4, 48 px entre la portada y la franja,** del color de la página, "para probar". F4, mínimo 4.
    - **G.5, el inicio de sesión es un diálogo solo** ("ok, dialogo solo"): con el logo nuevo; se cierra con una equis
      a la vista, con Escape y pulsando fuera, y deja a la persona donde estaba; sin foto, ni carrusel, ni el nombre
      sobre una imagen. Fase H, mínimo 7.
    - **G.6, lo demás de F2 y F3, dado por bueno:** "qué incluye" leído de la descripción (ADR-0009), la flecha de
      volver, la página de fotos y el visor (también sin flechas en teléfono), el velo de la portada al 54 % y la
      ruta gastronómica del arroz. Ninguna fase lo vuelve a tocar.
    - **G.7, "Más información"** ("que más información entre y de acuerdo con lo que propones para el enlace y el
      subrayado"): un enlace subrayado tras la última etiqueta de "Qué incluye", solo donde hay bloque; abre un
      diálogo titulado "Más información", que dice "¿Quieres saber más sobre este paquete? Escríbenos a
      asoprado2008@yahoo.es y te responderemos." y tiene un botón "Cerrar"; el correo es el dato del pie, escrito
      una vez. F4, mínimo 5. El correo pasa a ser enlace con los del pie: fase G, mínimo 8.
    - **G.8, la franja se queda como está:** se detiene con el puntero encima ("que el carrousel se quede así").
      Ninguna fase la toca.
    - **G.9, a Residuales** lo que las auditorías dejaron para la parada y no señalaste: la tarjeta de reserva que se
      queda a la vista y empieza 36 px más abajo; el precio con "Para N personas" debajo; el párrafo `Incluye:` en la
      tarjeta del catálogo; y la franja con la letra del sistema al doble (Residuales 27 a 30). **Y el pie nuevo no
      desborda con la letra del sistema al doble.** F4, mínimo 3.
    - **Con ello, del punto 19 ya no queda nada por decidir:** el calendario a 320 px, los dos mínimos de G y la
      página de confirmar la reserva los cerró la Enmienda 7; lo que la auditoría de F dejó para la parada, el G.9.
22. **Propuesto por el redactor: lo confirmas al aprobar F4.** El apartado G dice qué quieres; esto es cómo, y en cada
    una va lo que cuesta.
    - **(s) El logo se compone en el código, no con un archivo nuevo.** `AppLogo` pinta el archivo de ASOPRADO, que no
      cambia, y la palabra "Ecotur" encima, como texto, en su sitio. Así la palabra sale de la fuente del
      repositorio y del tema, se ve nítida a cualquier tamaño y densidad, y nadie tiene que fabricar ni mantener una
      imagen. Cuesta que su sitio son tres fracciones medidas sobre una maqueta, que ningún agente ve: se juzga en la
      parada. Un archivo nuevo sería idéntico a la maqueta, pero deja la palabra hecha píxeles, pide rehacerlo en
      cada cambio y que la sesión Mentor lo deje en el repositorio antes de la fase.
    - **(t) En teléfono, el logo a 64 px de alto y la barra a 88 px: los de escritorio.** El punto 12 G.2 da la
      cuenta (a 64 px la "E" mide 11,9 px; a 44, 8,2; a 32, 6,0) y no elige. De las tres, solo la de 64 pide más barra
      (un logo de 44 cabe en los 64 px de hoy), y "prefiero que se le de mas altura" la señala. Queda una sola barra
      para todos los anchos, y dos constantes menos. Cuesta 24 px de alto en el teléfono.
    - **(u) El logo del pie, también a 64 px** (hoy 40). El punto 12 G.3 no da su tamaño; a 40 px la "E" mediría
      7,5 px, menos que los 8,2 que no te bastaron en la barra.
    - **(v) El pie en teléfono, apilado en el mismo orden:** la placa, el contacto, "Atención" y "Quejas y
      reclamos", y la frase. El punto 12 G.3 describe el pie "de izquierda a derecha", que es el de escritorio; a
      375 px las tres columnas no caben. La alineación en teléfono la compone el ejecutor y la declara.
    - **(w) La banda de 48 px va con la franja:** se pinta cuando se pinta la franja o su marcador de carga. Sin
      franja (la API apagada, sin paquetes o sin fotos) no hay banda: el catálogo ya trae 48 px sobre su título, y
      con las dos serían 96. No añade ningún valor al tema: 48 px ya es `AppSpacing.section`.
    - **(x) El correo se queda escrito en el pie** (`lib/widgets/common/app_footer.dart`), en una constante pública
      que el diálogo lee. Es el cambio más chico que lo deja escrito una vez. La otra forma, un archivo de datos de
      contacto en `lib/utils/`, es más limpia y mueve una línea de la "Verificación final" (la de los datos del pie).
    - **(y) El enlace subrayado pasa a ser un componente común.** Hoy es privado de la casilla de datos del registro
      (`_InlineLink`, `lib/widgets/auth/consent_checkbox.dart:111-145`); F4 lo saca a
      `lib/widgets/common/app_link.dart`, sin cambiarle el aspecto, y lo usan la casilla y "Más información". En G
      lo usan los enlaces del pie. Cuesta tocar la casilla; su cadena no cambia.
    - **(z) F4 no añade pruebas** (`AGENTS.md` §6: solo cambia el aspecto, y un diálogo con un texto y un botón no
      tiene lógica). Que el pie no desborda con la letra al doble lo demuestra una tabla del handoff, medida fuera
      del repositorio, que el auditor repite. Cuesta que ninguna prueba del repositorio lo guarda. Si prefieres una
      prueba del pie, dilo: es un archivo más, y roza la regla de no probar que algo "no lanza".
    - **(aa) Dos valores nuevos en el tema y uno que sale:** el verde de la palabra (un color con nombre por uso; no
      es de la paleta "Arrozal") y su letra (Bricolage Grotesque 800, a la medida del archivo del logo); sale
      `AppTextStyles.brandCompact`, que solo usaba el nombre bajo el logo.
    - **(ab) En la fase G, el correo del diálogo se abre por el mismo camino que los del pie:** lo pide al
      `ShellViewModel` del marco, a través de `AppShell`, que ya enmarca el bloque "Qué incluye". No suma archivos a
      G ni le da el servicio a `DetailsViewModel`. La otra forma (dárselo) son dos archivos más, y con ellos los
      enlaces ya no caben en G.
    - **(ac) En la fase H, la equis lleva `Key('login_close')`** y la prueba de pantalla del inicio de sesión al
      reservar gana un caso: cerrar deja el detalle debajo y no abre la confirmación.
    - **(ad) F4 es una fase, con su parada al final,** y va antes de G: `progress.json` pasa a apuntar a ella.
23. **Por decidir.**
    - **Cuánto crece la barra en teléfono** (punto 12 G.2). Es lo único que condiciona F4. La fase está escrita con la
      propuesta (t), 64 px de logo y 88 de barra; si quieres otro número, son dos constantes, y lo dices al aprobar
      o en la parada.
    - **La prueba 2 de `test/ui_render_test.dart`,** que la auditoría de F2 dejó a tu decisión (su primer hallazgo) y
      el punto 12 G no recoge. Hoy encuentra el mensaje del catálogo vacío porque asoman 32 px de su caja en la
      ventana de 800 × 600 de las pruebas; con la barra de 88 px asomarán 8 (cuenta del redactor, sin medir). F4 no
      edita la prueba: si deja de pasar, se detiene y lo dice. Decides: dejarlo así, o que la fase H, que ya edita
      ese archivo, le dé una ventana más alta. El redactor recomienda lo segundo.
    - **Cómo es el inicio de sesión en un teléfono** (punto 12 G.5). Dices "diálogo solo"; el mínimo 1 de H deja el
      teléfono al ejecutor ("lo que el ejecutor resuelva"), y a 375 px casi no queda "fuera" donde pulsar. H queda
      escrita así: en teléfono lo compone el ejecutor, siempre con la equis a la vista y sin foto. Si quieres otra
      cosa, dilo antes de H.
24. **Cinco avisos.**
    - **Las medidas del logo son de una maqueta** que la sesión Mentor compuso fuera del repositorio (punto 12 G.1):
      no salen del código ni de una pantalla. El redactor midió el archivo del logo (920 × 525 px) y la fuente: el
      hueco donde va la palabra está en blanco, la "E" mide los 98 px que dice la maqueta, y el azul de "ASOPRADO"
      acaba en el 95,7 % del ancho, no en el 96,1 % (4 px del archivo; medio píxel con el logo a 64 px). El handoff de F4
      trae dónde queda la palabra de verdad.
    - **El verde de "Ecotur" sobre blanco da 3,9:1** (cuenta del redactor con el `#009614` de la maqueta), por debajo
      del 4,5:1 de la skill. Es la palabra de un logotipo, y el color lo elegiste tú; se anota (Residual 31).
    - **La primera vista cambia.** A 1280 × 800 la franja ya no asoma: asoman 40 px de la banda. El título del
      catálogo pasa de 1,51 a 1,57 ventanas en escritorio y de 1,43 a 1,54 en un teléfono de 375 × 667 (cuenta sobre
      las medidas de `handoff-F2.md`). Aceptaste "pantalla y media" (punto 12 C).
    - **Ningún agente ve la pantalla,** y esta fase es casi toda aspecto: por eso para.
    - **`progress.json`:** entra `Fase_F4`, pendiente, y `current_target` pasa a ella. `last_handoff` no se toca (es
      de quien ejecuta una fase) y sigue diciendo que el objetivo era la fase G.

## Contrato de la API
Transcrito del punto 5 de la adenda, de las filas FE-13, FE-18 y FE-21, del punto 4 de la segunda adenda (los seis datos que el
primer plan daba por faltantes; leídos en el backend local el 26 dic) y de su punto 7 (BE-97: los dos listados de cuentas).
Fechas `AAAA-MM-DD`; horas en UTC, que el cliente muestra en hora local. El cliente HTTP ya entrega `message`, `statusCode` y,
en un 422, `field` (`api_client.dart:191-241`).

| Ruta | Envía | Responde |
|---|---|---|
| `GET /servicios/` (pública) | — | lista de `id`, `name`, `description`, `category`, `base_price`, `party_size`, `is_available`, `availability_mode` (`always` o `date_ranges`), `availability_windows` (`start_date`, `end_date`), `min_lead_days`, `images` (`id`, `image_url`, `is_primary`). `is_available` es la marca de paquete activo: aquí vale siempre `true` |
| `GET /servicios/{id}/disponibilidad` (pública) | `date_from` y `date_to`, los dos obligatorios | lista de fechas reservables; `[]` si no hay ninguna ("Próximamente"). El rango no tiene tope: los días más allá de hoy más 365 se dejan fuera, sin rechazar. Un rango al revés, 422 |
| `POST /reservas/` (turista) | `service_id`, `reservation_date` | 201: `id`, `service_id`, `cedula`, `reservation_date`, `status`, `total_amount`, `party_size_snapshot`, `expires_at`. 400 y 422: corregir lo enviado. 409: el estado no lo permite ahora; el texto no promete cuándo |
| `POST /reservas/{id}/pagos` (turista) | — | 201 o 200, el mismo cuerpo y el mismo trato: `reference`, `status`, `amount`, `expires_at`, `checkout_url`. `status` es `pending`, `approved`, `declined`, `voided` o `error`, y el cliente no lo lee. Una reserva tiene como mucho un intento sin resultado: pedirlo otra vez devuelve el mismo, con 200. 409: ya no se puede pagar. 404: no es suya |
| `GET /reservas/mias` (turista) | `group` (`upcoming`, `past`, `cancelled`, `expired`; sin él, `upcoming`), `limit` (20; de 1 a 100), `offset` | lista de `id`, `service_id`, `service_name`, `reservation_date`, `status`, `total_amount`, `party_size_snapshot`, `expires_at`, `created_at`. El estado que llega es el real |
| `GET /reservas/` (administrador) | `cedula`, `service_id`, `status` (`pending`, `confirmed`, `cancelled`, `expired`, o `live`: confirmada, o pendiente dentro de su plazo de pago), `date_from`, `date_to`, `created_from`, `created_to`, `limit`, `offset`; todos opcionales. **Un filtro que no se usa no se envía:** vacío responde 422, y `cedula` vacía responde `[]` | las filas de `mias` más `cedula` y `tourist_deleted_at` |
| `GET /reservas/por-estado` (administrador) | `created_from`, `created_to`, opcionales | `pending`, `confirmed`, `cancelled`, `expired` (cuatro enteros) |
| `POST /usuarios/login` (pública) | lo que el cliente ya envía hoy | lo de hoy. Una cuenta sin verificar: 403, "Debe verificar su cuenta. Revise su correo electrónico.". Una contraseña equivocada: 401 |
| `GET /usuarios/mi-perfil` (con sesión) | — | `cedula`, `email`, `first_name`, `last_name`, `phone`, `id`, `role`, `is_active`, `created_at` |
| `PATCH /usuarios/{cedula}` (con sesión) | los campos que cambian: `email`, `first_name`, `last_name`, `phone` | la cuenta, como `mi-perfil`. Cambiar el propio correo deja sin valor el token en uso (fila FE-01) |
| `DELETE /usuarios/{cedula}` (con sesión) | — | `success`, `message`. Un administrador que elimina su propia cuenta: 403, "Una cuenta administrativa no puede eliminarse a sí misma. Solicítelo a un superadministrador." |
| `GET /usuarios/verificar-email` (pública) | `token` | 200 con `message`, que el cliente muestra (fila FE-16). Un enlace caducado: 400, "El enlace de verificación ha expirado. Por favor solicite uno nuevo."; uno roto, 400 con otro texto |
| `POST /usuarios/reenviar-verificacion` (pública) | `email` | siempre 200: `success`, `message`, el mismo en todos los casos. 422 con `{"detalle": [...]}` si no es un correo |
| `GET /usuarios/` y `GET /usuarios/admin/eliminados` (administrador; BE-97) | `search` (un fragmento del nombre completo o del correo, sin mirar mayúsculas ni acentos; hasta 150 caracteres; vacío no filtra), `role` (un solo rol; "todos los roles" es no enviarlo: `role=` vacío responde 422), `limit` (20 si no se envía; 100 como mucho) y `offset`; todos opcionales y combinables | la lista de cuentas, como hoy: `cedula`, `email`, `first_name`, `last_name`, `phone`, `id`, `role`, `is_active`, `created_at`. **No trae el total:** si llegan menos de `limit`, no hay más. La API no filtra por `is_active`. Un administrador no recibe administradores, superadministradores ni su propia cuenta (con `role=admin` recibe 200 y `[]`); un superadministrador recibe todas. 422 si el rol no existe, si `search` pasa de 150 caracteres o si la página está fuera de rango |
| `POST /servicios/` y `PUT /servicios/{id}` (administrador) | además de lo de hoy (`name`, `description`, `category`, `base_price`, `image_urls`; en `PUT`, `is_available`): `party_size` (de 1 a 30) en lugar de `max_capacity`, `availability_mode` (obligatorio al crear), `availability_windows` (al menos una con `date_ranges`, ninguna con `always`; para cambiarlas se envía la lista completa), `min_lead_days` (de 1 a 365; 1 si no se envía) | el paquete; `PUT` añade `reservations_left_outside` (`id`, `cedula`, `reservation_date`, `status`) |
| `PATCH /servicios/{id}/activar` (administrador) | — | puede responder 400 (fila FE-21) |

Las categorías son `agroturismo`, `recreacional`, `metalmecanico` y `otro`; no hay ruta de categorías: las que tienen paquetes
activos se calculan de `GET /servicios/`. Un paquete admite 10 imágenes. Reservar es un paquete y una fecha: las personas las fija
el paquete. La auditoría tiene seis acciones (`CREATE`, `UPDATE`, `SOFT_DELETE`, `RECOVER`, `ACTIVATE` y `DEACTIVATE`), y quien
hizo cada una llega en `performed_by`: su cédula, o el actor del sistema; no llega su nombre (segunda adenda, puntos 2 y 3).

**BE-97: lo que el punto 7 de la segunda adenda añade a la tabla, y lo que no dice.** La búsqueda se vuelve a pedir al
escribir, tras una pausa corta, con `offset` otra vez en 0. El cliente pide hoy los dos listados sin parámetros
(`lib/services/user_service.dart:83` y `:101`): con BE-97 recibiría 20 cuentas y callaría las demás. El punto 7 no dice en qué
orden llegan las cuentas (el cliente las pinta como llegan) ni qué responde un `offset` igual al número de cuentas (pregunta 14
de "Lo que David confirma al aprobar"). Comprobarlo contra `develop` pide que BE-97 esté desplegada.

## Análisis del redactor
**Contrastado en el código.** Los 32 comandos de detección de la verificación dan hoy la cifra que dice (corridos el 26 dic sobre
`f16edca`). Confirmado además: los cuatro servicios crean su `ApiClient()` (`lib/services/*.dart`, líneas 6 a 10) y este lee el
token de `SharedPreferences`; las 21 rutas son `MaterialPageRoute(` sin `settings`; el tema es la función privada `_buildTheme`
(`lib/main.dart:87`); `test/ui_render_test.dart` monta 9 `MaterialApp` sin tema y exige `CustomBottomNavBar` (`:89`). El plan no se
ha ensayado: ninguna pantalla se ha visto.

**Qué se leyó en la revisión del 26 dic.** El contraste no se repitió: `lib/`, `test/` y `web/` no cambian desde `5eaae73`. Se leyó
solo lo que `go_router` obliga a mirar. De las 21 llamadas a `MaterialPageRoute(`, ocho reemplazan la pantalla (`pushReplacement` o
`pushAndRemoveUntil`): la de la bienvenida, que se borra, y siete más (`auth_screen.dart:132`, `verification_screen.dart:60`,
`profile_screen.dart:57`, `admin_kanban_screen.dart:151` y `admin_bottom_nav_bar.dart:35, 49 y 64`). Las pantallas con barra
superior fijan a mano su botón de volver; el tablero lo pinta si hay adónde volver (`admin_kanban_screen.dart:273`). Las 9 pruebas
de `test/ui_render_test.dart` montan una pantalla suelta y ninguna pulsa un control (no hay `tester.tap`): no necesitan un enrutador.

**Qué se leyó para BE-97 (segunda revisión del 26 dic) y qué arrastra.** Solo el tablero de usuarios. `UserService.fetchUsers` y
`fetchDeletedUsers` piden sin parámetros (`user_service.dart:83` y `:101`); `AdminKanbanViewModel` reparte la lista viva por
`isActive` (`admin_kanban_viewmodel.dart:73-76`) y recarga todo tras una acción (`:119` y `:158`); la pantalla pinta
`users.length` como número de cada columna (`admin_kanban_screen.dart:433-440`) y una lupa que solo avisa (`:157-163`). Todo eso
cambia en L y en ninguna otra fase: A a K no tocan esos dos listados. Lo que el ejecutor tiene delante: un "Ver más" que
alimenta dos columnas; ningún total; respuestas de búsquedas que pueden llegar desordenadas; y `MockUserService`, que se
regenera al cambiar la forma de `UserService` (lo usan tres pruebas; solo `test/ui_render_test.dart` llama a los dos listados).
L nombraba 18 archivos (decía "19") y pasa a 20: sigue siendo una fase, con 3 pantallas y margen de 5 archivos (ADR-0001).

**Qué se leyó para el retoque tras la parada de F (cuarta y quinta revisión, 28 dic) y qué arrastra.** La cuarta revisión
(sobre `ee4a40a`) leyó la portada, el pie, la placa del logo, el detalle, la página de fotos y sus pruebas, y escribió el
retoque en una fase de 19 archivos, 22 como mucho. **La quinta (sobre `52f6c37`, con `lib/`, `test/` y `pubspec.yaml` sin
cambiar desde entonces) lo parte en dos** por lo que David decidió al leerla (punto 12 D): el visor con dirección propia
suma una ruta, su pantalla y sus pruebas, y las peticiones compartidas, un servicio y dos archivos de pruebas. **F2,** la
portada y el marco: 1 pantalla y 12 archivos, 14 como mucho. **F3,** las dos páginas del paquete y el visor: 3 pantallas
y 14 archivos, 17 como mucho. Las dos, lejos de 25 (ADR-0001). Para la quinta se midió además cómo se declaran y se leen
las direcciones (`lib/app_router.dart`, `AppRoutes.redirect` y `test/app_router_test.dart`), cómo llega `CatalogService`
a cada pantalla (`lib/main.dart`, la tabla y las tres pantallas) y qué hace `go_router` 17.5.0 con la clave de una
página y con el historial del navegador: las rutas y las líneas están en "Leído para esta fase" de F3. Lo que los
ejecutores tienen delante. En F2: una franja que cambia sola, montada también debajo del detalle (que es ruta hija de
`/`) y, desde H, debajo del inicio de sesión; pruebas de pantalla que esperan con `pumpAndSettle`; y una placa del logo
más ancha en una barra que a 375 px deja 190 px a "Experiencias". En F3: cuatro páginas apiladas cuando el visor se abre
por su dirección, que deben pedir el catálogo una sola vez; un visor que cambia de dirección sin volver a montarse; y la
primera prueba del repositorio que monta la aplicación entera, con el servicio real sobre la red doblada, que nadie ha
ensayado. **La fase G gana dos mínimos** (los días del calendario en teléfonos estrechos y los enlaces del pie) y con
ellos roza el tope de 25 archivos: lleva su regla de parada. El punto 12 A contradice la skill `design-system` en cuatro
reglas: manda David (punto 12 D.5), y la skill queda vieja (Residual 13).

**Qué se leyó para la fase F4 (sexta revisión, 28 dic, sobre `ff9a549`) y qué arrastra.** `lib/`, `test/`, `assets/` y
`pubspec.yaml` no cambian desde el cierre de F3 (`b5b92e1`). Se leyeron el logo, la barra, el pie, el marco, la
portada, el bloque "Qué incluye", el tema y el inicio de sesión, y se midieron el archivo del logo y la palabra con la
fuente del repositorio: las rutas y las líneas están en "Leído para esta fase" de F4. **F4** son 2 pantallas (la
portada y el detalle) y el marco, 9 archivos previstos y 11 como mucho (ADR-0001), y ninguna prueba nueva. Lo que el
ejecutor tiene delante: un logo cuya palabra se coloca con tres fracciones medidas sobre una maqueta que ningún
agente vio; un pie al que el marco le pregunta el alto con un ancho y lo pinta con otro; y una prueba, la 2 de
`test/ui_render_test.dart`, que con la barra más alta pasa por 8 px. **La fase G no gana archivos** con el correo del
diálogo, porque lo abre el marco; **la H gana un mínimo, el 7,** sin archivos nuevos. El punto 12 G.1 mete una palabra
dentro del logo de ASOPRADO y un verde que no es de "Arrozal": manda David, que cuenta con el permiso de ASOPRADO, y
la skill queda más vieja (Residual 31).

**Orden y dependencias.**
- A no toca Dart: es la de menor riesgo y sustituye a la bienvenida, que D quita.
- B antes que D: la función que guarda las direcciones decide con la sesión. C antes que E: la tarjeta necesita `party_size`, el precio con formato y
  la disponibilidad. D antes que E: la portada pasa a ser `/`.
- E crea el marco (`AppShell`) que usan todas las demás; F crea el calendario (`AppCalendar`) que reutiliza K.
- F2 y F3 después de F y antes de G: retocan la portada, el marco, el detalle y la página de fotos, y G construye sobre
  ese detalle. F2 antes que F3: F3 monta la portada debajo de sus páginas en una prueba, y la franja de F2 no debe impedir
  que termine; en lo demás no dependen una de otra (comparten un archivo, `lib/theme/app_colors.dart`). F2 deja el
  catálogo a pantalla y media de la primera vista: por eso el aviso de la sesión terminada, que es de H, va arriba.
- F4 después de F3 y antes de G: rehace la placa del logo y el pie de F2 con lo que David vio en la parada, y G
  escribe sus enlaces sobre ese pie y sobre el diálogo "Más información", que nace en F4. H usa el logo de F4 en su
  diálogo. De lo que hizo F3, F4 solo toca el bloque "Qué incluye", que gana un enlace.
- G antes que H: el inicio de sesión "vuelve a la reserva", y la reserva (la página de confirmar) nace en G. Entre G y H,
  "Reservar" sin sesión abre la página vieja de inicio de sesión, que lleva a la portada.
- I reutiliza el panel de pago de G. J da a la administración el marco de E; K y L lo usan.

**Cómo cumple la navegación la lista de la segunda adenda** (punto 2, "Lo que la navegación tiene que seguir cumpliendo"):

| Lo que tiene que cumplir | Cómo, con `go_router` 17.5.0 | Fase |
|---|---|---|
| Las direcciones llevan `#` | Es la estrategia que Flutter trae por defecto y `go_router` no la cambia; no se llama a `usePathUrlStrategy` | D |
| Al salir de la verificación o del inicio de sesión, la dirección deja de llevar el token | Se sale con `context.go`, que sustituye la pila y la dirección | D |
| Una dirección que pide sesión, o un rol que la persona no tiene, abre la entrada | El `redirect` del enrutador llama a una función pura, `AppRoutes.redirect`; una dirección sin ruta va a `/` por `onException` | D, y cada fase que registra una dirección |
| El inicio de sesión se abre sobre la página y, desde "Reservar", continúa a la confirmación con la fecha elegida | La ruta pinta una página no opaca; quien la abre espera `context.push<bool>` y sigue con `context.go` a la reserva | G (la dirección de la reserva) y H |
| Un 401 con token lleva a la entrada con su aviso, sin que un ViewModel navegue | `EcoturApp` escucha la sesión y llama a `router.go('/')` con el aviso en `extra`; ningún ViewModel importa `go_router` | B (la marca) y H |
| Qué pantalla corresponde a una dirección según la sesión se prueba sin montar pantallas | `AppRoutes.redirect` y `AppRoutes.initialLocation` son funciones puras; que una dirección tiene ruta se pregunta a la tabla real, sin montarla | D en adelante (`test/app_router_test.dart`) |

**Qué congelan las pruebas** (ninguna se borra; se editan estas):
- `test/ui_render_test.dart`: las 9 ganan el tema en D. La 2 (catálogo, exige `CustomBottomNavBar`) cambia en E; la 1 (inicio de
  sesión) y la 3 (verificación), en H; la 4 (panel), en J; la 8 y la 9 (paquete), en K; la 5, la 6 (tablero) y la 7 (usuario), en L.
- `test/admin_create_package_viewmodel_test.dart:30` y `test/ui_render_test.dart:276` construyen `TouristService` con
  `maxCapacity`: cambian en C.
- `test/ui_render_test.mocks.dart` se regenera (`dart run build_runner build`) cuando cambia la forma de un servicio doblado o se
  añade uno a `@GenerateMocks`: en C, G y donde haga falta.
- `test/api_client_test.dart` gana casos en B; `test/register_viewmodel_test.dart` no cambia.
- En F2, `test/catalog_viewmodel_test.dart` y `test/catalog_layout_test.dart` ganan casos y no pierden ninguno; la prueba
  2 de `test/ui_render_test.dart`, sin editarse, comprueba que la portada nueva termina de pintarse. En F3 ganan casos
  `test/details_viewmodel_test.dart` y `test/app_router_test.dart`, y `test/ui_render_test.mocks.dart` no se regenera: el
  parámetro nuevo del constructor de `CatalogService` no cambia la forma de su doble.
- En F4 no entra ni se edita ninguna prueba. La 2 de `test/ui_render_test.dart` sigue comprobando, sin editarse,
  que el catálogo vacío está en la página: con la barra de 88 px, por 8 px (cuenta). En H, `test/auth_flow_test.dart`
  gana el caso de cerrar el diálogo.

**Riesgos que el ejecutor tiene delante.**
- En las pruebas la ventana mide 800 × 600 y cada letra es un cuadrado: una fila con texto sin `Expanded`, `Flexible` o `Wrap`
  desborda y rompe la prueba. Una foto de red siempre falla en las pruebas: su marcador no puede animarse sin fin.
- El auditor busca `circular(` y `Color(0x` en las líneas añadidas a pantallas y widgets: un radio o un color nuevo va a `lib/theme/`.
- Un navegador bloquea una pestaña que no se abre con un toque: por eso la página de pago se abre siempre con un toque, con la
  dirección ya conocida. Pedir el pago no abre nada, y por eso puede ir sin toque (ADR-0006).
- El logotipo es un JPEG de fondo blanco: va sobre una placa `surface`, entero, nunca sobre `forest` ni sobre `canvas` a pelo.
- La portada pide la disponibilidad de cada paquete (una petición por paquete): la etiqueta "Próximamente" no se afirma mientras
  esa respuesta no llega ni si falla.
- La fase G cambia de verdad los archivos generados de complementos: son parte de su commit.
- **Sobre una página de `go_router` no se reemplaza con el `Navigator`:** `pushReplacement` y `pushAndRemoveUntil` quitan una
  página que el enrutador sigue creyendo puesta; su documentación solo admite seguir usando `Navigator.push` y `pop`. Por eso D
  convierte las siete llamadas que reemplazan, y cinco que apilan una pantalla que pasa a tener dirección; las seis que quedan
  solo apilan y esperan a la fase de su pantalla.
- **Lo que se abre con `context.push` no cambia la barra de direcciones** (`GoRouter.optionURLReflectsImperativeAPIs` es falso por
  defecto y su documentación desaconseja subirlo). Se navega con `context.go`; `push` queda para lo que devuelve un resultado.
- **`extra` es de toda la pila que arma una dirección, no de una ruta,** y un objeto se pierde al recargar (no se añade un
  `extraCodec`): cada ruta lee el suyo comprobando el tipo, nunca con `as`, y dice qué hace sin él.
- **La clave de una página de `go_router` sale del patrón de su ruta, no de la dirección** (17.5.0, `lib/src/match.dart:231`):
  `/paquetes/8/fotos/2` y `/paquetes/8/fotos/3` son la misma página y el mismo `State`. El visor de F3 depende de eso para
  cambiar de foto sin volver a montarse; por eso su clave lleva el `id` del paquete y no el número de foto.
- **"Atrás" y "adelante" del navegador llegan sin `extra`** (`lib/src/match.dart:1012-1018`): una página que se vuelve a
  montar pide el catálogo. Lo que F3 comparte es la petición en curso, no una memoria.
- **Nada de `go_router` se ha ensayado,** y Context7 no sirve la documentación de la 17.5.0: lo que el plan afirma del paquete se
  leyó en el propio paquete ("Referencias").

**Qué no se toca.** Lo del resumen, y además: las reglas de validación del registro, ADR-0003 (quién crea cuentas), el orden del
JSON de la auditoría (FE-15), los avisos del tablero con el `message` de la API (FE-19), la codificación de los filtros de la
auditoría (FE-27) y la búsqueda de paquetes del tablero (FE-10; la de usuarios entra en L, con BE-97).

## Regla de alcance
**Sí:** `lib/` entero salvo lo de abajo, `test/`, `web/index.html`, `pubspec.yaml` (dos paquetes: `go_router` en D y `url_launcher`
en G; imágenes: una entra en E, dos entran y esa sale en F2, y otra sale en H), `pubspec.lock` (en D y en G), los archivos
generados de complementos (solo en G), y `assets/images/` (las imágenes nombradas).
**No:** `lib/screens/password_screen.dart` salvo su marco; la cadena de la casilla de datos del registro; `tool/`;
`.azure-pipelines/`; `android/`; `web/manifest.json` y los iconos; el número de versión; `AGENTS.md`, `CLAUDE.md` y `.claude/`.

**Qué archivos puede tocar una fase.** Cada fase lista sus archivos previstos. Una fase de E a L puede además crear widgets nuevos
en las carpetas que nombra y añadir valores a `lib/theme/` (hasta sus tres archivos), sin pasar de 25 archivos y declarándolo en el
handoff. Tocar un archivo de otra fase es un hallazgo: se anota y, si bloquea, se detiene.

**Comprobación de interfaz** (la usan E a L sobre las pantallas y widgets de su fase; debe dar 0 líneas, sin contar
`lib/widgets/common/`, que sí usa los botones y la decoración de Material):
```bash
grep -nE 'Color\(0x|\bColor\($|\bColors\.|fontSize:|fontFamily:|circular\(|FontWeight\.|styleFrom|ButtonStyle\(|InputDecoration\(|(Elevated|Filled|Outlined|Text)Button\b|BoxShadow|LinearGradient|ClipOval|broken_image' <archivos> | grep -v 'Colors\.transparent'
grep -nE 'EdgeInsets\.[a-zA-Z]+\([^)]*[1-9]|SizedBox\((height|width): *[0-9]|^ *(horizontal|vertical|top|bottom|left|right|size): *-?[1-9]' <archivos>
grep -noE 'Icons\.[a-z_0-9]+' <archivos> | grep -v '_outlined'
```
Una medida propia de una pieza es una constante con nombre en su archivo. Una sombra solo en lo que flota (un menú, una hoja), y
sale del tema.

## Fases

### Fase A — Pintar una pantalla de carga en `web/index.html` (la de menor riesgo)
- **Archivos (1):** `web/index.html`.
- **Cambios exactos:** dentro de `<body>`, antes del `<script>` de arranque, un bloque con `id="loading"` y su `<style>`: fondo
  `#FBFAF6` (el `canvas` del tema) a toda la ventana, el icono `icons/Icon-192.png` centrado y un indicador de avance hecho con
  CSS, quieto si el navegador pide menos movimiento (`prefers-reduced-motion`). Un `<script>` de una línea lo retira cuando
  `window` recibe `flutter-first-frame`. Sin texto, sin fuentes, sin peticiones fuera del dominio (ADR-0002) y sin código Dart.
- **Pruebas:** ninguna: las existentes siguen pasando.
- **Parada visual:** no. Se mira en la parada de E (recarga sin caché: fondo, icono e indicador en lugar de la página en blanco).
- **Criterio de aceptación:** `grep -c 'id="loading"' web/index.html` da 1; `grep -c 'flutter-first-frame' web/index.html` da 1;
  `grep -ci 'FBFAF6' web/index.html` da 1 o más; `grep -cE 'https?://' web/index.html` no sube (hoy 1, un comentario);
  `flutter build web --no-web-resources-cdn` termina bien; `git show --stat <hash>` lista un archivo; compuerta en PASS, 44 pruebas.
- **Fuera de alcance de esta fase:** quitar la bienvenida (D) y acortar la descarga.
- **Commit:**
  ```text
  feat(web): show a loading screen while the engine downloads

  Before its first frame the web client shows a blank page: the browser has
  to fetch about 8 MB of engine and code first. web/index.html now paints the
  page background, the app icon and a progress mark with plain HTML and CSS,
  and removes them when Flutter reports its first frame.

  It does not shorten the download; it changes what is seen meanwhile. It
  replaces the splash screen, which a later commit removes.
  ```

### Fase B — Dejar una sola sesión y cerrarla ante un 401
- **Archivos (12; ninguna pantalla cambia de aspecto):** `lib/services/session_service.dart`, `lib/abstractions/api_client.dart`,
  `lib/main.dart`, `lib/services/auth_service.dart`, `lib/services/user_service.dart`, `lib/view_models/login_viewmodel.dart`;
  una línea en `lib/screens/auth_screen.dart`, `catalog_screen.dart`, `profile_screen.dart` y `admin_user_form_screen.dart`;
  `test/api_client_test.dart` y `test/session_service_test.dart` (nuevo).
- **Cambios exactos (ADR-0004):**
  1. `SessionService`: gana `static final SessionService shared`; `readToken()`, que devuelve el token guardado o `null`;
     `expire()`, que borra el token, deja `isAuthenticated` en falso y `sessionExpired` en verdadero, y avisa; y
     `acknowledgeExpiry()`, que baja esa marca. `establishSession` también la baja. Los métodos de hoy conservan nombre y firma.
  2. `ApiClient`: constructor `ApiClient({SessionService? session})`, con `SessionService.shared` por defecto. Pide el token a la
     sesión en `_request` y en `postMultipart`; deja de importar `shared_preferences`. Si la respuesta es 401 **y la petición
     llevaba token**, llama a `expire()` antes de devolver el error de siempre. **El `try` de `_request` (`:130-181`), que hoy
     envuelve leer el token, pedir y leer la respuesta, se parte en dos: pedir y leer.** Si falla pedir, no llegó respuesta, y
     el resultado no lleva `statusCode`. Si la respuesta llegó y no se pudo leer, el resultado lleva su `statusCode` y un texto
     propio (tabla del punto 5).
  3. `main()` espera `SessionService.shared.checkExistingSession()` antes de `runApp`.
  4. Las cuatro pantallas que hacían `SessionService()` usan `SessionService.shared` como valor por defecto.
  5. Textos (solo la cadena):

     | Dónde | Antes | Después |
     |---|---|---|
     | `api_client.dart:179` (no llegó respuesta) | Falla de conexión a la red. Verifique su internet. | No recibimos respuesta del servidor. Inténtalo de nuevo en un momento. |
     | `api_client.dart`, nuevo (llegó una respuesta correcta y no se pudo leer) | hoy sale el texto de la fila anterior | El servidor respondió (código 502), pero no pudimos leer su respuesta. *(502 es el código que llegue)* |
     | `api_client.dart:236-237` (llegó un error y no se pudo leer) | Error inesperado del servidor (Código: 502) | el texto de la fila anterior, escrito una sola vez |
     | `auth_service.dart:22` | Unexpected network error during login. | No pudimos iniciar sesión. Inténtalo de nuevo. |
     | `auth_service.dart:35` | Unexpected network error during verification. | No pudimos verificar tu correo. Inténtalo de nuevo. |
     | `user_service.dart:56` | No pudimos crear tu cuenta. Revisa tu conexión e inténtalo de nuevo. | No pudimos crear tu cuenta. Inténtalo de nuevo. |
     | `user_service.dart:72` | Unexpected network error loading profile. | No pudimos cargar tu perfil. |
     | `login_viewmodel.dart:29` | Please enter your email and password. | Escribe tu correo y tu contraseña. |
     | `login_viewmodel.dart:35` | Please enter a valid email address. | Escribe un correo válido. |

     Ningún texto afirma una causa: cuando no llega respuesta, el cliente no sabe por qué (un 500 sin cabeceras CORS llega
     igual; fila FE-01). Decidido por David (segunda adenda, puntos 5 y 8.1; en la revisión anterior de este plan era el punto
     6 de "Lo que David confirma al aprobar").
- **Pruebas (`AGENTS.md` §6):**
  - `ApiClient`: con token guardado, la petición lleva `Authorization: Bearer <token>`; un 401 con token deja la sesión cerrada,
    `sessionExpired` en verdadero y el almacenamiento sin token, y devuelve `statusCode` 401 con su mensaje; un 401 sin token no
    marca nada; una excepción de red devuelve el texto nuevo de "no llegó respuesta", sin `statusCode`; una respuesta 200 cuyo
    cuerpo no es JSON devuelve su código y el texto propio, no el de "no llegó respuesta". Las cuatro de hoy siguen pasando.
  - `SessionService`: restaurar con token (sesión y rol leídos de él) y sin token; un token mal formado da rol `tourist`;
    `expire()` avisa a quien escucha y borra; iniciar sesión después de vencer baja la marca.
- **Parada visual:** no.
- **Criterio de aceptación:** `grep -rnE '\bSessionService\(\)' lib | wc -l` da 1 (la compartida); `grep -rl 'SharedPreferences'
  lib` da solo `lib/services/session_service.dart`; `grep -rnE "'(Unexpected|Please)[^']*'" lib`, `grep -rn 'Verifique su
  internet' lib` y `grep -rn 'Revisa tu conexión' lib`, 0 líneas; `grep -cE '\b401\b' lib/abstractions/api_client.dart` da 1 o
  más; compuerta en PASS con las 44 y las nuevas.
- **Fuera de alcance de esta fase:** llevar a la entrada con un aviso (H); leer el vencimiento del token (Residual 2).
- **Commit:**
  ```text
  feat(session): keep one session and close it on a 401

  Each screen built its own SessionService and the HTTP client read the
  token by itself, so nothing could tell from anywhere whether someone was
  signed in, and an expired token kept failing on every action.
  - SessionService.shared is the only session; main restores it before the
    first frame and the four screens that built their own now use it.
  - ApiClient asks the session for the token and, when a request that
    carried one gets a 401, ends the session and marks it as expired. A 401
    without a token, such as a wrong password, changes nothing.
  - The messages a person could read in English are now in Spanish.
  - The client now tells "no response arrived" from "a response arrived
    and could not be read", which carries its status code, and neither
    message states a cause. One try block used to report both as a network
    failure, and the sign-up told people to check their connection; a 500
    without CORS headers reaches the client as no response at all.

  Taking the person back to the entry with a notice comes with the sign-in
  dialog. See ADR-0004.
  ```

### Fase C — Leer el contrato de hoy: paquete, reservas y disponibilidad
- **Archivos (14; ninguna pantalla cambia de aspecto):** `lib/models/tourist_service_model.dart`, `lib/models/reservation_model.dart`
  (nuevo), `lib/services/reservation_service.dart` (nuevo), `lib/services/catalog_service.dart`, `lib/utils/currency_formatter.dart`,
  `lib/utils/date_formatter.dart` (nuevo), `lib/utils/labels.dart`; una línea en `lib/screens/details_screen.dart` y en
  `lib/view_models/admin_create_package_viewmodel.dart`; `test/models_test.dart` y `test/formatters_test.dart` (nuevos),
  `test/admin_create_package_viewmodel_test.dart`, `test/ui_render_test.dart` y `test/ui_render_test.mocks.dart`.
- **Cambios exactos:**
  1. `TouristService`: `maxCapacity` pasa a `partySize` (lee `party_size`) y gana `availabilityMode`, `availabilityWindows`
     (inicio y fin de cada franja) y `minLeadDays`. `isAvailable` se queda: el formulario lo reenvía al editar. Las dos líneas que
     leían `maxCapacity` (`details_screen.dart:254`, `admin_create_package_viewmodel.dart:36`) leen `partySize`.
  2. `reservation_model.dart`: `Reservation`, con los campos de las tres formas del contrato (los que una forma no trae,
     opcionales: `serviceName`, `createdAt`, `cedula`, `touristDeletedAt`); `ReservationStatusCounts` (los cuatro enteros); y
     `PaymentCheckout` (`reference`, `status`, `amount`, `expiresAt`, `checkoutUrl`). Las horas se guardan en UTC.
  3. `ReservationService`, una clase para el recurso: `createReservation(serviceId, date)`, `createPayment(reservationId)`,
     `fetchMine(group, limit, offset)`, `fetchAll(filters, limit, offset)` y `fetchCountsByStatus(createdFrom, createdTo)`. Las
     consultas se arman con `Uri(queryParameters:)`: solo viaja lo que se le pasa, y codificado. Las dos que cambian algo devuelven
     el mapa del cliente HTTP (con `statusCode`); las tres que leen devuelven modelos o lanzan con el mensaje.
  4. `CatalogService.fetchAvailability(serviceId, from, to)`: la lista de días reservables.
  5. `currency_formatter.dart` gana `formatCop` ("$85.000"; pesos enteros). `date_formatter.dart`: fecha larga en español
     ("15 de enero de 2027"), hora local de una hora UTC, y la fecha en `AAAA-MM-DD` para enviar.
  6. `labels.dart` gana `reservationStatusLabel` ("Pendiente de pago", "Confirmada", "Cancelada", "Vencida") y
     `reservationGroupLabel`; un valor desconocido se devuelve tal cual, como los demás.
- **Pruebas:**
  - Formatos: 0, 999, 1000, 85000, 1234567 y un precio que llega como `"85000.00"`; una fecha larga; `AAAA-MM-DD` con ceros a la
    izquierda; una hora UTC convertida es igual a su `toLocal()`.
  - Modelos: un paquete con el contrato entero; con `availability_windows` vacía; con un campo ausente. Una reserva en sus tres
    formas (la del 201, la de `mias` y la del administrador, con `tourist_deleted_at` nulo y con fecha).
  - Las dos pruebas que construían `TouristService` con `maxCapacity` pasan a `partySize`; los dobles se regeneran.
- **Parada visual:** no.
- **Criterio de aceptación:** `grep -rnE 'maxCapacity' lib test | grep -v mocks` da 0 líneas; `grep -rn 'max_capacity' lib` da 1
  (el cuerpo del formulario, que cambia en K); `grep -c "_apiClient\." lib/services/reservation_service.dart` da 5;
  `grep -c 'disponibilidad' lib/services/catalog_service.dart` da 1 o más; `grep -rn 'package:intl' lib` da 0; compuerta en PASS.
- **Fuera de alcance de esta fase:** usar nada de esto en una pantalla; el cuerpo que envía el formulario de paquete (K); el
  reenvío de la verificación (H).
- **Commit:**
  ```text
  feat(data): read the current package contract and add reservations

  The client still read max_capacity, which the API renamed to party_size,
  so every package showed room for 0 people, and it had no model or service
  for reservations.
  - TouristService reads party_size, the availability mode, its windows and
    the minimum lead days.
  - ReservationService covers creating a reservation, starting its payment,
    the tourist's own list, the admin list and the counts by status;
    CatalogService asks for the days a package can be booked.
  - Prices get their thousands separator and dates their Spanish wording in
    lib/utils, without a formatting package; API times are UTC and are shown
    in local time.

  No screen uses the new calls yet. The package form still sends the old
  body: it changes with its screen.
  ```

### Fase D — Dar dirección a las pantallas con `go_router` y quitar la bienvenida
- **Archivos (15; ninguna pantalla cambia de aspecto):** `pubspec.yaml`, `pubspec.lock`, `lib/app_router.dart` (nuevo),
  `lib/theme/app_theme.dart` (nuevo), `lib/main.dart`, `lib/screens/auth_screen.dart`, `lib/screens/verification_screen.dart`,
  `lib/screens/profile_screen.dart`, `lib/screens/admin_dashboard_screen.dart`, `lib/screens/admin_kanban_screen.dart` (solo
  `_closeBoard`), `lib/widgets/admin/admin_bottom_nav_bar.dart`, `lib/widgets/common/custom_bottom_nav_bar.dart`,
  `lib/screens/splash_screen.dart` (se borra), `test/ui_render_test.dart` y `test/app_router_test.dart` (nuevo).
- **Cambios exactos (ADR-0005):**
  1. `flutter pub add go_router`. Con Dart 3.10.8 resuelve la **17.5.0** (ensayo en seco del redactor, 26 dic: "+ go_router 17.5.0
     (18.2.1 available)", un solo paquete nuevo en `pubspec.lock`); el handoff anota la que quede. Una 18 no puede entrar: pide
     Dart 3.12. El paquete no trae código nativo: los archivos generados de complementos no cambian.
  2. `app_theme.dart`: `buildAppTheme()`, que es `_buildTheme()` y `_fieldBorder` movidos de `main.dart` sin cambiar un valor.
  3. `app_router.dart`, el único archivo que arma el enrutador:
     - `AppRoutes`: las direcciones, como constantes y funciones, y dos funciones puras. `redirect` recibe la dirección pedida, si
       hay sesión y el rol, y devuelve la dirección a la que hay que ir en su lugar, o `null`. `initialLocation` recibe el rol y
       dice dónde arranca la aplicación (en esta fase, siempre `/`).
     - `AppServices`: los servicios que una prueba puede sustituir, todos opcionales, **y la sesión** (`SessionService.shared` si
       no se le pasa otra).
     - `buildAppRouter(AppServices)`: el `GoRouter`, con sus rutas, su `redirect` (solo llama a la función pura con lo que dice la
       sesión) y `onException`, que lleva a `/` una dirección sin ruta. Entrega a cada pantalla sus servicios **y la sesión de
       `AppServices`:** ninguna pantalla que monta la tabla usa su valor por defecto. Sin `refreshListenable`: quien cambia la
       sesión ya navega.
     - Una dirección que no es `/` ni `/admin` se declara como ruta hija: al abrirla, debajo queda su madre y "volver" tiene
       adónde ir. En esta fase, el catálogo de hoy queda montado, sin verse, debajo del inicio de sesión, de la verificación y
       de la contraseña cuando se abren por su dirección.

     | Dirección | Abre | `AppRoutes.redirect` la cambia por |
     |---|---|---|
     | `/` | El catálogo de hoy | `/ingresar` sin sesión; `/admin` con administrador (lo de hoy, sin la bienvenida; E lo cambia) |
     | `/ingresar` | Inicio de sesión y registro | — |
     | `/recuperar-contrasena` | La pantalla de contraseña | — |
     | `/usuarios/verificar-email?token=…` | La verificación | `/` sin `token` |
     | `/perfil` | El perfil de hoy | `/` sin sesión |
     | `/admin`, `/admin/paquetes` y `/admin/usuarios` | El panel y los dos tableros de hoy | `/` sin rol de administrador |
     | Cualquier otra | — | `/` (`onException`) |

  4. `main.dart`: `EcoturApp` recibe `AppServices` (vacío por defecto), crea el enrutador una sola vez (pasa a ser un
     `StatefulWidget`) y monta `MaterialApp.router` con `buildAppTheme()`. No se llama a `usePathUrlStrategy`: las direcciones
     siguen con `#`. `SplashScreen` se borra.
  5. **Las siete llamadas que hoy reemplazan una pantalla pasan a `context.go(dirección)`:** tras iniciar sesión
     (`auth_screen.dart:132`; el turista a `/` y el administrador a `/admin`), tras verificar (`verification_screen.dart:60`) y al
     cerrar sesión (`profile_screen.dart:57`), con lo que la dirección deja de llevar el token; las tres de la barra de
     administración (`admin_bottom_nav_bar.dart:35, 49 y 64`) y `_closeBoard` (`admin_kanban_screen.dart:151`).
  6. **Lo que hoy abre una de esas pantallas apilándola usa su dirección:** las dos tarjetas del panel que abren un tablero
     (`admin_dashboard_screen.dart:92 y 101`), con `context.go`; el perfil (`admin_dashboard_screen.dart:110` y
     `custom_bottom_nav_bar.dart:36`) y la contraseña (`auth_screen.dart:140`), con `context.push`, que las pone encima como hoy.
  7. `test/ui_render_test.dart`: los 9 `MaterialApp` montan `theme: buildAppTheme()`.
- **Pruebas** (`test/app_router_test.dart`, sin montar pantallas):
  - `AppRoutes.redirect`: `/` sin sesión (`/ingresar`), con turista (no cambia) y con administrador (`/admin`); la verificación con
    `token` (no cambia) y sin él (`/`); `/perfil` sin sesión (`/`) y con ella (no cambia); `/admin` y `/admin/usuarios` con turista
    (`/`) y con administrador (no cambian).
  - La tabla real, tras `TestWidgetsFlutterBinding.ensureInitialized()`: cada dirección de `AppRoutes` tiene ruta y `/no-existe` no
    (`buildAppRouter(...).configuration.findMatch(uri).isError`; crear el enrutador no monta ninguna pantalla).

  **Cada fase que registre una dirección añade aquí su caso.**
- **Parada visual:** no.
- **Criterio de aceptación:** `grep -cE '^  go_router:' pubspec.yaml` da 1; `grep -A8 '^  go_router:' pubspec.lock | grep -c
  'version: "17\.'` da 1; `grep -rn 'SplashScreen' lib test | wc -l` da 0; `grep -rnE
  'Navigator\.(pushReplacement|pushAndRemoveUntil)' lib | wc -l` da 0; `grep -rn 'MaterialPageRoute(' lib | wc -l` da 6 (cinco en
  `admin_kanban_screen.dart` y una en `tourist_card.dart`, que solo apilan); `grep -cE 'onGenerateRoute|initialRoute' lib/main.dart`
  da 0 y `grep -c 'MaterialApp.router' lib/main.dart` da 1; `grep -rl 'GoRouter(' lib` da solo `lib/app_router.dart`; `grep -rn
  'usePathUrlStrategy' lib | wc -l` da 0; `grep -rl 'package:go_router' lib/view_models lib/services lib/models lib/abstractions`
  no lista nada; `grep -c 'theme: buildAppTheme()' test/ui_render_test.dart` da 9; `grep -c 'ThemeData(' lib/main.dart` da 0;
  `git diff --stat <hash>~1 <hash> -- android linux macos windows` no da salida; compuerta en PASS.
- **Fuera de alcance de esta fase:** la portada como entrada (E); las direcciones de las pantallas que aún no existen; las otras
  seis llamadas a `MaterialPageRoute(`, que solo apilan y se van con la fase de su pantalla (F y L).
- **Commit:**
  ```text
  feat(nav): give screens an address with go_router and drop the splash

  Routes were built without a name, so the browser kept the address of the
  verification link, token included, after signing in, and no page could be
  reloaded or linked.
  - go_router comes in (17.5.0, the newest that runs on Dart 3.10).
    lib/app_router.dart is the one place that builds the router; the hash
    strategy stays, because the verification e-mail already links to it.
  - Which address a session may open is decided by a pure function, so it
    is tested without mounting a screen. An address that needs a session
    or a role the person lacks opens the entry.
  - Leaving the verification or the sign-in is a go(), which replaces the
    stack, so the address no longer carries the token. The calls that
    replaced a screen through the Navigator now go through the router,
    whose pages cannot be replaced from outside.
  - The splash screen goes away: the web page already shows a loading
    screen while the engine downloads.
  - The theme moves to lib/theme/app_theme.dart so a test can mount it; the
    nine screen tests now do.

  Who sees what at "/" still depends on the session; the public cover comes
  next. Screens that only stack another one keep doing so until their own
  commit. See ADR-0005.
  ```

### Fase E — Hacer el marco común y la portada con el catálogo
**Encargo de diseño** (decisión bloqueada 2; adenda, punto 6: "Marco común" y pantalla 1).
- **Antes de empezar:** `git ls-files assets/images/portada-01.jpg` la encuentra. Si no, detente y dilo.
- **Archivos (previstos 18; 1 pantalla y el marco):** nuevos `lib/widgets/common/app_shell.dart`, `app_top_bar.dart` y
  `app_footer.dart`, y `lib/view_models/shell_viewmodel.dart`; `lib/screens/catalog_screen.dart`, `lib/view_models/catalog_viewmodel.dart`,
  `lib/widgets/catalog/tourist_card.dart`, `lib/widgets/common/custom_bottom_nav_bar.dart` (se borra), `lib/app_router.dart`, `lib/screens/auth_screen.dart` (adónde va cada
  rol tras iniciar sesión), `pubspec.yaml` (la imagen), `lib/theme/` (lo que falte), `test/catalog_viewmodel_test.dart` y `test/shell_viewmodel_test.dart`
  (nuevos), `test/app_router_test.dart` y `test/ui_render_test.dart`. Widgets nuevos: en `lib/widgets/common/` y `lib/widgets/catalog/`.
- **Mínimos:**
  1. **Marco (`AppShell`), para todas las pantallas del turista:** el logotipo entero sobre una placa `surface`, "Experiencias" y la
     cuenta. La cuenta escucha la sesión: sin ella, "Iniciar sesión" (abre `/ingresar`); con ella, el perfil y "Cerrar sesión", y
     para un administrador, el camino a su panel. Desde 900 px va arriba, sin barra inferior ni menú de tres rayas. En teléfono lo
     resuelve el ejecutor: sin "Mapa", sin "Reservas" (llega en I) y sin ningún destino que no lleve a algo. Un mismo pie en
     `forest`, sin datos de contacto. Ancho máximo, 1120 px.
  2. **`/` es la portada para todos:** `AppRoutes.redirect` deja de cambiarla. Al arrancar o al iniciar sesión, un administrador va
     a `/admin`; desde ahí puede abrir `/`. El arranque lo decide `AppRoutes.initialLocation` (el `initialLocation` del enrutador,
     que solo cuenta cuando el navegador abre en `/`: recargar en `/` con sesión de administrador abre el panel).
  3. **Portada:** en la primera vista se entiende qué es Ecotur-ASOPRADO (la foto `portada-01.jpg` a sangre, con el velo del tema)
     y se llega a los paquetes.
  4. **Tarjeta:** foto, nombre completo (sin cortar a dos líneas), precio con `formatCop` y para cuántas personas es
     (`partySize`). "Próximamente" solo donde la disponibilidad respondió `[]`; "Disponible" deja de salir de `is_available`.
  5. **"Experiencias":** las categorías que tienen algún paquete en `GET /servicios/`, con su rótulo de `labels.dart`; elegir una
     deja solo sus paquetes, y se puede volver a verlos todos. Donde el marco no tenga la lista sin otra petición, el ejecutor
     decide y lo declara.
  6. **Estados del catálogo:** cargando (`AppSkeleton` con la forma de las tarjetas), vacío (`AppEmptyState`; también una categoría
     sin paquetes), error (`AppErrorState` con reintento) y con datos. *Teléfono (375 px):* una tarjeta por fila. *Escritorio
     (1280 px):* varias por fila, dentro de 1120 px.
- **Límites:** el marco no llama a un servicio desde un widget (`AGENTS.md` §3): lo que la cuenta muestra y "Cerrar sesión"
  pasan por `ShellViewModel`, que recibe la sesión por constructor. `CatalogViewModel` pide la disponibilidad de cada paquete de
  hoy a hoy más 365 días (constante con nombre; el contrato deja fuera los días de más allá), en paralelo y sin frenar la lista.
  El marco navega con `context.go` y las direcciones de `AppRoutes` (ADR-0005). `CatalogScreen` conserva su constructor: el
  tablero aún la abre.
  La tarjeta sigue abriendo el detalle de hoy; su dirección llega en F. `availability_label.dart` no se toca: el detalle de hoy
  lo usa hasta F; la tarjeta deja de usarlo.
- **Pruebas:**
  - `CatalogViewModel`: carga correcta; lista vacía (ninguna categoría); fallo de la API (mensaje, y el reintento funciona); las
    categorías son solo las que tienen paquetes; elegir una filtra y quitarla devuelve todos; disponibilidad `[]` marca
    "Próximamente", con fechas no, y si esa petición falla no se afirma nada.
  - `ShellViewModel`: sin sesión, con turista y con administrador dice qué ofrecer; cerrar sesión la destruye y avisa.
  - `ui_render_test.dart`, prueba 2: deja de exigir `CustomBottomNavBar`; comprueba, sin sesión, que la portada pinta `AppShell`, el
    estado vacío y que pidió el catálogo una vez.
  - `app_router_test.dart`: `/` sin sesión ya no cambia (es la portada); `AppRoutes.initialLocation` da `/admin` con administrador
    y `/` con turista o sin sesión.
- **Parada visual: sí.** Las fases siguientes construyen sobre este marco.
- **Criterio de aceptación:** la comprobación de interfaz da 0 en los archivos de la fase; `grep -rnE 'Mapa|map_outlined' lib test`,
  `grep -rn 'CustomBottomNavBar' lib test` y `grep -rnE 'isAvailable|AvailabilityLabel' lib/screens/catalog_screen.dart
  lib/widgets/catalog/tourist_card.dart`, 0 líneas; `grep -c 'formatCop' lib/widgets/catalog/tourist_card.dart` da 1 o más; `grep -rl 'asoprado_logo' lib/widgets/common`
  lista un archivo; compuerta en PASS. El handoff lista los textos nuevos y las desviaciones de forma.
- **Fuera de alcance de esta fase:** el detalle (F); el inicio de sesión sobre la página (H); "Mis reservas" en la cuenta (I); el
  marco de la administración (J).
- **Commit:**
  ```text
  feat(ui): add the shared frame and the public cover with the catalog

  Nobody could see a package without signing in, and on a desktop the app
  showed a phone bottom bar with destinations that led nowhere.
  - AppShell frames every tourist page: the ASOPRADO logo on a light plate,
    "Experiencias" and the account, on top on a desktop; a footer below.
    "Mapa" and the other painted destinations are gone.
  - "/" is a public cover with the catalog. A card shows the photo, the full
    name, the price with its separator and how many people it is for.
  - "Experiencias" lists the categories that have an active package and
    keeps only theirs.
  - "Próximamente" now means that a package has no bookable day, as the
    availability route says; is_available only marks it as active.
  ```

### Fase E2 — Retocar la portada y el catálogo para que cada paquete destaque
**Encargo de diseño,** como E (decisión bloqueada 2; segunda adenda de la verificación, punto 11, apartados 1 a 5: léelo entero
antes de empezar, con `handoff-E.md` y el bloque "Auditoría Fase E" de `gaps.md`). Sale de la parada visual de E: a David la
portada y el catálogo le parecieron pobres, y con seis paquetes cada uno tiene que destacar. No es la enmienda 2 de
"Enmiendas aprobadas", que es de la fase L.
- **Leído para esta fase** (26 dic, sobre `b147784`): el velo parejo `AppColors.photoScrim` se usa solo en
  `catalog_screen.dart:236`; `AppColors.photoVeil`, además, en `auth_screen.dart:426` y en `image_carousel.dart:109`. La foto de
  una tarjeta es 3:2 (`tourist_card.dart:14`) y van tres por fila desde 900 px (`catalog_screen.dart:64-67`): a 1280 px mide
  unos 357 × 238 px. `AppSkeleton` lo usan siete archivos (la tarjeta, `AppPhoto`, el formulario de registro y cuatro pantallas
  de la administración) y `AppPhoto`, tres (la tarjeta, el carrusel del detalle y el formulario de paquete). Una foto sin
  dirección o que falla pinta hoy el mismo bloque gris que una que carga (`app_photo.dart:25-38`). `Icons.login_outlined`
  aparece una vez (`app_top_bar.dart:213`). Las nueve pruebas de `test/ui_render_test.dart` esperan con `pumpAndSettle`, que
  falla si a los 10 minutos de reloj de prueba sigue quedando un cuadro por pintar. Línea base: formato 0, análisis 0, 130
  pruebas.
- **Archivos (previstos 8, y hasta 12; 1 pantalla):** `lib/screens/catalog_screen.dart`, `lib/widgets/catalog/tourist_card.dart`,
  `lib/widgets/common/app_skeleton.dart`, `lib/widgets/common/app_photo.dart`, `lib/widgets/common/app_top_bar.dart`,
  `lib/theme/app_colors.dart`, y nuevos `test/app_skeleton_test.dart` y `test/app_photo_test.dart`. Solo si hacen falta: otros
  dos archivos de `lib/theme/`, y `lib/view_models/catalog_viewmodel.dart` con `test/catalog_viewmodel_test.dart` (límites).
  Widgets nuevos: en `lib/widgets/catalog/` y `lib/widgets/common/`.
- **Mínimos:**
  1. **El catálogo, en composición editorial** (punto 11.1). El primer paquete de la lista va ancho (todo el ancho del
     contenido), con su foto grande y hasta dos renglones de su descripción. Los demás van de a dos por fila en escritorio
     (desde 900 px), con la foto más alta que la de hoy (a 1280 px, más de 238 px de alto) y un renglón de su descripción. En
     teléfono (menos de 600 px), uno por fila. "El primero" es el primero de lo que se está mostrando, en el orden en que la
     API lo da: con una categoría elegida, el primero de esa; con un solo paquete a la vista, solo va el ancho. Toda tarjeta,
     ancha o no, conserva lo del criterio (4): foto, nombre entero, precio con `formatCop` y para cuántas personas es; y
     "Próximamente" solo donde la disponibilidad respondió `[]`. La descripción es el texto de la API tal como llega, cortado
     a esos renglones con puntos suspensivos; vacía, no se pinta. Los estados vacío y de error no cambian (`AppEmptyState`,
     `AppErrorState` con reintento). Cómo se ve el primero en teléfono y qué pasa entre 600 y 899 px lo decide el ejecutor y
     lo declara.
  2. **La foto de la portada respira** (punto 11.2). El velo parejo sobre toda la foto se va: `AppColors.photoScrim` sale de
     la portada y del tema (no tiene otro uso). En su lugar, un degradado de `forest` solo detrás del texto, que termina en
     transparente y deja foto sin velo. **El contraste se vuelve a medir como lo midió la auditoría de E** (`gaps.md`, quinto
     hallazgo): sobre `portada-01.jpg`, con el recorte de `BoxFit.cover` y la posición real del título y de la frase nueva
     con las fuentes del repositorio, tomando el píxel más claro que queda bajo el texto, en 14 tamaños de ventana o más, de
     320 × 568 a 1920 × 1080, entre ellos 320 × 568, 360 × 640 y 375 × 667 (donde el título subía al cielo de la foto y
     quedaba en 1,9:1 sin el velo parejo). **El título y la frase dan 4,5:1 como mínimo en todos.** El handoff trae la tabla
     (tamaño, título, frase), dice qué parte de la foto queda sin velo y dónde está el guion, que no entra en el
     repositorio. Qué degradado (dirección, alcance, opacidad) y dónde descansa el texto son del ejecutor.
  3. **El marcador de carga se anima, y "sin foto" tiene su propio aspecto** (punto 11.3).
     - `AppSkeleton` lleva un brillo que lo recorre. Con "reducir movimiento" pedido al sistema
       (`MediaQuery.disableAnimationsOf`, como ya hace `catalog_screen.dart:77`) no se mueve: es el bloque quieto de hoy.
     - **No impide que una prueba termine, porque el brillo se detiene solo.** Recorre el bloque un número fijo de veces (una
       constante con nombre) y después se queda quieto, como el bloque de hoy. El tope lo pone el propio controlador de la
       animación (`AnimationController.repeat(count:)` lo hace; "Referencias"), sin `Timer` ni `Future.delayed`, y nada en
       `lib/` pregunta si corre dentro de una prueba. Así toda prueba de pantalla que espere con `pumpAndSettle`, las nueve de
       hoy y las de G y H, termina sin saber que el marcador existe.
     - `AppPhoto` distingue tres casos: mientras la foto descarga, el marcador de carga; **sin dirección, o si la descarga
       falla, un aspecto propio** (`Key('photo_missing')`), que se distingue a la vista del marcador, no se mueve, no lleva
       icono de imagen rota y un lector de pantalla no lo anuncia como carga. Vale donde ya se usa `AppPhoto` (la tarjeta, el
       carrusel del detalle de hoy y el formulario de paquete), sin tocar esos dos últimos archivos.
     - El estado de carga del catálogo toma la forma de la composición nueva (uno ancho y, en escritorio, filas de a dos).
  4. **La frase de la portada** (punto 11.4) pasa a ser, letra a letra: "Conoce los paquetes turísticos de ASOPRADO y elige
     tu experiencia." Va en una constante con nombre de `_CoverHero`, en un solo renglón (como `_title`). El título, "Prado,
     Tolima, te espera", y el botón, "Ver experiencias", no cambian.
  5. **En teléfono y sin sesión, la cuenta es el icono de persona** (punto 11.5): por debajo de 900 px,
     `Icons.person_outlined`, el mismo que con sesión, en lugar de `Icons.login_outlined`. Sigue abriendo `/ingresar` (no un
     menú) y sigue llamándose "Iniciar sesión" para el lector de pantalla y en el texto de ayuda. Desde 900 px no cambia
     nada: el botón "Iniciar sesión". Cierra la desviación de forma 1 de la fase E.
- **Lecturas del redactor, que David confirma al aprobar esta fase** (el punto 11 no las trae): (a) que el brillo se detenga
  solo tras unas pasadas: en una carga larga el marcador acaba quieto; la otra forma es que cada prueba pida "reducir
  movimiento", y obliga a tocar las pruebas de hoy y a recordarlo en las de G y H; (b) que una foto que falla al descargar
  pinte lo mismo que "sin foto", como hoy, que ya comparten aspecto; (c) que "fotos más altas que las de hoy" se compruebe a
  1280 px contra los 238 px de hoy; (d) que "un par de líneas" sean dos renglones como mucho.
- **Límites:**
  - `AppColors.photoVeil` conserva su valor: lo usan el inicio de sesión y el carrusel. El degradado de la portada es un
    valor del tema con nombre por uso (`lib/theme/app_colors.dart`), no un `LinearGradient` escrito en la pantalla; es de
    `forest` y está para que el texto se lea, no de adorno. Si no va de abajo hacia arriba, como dice hoy la skill
    `design-system` ("un velo de `forest` de abajo hacia arriba"), el handoff lo declara. Los comentarios que citan las
    medidas viejas (`1.9:1` y `4.7:1`, `catalog_screen.dart:185-189`) se ponen al día con las nuevas.
  - La portada sigue dejando asomar el inicio del catálogo en la primera vista, y sigue habiendo un solo botón naranja.
  - Ningún color, tamaño ni radio a mano: los colores del brillo y del aspecto "sin foto" salen de `lib/theme/`, y el
    contraste de un par nuevo con texto o icono encima se mide. Si "sin foto" lleva un icono, es `_outlined`; si lleva un
    texto, dice lo que el cliente sabe (una foto que no descargó no es un paquete sin fotos).
  - Nada dice que el primer paquete es "destacado" ni "recomendado": va primero porque la API lo da primero.
  - Ningún paquete nuevo, tampoco uno de brillos: `pubspec.yaml` y `pubspec.lock` no cambian.
  - **Cuál es el primero es composición:** sale de `CatalogViewModel.visibleServices`, que ya da la lista en el orden de la
    API y con la categoría aplicada. `CatalogViewModel` no cambia; si el ejecutor necesita en él un dato nuevo, lo añade con
    sus pruebas y lo declara. La vista sigue sin llamar a un servicio (`AGENTS.md` §3).
  - La tarjeta sigue abriendo el detalle de hoy, y lo hace en un solo sitio, `tourist_card.dart`: si la tarjeta ancha es otro
    widget, navega por ahí. La fase F cambia esa navegación en ese archivo y no nombra otro.
  - No se tocan `AppShell`, `AppFooter`, `ShellViewModel`, `lib/app_router.dart`, "Experiencias" (el menú de la barra y las
    píldoras), los textos de los estados vacío y de error, `details_screen.dart`, `image_carousel.dart` ni ninguna pantalla
    de la administración: a esas el brillo les llega por `AppSkeleton`, sin cambiar sus archivos.
- **Pruebas** (`AGENTS.md` §6: se prueba donde hay lógica, y las dos piezas comunes ganan la de cuándo se mueven y qué pintan):
  - `test/app_skeleton_test.dart` (nuevo; pruebas de widget del componente, con `buildAppTheme()`): (1) sin "reducir
    movimiento", recién montado se está moviendo; (2) con `MediaQueryData(disableAnimations: true)`, tras el primer cuadro no
    queda ninguno pedido y el bloque está pintado; (3) se detiene solo: `pumpAndSettle()` vuelve tras más de un cuadro, no
    queda ninguno pedido y el marcador sigue en pantalla. "Se mueve" y "está quieto" se afirman con lo que dice el motor de
    pruebas (`tester.binding.hasScheduledFrame`), no con un detalle interno del widget.
  - `test/app_photo_test.dart` (nuevo): (4) sin dirección pinta `Key('photo_missing')` y ningún `AppSkeleton`, y no queda
    ningún cuadro pedido; (5) con una dirección cuya descarga falla (en las pruebas una foto de red siempre falla), una vez
    que falló pinta `Key('photo_missing')` y ningún `AppSkeleton`.
  - **Las 130 de hoy siguen pasando sin tocar una espera:** `test/ui_render_test.dart` no se edita, y sus nueve
    `pumpAndSettle` son la comprobación de que una pantalla con el marcador nuevo termina. Si una se cuelga, se arregla el
    marcador, no la prueba.
  - `CatalogViewModel` no cambia de lógica: sin pruebas nuevas. El catálogo no es una pantalla de las de `AGENTS.md` §6
    (reservar, pagar, iniciar sesión al reservar, sesión vencida): la composición, el degradado, la frase y el icono se
    miran a mano en la parada.
- **Parada visual: sí.** David vuelve a mirar la portada y el catálogo antes de que F construya sobre la tarjeta, la foto y
  el marcador.
- **Criterio de aceptación:** la comprobación de interfaz da 0 en `lib/screens/catalog_screen.dart` y en los archivos de
  `lib/widgets/catalog/` que la fase toque o cree; en los tres de `lib/widgets/common/` que toca,
  `grep -nE 'Color\(0x|\bColors\.|fontSize:|fontFamily:|circular\(|FontWeight\.|broken_image' lib/widgets/common/app_skeleton.dart
  lib/widgets/common/app_photo.dart lib/widgets/common/app_top_bar.dart | grep -v 'Colors\.transparent'`, 0 líneas (hoy 0);
  `grep -rn 'photoScrim' lib | wc -l` da 0 (hoy 2); `grep -rn 'login_outlined' lib | wc -l` da 0 (hoy 1);
  `grep -c 'Iniciar sesión' lib/widgets/common/app_top_bar.dart` da 1 o más;
  `grep -c 'Conoce los paquetes turísticos de ASOPRADO y elige tu experiencia\.' lib/screens/catalog_screen.dart` da 1 y
  `grep -rn 'reúne los paquetes' lib | wc -l` da 0 (hoy 1); `grep -rn "Key('photo_missing')" lib | wc -l` da 1 o más;
  `grep -rnE 'FLUTTER_TEST|Platform\.environment' lib | wc -l` da 0 y
  `grep -nE 'Timer\(|Timer\.periodic\(|Future\.delayed\(' lib/widgets/common/app_skeleton.dart`, 0 líneas;
  `grep -rn 'MaterialPageRoute(' lib | wc -l` sigue en 6; `grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l` da 14 o
  más (las 9 de hoy y las 5 de la fase); `git diff --stat <hash>~1 <hash> -- test/ui_render_test.dart pubspec.yaml pubspec.lock
  lib/app_router.dart lib/screens/details_screen.dart lib/screens/auth_screen.dart lib/widgets/catalog/image_carousel.dart
  lib/widgets/common/app_shell.dart lib/widgets/common/app_footer.dart lib/view_models/shell_viewmodel.dart` no da salida;
  compuerta en PASS. El handoff trae la tabla de contraste (4,5:1 o más en cada fila), cuántas veces pasa el brillo y cuánto
  dura, la medida de la foto de una tarjeta a 1280 px, los textos nuevos y las desviaciones de forma.
- **Fuera de alcance de esta fase:** el detalle, su estado sin fotos y su contenido (F; lo que la API no da es del backend,
  punto 11.6); los nombres de los paquetes con cada palabra en mayúscula (los guarda así el backend); la desviación de forma
  2 de E ("Experiencias" fuera de la portada), que David no objetó; "Experiencias" cortada a 320 px (tercer hallazgo de la
  auditoría de E); lo que la skill `design-system` dice del marcador (Residual 12, de David); y reescribir las descripciones
  de los seis paquetes de la demostración (contenido, de la sesión Mentor).
- **Commit:**
  ```text
  feat(ui): make each package stand out on the cover and the catalog

  At the visual stop the cover and the catalog looked plain: six packages
  in a grid of small cards, a photo darkened from edge to edge, and a grey
  block that looked the same while a photo loaded and when there was none.
  - The catalog is laid out like an editorial page. The first package the
    API lists goes wide, with a large photo and two lines of its
    description; the others go two per row on a desktop, with taller
    photos and one line of it.
  - The cover photo keeps a veil only behind its text instead of an even
    one over the whole photo. The title and the sentence were measured
    again over the photo and keep 4.5:1 or more.
  - A loading placeholder carries a shine that crosses it a fixed number
    of times and then rests, so a widget test can still settle; it stays
    still when the system asks for less motion. A photo that is missing
    or fails gets its own look instead of the placeholder.
  - The cover sentence no longer repeats ASOPRADO, and on a phone the
    account is the person icon with and without a session.

  The package page is rebuilt in the next commit.
  ```

### Fase F — Rehacer el detalle de un paquete, con sus fotos y sus fechas
**Encargo de diseño** (adenda, punto 6: pantalla 2 y lo que David toma de Airbnb y de FR Hotel; segunda adenda, punto 11.6:
presentar bien lo que la API da).

**Esta fase se ejecuta además con la enmienda 6 de "Enmiendas aprobadas" (al final de este plan): en el catálogo, la
tarjeta que queda sola en la última fila también va ancha. Suma a sus archivos `lib/screens/catalog_screen.dart` y una
prueba.**
- **Archivos (previstos 15, y 16 con `labels.dart`; 2 pantallas):** `lib/screens/details_screen.dart`, `lib/view_models/details_viewmodel.dart`,
  `lib/widgets/catalog/image_carousel.dart`, `lib/widgets/catalog/availability_label.dart` (se borra); nuevos `lib/widgets/catalog/photo_mosaic.dart`, `lib/widgets/catalog/booking_card.dart`,
  `lib/screens/photo_gallery_screen.dart` y `lib/widgets/common/app_calendar.dart`; `lib/widgets/catalog/tourist_card.dart` (cómo
  navega), `lib/app_router.dart`, `lib/theme/` (lo que falte), `test/details_viewmodel_test.dart` (nuevo) y
  `test/app_router_test.dart`; y `lib/utils/labels.dart`, solo si el texto de la antelación va ahí (límites). Widgets nuevos:
  en `lib/widgets/catalog/` y `lib/widgets/common/`.
- **Mínimos:**
  1. **Dirección propia, `/paquetes/<id>`** (ruta hija de `/`, con el `id` restringido a dígitos: `paquetes/:id(\d+)`). La tarjeta
     navega con `context.go` y lleva el paquete en `extra`; sin él (recarga, enlace), el ViewModel carga `GET /servicios/` y busca
     el `id`. Estados: cargando, error con reintento, "este paquete no está disponible" con el camino a la portada, y con datos.
     Un `id` que no es un número no tiene ruta y abre la entrada.
  2. **Fotos:** con cinco o más, un mosaico (una grande y cuatro chicas) y "Mostrar todas las fotos", que abre una página con
     todas (`/paquetes/<id>/fotos`, ruta hija); con una a cuatro, una composición propia; sin ninguna, un estado propio, que no
     es el marcador de carga; en teléfono, un carrusel con contador ("2 / 5"), sin avance automático. Cuántas fotos piden qué
     composición es una función pura, probada.
  3. **Datos** (segunda adenda, punto 11.6: mientras la API no dé más, la fase presenta bien lo que hay): el nombre; **una
     franja de datos** con los cuatro que la API sí da: el precio (`formatCop`), para cuántas personas es (`partySize`), la
     categoría (`categoryLabel`) y con cuántos días de antelación se reserva (`minLeadDays`, el `min_lead_days` del
     contrato); y **la descripción entera, por párrafos:** un párrafo por cada salto de línea que traiga `description`, sin
     párrafos vacíos; un texto con saltos nunca se pinta como un solo bloque. El cliente no decide dónde acaba un párrafo: un
     texto sin saltos es uno. Un dato que no llegó no se pinta (`partySize` o `minLeadDays` menor que 1, categoría vacía).
     Nada dice "Máx. 0".
  4. **Reservar:** una tarjeta fija junto al contenido en escritorio; en teléfono, una barra inferior con el precio y el botón.
     Dentro, `AppCalendar`: un mes a la vez, con sus nombres en español, donde solo se pueden elegir los días que devolvió la
     disponibilidad. Estados de las fechas: cargando, error con reintento, "Próximamente" si la lista llega vacía, y con fechas.
     "Reservar" (`AppButton.primary`, el único naranja) se habilita con una fecha elegida. **En esta fase no hace nada más:** su
     acción la pone G.
- **Límites:** `AppCalendar` no usa el selector de fechas de Material (saldría en inglés sin un paquete de idiomas) y sirve
  también para K. El detalle usa `AppShell`. `DetailsScreen` deja de recibir el paquete como parámetro obligatorio.
  La franja no dice si el precio es por persona o por el paquete (el contrato no lo dice; la tarjeta ya los pinta separados),
  y el texto de la antelación dice solo cuántos días: no promete que haya fecha. El detalle no abre ningún apartado para lo
  que la API no da (qué incluye, dónde empieza, las paradas, preguntas frecuentes). Cómo se parte la descripción y cómo se
  dice la antelación son dos funciones puras: en `details_viewmodel.dart` o en `lib/utils/labels.dart`.
- **Pruebas:** `DetailsViewModel`: por dirección, el `id` está (con datos), no está (no disponible) y la API falla (error, y el
  reintento funciona); con el paquete en memoria no pide el catálogo; disponibilidad con fechas, vacía y con fallo; elegir un día
  ofrecido lo guarda y elegir uno que no está no cambia nada; la función de las fotos con 0, 1, 4, 5 y 10. En `app_router_test.dart`:
  `/paquetes/8` y `/paquetes/8/fotos` tienen ruta y no piden sesión; `/paquetes/abc` no tiene ruta.
  **La descripción por párrafos:** dos párrafos separados por un salto de línea dan dos, en su orden; con renglones vacíos
  entre ellos no sale ninguno vacío; un texto sin saltos da uno, entero; una descripción vacía no da ninguno. **La
  antelación:** 1 día va en singular, varios en plural, y un valor menor que 1 no da texto.
- **Parada visual: sí.** Es la pantalla que David pidió copiar, y la última antes de que entre el dinero.
- **Criterio de aceptación:** la comprobación de interfaz da 0; `grep -rnE 'toStringAsFixed|isAvailable|AvailabilityLabel'
  lib/screens lib/widgets`, 0 líneas; `grep -rn 'Mostrar todas las fotos' lib | wc -l` da 1 o más; `grep -rn 'Future.delayed'
  lib/view_models/details_viewmodel.dart`, 0 líneas; `grep -c 'MaterialPageRoute(' lib/widgets/catalog/tourist_card.dart` da 0;
  `grep -rn 'minLeadDays' lib/screens/details_screen.dart lib/view_models/details_viewmodel.dart lib/widgets/catalog
  lib/utils/labels.dart | wc -l` da 1 o más (hoy 0); las pruebas de los párrafos y de la antelación existen y pasan;
  compuerta en PASS. El handoff lista los textos nuevos (el de la antelación entre ellos), dónde viven las dos funciones y
  las desviaciones de forma.
- **Fuera de alcance de esta fase:** lo que pasa al pulsar "Reservar" (G) y decir por qué un día está cerrado. Y lo que David
  echa en falta en el detalle y la API no da (qué incluye, dónde empieza, las paradas con su foto, preguntas frecuentes): pide
  campos nuevos y es el sexto texto para el backend de `docs/CONTEXT.md` §5. Reescribir las seis descripciones de la
  demostración es contenido, de la sesión Mentor.
- **Commit:**
  ```text
  feat(catalog): rebuild the package page with its photos and dates

  The package page showed one carousel, "Máx. 0 personas" and a price
  without separator, and could only be opened from the catalog.
  - It has its own address: opened directly, it loads the catalog and looks
    for its id, and says so when the package is not there.
  - Five or more photos make a mosaic with a page that shows them all; one
    to four get their own layout, none gets its own state, and a phone gets
    a carousel with a counter.
  - The booking card shows the price and the people, and a calendar where
    only the days the API returns can be chosen.

  "Reservar" is wired in the next commit.
  ```

### Fase F2 — Reformar la portada y retocar el marco
**Encargo de diseño,** como E (decisión bloqueada 2; segunda adenda de la verificación, punto 12, apartados A a D: léelo
entero antes de empezar, con `handoff-F.md` y el bloque "Auditoría Fase F" de `gaps.md`). Es la primera mitad del retoque
que sale de la parada visual de F (28 dic): la portada, la franja de fotos, el pie y la placa del logo. La otra mitad,
las dos páginas del paquete, es la fase F3; las dos se miran juntas, en la parada de F3. **Donde el punto 12 y una fase
anterior no coincidan, manda el punto 12:** sustituye lo que E y E2 fijaron de la portada (la foto `portada-01.jpg`, el
velo de `forest`, el título, la frase, el botón y que la portada deje asomar el catálogo) y del pie ("sin datos de
contacto"; segunda adenda, punto 1.4). Las medidas de FR Hotel que aparecen aquí son de la sesión Mentor (punto 12 B.3,
tomadas a 1280 × 800): el redactor no las midió.
- **Antes de empezar:** `git ls-files assets/images/portada-02.jpg assets/images/portada-02-movil.jpg` lista los dos archivos.
  Si falta alguno, **BLOQUEO: la fase no arranca.** El handoff dice cuál falta y que lo deja la sesión Mentor en un commit
  propio (el 28 dic están los dos, desde `178cef3`). No se sigue con `portada-01.jpg` ni con otra foto.
- **Leído para esta fase** (28 dic, sobre `52f6c37`. `git diff --stat ee4a40a 52f6c37 -- lib test pubspec.yaml assets web`
  no da salida: el código es el que leyó la cuarta revisión, y cada ruta y cada línea se volvió a comprobar):
  - *Portada.* `_CoverHero` (`lib/screens/catalog_screen.dart:229-346`) pinta `portada-01.jpg` (`:235`) al 66 % del alto de
    la ventana, entre 360 y 560 px (`:239-241`), con `AppColors.coverVeil` solo detrás del texto (`:289-292`;
    `lib/theme/app_colors.dart:78-101`), y el título (`:252`), la frase (`:255-256`) y el botón "Ver experiencias"
    (`:330-334`) abajo y a la izquierda. `coverVeil` y `coverVeilTextFraction` no tienen otro uso (`grep -rn coverVeil lib`,
    7 líneas). `pubspec.yaml` declara `portada-01.jpg` (`:35`) y todavía no las dos nuevas.
  - *Las fotos, medidas en su cabecera JPEG.* `portada-01.jpg`, 1600 × 1067 px y 161 512 bytes; `portada-02.jpg`,
    3840 × 2563 px y 1 943 191 bytes; `portada-02-movil.jpg`, 1600 × 1068 px y 348 582 bytes. Las dos nuevas son
    apaisadas.
  - *Letra.* `pubspec.yaml` empaqueta Bricolage Grotesque en 700 y 800 y DM Sans en 400, 500 y 700
    (`lib/theme/app_text_style.dart:6-8`): **no hay seminegrita (600).** La escala no tiene 60, 35 ni 17 px (skill
    `design-system`, líneas 43-46: 64, 36, 32, 24, 20, 16, 14 y 13), y ningún estilo separa las letras
    (`grep -rn letterSpacing lib`, 0 líneas).
  - *Catálogo.* `CatalogViewModel.visibleServices` aplica la categoría elegida (`lib/view_models/catalog_viewmodel.dart:27-31`)
    y la lista entera, `_services`, es privada (`:18`). La foto principal de un paquete es la primera de `images`
    (`lib/models/tourist_service_model.dart:115-117`), la que ya pinta su tarjeta (`lib/widgets/catalog/tourist_card.dart:98`).
  - *Marco.* `AppLogo` (`lib/widgets/common/app_logo.dart:29-46`) lo usan la barra (`app_top_bar.dart:118`; el logo mide 64
    px de alto desde 900 px y 44 por debajo, `:52-53`) y el pie (`app_footer.dart:31`). El pie es una fila
    (`app_footer.dart:29-54`): la placa a la izquierda y, a su lado, "Ecotur ASOPRADO" (`:38-43`) y una frase (`:45-50`),
    alineados a la izquierda; su comentario dice que no lleva contacto (`:11`). A 375 px la barra deja 190 px a
    "Experiencias": 343 de contenido (375 menos dos márgenes de 16, `app_content.dart:26-28`), menos 85 de la placa
    (44 × 920 / 525 más dos rellenos de 4, `app_logo.dart:20` y `:25`), 48 de la cuenta y 20 de separación
    (`app_top_bar.dart:70` y `:82`). Cuenta con las constantes; no medido en pantalla.
  - *Movimiento.* "Reducir movimiento" se pregunta hoy en tres sitios (`catalog_screen.dart:93`, `details_screen.dart:120`
    y `app_skeleton.dart:65`), y en `lib` no hay ningún `Timer` (`grep -rn Timer lib`, 0 líneas). El detalle es ruta hija
    de `/` (`lib/app_router.dart:221-253`): con un paquete abierto, la portada sigue montada debajo. La prueba 2 de
    `test/ui_render_test.dart` (`:71-98`) monta la portada con un catálogo vacío y espera con `pumpAndSettle` (`:91`).
  - *Línea base:* 186 pruebas, 19 de ellas `testWidgets` (contadas con `grep`; es la que declara `handoff-F.md`, con formato
    0 y análisis 0. El redactor no corrió la compuerta).
- **Archivos (previstos 12, y hasta 14; 1 pantalla y el marco):** `lib/screens/catalog_screen.dart`,
  `lib/view_models/catalog_viewmodel.dart`, nuevo `lib/widgets/catalog/photo_strip.dart`, `lib/theme/app_colors.dart`,
  `lib/theme/app_text_style.dart`, `pubspec.yaml`, `assets/images/portada-01.jpg` (se borra),
  `lib/widgets/common/app_footer.dart` y `lib/widgets/common/app_logo.dart`; `test/catalog_viewmodel_test.dart` y
  `test/catalog_layout_test.dart` (ganan casos) y nuevo `test/photo_strip_test.dart`. Solo si hacen falta:
  `lib/theme/app_dimens.dart` y `lib/widgets/common/app_top_bar.dart` (si la placa nueva no cabe en la barra de un
  teléfono sin tocarla). **Cuenta: 7 de `lib/`, `pubspec.yaml`, la foto que se borra y 3 de `test/`: 12; con los dos
  opcionales, 14, de 25** (ADR-0001).
- **Mínimos:**
  1. **La portada se reforma entera** (punto 12 A.1; B.2, B.3 y B.6).
     - *Foto.* `portada-02.jpg` y `portada-02-movil.jpg` entran en `pubspec.yaml`; `portada-01.jpg` sale de `pubspec.yaml` y
       del repositorio (`git rm`). Va a sangre, con `BoxFit.cover`. **Cuál de las dos se pinta lo decide una función pura,
       probada:** la de 1600 px solo donde no se estira (la caja de la portada, en píxeles físicos, cabe en 1600 × 1068);
       en cualquier otro caso, la de 3840 px. Nunca se elige la pequeña para ahorrar peso ("no negociable"). Con esta
       regla casi todos los teléfonos pintan la de 3840 px: a 375 × 667 px con densidad 3 la pequeña se estiraría 1,57
       veces, y con densidad 2, 1,05 (cuenta de la cuarta revisión; no vista en pantalla). No hay foto vertical para
       teléfono por ahora (punto 12 D.3).
     - *Velo.* Negro, parejo, sobre toda la foto, al **54 %** (David, 10:15). Es un valor de `lib/theme/app_colors.dart`,
       con nombre por uso; `coverVeil` y `coverVeilTextFraction` salen del tema. Bajarlo al 40 % en la parada es cambiar
       ese número.
     - *Alto.* El 84 % del alto de la ventana, sin tope máximo (medida de la sesión Mentor: 675 de 800 px). Si conserva un
       mínimo para ventanas muy bajas, el handoff lo declara.
     - *Textos, letra a letra, y ningún botón.* Título "VIVE TU TERRITORIO" y subtítulo "CONOCE TU PAÍS", centrados a lo
       ancho y a lo alto de la foto. Se van "Prado, Tolima, te espera", la frase y "Ver experiencias". El título sigue
       siendo el encabezado de la página para un lector de pantalla.
     - *Letra* (tamaños de la sesión Mentor; las familias son las del cliente). Desde 900 px, el título a 60 px y el
       subtítulo a 17 px con las letras separadas; por debajo se reducen para caber, sin partir una palabra. Son estilos
       nuevos de `lib/theme/app_text_style.dart`, con nombre por uso. **El peso del título es 700,** negrita: el cliente
       no empaqueta la seminegrita de FR Hotel (punto 12 D.3). Cuánto se separan las letras y los tamaños de teléfono no
       los trae el punto 12: los fija el ejecutor en el tema y los declara.
     - *Aparición.* El bloque de texto sube desde abajo mientras se aclara, en 1,25 s (medida de la sesión Mentor), una
       sola vez, al montarse la portada. Con "reducir movimiento" aparece sin animación. Termina sola.
     - *Contraste, medido como en E2* (`gaps.md`, quinto hallazgo de la auditoría de E): sobre el archivo que la función
       elige en cada tamaño, con el recorte de `BoxFit.cover` y la posición real del título y del subtítulo con las fuentes
       del repositorio, tomando el píxel más claro bajo cada texto, en 14 tamaños de ventana o más, de 320 × 568 a
       2560 × 1440, entre ellos 320 × 568, 360 × 640, 375 × 667, 1280 × 800 y 2560 × 1440. **Con el 54 %, 4,5:1 como
       mínimo en todos.** La tabla del handoff trae además la columna del 40 %, para que David decida en la parada sin
       otra corrida, y, por tamaño y densidad de pantalla (1, 2 y 3), qué archivo se eligió y cuánto se estira. El guion
       no entra en el repositorio.
  2. **Una franja de fotos en movimiento, justo debajo de la portada** (punto 12 A.2; B.3 y B.4). Componente nuevo
     (`PhotoStrip`), entre la portada y el título del catálogo.
     - *Qué pinta.* Una foto por paquete, la principal (la que pinta su tarjeta), en el orden en que la API da los
       paquetes; encima, un velo negro y, centrados, el título "DISFRUTA NUEVAS EXPERIENCIAS" y el subtítulo "QUE ASOPRADO
       TIENE PARA TI" ("TI", sin tilde), los mismos sobre todas las fotos. **Sin botón:** no lleva a ningún sitio y no
       parece un control.
     - *Medidas* (de la sesión Mentor): 400 px de alto; el título a 35 px, en negrita, y el subtítulo a 17 px. Son
       estilos del tema. En teléfono las letras se reducen para caber; el alto en teléfono no lo trae el punto 12: lo
       decide el ejecutor y lo declara.
     - *Movimiento.* Cambia sola cada 5 s con un deslizamiento de 0,5 s hacia la izquierda, en el que el título y el
       subtítulo se van con su foto; tras la última vuelve la primera. Se detiene con el puntero encima. Lleva un control
       para pausarla y reanudarla (48 px, icono `_outlined`, con nombre para el lector de pantalla), para quien no usa
       puntero. Con "reducir movimiento" no cambia sola ni se desliza. No cambia mientras hay otra página o un diálogo
       encima de la portada. Con una sola foto se queda quieta y no lleva control.
     - *Estados.* **Mientras el catálogo carga, su sitio lo guarda el marcador de carga,** para que el catálogo no baje
       de golpe cuando llegan las fotos (punto 12 D.3). Si el catálogo falla, llega vacío o ningún paquete tiene foto, la
       franja no se pinta. Una foto que no descarga pinta lo que ya pinta `AppPhoto`.
     - *Velo.* Un valor propio del tema, distinto del de la portada (que puede bajar en la parada): **el 54 %, y no el
       49 % de FR Hotel** (punto 12 D.3). Las fotos de la franja las da la API y pueden ser cualesquiera: con el 49 %, el
       texto blanco sobre una foto blanca da 3,8:1, y el subtítulo de 17 px pide 4,5:1; con el 54 % da 4,6:1 (cuenta de
       la cuarta revisión).
     - *De dónde salen las fotos.* De un dato nuevo de `CatalogViewModel`, con sus pruebas: **enseña todos los paquetes,
       aunque abajo se haya elegido una categoría** (punto 12 D.3). La franja recibe la lista y no llama a nada.
     - **No impide que una prueba termine:** entre un cambio y el siguiente no queda ningún cuadro pedido. El avance lo
       lleva un `Timer` que se cancela al desmontarse, no una animación que se repite, y nada en `lib/` pregunta si corre
       dentro de una prueba. La fase F3 monta la portada debajo de sus páginas en una prueba: depende de esto.
  3. **El pie, centrado y con los datos de ASOPRADO** (punto 12 A.4; deja sin efecto el punto 1.4 de la segunda adenda).
     La placa del logo, la frase "Paquetes turísticos de ASOPRADO en Prado, Tolima." y los cinco datos van centrados. Los
     datos, letra a letra, como los dio David (de una captura que dice tomada de la página de ASOPRADO):
     - "Dirección": "Km 1 vía Prado - Purificación"
     - "Correo electrónico": "asoprado2008@yahoo.es"
     - "Celular": "318 390 25 25 - 318 415 20 37"
     - "Horario de atención": "7:00 am - 12:30 pm y 2:00 pm - 6:00 pm"
     - "Quejas y reclamos": "atencionalciudadanoasoprado@gmail.com"

     **En esta fase son texto que se puede seleccionar y copiar, no enlaces:** el correo y los celulares pasan a serlo
     en la fase G, cuando entre `url_launcher` (punto 12 D.3). **El "Ecotur ASOPRADO" suelto del pie se va,** porque lo
     dice la placa (punto 12 D.3). *Teléfono:* una columna centrada, sin cortar un correo. *Escritorio:* como lo componga
     el ejecutor, centrado y dentro de 1120 px. Sigue siendo el mismo pie en todas las páginas del marco.
  4. **"Ecotur ASOPRADO" dentro de la placa del logo** (punto 12 A.5). `AppLogo` pinta, dentro de la misma placa `surface`,
     el logo entero y las palabras "Ecotur ASOPRADO", como texto y con un estilo del tema: no se dibuja un logotipo nuevo.
     Vale para la barra y para el pie, que usan ese componente. **A 375 px la barra no desborda y "Experiencias" se lee
     entera;** a 320 px no desborda. Cómo van las palabras (al lado o debajo, en uno o dos renglones) lo decide el
     ejecutor; el handoff trae el ancho de la placa y el que le queda a "Experiencias" a 375 y a 320 px. Un lector de
     pantalla oye el nombre una vez.
- **Decidido por David al leer el retoque** (punto 12 D.3: "acepto todo como esta excepto por lo siguiente"; ya no se
  pregunta). De las lecturas de la cuarta revisión, las de esta fase: (a) el título en negrita, 700; (b) la foto
  pequeña, solo donde no se estira; (c) el velo de la franja, al 54 %; (d) la franja guarda su sitio mientras carga; (e)
  la franja enseña todos los paquetes; (i) los datos del pie, texto que se copia; y (j) el "Ecotur ASOPRADO" suelto del
  pie se va. Están escritas dentro de cada mínimo. Y sobre la skill `design-system`, de la que la portada y la franja se
  apartan: "esta por encima de la skill mi criterio; si me gusta como se ve, se queda" (punto 12 D.5).
- **Límites:**
  - Ningún color, tamaño de letra, peso, separación de letras, radio ni espaciado a mano (`AGENTS.md` §4): los dos velos
    y los estilos nuevos son valores de `lib/theme/`, con nombre por uso, y el contraste de cada par nuevo se mide y se
    declara. Los únicos textos en mayúsculas sostenidas son los cuatro que fijó David.
  - Ningún paquete nuevo: `pubspec.yaml` cambia solo en sus líneas de imágenes y `pubspec.lock` no cambia.
  - Capas (`AGENTS.md` §3): la franja recibe datos y no llama a un servicio; qué fotos van en ella lo dice
    `CatalogViewModel`.
  - No se usa `TickerMode.of`: la documentación actual lo marca obsoleto ("Referencias").
  - La portada no lleva ningún botón naranja.
  - No se tocan las dos páginas del paquete ni lo suyo, que es de F3 (`details_screen.dart`, `photo_gallery_screen.dart`,
    `details_viewmodel.dart`, `app_back_button.dart`, `lib/app_router.dart`, `lib/services/`); ni `AppShell`,
    `ShellViewModel`, `tourist_card.dart`, `booking_card.dart`, `app_calendar.dart`, `image_carousel.dart`,
    `photo_mosaic.dart`, la composición del catálogo, "Experiencias", `AppColors.photoVeil` (lo usa el inicio de sesión)
    ni ninguna pantalla vieja.
- **Pruebas** (`AGENTS.md` §6: se prueba donde hay lógica, y la pieza nueva que se mueve gana la suya, como
  `AppSkeleton` y `AppCalendar`). En los dos archivos que ya existen se añaden casos; ninguno se borra ni se cambia.
  - `test/catalog_viewmodel_test.dart`, las fotos de la franja: (1) una por paquete con foto, la principal, en el orden
    de la API; (2) un paquete sin fotos no aporta ninguna; (3) elegir una categoría no las cambia; (4) con el catálogo
    vacío, o si la API falla, no hay ninguna.
  - `test/catalog_layout_test.dart`, qué foto de portada se elige: (5) una caja de 1280 × 672 con densidad 1, la
    pequeña; (6) de 2560 × 1210 con densidad 1, la grande; (7) de 375 × 560 con densidad 3, la grande; (8) justo
    1600 × 1068 físicos, la pequeña.
  - `test/photo_strip_test.dart` (nuevo; pruebas de widget del componente, con `buildAppTheme()`): (9) con tres fotos,
    a los 5 s enseña la segunda y, tras la última, vuelve la primera; (10) con el puntero encima no cambia, y al salir
    vuelve a cambiar; (11) el control la pausa y la reanuda; (12) con `MediaQueryData(disableAnimations: true)` no cambia
    en 10 s; (13) con una sola foto no cambia nunca y no hay control; (14) recién montada, `pumpAndSettle()` vuelve y
    `tester.binding.hasScheduledFrame` es falso; (15) con otra ruta encima no cambia, y al volver sigue.
  - **Las 186 de hoy siguen pasando sin tocar una espera.** `test/ui_render_test.dart` no se edita: su prueba 2 es la
    comprobación de que la portada, con su aparición, termina. Si se cuelga, se arregla la portada, no la prueba.
  - La portada, el pie y la placa solo cambian el aspecto: se miran a mano en la parada de F3. Se busca por `Key` o por
    tipo; ningún texto se afirma.
- **Parada visual: no.** Lo que esta fase cambia lo mira David en la parada de F3, con las dos páginas del paquete (una
  sola parada para todo el retoque). F3 no construye sobre la portada ni sobre el pie: si en la parada algo de aquí no
  convence, se retoca sin deshacer F3.
- **Criterio de aceptación:** la comprobación de interfaz da 0 en `lib/screens/catalog_screen.dart` y en
  `lib/widgets/catalog/photo_strip.dart`; en los de `lib/widgets/common/` que toca, `grep -nE
  'Color\(0x|\bColors\.|fontSize:|fontFamily:|circular\(|FontWeight\.|broken_image' lib/widgets/common/app_footer.dart
  lib/widgets/common/app_logo.dart lib/widgets/common/app_top_bar.dart | grep -v 'Colors\.transparent'`, 0 líneas (hoy 0);
  `git ls-files assets/images/portada-01.jpg | wc -l` da 0 (hoy 1), `grep -rn 'portada-01' lib pubspec.yaml | wc -l` da 0
  (hoy 2) y `grep -c 'portada-02' pubspec.yaml` da 2 (hoy 0); `grep -rn 'coverVeil' lib | wc -l` da 0 (hoy 7);
  `grep -rnE 'te.u00A0espera|Ver experiencias|Conoce los paquetes turísticos' lib | wc -l` da 0 (hoy 3);
  `grep -rn 'VIVE TU TERRITORIO' lib | wc -l`, `grep -rn 'CONOCE TU PAÍS' lib | wc -l`,
  `grep -rn 'DISFRUTA NUEVAS EXPERIENCIAS' lib | wc -l` y `grep -rn 'QUE ASOPRADO TIENE PARA TI' lib | wc -l` dan 1 o
  más cada uno (hoy 0), y `grep -rn 'PARA TÍ' lib | wc -l` da 0;
  `grep -c 'asoprado2008@yahoo.es' lib/widgets/common/app_footer.dart`,
  `grep -c 'atencionalciudadanoasoprado@gmail.com' lib/widgets/common/app_footer.dart`,
  `grep -c '318 390 25 25 - 318 415 20 37' lib/widgets/common/app_footer.dart`,
  `grep -c 'Km 1 vía Prado - Purificación' lib/widgets/common/app_footer.dart` y
  `grep -c '7:00 am - 12:30 pm y 2:00 pm - 6:00 pm' lib/widgets/common/app_footer.dart` dan 1 o más cada uno (hoy 0);
  `grep -c 'Ecotur ASOPRADO' lib/widgets/common/app_logo.dart` da 1 o más (hoy 0) y
  `grep -c "'Ecotur ASOPRADO'" lib/widgets/common/app_footer.dart` da 0 (hoy 1);
  `grep -rnE 'FLUTTER_TEST|Platform\.environment|TickerMode\.of' lib | wc -l` da 0 (hoy 0);
  `grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l` da 26 o más (las 19 de hoy y las 7 de la franja);
  `git diff --stat <hash>~1 <hash> -- lib/app_router.dart test/app_router_test.dart test/ui_render_test.dart
  test/ui_render_test.mocks.dart test/details_viewmodel_test.dart pubspec.lock lib/screens/details_screen.dart
  lib/screens/photo_gallery_screen.dart lib/view_models/details_viewmodel.dart lib/widgets/common/app_back_button.dart
  lib/widgets/common/app_shell.dart lib/view_models/shell_viewmodel.dart lib/widgets/catalog/tourist_card.dart
  lib/widgets/catalog/booking_card.dart lib/widgets/catalog/image_carousel.dart lib/widgets/catalog/photo_mosaic.dart
  lib/widgets/common/app_calendar.dart lib/services lib/models lib/abstractions` no da salida; compuerta en PASS. El
  handoff trae: la tabla de contraste de la portada (con el 54 % y con el 40 %) y la de qué foto se elige y cuánto se
  estira; el velo de la franja y su contraste sobre una foto blanca; cada valor nuevo del tema con su contraste; el
  ancho de la placa y de "Experiencias" a 375 y a 320 px; los textos nuevos y los que se van; y las desviaciones de
  forma.
- **Fuera de alcance de esta fase:** las dos páginas del paquete, el visor, "qué incluye" y las peticiones repetidas
  (F3); que los datos del pie sean enlaces (G); que una foto de la franja lleve a su paquete; una foto de portada
  vertical para teléfono (punto 12 D.3: por ahora no); los festivos cerrados en el calendario (punto 12 A.9: son del
  backend); los nombres y los textos de los seis paquetes (punto 12 A.10: contenido, fuera del repositorio; los carga
  David); y poner al día la skill `design-system` (Residual 13, de David).
- **Commit:**
  ```text
  feat(ui): rework the cover and the frame after the visual stop

  At the visual stop after the package page the cover looked dated (a
  small photo stretched on a wide monitor, under a green veil) and the
  frame gave no way to reach ASOPRADO.
  - The cover is rebuilt: a new photo of the Prado reservoir in two
    sizes, the small one only where it is not stretched; an even black
    veil; the title and the subtitle centred, rising once as they fade
    in; and 84 % of the window height. The old photo leaves the
    repository.
  - Under it, a strip slides through the main photo of each package
    every five seconds. It rests under the pointer, on its pause control,
    when the system asks for less motion and while another page is on
    top, and it schedules no frame between changes, so a widget test can
    still settle.
  - The footer is centred and carries ASOPRADO's address, e-mails,
    phones and opening hours as text; the logo plate reads "Ecotur
    ASOPRADO".

  The package pages are retouched in the next commit.
  ```

### Fase F3 — Retocar las dos páginas del paquete y dar dirección al visor de fotos
**Encargo de diseño,** como E (decisión bloqueada 2; segunda adenda de la verificación, punto 12, apartados A, B y D:
léelo entero antes de empezar, con `handoff-F.md`, `handoff-F2.md` y el bloque "Auditoría Fase F" de `gaps.md`). Es la
segunda mitad del retoque que sale de la parada visual de F: la flecha de volver, la página de fotos sin su rótulo, el
visor de fotos y "qué incluye". Trae además lo que David decidió al leer el retoque (punto 12 D.1, D.2 y D.4): **el
visor tiene dirección propia, "qué incluye" va bajo la franja de datos, y abrir una de estas páginas por su dirección
no repite peticiones.**
**Enmienda 7 (David, 28 dic, 14:15 y 14:19; sección "Enmiendas aprobadas"): de la propuesta (m) vale la otra forma.
"Atrás" del navegador sale del visor de una vez: cambiar de foto navega dentro de `Router.neglect`, y el criterio
`grep -rn 'Router.neglect' lib | wc -l` da 1 (ADR-0008). El ADR-0007 recoge el mínimo 5.**
**Enmienda 8 (David, 28 dic, 15:58; sección "Enmiendas aprobadas"): para cerrar esta fase, que quedó parcial en
`2cd436b`, se puede tocar `lib/widgets/common/app_footer.dart`, y solo para lo que esa enmienda dice: los datos de
contacto del pie pasan a texto corriente, sin `SelectionArea`. Con eso entra `test/package_addresses_test.dart`.**
- **Leído para esta fase** (28 dic, sobre `52f6c37`; cada ruta y cada línea, medidas ese día):
  - *Cómo se declaran las direcciones.* Son constantes y funciones de `AppRoutes` (`lib/app_router.dart:24-113`): la del
    paquete, `package(int id)` (`:53`); la de sus fotos, `packagePhotos(int id)` (`:56`), con su último tramo en una
    constante privada (`_photosSegment`, `:59`); el nombre del parámetro, `packageIdParameter` (`:50`). La tabla las
    anida: el paquete es hija de `/` (`:187-193`, `:221-225`), con el `id` restringido a dígitos (`:id(\d+)`, `:225`), y
    sus fotos, hija del paquete (`:238-240`). El `id` lo lee `_packageIdOf` con `int.tryParse` (`:152-154`; un número
    demasiado largo vale `_noPackageId`, `:157`); el paquete que viaja en `extra` se lee por su tipo (`_packageIn`,
    `:162-163`); y cada página lleva `ValueKey<int>(id)` (`:231`, `:244`). Una dirección sin ruta abre la portada
    (`onException`, `:185`).
  - *`AppRoutes.redirect`* (`:81-100`) solo guarda la verificación (`:89-92`), el perfil (`:93-95`) y la administración
    (`:96-98`); lo demás pasa (`:99`). Las páginas de un paquete son públicas, como la portada, y su comentario avisa:
    una ruta no pide más que las rutas declaradas debajo de ella (`:79-80`).
  - *Pruebas de las direcciones* (`test/app_router_test.dart`, 26 pruebas, ninguna monta una pantalla): `redirectFor`
    llama a la función pura (`:7-17`) y `hasRoute` pregunta a la tabla real (`:21-23`). Del paquete hay: no pide sesión
    (`:111-119`); `AppRoutes.package` y `packagePhotos` escriben la dirección (`:122-127`); tienen ruta (`:183-186`); y
    no la tiene un `id` que no es un número (`:188-192`) ni `/paquetes` solo (`:194-196`). Ninguna prueba del repositorio
    monta `EcoturApp` (`grep -rn EcoturApp test`, 0 líneas).
  - *`go_router` 17.5.0, leído en la caché local* (`pubspec.lock:283-290`): la clave de una página sale del patrón de su
    ruta, no de la dirección (`lib/src/match.dart:211`, `:231` y `:272`): dos direcciones de la misma ruta comparten página y
    `State`, salvo que la pantalla lleve otra clave. Una dirección que cambia con `go` añade una entrada al historial
    del navegador (`lib/src/information_provider.dart:118-125` y `:131-136`); con `Router.neglect` la sustituye
    (`:126-127`; `doc/navigation.md:52-62`). Un `extra` que no es JSON se pierde al guardarse en el historial
    (`lib/src/match.dart:1012-1018`): "atrás" y "adelante" del navegador llegan sin él. La dirección con la que arranca
    es la de la plataforma si no es `/` (`lib/src/router.dart:607-625`), y una prueba la fija con
    `defaultRouteNameTestValue` (`flutter_test`, `lib/src/window.dart:462-469`).
  - *Cómo llega `CatalogService` a cada pantalla.* `EcoturApp` arma la tabla una vez (`lib/main.dart:56-62`) con
    `const AppServices()` si nadie le pasa otra cosa (`:47`). `AppServices.catalogService` puede ser nulo y no tiene
    valor de reserva (`lib/app_router.dart:133`; la sesión sí lo tiene, `:142`), y la tabla lo entrega tal cual a cinco
    rutas (`:190`, `:234`, `:247`, `:265` y `:273`). Con nulo, cada pantalla crea el suyo
    (`lib/screens/catalog_screen.dart:70`, `lib/screens/details_screen.dart:90`,
    `lib/screens/photo_gallery_screen.dart:88`), y cada servicio, su `ApiClient` (`lib/services/catalog_service.dart:10`):
    **en la aplicación real son tres servicios distintos, uno por página.**
  - *Qué pide cada página.* La portada, el catálogo (`lib/view_models/catalog_viewmodel.dart:80`) y, al llegar, la
    disponibilidad de cada paquete (`:95-97`, `:108`). El detalle, sin paquete en `extra`, el catálogo
    (`lib/view_models/details_viewmodel.dart:120-123`, `:133`) y después la disponibilidad del suyo (`:158`), con el
    mismo rango que la portada: de hoy a hoy más 365 (`catalog_viewmodel.dart:88-94`; `details_viewmodel.dart:180-187`).
    La página de fotos, sin paquete en `extra`, solo el catálogo (`photo_gallery_screen.dart:92-93`). Como una
    dirección hija deja montadas a sus madres (ADR-0005, punto 4), abrir `/paquetes/1` por su dirección pide el
    catálogo 2 veces y la disponibilidad de ese paquete 2 veces, y `/paquetes/1/fotos`, el catálogo 3 veces (medido por
    la auditoría de F con dobles, `gaps.md`, noveno hallazgo; el redactor no lo volvió a correr). Un visor con página
    propia sería la cuarta.
  - *Por qué no se comparte en la administración.* El tablero crea su servicio (`lib/screens/admin_kanban_screen.dart:71`),
    lee con `fetchServices` (`lib/view_models/admin_kanban_viewmodel.dart:60`) y, tras una acción, vuelve a leer sin
    esperar a esa lectura (`:119`) y deja de marcarse como cargando (`:126`): con otra acción en ese hueco, una lectura
    compartida sería la de antes de la acción.
  - *Volver.* `AppBackButton` ya existe (`lib/widgets/common/app_back_button.dart:7-23`: `Icons.arrow_back_outlined`, 48 px,
    texto de ayuda "Volver" y `Navigator.maybePop`, `:20`), y lo usan seis pantallas viejas (`grep -rn AppBackButton lib`).
    El detalle no tiene flecha (`details_screen.dart:183-284`; en teléfono lo primero que pinta es el carrusel, `:242`).
    **La página de fotos ya tiene un camino de vuelta:** el botón "Volver al paquete", arriba a la izquierda
    (`photo_gallery_screen.dart:157-162`, `Key('gallery_back')`), que navega con `context.go` (`:103-105`).
  - *Página de fotos.* El rótulo sale de `_photoCountLabel` (`photo_gallery_screen.dart:27`) y se pinta en `:174-178`. Una
    foto no se puede pulsar (`_GalleryPhoto`, `:210-235`). `AppPhoto` admite cómo se ajusta la foto
    (`lib/widgets/common/app_photo.dart:21-24`).
  - *Descripción.* `descriptionParagraphs` (`details_viewmodel.dart:36-39`) y `_Description` (`details_screen.dart:488-526`,
    que pinta el título "Sobre esta experiencia", `:513`), con cuatro pruebas (`test/details_viewmodel_test.dart:317-341`).
    La franja de datos es `_DataStrip`, y `_Description` va justo después: en escritorio, en la columna de la izquierda
    (`details_screen.dart:198` y `:209`); por debajo de 900 px, seguidas (`:259` y `:261`). **Los seis textos de la
    demostración terminan el párrafo con un punto** ("Incluye: guía, chaleco salvavidas, refrigerio."; lo leyó la cuarta
    revisión en `paquetes.json`, fuera del repositorio): partido solo por comas, la última etiqueta saldría con su punto.
  - *Línea base:* la que declare `handoff-F2.md` (hoy, 186 pruebas y 19 `testWidgets`; con F2, 26 `testWidgets`).
- **Archivos (previstos 14, y hasta 17; 3 pantallas):** `lib/widgets/common/app_back_button.dart`,
  `lib/screens/details_screen.dart`, `lib/view_models/details_viewmodel.dart`, `lib/screens/photo_gallery_screen.dart`,
  nuevos `lib/widgets/catalog/photo_viewer.dart` y `lib/screens/photo_viewer_screen.dart`, `lib/app_router.dart`,
  `lib/services/catalog_service.dart` y `lib/theme/app_colors.dart`; `test/details_viewmodel_test.dart` y
  `test/app_router_test.dart` (ganan casos), y nuevos `test/photo_viewer_test.dart`, `test/catalog_service_test.dart` y
  `test/package_addresses_test.dart`. Solo si hacen falta: `lib/theme/app_text_style.dart`, `lib/theme/app_dimens.dart`
  y un widget nuevo en `lib/widgets/catalog/` para "qué incluye". **Cuenta: 9 de `lib/` y 5 de `test/`: 14; con los
  tres opcionales, 17, de 25** (ADR-0001). Las pantallas son tres: el detalle, la página de fotos y el visor.
- **Mínimos:**
  1. **Una flecha de volver, arriba a la izquierda, en el detalle y en la página de fotos** (punto 12 A.3), en teléfono y
     en escritorio y en todos los estados de las dos páginas. Es `AppBackButton`, el componente que ya existe: un solo
     botón de volver en todo el cliente. **Lleva a la página madre,** no a la última visitada, con `context.go` y las
     direcciones de `AppRoutes` (ADR-0005, punto 4): del detalle a la portada (`Key('details_back')`) y de las fotos al
     paquete, con el paquete en `extra` como hoy (`Key('gallery_back')`, que se conserva). `AppBackButton` gana para eso
     una acción opcional; sin ella hace lo de hoy, y las seis pantallas viejas no cambian. **En la página de fotos
     sustituye al botón "Volver al paquete":** no quedan dos caminos de vuelta arriba (punto 12 D.3). En teléfono, donde
     el carrusel va de borde a borde, la flecha se lee sobre cualquier foto.
  2. **La página de fotos pierde el rótulo "5 fotos"** (punto 12 A.6): se van `_photoCountLabel` y su texto. El nombre
     para el lector de pantalla ("Foto 2 de 5") se queda.
  3. **Un visor de fondo oscuro, con dirección propia** (punto 12 A.7, B.5 y D.1), como el de Airbnb. Son dos piezas:
     el componente `PhotoViewer` (`lib/widgets/catalog/photo_viewer.dart`), que recibe las direcciones de las fotos, cuál
     enseña y a quién avisar cuando la persona cambia de foto o cierra, y no sabe nada de paquetes, de direcciones ni de
     `go_router`; y su pantalla, `PhotoViewerScreen` (`lib/screens/photo_viewer_screen.dart`), que tiene el paquete,
     pinta los estados y convierte esos avisos en navegación.
     - *Qué se ve.* La foto, grande, sobre negro: la página cubre toda la ventana (no usa `AppShell`: ni barra ni pie) y
       la foto se ajusta a lo que la ventana deja (`BoxFit.contain`, sin tamaño fijo; al cambiar la ventana, se
       reajusta). Arriba, a la izquierda, "Cerrar" con su equis; arriba, el contador ("2 / 5"); y una flecha a cada
       lado. En la primera foto no hay anterior y en la última no hay siguiente. Con una sola foto, ni flechas ni
       contador.
     - *Cómo se maneja.* Cambia con las flechas, con las teclas de flecha (sin haber pulsado antes dentro) y, en
       teléfono, con el dedo; se cierra con "Cerrar" y con Escape.
     - *Su dirección: `/paquetes/<id>/fotos/<n>`.* Es ruta hija de la página de fotos, como esta lo es del paquete:
       un tramo solo de dígitos (`:foto(\d+)`, con el nombre del parámetro en una constante de `AppRoutes`), y la
       escribe una función nueva, `AppRoutes.packagePhoto(id, n)`. **`n` es el número que enseña el contador:** la
       primera foto es la 1. Es pública, como su madre: `AppRoutes.redirect` no cambia. La página lleva
       `ValueKey<int>(id)`, como las otras dos; **el número de foto no entra en la clave,** para que cambiar de foto
       no vuelva a montar el visor.
     - *Abrirlo.* Pulsar una foto de la página de fotos navega con `context.go` a la dirección de esa foto, con el
       paquete en `extra`. Las fotos del mosaico y del carrusel del detalle siguen abriendo la página de fotos, no el
       visor.
     - *Recargar* (punto 12 D.1): la dirección es la de la foto que se está viendo, así que recargar vuelve a abrir el
       visor en esa foto. Sin paquete en `extra` (recarga, enlace), la pantalla lo pide como la página de fotos
       (`DetailsViewModel.loadPackage`): no hay un ViewModel nuevo.
     - *Cambiar de foto* navega con `context.go` a la dirección de la otra foto, con el paquete en `extra`: cambia la
       barra de direcciones, y no la página ni su estado (no hay transición de página ni se vuelve a pedir nada).
       **Cada foto vista queda en el historial del navegador** (propuesta (m)).
     - *Cerrar* lleva a la página de fotos, su madre, con `context.go` y el paquete en `extra`, también si el visor se
       abrió por su dirección. La página de fotos sigue montada debajo: se ve como estaba.
     - *"Atrás" del navegador* va a la dirección anterior del historial: si la persona abrió el visor desde la página
       de fotos y no cambió de foto, a la página de fotos; si pasó fotos, a la foto anterior; si abrió el visor por su
       dirección en una pestaña nueva, fuera del cliente, como con cualquier página abierta así. El "atrás" del
       sistema en Android cierra la página de arriba, el visor, y deja la de fotos (así lo vio la auditoría de F entre
       las fotos y el paquete; con el visor, sin ensayar).
     - *Un número de foto que no existe* (el 0, uno mayor que las fotos que hay, un paquete sin fotos o un paquete que
       no está en el catálogo): el visor lo dice sobre su fondo y ofrece el camino a la página de fotos
       (`Key('viewer_no_photo')`); no redirige solo y la dirección no cambia (propuesta (l)). La página de fotos ya dice
       lo que pasa con ese paquete. Un tramo que no es un número (`/paquetes/8/fotos/abc`) no tiene ruta y abre la
       portada, como `/paquetes/abc`; un número demasiado largo no es ninguna foto. **Qué foto es un número de la
       dirección lo decide una función pura, probada,** en `details_viewmodel.dart`, junto a `photoLayoutFor`.
     - *Estados de la pantalla* (`AGENTS.md` §4): cargando (mientras llega el catálogo; "Cerrar" ya funciona), error con
       reintento, "esta foto no existe" y con la foto. Una foto que no descarga pinta lo que ya pinta `AppPhoto`.
     - El negro, y el blanco de lo que va encima, son valores del tema, con su contraste declarado; los iconos,
       `_outlined`, con zonas de 48 px y nombre para el lector de pantalla.
  4. **"Qué incluye", a la vista en el detalle** (punto 12 A.8, B.1 y D.2).
     - *De dónde sale.* Del último párrafo de `description`, cuando empieza por `Incluye:`. Lo que sigue se parte por
       comas y cada trozo es una etiqueta. Ese párrafo deja de pintarse en "Sobre esta experiencia". Lo decide una función
       pura, probada, en `details_viewmodel.dart`, junto a `descriptionParagraphs`, que no cambia.
     - *Bordes* (punto 12 D.3): `Incluye:` vale en mayúsculas o en minúsculas; el punto final del párrafo no entra en la
       última etiqueta; un trozo vacío no es una etiqueta; un párrafo `Incluye:` que no es el último, o que no deja
       ninguna etiqueta, se queda como texto. La etiqueta se pinta como está escrita: el cliente no la recorta a cinco
       palabras ni le cambia las mayúsculas.
     - *Dónde va* (punto 12 D.2): **debajo de la franja de datos y antes de "Sobre esta experiencia",** a 375 y a
       1280 px. En escritorio, si ocupa todo el ancho bajo la franja o va en la columna del texto, encima de él, lo
       decide el ejecutor y lo declara, con el píxel en el que empieza la tarjeta de reserva a 1280 px (hoy, el 778:
       auditoría de F, séptimo hallazgo).
     - *Cómo se ve.* Un bloque con el título "Qué incluye" (`Key('details_includes')`) y las etiquetas, todas a la vista
       sin un toque; si no caben en un renglón, pasan al siguiente, sin cortarse. No son botones: ni tinta ni foco. Sin
       etiquetas, el bloque no se pinta, tampoco su título.
     - Es provisional: cuando la API dé las etiquetas, se leen de ahí `(backlog FE-31)`. El comentario de la función lo
       dice.
  5. **Abrir por su dirección un paquete, su página de fotos o el visor no repite la petición del catálogo ni la de
     disponibilidad** (punto 12 D.4): la que ya está en curso se comparte entre las páginas.
     - *En el servicio.* `CatalogService` gana un parámetro de constructor con nombre, falso si no se dice. Con él en
       verdadero, `fetchServices` devuelve la petición que ya está en curso, si la hay, y `fetchAvailability` hace lo
       mismo para el mismo paquete y el mismo rango. Cuando la petición termina, con respuesta o con fallo, se olvida:
       **no se guarda ninguna respuesta,** y la llamada siguiente (un reintento, volver a entrar) pide otra vez a la
       API. Un fallo llega a todas las páginas que la compartían. Sin el parámetro, el servicio hace lo de hoy.
     - *En la tabla.* `buildAppRouter` crea una sola vez el servicio de las páginas públicas (el que venga en
       `AppServices` o, si no viene ninguno, uno que comparte) y entrega ese mismo a la portada, al paquete, a sus fotos
       y al visor. Las dos rutas de la administración siguen recibiendo `services.catalogService`, como hoy
       (`app_router.dart:265` y `:273`): su tablero escribe y vuelve a leer, y no comparte.
     - *Lo que se cuenta después.* Abierta por su dirección cualquiera de las tres, sale 1 `GET /servicios/` y 1
       `GET /servicios/<id>/disponibilidad` de ese paquete (más la de cada uno de los demás, que pide la portada, como
       hoy). Hoy son 2 y 2 con el paquete, y 3 con la página de fotos.
     - *Lo que no cubre,* y se declara: el reintento vuelve a pedir, y es lo que se quiere; y "atrás" o "adelante" del
       navegador hacia una página que ya se cerró la monta de nuevo sin `extra`, así que pide el catálogo una vez
       (propuesta (o)).
- **Decidido por David al leer el retoque** (punto 12 D; ya no se pregunta): el visor tiene dirección propia y recargar
  lleva a él, en la misma foto (D.1, que deja sin efecto la lectura (f) de la cuarta revisión); "qué incluye" va bajo la
  franja de datos y antes de "Sobre esta experiencia" (D.2); las peticiones repetidas se arreglan (D.4); y, de las
  lecturas de la cuarta revisión, las de esta fase (D.3): (g) la flecha sustituye a "Volver al paquete" y lleva a la
  página madre, y (h) los bordes de `Incluye:`.
- **Propuestas del redactor, que David confirma al aprobar esta fase** (punto 18 de "Lo que David confirma al aprobar";
  cada una dice cómo se cumple una decisión del apartado D, que no lo fija):
  - (k) **La dirección del visor es `/paquetes/<id>/fotos/<n>`,** con `n` desde 1. Sigue la forma de las otras dos del
    paquete y no pide nada nuevo a `go_router`; a cambio hay una página más en la pila (la cuarta).
  - (l) **Una foto que no existe se dice, con el camino a la página de fotos;** no se redirige sola. Es lo que ya hace
    `/paquetes/999999`. Cuesta un estado más que pintar.
  - (m) **Cada foto vista es una entrada del historial:** "atrás" del navegador vuelve a la foto anterior, y "Cerrar"
    o Escape salen de una vez. Es navegar como en el resto del cliente (ADR-0005, punto 4). **Si David prefiere que
    "atrás" salga del visor de una vez, la fase cambia así, y nada más:** el cambio de foto navega dentro de
    `Router.neglect`, que sustituye la dirección sin añadir una entrada (documentado por `go_router` y por Flutter;
    "Referencias"); el criterio `grep -rn 'Router.neglect' lib | wc -l` pasa de 0 a 1; y se deja constancia en un ADR,
    porque el ADR-0005 dice de esa llamada "no hace falta y no se hace" (su línea 78, a propósito del enlace de
    verificación).
  - (n) **Se comparte la petición en curso, sin guardar respuestas, y solo entre las cuatro páginas públicas.** Es el
    cambio más chico que cumple D.4: un parámetro en el servicio y una línea en la tabla. Una memoria con caducidad
    ahorraría además las peticiones de (o), pero podría enseñar un catálogo viejo después de que un administrador
    cambie un paquete, y pide decidir cuánto dura.
  - (o) **"Atrás" y "adelante" del navegador hacia una página ya cerrada vuelven a pedir el catálogo, una vez.** D.4
    habla de abrir por la dirección; esto es lo que (n) deja fuera. Si David no lo acepta, es la memoria con caducidad
    de (n), en una fila nueva.
  - (p) **Un ADR corto para (n),** antes de ejecutar la fase o junto al de "qué incluye", tras la parada: el servicio
    pasa a tener memoria mientras dura una petición, la tabla crea un servicio (el punto 11 del ADR-0005 dice que sin
    `AppServices` "cada pantalla usa su valor por defecto") y la línea 79-80 de ese ADR pasa a ser cierta. El redactor
    no lo escribió: este encargo solo le dejaba escribir en `docs/deuda/FE-29/`.
- **Límites:**
  - Ningún color, tamaño de letra, peso, radio ni espaciado a mano (`AGENTS.md` §4): el negro del visor y lo que va
    encima son valores de `lib/theme/`, con nombre por uso, y el contraste de cada par nuevo se mide y se declara.
  - Ningún paquete nuevo: `pubspec.yaml` y `pubspec.lock` no cambian. Si el visor cambia la transición de su página,
    usa lo que `go_router` ya trae (`pageBuilder`), y el handoff lo declara.
  - Capas (`AGENTS.md` §3): `PhotoViewer` recibe datos y no navega ni llama a un servicio; `DetailsViewModel` no
    importa nada de la vista ni `go_router`; `CatalogService` sigue sin guardar estado de pantalla: lo único que
    recuerda es la petición que todavía no ha terminado.
  - `AppRoutes.redirect` no cambia; `descriptionParagraphs` conserva lo que hace y sus cuatro pruebas no se editan.
  - El visor no se abre con `showDialog` ni con `Navigator.push`: es una página de la tabla.
  - El detalle sigue con un solo botón naranja, "Reservar"; el visor no lleva ninguno.
  - No se tocan lo que hizo F2 (`catalog_screen.dart`, `catalog_viewmodel.dart`, `photo_strip.dart`, `app_footer.dart`,
    `app_logo.dart`, `app_top_bar.dart`), `AppShell`, `ShellViewModel`, `tourist_card.dart`, `booking_card.dart`,
    `app_calendar.dart`, `image_carousel.dart`, `photo_mosaic.dart`, `_PinnedInColumn`, "Experiencias", `_book` (es de
    G), las rutas ni las pantallas de la administración, `lib/main.dart` ni ninguna pantalla vieja.
- **Pruebas** (`AGENTS.md` §6: se prueba donde hay lógica; el visor atiende al teclado y gana la suya, como
  `AppCalendar`). En los dos archivos que ya existen se añaden casos; ninguno se borra ni se cambia.
  - `test/details_viewmodel_test.dart`, "qué incluye": (1) un último párrafo "Incluye: a, b, c." da tres etiquetas, sin
    el punto, y los demás párrafos sin él; (2) una descripción sin ese párrafo no da etiquetas y conserva sus párrafos;
    (3) un párrafo `Incluye:` que no es el último se queda como texto; (4) "incluye:" en minúsculas vale; (5) un trozo
    vacío no es etiqueta, y `Incluye:` sin nada detrás no da etiquetas y se queda como texto. Y qué foto es un número
    de la dirección: (6) con cinco fotos, el 1 es la primera y el 5 la última; (7) el 0, el 6 y un número negativo no
    son ninguna; (8) sin fotos, ningún número lo es.
  - `test/photo_viewer_test.dart` (nuevo; el componente, con `buildAppTheme()`): (9) enseña la foto que se le pide, con
    su contador; (10) las flechas y las teclas de flecha avisan de la foto siguiente y de la anterior, y no pasan de la
    primera ni de la última; (11) Escape y "Cerrar" avisan del cierre; (12) con una sola foto no hay flechas ni
    contador.
  - `test/app_router_test.dart`: (13) `AppRoutes.packagePhoto(8, 3)` escribe `/paquetes/8/fotos/3`; (14)
    `/paquetes/8/fotos/3` tiene ruta y no pide sesión; (15) `/paquetes/8/fotos/abc`, `/paquetes/8/fotos/3/x` y
    `/paquetes/abc/fotos/3` no tienen ruta.
  - `test/catalog_service_test.dart` (nuevo; el servicio real sobre la red doblada, como `test/api_client_test.dart`
    hace con `UserService`: `http.runWithClient` y el `MockClient` de `api_client_test.mocks.dart`, que no se
    regenera; la red no responde hasta que la prueba lo dice): (16) dos llamadas a `fetchServices` mientras la primera
    no ha respondido son una sola petición, y las dos reciben los paquetes; (17) después de la respuesta, otra llamada
    es otra petición; (18) si la petición compartida falla, las dos reciben el fallo, y la llamada siguiente vuelve a
    pedir; (19) dos llamadas a `fetchAvailability` del mismo paquete y el mismo rango son una petición, y de otro
    paquete o de otro rango, otra; (20) un servicio creado sin el parámetro pide dos veces.
  - `test/package_addresses_test.dart` (nuevo; monta `EcoturApp` por una dirección, con su propia `SessionService()`,
    sin sesión abierta, el `CatalogService` real y la red doblada, que no responde hasta que la prueba lo dice): (21)
    `/paquetes/1` pide el catálogo una vez y, con él, la disponibilidad del paquete 1 una vez; (22)
    `/paquetes/1/fotos` pide el catálogo una vez; (23) `/paquetes/1/fotos/2` pide el catálogo una vez y abre el visor
    en la segunda foto; "siguiente" deja la dirección en `/paquetes/1/fotos/3` sin otra petición, y "Cerrar", en
    `/paquetes/1/fotos`; (24) `/paquetes/1/fotos/9`, con cinco fotos, pinta `Key('viewer_no_photo')`, y su camino lleva a
    `/paquetes/1/fotos`. **Es la primera prueba del repositorio que monta la aplicación entera, y nadie ha ensayado el
    servicio real sobre la red doblada dentro de una prueba de widget:** el ejecutor y el auditor de F la montaron por
    su dirección con dobles, fuera del repositorio (`handoff-F.md`, "Comprobaciones añadidas"). Si no se puede, el
    ejecutor se detiene y lo dice; no la sustituye por otra.
  - Las pruebas que deje F2 siguen pasando sin tocar una espera; `test/ui_render_test.dart` y sus dobles no se editan
    (el parámetro nuevo del constructor no cambia la forma del doble).
  - La flecha, el rótulo y el aspecto del visor y de "qué incluye" se miran a mano en la parada. Se busca por `Key` o
    por tipo; el único texto que se afirma es el contador del visor, que es todo lo que esa pieza escribe.
- **Parada visual: sí.** Una sola para todo el retoque: David mira la portada, el marco, el detalle, las fotos y el
  visor (lo de F2 y lo de F3) antes de que entre el dinero (G).
- **Criterio de aceptación:** la comprobación de interfaz da 0 en `lib/screens/details_screen.dart`,
  `lib/screens/photo_gallery_screen.dart`, `lib/screens/photo_viewer_screen.dart` y en los archivos de
  `lib/widgets/catalog/` que la fase toque o cree; `grep -nE
  'Color\(0x|\bColors\.|fontSize:|fontFamily:|circular\(|FontWeight\.|broken_image' lib/widgets/common/app_back_button.dart
  | grep -v 'Colors\.transparent'`, 0 líneas (hoy 0);
  `grep -c 'AppBackButton' lib/screens/details_screen.dart` y `grep -c 'AppBackButton' lib/screens/photo_gallery_screen.dart`
  dan 1 o más (hoy 0 y 0); `grep -c '_photoCountLabel' lib/screens/photo_gallery_screen.dart` da 0 (hoy 2),
  `grep -cE "'1 foto'|fotos'" lib/screens/photo_gallery_screen.dart` da 0 (hoy 1) y
  `grep -c 'Volver al paquete' lib/screens/photo_gallery_screen.dart` da 0 (hoy 1);
  `grep -c 'packagePhoto(' lib/app_router.dart`, `grep -c 'packagePhoto(' lib/screens/photo_gallery_screen.dart` y
  `grep -c 'packagePhoto(' lib/screens/photo_viewer_screen.dart` dan 1 o más (hoy 0, 0 y sin archivo);
  `grep -rnE 'showDialog|Dialog\.fullscreen' lib/screens/photo_gallery_screen.dart lib/screens/photo_viewer_screen.dart
  lib/widgets/catalog/photo_viewer.dart | wc -l` da 0; `grep -c 'package:go_router' lib/widgets/catalog/photo_viewer.dart` da 0;
  `grep -rn 'Router.neglect' lib | wc -l` da 0 (hoy 0; 1 si David elige la otra forma de (m));
  `grep -rn "Key('viewer_no_photo')" lib | wc -l` da 1 o más;
  `grep -rn 'Incluye:' lib | wc -l` y `grep -rn "Key('details_includes')" lib | wc -l` dan 1 o más (hoy 0 y 0);
  `grep -c 'catalogService: services.catalogService' lib/app_router.dart` da 2, las dos rutas de la administración (hoy
  5);
  `grep -rnE 'import .*(screens|widgets)/|BuildContext|Navigator\.|go_router' lib/view_models lib/services | wc -l` da 0
  (hoy 0); `grep -rn 'MaterialPageRoute(' lib | wc -l` sigue en 5 y `grep -rnE 'Navigator\.push' lib | wc -l` sigue en 5;
  `git ls-files test/catalog_service_test.dart test/package_addresses_test.dart test/photo_viewer_test.dart | wc -l` da 3;
  `grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l` da 34 o más (las 26 que deja F2 y las 8 de la fase);
  `git diff --stat <hash>~1 <hash> -- lib/main.dart lib/screens/catalog_screen.dart lib/view_models/catalog_viewmodel.dart
  lib/widgets/catalog/photo_strip.dart lib/widgets/common/app_footer.dart lib/widgets/common/app_logo.dart
  lib/widgets/common/app_top_bar.dart lib/widgets/common/app_shell.dart lib/view_models/shell_viewmodel.dart
  lib/widgets/catalog/tourist_card.dart lib/widgets/catalog/booking_card.dart lib/widgets/catalog/image_carousel.dart
  lib/widgets/catalog/photo_mosaic.dart lib/widgets/common/app_calendar.dart lib/screens/admin_kanban_screen.dart
  lib/view_models/admin_kanban_viewmodel.dart lib/models lib/abstractions pubspec.yaml pubspec.lock
  test/ui_render_test.dart test/ui_render_test.mocks.dart test/api_client_test.dart test/api_client_test.mocks.dart`
  no da salida; compuerta en PASS. El handoff trae: cuántas peticiones del catálogo y de disponibilidad salen al abrir
  por su dirección cada una de las tres páginas (las de las pruebas 21 a 23); qué pasa con "atrás" y con "adelante",
  tal como lo deje; dónde quedó "Qué incluye" y en qué píxel empieza la tarjeta de reserva a 1280 px; cada valor nuevo
  del tema con su contraste; los textos nuevos (el de la foto que no existe entre ellos) y los que se van; y las
  desviaciones de forma.
- **Fuera de alcance de esta fase:** la portada, la franja, el pie y la placa (F2); los festivos cerrados en el
  calendario (punto 12 A.9: son del backend); los nombres y los textos de los seis paquetes (punto 12 A.10); que la
  tarjeta del catálogo deje de enseñar el párrafo `Incluye:` cuando la descripción es corta (`tourist_card.dart:235-241`);
  un selector de etiquetas en el formulario de paquete `(backlog FE-31)`; guardar el catálogo en memoria entre
  navegaciones; compartir peticiones en la administración; los días del calendario de menos de 48 px en teléfonos
  estrechos (G, punto 12 D.3); lo que el apartado D no nombra de la auditoría de F (punto 19 de "Lo que David confirma
  al aprobar"); y poner al día la skill `design-system` (Residual 13, de David).
- **Commit:**
  ```text
  feat(catalog): retouch the package pages and add a photo viewer

  At the visual stop the package pages had no way back, no large view of
  a photo and nothing about what a package includes, and a page opened by
  its address asked the API for the catalog once per page under it.
  - The package page and its photo page get a back arrow to their parent
    page. The photo page drops its photo count.
  - A tap on a photo opens it large on a dark viewer with a counter,
    arrows, the arrow keys and Escape. The viewer has an address of its
    own, /paquetes/<id>/fotos/<n>, so a reload opens the same photo; a
    number no photo has says so and leads to the photo page.
  - The package page shows what it includes as labels, under the strip
    of data, read from a last paragraph of the description that starts
    with "Incluye:". It is a stopgap until the API serves them (FE-31).
  - The route table hands one CatalogService to the four public pages,
    and that one shares a request that is still in flight: a package, its
    photos or the viewer opened by address ask for the catalog once and
    for the days of that package once. Nothing is cached, and the
    administration keeps a service that never shares.

  "Reservar" is wired in the next commit.
  ```

### Fase F4 — Componer el logo en una pieza y ordenar el marco
**Encargo de diseño,** como E (decisión bloqueada 2; segunda adenda de la verificación, punto 12, **apartado G entero:**
léelo antes de empezar, con `handoff-F2.md`, `handoff-F3.md` y los bloques "Auditoría Fase F2" y "Auditoría Fase F3"
de `gaps.md`). Es el retoque que sale de la parada visual de F2 y F3 (28 dic, de 16:23 a 17:20): el logo, la barra del
teléfono, el pie, la separación bajo la portada y el enlace "Más información". **Donde el apartado G y una fase
anterior no coincidan, manda el apartado G:** sustituye lo que F2 fijó de la placa del logo (las palabras "Ecotur
ASOPRADO" junto al logo, su mínimo 4) y del pie (centrado, con cinco datos rotulados, su mínimo 3). **Las medidas del
logo son de la sesión Mentor, tomadas sobre una maqueta** que compuso fuera del repositorio con el archivo del logo y
las fuentes del cliente (punto 12 G.1): no salen del código ni de una pantalla. Lo que el redactor sí midió, sobre el
archivo y la fuente, va en "Leído para esta fase". Lo que el apartado G no dice y la fase propone va marcado como
propuesta, con su letra del punto 22 de "Lo que David confirma al aprobar".
**Enmienda 9 (David, 28 dic, 18:06; sección "Enmiendas aprobadas"): la fase está aprobada con la propuesta (t), el
logo a 64 px y la barra de 88 px también en teléfono. Y si la prueba 2 de `test/ui_render_test.dart` deja de pasar
con la barra más alta, esta fase no se detiene: le da una ventana más alta, sin cambiar lo que comprueba, y lo
declara.**
- **Leído para esta fase** (28 dic, sobre `ff9a549`. `git diff --stat b5b92e1 ff9a549 -- lib test pubspec.yaml assets web`
  no da salida: el código es el del cierre de F3, y cada ruta y cada línea se leyó ese día):
  - *El logo.* `AppLogo` (`lib/widgets/common/app_logo.dart:17-94`) pinta el archivo (`:69-74`;
    `assets/images/asoprado_logo.jpeg`, `:33`) y, a su lado desde 900 px o debajo por debajo, las palabras "Ecotur
    ASOPRADO" (`:31` y `:76-85`), que no crecen con la letra del sistema (`:83`), en una placa `surface` con 4 px de
    relleno (`:27` y `:56-62`). Lo usan la barra (`lib/widgets/common/app_top_bar.dart:122`) y el pie
    (`lib/widgets/common/app_footer.dart:55`), y nadie más: el inicio de sesión pinta el archivo suelto
    (`lib/screens/auth_screen.dart:255-261`), y eso es de la fase H. `AppTextStyles.brandCompact`
    (`lib/theme/app_text_style.dart:101-108`) no tiene otro uso (`grep -rn brandCompact lib`, 2 líneas).
  - *El archivo del logo, medido por el redactor* (su cabecera JPEG y sus píxeles, con Pillow): 920 × 525 px y
    132 555 bytes. En el rectángulo donde la maqueta pone la palabra, con margen para sus letras altas (columnas 397
    a 884, filas 167 a 297), no hay un solo píxel que no sea blanco (umbral 235 sobre 255). Las letras "SOPRADO"
    empiezan en la fila 311: 19 px bajo la línea base de la maqueta (fila 292). El azul de "ASOPRADO" acaba en la
    columna 880, el 95,7 % del ancho; la maqueta alinea la palabra al 96,1 % (columna 884). El verde más repetido
    del campo es `#009A14`, y el de la maqueta, `#009614` (el archivo es un JPEG). Con el de la maqueta, la palabra
    sobre blanco da 3,91:1 (cuenta).
  - *La palabra, medida por el redactor* con la fuente del repositorio
    (`assets/fonts/bricolage_grotesque/BricolageGrotesque_24pt-ExtraBold.ttf`, el peso 800 de `pubspec.yaml:43-44`;
    con Pillow, que no es el motor de Flutter): a 150 px, "Ecotur" mide 490 px de ancho, el 53,3 % del ancho del logo
    (la maqueta le da el 52,9 %, de 43,2 a 96,1), y la "E", 98 px de alto, como dice la maqueta.
  - *La barra.* 88 px de alto y logo de 64 desde 900 px; 64 y 32 por debajo (`app_top_bar.dart:51-57`, `:68` y `:72`).
    Medido por el ejecutor de F2 (`handoff-F2.md`, "La placa y 'Experiencias' en la barra"): por debajo de 900 px la
    placa mide 123,3 × 60 px; a 375 px "Experiencias" se lee entera, y a 320 px le quedan 52,7 de sus 88,2 px, con
    puntos suspensivos. Cuenta del redactor, con las constantes: con el logo a 64 px y sin palabras al lado, la placa
    mide 120,2 × 72 px (64 × 920 / 525 más dos rellenos de 4).
  - *El pie.* `AppFooter` (`app_footer.dart:16-86`): centrado; la placa con el logo a 40 px (`:20` y `:55`), la frase
    (`:57-63`) y los cinco datos, cada uno con su nombre encima (`_contact`, `:28-34`; `_ContactLine`, `:107-131`),
    en una columna por debajo de 900 px y en dos filas, de tres y de dos, desde 900 (`:69-78`). Son texto corriente
    (Enmienda 8). Medido en el cierre de F3: 494 px de alto a 375 px de ancho y 273 a 1280.
  - *Por qué el pie desbordaba con la letra al doble* (auditoría de F2, sexto hallazgo: 42 px a 1280 × 800 con la
    letra a 2,0), leído en el SDK local, 3.38.9 (`packages/flutter/lib/src/`). El marco pide al pie su alto con el
    ancho de la ventana y lo pinta con ese alto (`lib/widgets/common/app_shell.dart:100-106`;
    `rendering/sliver_fill.dart:150-166`). `AppContent` estrecha el contenido a 1120 px con un `ConstrainedBox`
    (`lib/widgets/common/app_content.dart:30-38`), y ese componente, cuando le preguntan un alto, pasa el ancho sin
    recortar (`rendering/proxy_box.dart:272-282`). En una ventana de más de 1168 px, al pie se le pregunta el alto
    con más ancho del que va a tener: con la letra grande, los renglones se parten distinto en uno y en otro. Un
    `Padding` sí descuenta sus lados en esa pregunta (`rendering/shifted_box.dart:186-205`), y un `LayoutBuilder`
    no la responde.
  - *La portada y la franja.* Van seguidas (`lib/screens/catalog_screen.dart:145-154`): tras la portada, la franja o,
    mientras carga el catálogo, su marcador; si no hay fotos, ninguno de los dos. El catálogo ya trae 48 px sobre su
    título (`:433-437`). 48 px es `AppSpacing.section` (`lib/theme/app_dimens.dart:46-47`), y el fondo de la página,
    `canvas` (`lib/theme/app_theme.dart:35`). Medido en F2: a 1280 × 800 la portada va del píxel 88 al 760 y la
    franja del 760 al 1160; a 375 × 667, del 64 al 624 y del 624 al 904.
  - *"Qué incluye".* `_Includes` (`lib/screens/details_screen.dart:565-598`) pinta el título y un `Wrap` con una
    etiqueta por cosa (`:587-593`), y lo usan las dos composiciones del detalle (`:241` y `:317`). En `lib` hay un
    solo diálogo, el de confirmar un paquete (`lib/screens/admin_create_package_screen.dart:109-133`: `showDialog`
    con `AlertDialog` y `AppButton`), y el tema ya le da forma (`dialogTheme`, `app_theme.dart:139-145`). Hay un solo
    enlace subrayado, privado de la casilla de datos (`_InlineLink`,
    `lib/widgets/auth/consent_checkbox.dart:111-145`; `grep -rn 'TextDecoration.underline' lib`, 1 línea). El correo
    está escrito una vez (`app_footer.dart:30`; `grep -rn 'asoprado2008@yahoo.es' lib`, 1 línea).
  - *Pruebas.* Ninguna nombra `AppLogo`, `AppFooter` ni `AppTopBar` (`grep -rn` en `test`, 0 líneas). La prueba 2 de
    `test/ui_render_test.dart` (`:71-98`) monta la portada a 800 × 600 con el catálogo vacío y busca `AppEmptyState`
    (`:95`): lo encuentra porque asoman 32 px de su caja (auditoría de F2, primer hallazgo).
  - *Línea base:* formato 0, análisis 0, 229 pruebas y 34 `testWidgets` (la que declara el cierre de `handoff-F3.md`;
    el redactor contó los 34 con `grep` y no corrió la compuerta).
- **Archivos (previstos 9, y hasta 11; 2 pantallas y el marco):** `lib/widgets/common/app_logo.dart`,
  `lib/widgets/common/app_top_bar.dart`, `lib/widgets/common/app_footer.dart`, nuevo
  `lib/widgets/common/app_link.dart`, `lib/widgets/auth/consent_checkbox.dart` (solo pasa a usar ese enlace),
  `lib/screens/catalog_screen.dart`, `lib/screens/details_screen.dart`, `lib/theme/app_colors.dart` y
  `lib/theme/app_text_style.dart`. Solo si hacen falta: `lib/theme/app_dimens.dart` (si el alto del logo pasa a ser
  un valor compartido) y `lib/widgets/catalog/photo_strip.dart` (si la banda se pinta con la franja y no en la
  pantalla). Ninguno de `test/`. **Cuenta: 9 de `lib/`; con los dos opcionales, 11, de 25** (ADR-0001).
- **Mínimos:**
  1. **El logo, una sola pieza que se lee "Ecotur ASOPRADO"** (punto 12 G.1). `AppLogo` pinta el archivo del logo de
     ASOPRADO entero, sin tocarlo, y la palabra "Ecotur" (la E en mayúscula) dentro de él, en el hueco blanco que
     queda sobre "SOPRADO". **Se compone en el código** (propuesta (s)): no entra ninguna imagen y `pubspec.yaml` no
     cambia.
     - *Dónde va la palabra* (medidas de la maqueta de la sesión Mentor, sobre el archivo de 920 × 525 px): acaba en
       el 96,1 % del ancho, alineada por la derecha con el final de "ASOPRADO"; su línea base está al 55,6 % del
       alto; y su tamaño de letra es el 28,6 % del alto del logo (150 px sobre 525; la "E" mide 98 px). Con eso
       empieza hacia el 43,2 % del ancho: es una consecuencia, y el handoff la mide. Las tres fracciones son
       constantes con nombre en `app_logo.dart`.
     - *Con qué letra y con qué color.* Bricolage Grotesque 800, en un estilo nuevo de
       `lib/theme/app_text_style.dart`, y en el verde del campo del logo, un color nuevo de
       `lib/theme/app_colors.dart` (en la maqueta, `#009614`); los dos, con nombre por uso (propuesta (aa)). El
       color no es de la paleta "Arrozal": lo decidió David.
     - *Cómo crece.* La palabra crece y encoge con el logo, a cualquier `height`, y no con la letra del sistema (como
       hoy, `app_logo.dart:83`). **En `lib/widgets/` no se escribe ningún tamaño de letra** (`AGENTS.md` §4): una
       forma es componer la pieza a la medida del archivo, con la palabra sentada en su línea base, y escalarla
       entera; si el ejecutor lo resuelve de otra, lo declara.
     - *Qué sustituye.* Se van las palabras "Ecotur ASOPRADO" de al lado y de debajo del logo (`app_logo.dart:63-88`)
       y sus tres separaciones (`:38-46`); `AppTextStyles.brandCompact` sale del tema, porque no le queda uso. La
       pieza es la misma a todos los anchos. La placa `surface`, con su relleno, se queda: el archivo es un JPEG de
       fondo blanco.
     - Un lector de pantalla sigue oyendo "Ecotur ASOPRADO" una vez por placa (`app_logo.dart:52-55`).
     - *Contraste.* El verde de la maqueta sobre el blanco del logo da 3,9:1 (cuenta del redactor): el handoff lo mide
       con el valor que quede en el tema y lo declara. Es la palabra de un logotipo: ese color no se usa en ningún
       otro texto.
  2. **En teléfono la barra gana alto, para que "Ecotur" se lea** (punto 12 G.2). El punto da la cuenta de la sesión
     Mentor sobre la maqueta (con el logo a 64 px de alto la "E" mide 11,9 px y el logo, 112 px de ancho; a 44 px,
     8,2; a 32 px, 6,0) y no fija el número. **Propuesta (t):** por debajo de 900 px, el logo a 64 px y la barra a
     88, los de escritorio (`app_top_bar.dart:51` y `:53`): queda una sola barra para todos los anchos y se van
     `_heightCompact` y `_logoHeightCompact` (`:52` y `:57`). Si David fija otro número, son esas dos constantes.
     **A 375 px la barra no desborda y "Experiencias" se lee entera; a 320 px no desborda;** la cuenta sigue midiendo
     48 px. Cuenta del redactor con las constantes, sin medir: la placa queda en 120,2 × 72 px, 3,1 px más estrecha
     que la de hoy, y "Experiencias" gana ese ancho (a 320 px sigue cortada con puntos suspensivos, como hoy).
  3. **El pie, ordenado** (punto 12 G.3) **y sin desbordar con la letra del sistema al doble** (punto 12 G.9).
     - *Escritorio (desde 900 px), de izquierda a derecha:* la placa blanca con el logo nuevo; una columna con el
       contacto **sin rótulos** (los dos celulares en un renglón, la dirección y el correo, en ese orden); y otra
       con lo único que lleva una palabra delante: "Atención" (el horario) y "Quejas y reclamos" (su correo).
       Debajo, pequeña y centrada, la frase "Paquetes turísticos de ASOPRADO en Prado, Tolima.". Dentro de 1120 px.
       Ya no va centrado en una columna con cinco datos rotulados.
     - *Los datos, letra a letra,* los cinco del punto 12 A.4: "318 390 25 25 - 318 415 20 37", "Km 1 vía Prado -
       Purificación", "asoprado2008@yahoo.es", "7:00 am - 12:30 pm y 2:00 pm - 6:00 pm" y
       "atencionalciudadanoasoprado@gmail.com". Se van los rótulos "Dirección", "Correo electrónico", "Celular" y
       "Horario de atención" (`app_footer.dart:29-32`); "Atención" es nuevo y "Quejas y reclamos" se queda. Siguen
       siendo texto corriente: ni enlaces (serán de G) ni una región de selección (Enmienda 8).
     - *Teléfono (por debajo de 900 px).* El punto 12 G.3 no lo describe. **Propuesta (v):** los mismos bloques,
       apilados en ese orden (la placa, el contacto, "Atención" y "Quejas y reclamos", la frase); cómo se alinean lo
       compone el ejecutor y lo declara. A 320 px, con la letra normal, ningún correo se corta.
     - *El logo del pie.* El punto 12 G.3 no da su tamaño. **Propuesta (u):** a 64 px de alto, como en la barra
       (hoy 40, `app_footer.dart:20`: ahí la "E" mediría 7,5 px).
     - **No desborda con la letra del sistema al doble.** El alto que el marco le pide al pie y el alto con el que lo
       pinta coinciden a cualquier ancho y con cualquier tamaño de letra: ninguna excepción de desborde con la letra a
       1,0, a 1,5 y a 2,0, a 320, 360, 375, 414, 600, 899, 900, 1024, 1280, 1366, 1920 y 2560 px de ancho, bajo una
       página más alta que la ventana y bajo una vacía. La causa del desborde de hoy está en "Leído para esta fase".
       Una forma leída en el SDK y sin ensayar: que el pie lleve su contenido a su ancho con un relleno lateral
       calculado del ancho de la ventana, en lugar de `AppContent`. El pie no usa `LayoutBuilder`. **No se tocan
       `app_shell.dart` ni `app_content.dart`:** si no se puede cumplir sin tocarlos, el ejecutor se detiene y lo
       dice. Con la letra al doble un correo puede partirse en dos renglones; lo que no puede es salirse.
     - Sigue siendo el mismo pie en todas las páginas del marco.
  4. **48 px entre la portada y la franja** (punto 12 G.4): una banda del color de la página, con
     `AppSpacing.section`, que ya es 48 px; el tema no gana ningún valor. **Propuesta (w): la banda va con la
     franja.** Se pinta cuando se pinta la franja o su marcador de carga; sin franja no hay banda, porque el catálogo
     ya trae 48 px sobre su título. David dijo "para probar": cambiar el número en la parada es cambiar ese valor.
     Cuenta del redactor sobre las medidas de F2, con la barra de 88 px: a 1280 × 800 la franja empieza en el píxel
     808 y ya no asoma en la primera vista (asoman 40 px de la banda), y el título del catálogo pasa del 1208 al
     1256; a 375 × 667, la portada va del 88 al 648, la franja empieza en el 696 y el título pasa del 952 al 1024.
  5. **El enlace "Más información" y su diálogo** (punto 12 G.7).
     - *El enlace.* "Más información", subrayado, después de la última etiqueta de "Qué incluye" y solo donde hay
       bloque (`_Includes`, `details_screen.dart:565-598`): en el mismo `Wrap`, así que pasa al renglón siguiente si
       no cabe. `Key('details_more_info')`, zona de toque de 48 px, y un lector de pantalla lo oye como enlace.
     - *El componente.* **Propuesta (y):** es el enlace subrayado que el cliente ya tiene, hoy privado de la casilla
       de datos (`_InlineLink`, `consent_checkbox.dart:111-145`): sale a `lib/widgets/common/app_link.dart` como
       `AppLink`, con el mismo aspecto, y la casilla lo usa desde ahí. No se dibuja un segundo enlace. La cadena de
       la casilla no cambia.
     - *El diálogo.* Título "Más información"; texto "¿Quieres saber más sobre este paquete? Escríbenos a
       asoprado2008@yahoo.es y te responderemos."; y un botón "Cerrar", que no es naranja. Se cierra también con
       Escape y pulsando fuera. Usa el diálogo del tema y `AppButton`.
     - *El correo.* Es el dato del pie y sigue escrito una sola vez en `lib/`. **Propuesta (x):** queda en una
       constante pública de `app_footer.dart`, que el diálogo lee; ni el texto del diálogo ni un comentario lo
       repiten. En esta fase es texto: pasa a ser enlace en G, con los del pie.
- **Decidido por David en la parada de F2 y F3** (punto 12 G; ya no se pregunta): el logo en una pieza, la forma A de
  la maqueta, con el permiso de ASOPRADO (G.1); más alto en la barra del teléfono (G.2); el pie como lo propuso la
  sesión (G.3); 48 px, para probar (G.4); "Más información", con su enlace subrayado, su diálogo y su texto (G.7); la
  franja se queda como está (G.8); y el pie nuevo aguanta la letra del sistema al doble (G.9). Lo que el redactor
  propone encima, (s) a (aa), está en el punto 22 de "Lo que David confirma al aprobar".
- **Límites:**
  - Ningún color, tamaño de letra, peso, radio ni espaciado a mano (`AGENTS.md` §4): el verde y la letra de la
    palabra son valores de `lib/theme/`, con nombre por uso, y su contraste se mide y se declara. Las fracciones del
    logo y el alto de la barra son constantes con nombre en su archivo.
  - Ningún paquete nuevo y ninguna imagen nueva: `pubspec.yaml`, `pubspec.lock` y `assets/` no cambian, y
    `assets/images/asoprado_logo.jpeg` no se toca.
  - Capas (`AGENTS.md` §3): el diálogo solo pinta y se cierra; no llama a nada. Ningún ViewModel cambia.
  - No se tocan `AppShell`, `AppContent`, `ShellViewModel`, `lib/app_router.dart`, `lib/main.dart`, `lib/services/`,
    `lib/view_models/`, `lib/screens/auth_screen.dart` (su logo y su foto son de H), la página de fotos, el visor,
    `tourist_card.dart`, `booking_card.dart`, `app_calendar.dart` ni ninguna prueba. De `catalog_screen.dart` solo
    cambia lo que hay entre la portada y la franja; de `details_screen.dart`, el bloque "Qué incluye" y su diálogo;
    de `consent_checkbox.dart`, de dónde sale su enlace. La portada y lo que hace la franja (cambiar sola,
    detenerse con el puntero, su control) no cambian (punto 12 G.6 y G.8).
  - Ningún botón naranja nuevo.
- **Pruebas** (`AGENTS.md` §6): **ninguna: las existentes siguen pasando.** La fase solo cambia el aspecto, y el
  diálogo es un texto y un botón (propuesta (z)). Las 229 de hoy pasan sin editar ni una y sin tocar una espera.
  **La prueba 2 de `test/ui_render_test.dart` no se edita:** con la barra de 88 px, la caja del catálogo empieza en el
  píxel 592 de una ventana de 600 (88 de barra y 504 de portada), y asoman 8 px donde hoy asoman 32 (cuenta del
  redactor, sin medir). Si deja de pasar, el ejecutor se detiene y lo dice: no edita la prueba ni vuelve a ordenar
  el código de la portada para ella (punto 23). Lo que la fase pide medir (el logo, la barra y el pie) va en el
  handoff, con comprobaciones que no entran en el repositorio, como en F2 y en F3.
- **Parada visual: sí.** David mira el logo, la barra, el pie, la separación y "Más información" antes de que entre el
  dinero (G): G escribe sus enlaces sobre este pie, y H pone este logo en su diálogo.
- **Criterio de aceptación:** la comprobación de interfaz da 0 en `lib/screens/catalog_screen.dart` y en
  `lib/screens/details_screen.dart` (hoy 0); `grep -nE
  'Color\(0x|\bColors\.|fontSize:|fontFamily:|circular\(|FontWeight\.|broken_image' lib/widgets/common/app_logo.dart
  lib/widgets/common/app_top_bar.dart lib/widgets/common/app_footer.dart lib/widgets/common/app_link.dart
  lib/widgets/auth/consent_checkbox.dart | grep -v 'Colors\.transparent'`, 0 líneas (hoy 0, sin el archivo nuevo);
  **el logo:** `grep -cE "['\"]Ecotur['\"]" lib/widgets/common/app_logo.dart` da 1 o más (hoy 0),
  `grep -c 'Ecotur ASOPRADO' lib/widgets/common/app_logo.dart` da 1 o más (hoy 1: el nombre para el lector de
  pantalla), `grep -c 'TextScaler.noScaling' lib/widgets/common/app_logo.dart` da 1 o más (hoy 1),
  `grep -rn 'brandCompact' lib | wc -l` da 0 (hoy 2) y `git diff --stat <hash>~1 <hash> -- assets pubspec.yaml
  pubspec.lock` no da salida; **la barra:** `grep -c '_logoHeightCompact = 32' lib/widgets/common/app_top_bar.dart`
  da 0 (hoy 1); **el pie:** `grep -cE "['\"](Dirección|Correo electrónico|Celular|Horario de atención)['\"]"
  lib/widgets/common/app_footer.dart` da 0 (hoy 4), `grep -cE "['\"]Atención['\"]" lib/widgets/common/app_footer.dart`
  da 1 o más (hoy 0), `grep -c 'Quejas y reclamos' lib/widgets/common/app_footer.dart` da 1 o más (hoy 1), los cinco
  `grep -c` de los datos del pie que trae el criterio de F2 y `grep -c 'Paquetes turísticos de ASOPRADO en Prado,
  Tolima\.' lib/widgets/common/app_footer.dart` dan 1 o más cada uno (hoy 1), y `grep -rn 'SelectionArea' lib | wc -l`
  y `grep -c 'LayoutBuilder' lib/widgets/common/app_footer.dart` dan 0 (hoy 0 y 0); **"Más información":**
  `grep -c 'Más información' lib/screens/details_screen.dart`, `grep -c 'Quieres saber más'
  lib/screens/details_screen.dart`, `grep -c 'te responderemos' lib/screens/details_screen.dart` y
  `grep -rn "Key('details_more_info')" lib | wc -l` dan 1 o más cada uno (hoy 0), y
  `grep -rn 'asoprado2008@yahoo.es' lib | wc -l` da 1 (hoy 1: escrito una vez); **el enlace:**
  `git ls-files lib/widgets/common/app_link.dart | wc -l` da 1 (hoy 0), `grep -rn '_InlineLink' lib | wc -l` da 0
  (hoy 3), `grep -rn 'TextDecoration.underline' lib | wc -l` da 1 (hoy 1) y `git diff <hash>~1 <hash> --
  lib/widgets/auth | grep -cE '^[+-].*Acepto la política de privacidad'` da 0;
  `grep -rnE 'mailto:|tel:|url_launcher' lib | wc -l` da 0 (hoy 0);
  `grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l` da 34 (hoy 34);
  `git diff --stat <hash>~1 <hash> -- test lib/widgets/common/app_shell.dart lib/widgets/common/app_content.dart
  lib/view_models lib/services lib/models lib/abstractions lib/app_router.dart lib/main.dart
  lib/screens/auth_screen.dart lib/screens/photo_gallery_screen.dart lib/screens/photo_viewer_screen.dart
  lib/widgets/catalog/photo_viewer.dart lib/widgets/catalog/tourist_card.dart lib/widgets/catalog/booking_card.dart
  lib/widgets/common/app_calendar.dart pubspec.yaml pubspec.lock assets` no da salida; compuerta en PASS, con 229
  pruebas. El handoff trae: dónde queda la palabra dentro del logo (su borde izquierdo, su borde derecho y su línea
  base, en tanto por ciento del logo) junto a las medidas de la maqueta, y el alto de la "E" con el logo de la barra y
  con el del pie; la placa, la barra y el rótulo "Experiencias" a 320, 360, 375, 600, 899, 900 y 1280 px; la tabla
  del pie (alto pedido, alto pintado y desborde, por ancho y por tamaño de letra) y su alto a 375 y a 1280 px con
  la letra normal (hoy 494 y 273); dónde empiezan la franja y el título del catálogo a 375 × 667 y a 1280 × 800; el
  margen de la prueba 2; cada valor nuevo del tema con su contraste; los textos que entran y los que se van; y las
  desviaciones de forma.
- **Fuera de alcance de esta fase:** que el correo y los celulares, en el pie y en el diálogo, sean enlaces (G); el
  inicio de sesión, su logo y su foto (H); la franja con la letra del sistema al doble, la tarjeta de reserva que se
  queda a la vista, el precio con "Para N personas" y el párrafo `Incluye:` en la tarjeta del catálogo (punto 12 G.9:
  Residuales 27 a 30); editar la prueba 2 de `test/ui_render_test.dart` (punto 23); "Experiencias" cortada a 320 px
  (Residual 33); una foto de portada vertical para teléfono; y poner al día la skill `design-system` (Residual 31,
  de David).
- **Commit:**
  ```text
  feat(ui): make the logo one piece and tidy the frame

  At the visual stop the name of the client sat beside ASOPRADO's logo
  as loose words, too small to read on a phone, and the footer read as
  a list of labelled data with no order.
  - The logo is one piece: ASOPRADO's logo, untouched, with "Ecotur"
    inside it in the heading font. It is composed in code, so the word
    stays sharp at any size and no new image is needed.
  - Below 900 px the top bar gains height, so the word can be read.
  - The footer goes from left to right: the logo, the contact data
    without labels, and the opening hours and the complaints address
    with theirs. The height it is asked for is the height it is
    painted with, so it no longer overflows when the system doubles
    the size of the text.
  - The cover and the strip of photos are 48 px apart.
  - "Qué incluye" ends with a "Más información" link that opens a
    dialog with ASOPRADO's e-mail address. The underlined link becomes
    a shared widget.

  The contact data become links in the checkout phase.
  ```

### Fase G — Confirmar una reserva y llevar al turista a pagar
**Encargo de diseño** (adenda, punto 6: pantalla 5; punto 3: "Reservar", "Pagar" y "Volver de la pasarela"; segunda adenda,
punto 1.3: pagar son dos toques).
**Esta fase lleva además dos mínimos, el 7 y el 8, que David aceptó para ella al leer el retoque de F2 y F3 (segunda
adenda, punto 12 D.3; quinta revisión del plan): los días del calendario de 48 px en un teléfono estrecho, y el correo y
los celulares del pie como enlaces. Están al final de la fase, antes del commit, con sus archivos, sus pruebas y su
criterio. Con ellos la fase pasa de "20 a 23" a 24 archivos previstos; el resto de la fase no cambia.**
**Enmienda 7 (David, 28 dic, 14:15 y 14:19; sección "Enmiendas aprobadas"): los dos mínimos nuevos se quedan en esta
fase, y la página de confirmar la reserva recibe el mismo `CatalogService` que la tabla entrega a las páginas
públicas desde F3 (ADR-0007, punto 3): abierta por su dirección, no repite la petición del catálogo.**
**Sexta revisión (segunda adenda, punto 12 G.3 y G.7; 28 dic): el mínimo 8 se escribe sobre el pie que deja la fase
F4, que ya no rotula el contacto, y gana un enlace: el correo del diálogo "Más información" del detalle. No suma
archivos: los cuatro del mínimo siguen siendo cuatro, y uno más solo si el enlace sobre el verde pide una variante.**
- **Archivos (previstos 20 a 23; 1 pantalla):** nuevos `lib/screens/checkout_screen.dart`, `lib/view_models/checkout_viewmodel.dart`,
  `lib/view_models/payment_viewmodel.dart`, `lib/widgets/reservations/payment_panel.dart` y `lib/services/url_opener_service.dart`;
  `lib/screens/details_screen.dart` (la acción de "Reservar"), `lib/app_router.dart`, `pubspec.yaml`, `pubspec.lock` y los archivos
  generados de complementos que cambie `flutter pub add` (hasta 7, de `linux/`, `macos/` y `windows/`); `lib/theme/` (lo que falte);
  `test/checkout_viewmodel_test.dart`, `test/payment_viewmodel_test.dart` y `test/booking_flow_test.dart` (nuevos),
  `test/ui_render_test.dart` (solo `@GenerateMocks`), `test/ui_render_test.mocks.dart` y `test/app_router_test.dart`.
- **Mínimos (ADR-0006):**
  1. `flutter pub add url_launcher`: la versión la resuelve la herramienta para Flutter 3.38.9 y el handoff la anota. Solo
     `UrlOpenerService` importa el paquete: `open(String url)` llama a `launchUrl` con `LaunchMode.externalApplication` y
     `webOnlyWindowName: '_blank'`, sin `canLaunchUrl`, y devuelve si se abrió. La dirección no se lee ni se cambia.
  2. **Dirección `/paquetes/<id>/reservar?fecha=AAAA-MM-DD`** (ruta hija del paquete), solo para un turista con sesión; si no,
     `AppRoutes.redirect` la cambia por la entrada. "Reservar" del detalle la abre con `context.go` y la fecha elegida. Sin sesión
     abre `/ingresar` (la vuelta a la reserva es de H). A un administrador el detalle le dice que para reservar hace falta una
     cuenta de turista, sin botón que falle.
  3. **Primer toque, confirmar:** resumen (paquete, fecha larga, personas, total con `formatCop`) a un lado y un solo camino.
     "Confirmar reserva" llama a `POST /reservas/`. 400 y 422: el mensaje de la API y el camino para elegir otra fecha. 409: el
     mensaje de la API, sin prometer cuándo. Fallo de red: reintento. **Con el 201, sin otro toque, la aplicación pide el pago**
     (`POST /reservas/{id}/pagos`): pedirlo no abre nada.
  4. **Segundo toque, pagar (`PaymentPanel`, que I reutiliza):** con la respuesta del pago (el 201 y el 200 se tratan igual), la
     página muestra `amount`, la hora local de `expires_at` y **un solo botón, que abre `checkout_url` con ese mismo toque.** Si
     pedir el pago falla, la reserva ya existe: la página lo dice, con su `total_amount` y hasta cuándo se puede pagar (hora local
     del `expires_at` de la reserva), y deja reintentar; reintentar pide solo el pago, nunca otra reserva. 409: ya no se puede
     pagar. 404: no es suya. Si la pestaña no se abre, se dice y se puede intentar otra vez. **Fuera de esta página** ("Mis
     reservas", fase I) el panel empieza en "Pagar": un toque pide el pago y otro lo abre.
  5. **Después de abrir la página de pago:** la aplicación se queda y dice "Estamos confirmando tu pago". Lee `GET /reservas/mias`
     al volver a la pestaña y con un botón para actualizar; muestra el estado que llega. Mientras siga pendiente, deja volver a la
     página de pago. Nunca dice "Confirmada" si la API no lo dice.
  6. *Teléfono:* el resumen arriba y la acción debajo, a todo el ancho. *Escritorio:* dos columnas dentro de 1120 px.
- **Límites:** `DetailsViewModel` y `CheckoutViewModel` no navegan ni abren direcciones: devuelven el resultado y la pantalla
  decide. `UrlOpenerService` entra en `AppServices`.
- **Pruebas:**
  - `CheckoutViewModel`: reserva creada (envía el `id` y la fecha en `AAAA-MM-DD`); 409 (mensaje, sin reserva); 400 o 422 (pide
    corregir); fallo de red; una segunda pulsación mientras dura la petición no llama otra vez.
  - **Los dos toques,** en el ViewModel que los encadene: con el 201 se pide el pago una vez, sin otra llamada de la vista; si
    crear la reserva falla, el pago no se pide; si pedir el pago falla, la reserva queda expuesta, y reintentar llama a
    `createPayment` y no a `createReservation`.
  - `PaymentViewModel`: 201 y 200 dan lo mismo; expone `amount`, `expiresAt` y `checkoutUrl` sin tocarla; 409 y 404, cada uno su
    estado; tras abrir, "confirmando"; al actualizar, pendiente sigue confirmando y confirmada pasa a confirmada; si el servicio
    que abre devuelve falso, se dice y se puede reintentar.
  - **De pantalla, con el tema y su propia sesión de turista** (decisión 10; `test/booking_flow_test.dart`): **reservar** (el
    resumen; al confirmar, una llamada a `createReservation` y el botón deshabilitado mientras dura; un 409 pinta el mensaje de la
    API; con el 201, una llamada a `createPayment` sin otro toque) y **pagar** (se ven el importe, la hora límite y un solo botón;
    al pulsarlo, `UrlOpenerService.open` recibe la `checkout_url` exacta; queda `Key('payment_confirming')`; si `createPayment`
    responde 409 se pinta su mensaje, y si falla la red la página dice que la reserva existe y reintentar no crea otra; no
    aparece "Confirmada" sin que `fetchMine` la traiga).
- **Parada visual:** no.
- **Criterio de aceptación:** `grep -c 'url_launcher' pubspec.yaml` da 1; `grep -rl 'package:url_launcher' lib` da solo
  `lib/services/url_opener_service.dart`; `grep -rn 'canLaunchUrl' lib`, 0 líneas; `grep -rn 'Future.delayed' lib/view_models`
  da 1 (el perfil, hasta I); `grep -rn 'Estamos confirmando tu pago' lib | wc -l` da 1 o más; la comprobación de interfaz da 0;
  `git diff --stat <hash>~1 <hash> -- android` no da salida; `grep -c 'SessionService.shared' test/booking_flow_test.dart` da 0;
  compuerta en PASS.
- **Fuera de alcance de esta fase:** el inicio de sesión que vuelve a la reserva (H); la lista de reservas (I); que la pasarela
  devuelva al turista a la aplicación (backend).
- **Lo que la fase gana por el punto 12 D.3** (quinta revisión): los mínimos 7 y 8. Lo que sigue, hasta el commit, es
  solo de ellos.
- **Leído para ellos** (28 dic, sobre `52f6c37`):
  - *El calendario.* Cada semana es una fila de 48 px de alto con siete celdas iguales (`Expanded`) que se reparten el
    ancho (`lib/widgets/common/app_calendar.dart:192-216`), hasta 420 px (`:104`, `:138-139`). Por debajo de 900 px las
    fechas van dentro de `AppContent` (`lib/screens/details_screen.dart:243` y `:262-277`), que en teléfono deja 16 px a
    cada lado (`lib/widgets/common/app_content.dart:26-28`; `lib/theme/app_dimens.dart:35`): el día mide (ancho − 32) / 7.
    Siete días de 48 px son 336 px: con los márgenes, 368. Medido por la auditoría de F (`gaps.md`, sexto hallazgo):
    49,0 px a 375, 46,9 a 360 y 41,1 a 320. En escritorio la columna de la tarjeta ya mide siete días de 48 px más su
    relleno (`details_screen.dart:75-76`).
  - *El pie.* Hoy no lleva datos de contacto (`lib/widgets/common/app_footer.dart:11`); desde F2 los lleva como texto. Lo
    monta `AppShell` (`lib/widgets/common/app_shell.dart:104`), que crea su `ShellViewModel` con la sesión (`:58`;
    `lib/view_models/shell_viewmodel.dart:12`), y lo usan la portada, el detalle y la página de fotos
    (`grep -rn 'AppShell(' lib`). `test/shell_viewmodel_test.dart` ya existe, con seis pruebas.
  - *`mailto:` y `tel:` en la web.* **Si no se le da un nombre de ventana,** `url_launcher_web` abre esos dos esquemas
    en `_top` en Safari y sin nombre en los demás navegadores (`url_launcher_web` 2.4.3, leído en la caché local:
    `lib/url_launcher_web.dart:16` y `:81-87`; la versión la fija `flutter pub add`). El mínimo 1 de esta fase fija
    `_blank`, que es lo que la página de pago necesita y lo que ese cuidado de Safari dejaría sin efecto.
  - *Para la sexta revisión* (28 dic, sobre `ff9a549`). El pie pinta hoy cada dato con un `Text`
    (`lib/widgets/common/app_footer.dart:107-131`) y los dos celulares en uno solo (`:31`); la fase F4 lo reordena (su
    mínimo 3) y deja el correo en una constante pública de ese archivo. El bloque "Qué incluye", que desde F4 trae el
    enlace "Más información", se pinta dentro del marco (`lib/screens/details_screen.dart:146`, `:241` y `:317`): por
    eso quien abre un correo desde su diálogo puede ser el ViewModel del marco. `ShellViewModel` recibe hoy solo la
    sesión (`lib/view_models/shell_viewmodel.dart:12`), y `AppShell` lo crea en
    `lib/widgets/common/app_shell.dart:58`. El enlace subrayado del cliente es, desde F4,
    `lib/widgets/common/app_link.dart`.
- **Mínimos que suma:**
  7. **Los días del calendario, de 48 px en un teléfono estrecho** (criterio (2), "zonas de toque de 48 px"). De 336 a
     367 px de ancho de ventana, cada día mide 48 px de ancho o más: por debajo de 900 px, el bloque de las fechas del
     detalle cede el margen lateral que le falta (a 360 px le bastan 12 px por lado; a 336, ninguno). Desde 368 px no
     cambia nada, y en escritorio tampoco. **Por debajo de 336 px no hay arreglo que quepa en la ventana:** a 320 px,
     de borde a borde, cada día mide 45,7 px. Ahí el calendario va de borde a borde y el handoff lo declara (punto 19 de
     "Lo que David confirma al aprobar"). El margen que se cede sale del tema o de una constante con nombre.
  8. **El correo y los celulares del pie, como enlaces.** Las dos direcciones de correo (la de "Correo electrónico" y
     la de "Quejas y reclamos") abren `mailto:` con esa dirección; cada uno de los dos celulares abre `tel:` con sus
     diez dígitos, sin espacios y sin prefijo de país (`tel:3183902525` y `tel:3184152037`). La dirección y el horario
     siguen siendo texto. Lo que se lee no cambia, letra a letra. Cada enlace es un control: zona de 48 px de alto,
     foco, nombre para el lector de pantalla, y se distingue de un texto sin depender solo del color. **Capas
     (`AGENTS.md` §3):** el pie no llama a un servicio; recibe la acción de `AppShell`, que la toma de
     `ShellViewModel`, que llama a `UrlOpenerService`. `ShellViewModel` recibe ese servicio por constructor, y
     `AppShell` lo acepta como parámetro opcional y, sin él, crea el suyo. **Para `mailto:` y `tel:` el servicio no
     fija nombre de ventana:** `UrlOpenerService` gana para ello un segundo método; `open`, el de la página de pago,
     no cambia. Si el enlace no se abre, no pasa nada más: el dato sigue a la vista.
     **Sobre el pie de la fase F4, y con el diálogo (sexta revisión; punto 12 G.3 y G.7).** El pie ya no rotula el
     contacto: donde arriba dice 'la de "Correo electrónico"', es el correo de la columna de contacto; la otra sigue
     bajo "Quejas y reclamos". Los dos celulares van en un renglón ("318 390 25 25 - 318 415 20 37"): cada número es
     un enlace y el guion entre ellos, texto. La dirección, y "Atención" con su horario, siguen siendo texto. **Es
     enlace también el correo del diálogo "Más información" del detalle:** abre `mailto:` con la misma dirección, que
     sigue escrita una vez, en el pie. El diálogo no abre nada por su cuenta y `DetailsViewModel` no recibe el
     servicio: pide la acción al mismo `ShellViewModel`, a través de `AppShell`, que enmarca el bloque "Qué incluye"
     y la ofrece a lo que enmarca (propuesta (ab)). Los enlaces son el `AppLink` que deja F4; sobre el verde del
     pie, su color sale del tema y su contraste se mide y se declara. Tras abrir el correo, el diálogo sigue abierto.
- **Archivos que suman (4):** `lib/widgets/common/app_footer.dart`, `lib/widgets/common/app_shell.dart`,
  `lib/view_models/shell_viewmodel.dart` y `test/shell_viewmodel_test.dart` (gana casos), los cuatro por los enlaces.
  El calendario se arregla en `lib/screens/details_screen.dart`, que ya es de la fase; solo si hace falta, uno más
  (`lib/widgets/catalog/booking_card.dart` o `lib/widgets/common/app_calendar.dart`). **Con ellos la fase pasa de
  "20 a 23" a 24 archivos previstos, y hasta 28: roza el tope de 25 (ADR-0001) o lo pasa.** Lo que decide el margen son
  los archivos generados de complementos (`git ls-files` lista 7; `url_launcher` cambiaría 5 si no toca las dos
  cabeceras `.h`) y lo que falte en el tema. **Si al ejecutarla la fase llega a 25 archivos, se detiene antes del mínimo
  8, que sale entero (sus 4 archivos) a un commit propio después de G, y lo dice;** el mínimo 7 se queda. No se parte
  nada más.
- **Pruebas que suman:** `test/shell_viewmodel_test.dart`, con el doble generado de `UrlOpenerService` (el de
  `test/ui_render_test.mocks.dart`, que esta fase ya regenera): abrir un correo llama al servicio con `mailto:` y la
  dirección exacta; abrir un celular, con `tel:` y los diez dígitos sin espacios; y si el servicio devuelve falso, el
  ViewModel devuelve falso y no lanza. El calendario solo cambia de medida: ninguna prueba nueva; el handoff trae el
  ancho de un día a 320, 336, 360, 367, 368 y 375 px, medido con las fuentes del repositorio como lo midió la
  auditoría de F.
- **Criterio que suma:** `grep -c 'mailto:' lib/view_models/shell_viewmodel.dart` y
  `grep -c 'tel:' lib/view_models/shell_viewmodel.dart` dan 1 o más (hoy 0 y 0);
  `grep -c 'UrlOpenerService' lib/widgets/common/app_footer.dart` da 0; de los `grep -c` de los datos del pie del
  criterio de F2, los de la dirección, el horario y los dos correos siguen dando 1 o más, y el de los celulares se
  cuenta por número, porque cada uno pasa a ser un enlace: `grep -c '318 390 25 25' lib/widgets/common/app_footer.dart` y
  `grep -c '318 415 20 37' lib/widgets/common/app_footer.dart` dan 1 o más; `grep -rl 'package:url_launcher' lib` sigue
  dando solo `lib/services/url_opener_service.dart`; y el handoff trae la tabla de anchos del calendario, con 48 px o
  más de 336 px en adelante.
- **Lo que cambia con la sexta revisión, en archivos, pruebas y criterio.** *Archivos:* el enlace del diálogo no
  suma ninguno; se escribe en `lib/screens/details_screen.dart` y en `lib/widgets/common/app_shell.dart`, que ya
  están en la cuenta. Solo si el enlace sobre el verde pide una variante, `lib/widgets/common/app_link.dart`: 25
  previstos en lugar de 24. Si el mínimo 8 sale a su commit propio, se lleva también el enlace del diálogo.
  *Pruebas:* ninguna más; el correo del diálogo usa el mismo método de `ShellViewModel` que el del pie. *Criterio que
  suma:* `grep -c 'UrlOpenerService' lib/screens/details_screen.dart`, `grep -c 'UrlOpenerService'
  lib/view_models/details_viewmodel.dart` y `grep -c 'mailto:' lib/screens/details_screen.dart` dan 0;
  `grep -rn 'asoprado2008@yahoo.es' lib | wc -l` sigue dando 1; `grep -cE "['\"](Dirección|Correo
  electrónico|Celular|Horario de atención)['\"]" lib/widgets/common/app_footer.dart` sigue dando 0 (el pie no vuelve
  a rotular el contacto); y `grep -c 'AppLink' lib/widgets/common/app_footer.dart` y `grep -c 'AppLink'
  lib/screens/details_screen.dart` dan 1 o más.
- **Se mira** en la revisión final, tras L (filas "Calendario en un teléfono estrecho" y "Pie: enlaces" de la
  "Revisión visual"): la fase sigue sin parada.
- **Los dos mínimos en el commit:** el mensaje de la fase, justo debajo, gana dos renglones, uno por mínimo. **Si el
  mínimo 8 sale a un commit propio** (la regla de parada de arriba), su renglón sale del mensaje de G y ese commit lleva
  este:
  ```text
  feat(ui): open the e-mails and phones of the footer as links

  The footer and the "Más información" dialog showed ASOPRADO's e-mail
  addresses and phones as plain text, because nothing in the client
  could open an address until url_launcher came in with the payment.
  - The two e-mail addresses open the mail program and the two phones
    open the dialer. The street address and the opening hours stay text.
  - The footer does not open anything itself: it asks ShellViewModel,
    which asks UrlOpenerService. That service gets a second method that
    sets no window name, because mailto: and tel: must not open a tab.
  - The address in the "Más información" dialog of a package opens the
    mail program too: the dialog asks the same ViewModel through the
    frame.
  ```
- **Commit:**
  ```text
  feat(booking): confirm a reservation and take the tourist to pay

  "Reservar ahora" waited two seconds and did nothing.
  - The confirmation page shows what is being booked and creates the
    reservation; a 400 or 422 asks to correct the date and a 409 says the
    API's reason without promising when it will be possible.
  - Paying takes two taps. Confirming also asks the API for the checkout,
    which opens nothing, so the page can show the amount, the deadline and
    one button; that button opens the checkout address untouched in a new
    tab, on a tap, so the browser does not block it. If asking for the
    checkout fails the reservation already exists: the page says so and
    retries only the payment.
  - The app stays and says it is confirming the payment: the state comes
    from the tourist's reservations, never from coming back.
  - url_launcher comes in for this, wrapped in UrlOpenerService so a test
    can replace it.
  - On a narrow phone the days of the calendar keep their 48 px: below
    368 px of width the block of the dates gives up its side margin.
  - The e-mail addresses and the phones of the footer become links, and
    so does the address in the "Más información" dialog. Both ask
    ShellViewModel, which asks UrlOpenerService.

  Without a session "Reservar" still opens the old sign-in page; the dialog
  that returns to the reservation comes next. See ADR-0006.
  ```

### Fase H — Iniciar sesión sobre la página, verificar el correo y avisar de la sesión terminada
**Enmienda 9 (David, 28 dic, 18:06; sección "Enmiendas aprobadas"): la prueba 2 de `test/ui_render_test.dart` gana en
esta fase una ventana más alta, si la fase F4 no se la dio ya; y en teléfono el inicio de sesión lo compone el
ejecutor, siempre con la equis a la vista y sin foto.**
**Enmienda 11 (David, 29 dic, 11:36; sección "Enmiendas aprobadas"): para cerrar esta fase, que quedó parcial en
`d6d31fc`, se puede tocar `lib/widgets/common/app_top_bar.dart`, y solo para que "Iniciar sesión" de la barra abra
el diálogo encima de la página en la que está la persona (`context.push` en lugar de `context.go`), en un commit
propio.**
**Encargo de diseño** (adenda, punto 6: pantallas 3 y 4; punto 3: "Pedir otro enlace de verificación").
- **Archivos (previstos 22; 3 pantallas):** `lib/screens/auth_screen.dart`, los cinco de `lib/widgets/auth/` (solo si lo necesitan),
  `lib/view_models/login_viewmodel.dart`, `lib/screens/verification_screen.dart`, `lib/view_models/verification_viewmodel.dart`,
  `lib/services/auth_service.dart`, `lib/main.dart`, `lib/app_router.dart`, `lib/screens/catalog_screen.dart` (el aviso de la
  entrada), `lib/screens/details_screen.dart` (seguir a la reserva), `pubspec.yaml` y `assets/images/prado_splash.jpeg` (se borra);
  `test/login_viewmodel_test.dart`, `test/verification_viewmodel_test.dart` y `test/auth_flow_test.dart` (nuevos),
  `test/ui_render_test.dart`, `test/ui_render_test.mocks.dart` y `test/app_router_test.dart`.
- **Mínimos:**
  1. **`/ingresar` se pinta encima de la pantalla en la que estaba la persona** (ruta no opaca: un diálogo en escritorio; en
     teléfono, lo que el ejecutor resuelva) y devuelve si se inició sesión. Quien la abrió sigue donde estaba: desde "Reservar",
     un turista continúa a la confirmación con su fecha; un administrador va a su panel. Abierta por su dirección, debajo queda la
     portada. Con `go_router`: la ruta usa `pageBuilder` con una página no opaca (`CustomTransitionPage` con `opaque: false` y el
     velo del tema); quien la abre espera `context.push<bool>(…)`, ella cierra con `context.pop(true)` y la pantalla que la abrió
     sigue con `context.go`. Lo empujado no cambia la barra de direcciones: se queda la de la página de debajo. Y es ruta hija de
     `/`: por eso, abierta por su dirección, queda sobre la portada.
  2. **Inicio de sesión:** su error se pinta junto al formulario (`AppNotice`, `Key('login_error')`), no flotando. Conserva
     "¿Olvidaste tu contraseña?" y gana, siempre a la vista, el camino para pedir otro correo de verificación.
  3. **Registro:** conserva todo lo que hace (términos, casilla de datos con su texto, requisitos de la contraseña, el estado de
     "revisa tu correo"). Cambia solo lo que pida vivir dentro del diálogo.
  4. **Verificación:** deja el título "Verificación de seguridad". Tras un 200 muestra el `message` de la API en lugar de prometer
     acceso `(backlog FE-16)`. Ante un fallo muestra el mensaje junto al botón y ofrece pedir otro enlace: pide el correo, llama a
     `POST /usuarios/reenviar-verificacion` (`AuthService.resendVerification`) y muestra su `message`. El mismo formulario sirve al
     inicio de sesión. Usa `AppShell`. *Teléfono:* a todo el ancho. *Escritorio:* columna de 480 px.
  5. **Sesión terminada:** `EcoturApp` escucha la sesión (la de `AppServices`); cuando `sessionExpired` sube, llama a `router.go`
     hacia `/` con el aviso en `extra`, que quita lo demás, y baja la marca. La portada pinta "Tu sesión terminó. Inicia sesión de
     nuevo para continuar." (`AppNotice`, `Key('session_ended_notice')`), con la barra ofreciendo "Iniciar sesión". Ningún
     ViewModel navega ni importa `go_router`. **Por la fase F2,** el aviso va arriba, antes de la foto de la portada o
     sobre ella, donde se ve sin bajar: desde F2 el catálogo empieza a pantalla y media (segunda adenda, punto 12 C), y
     un aviso puesto junto a él no se vería, y la prueba de pantalla podría no encontrarlo.
  6. La foto de collage se va con la página vieja: `prado_splash.jpeg` sale de `pubspec.yaml` y del repositorio.
  7. **El inicio de sesión es un diálogo solo** (segunda adenda, punto 12 G.5; David, 28 dic, 16:56 y 17:02: "ok,
     dialogo solo"). Tres cosas que los mínimos 1 y 6 no decían. En teléfono lo sigue componiendo el ejecutor
     (mínimo 1), con las tres:
     - **no lleva foto,** ni carrusel, ni el nombre sobre una imagen: con `prado_splash.jpeg` se van `_BrandPhoto` y
       sus dos rótulos "ECOTUR ASOPRADO" (`lib/screens/auth_screen.dart:185-190`, `:225-231` y `:398`);
     - **lleva el logo nuevo,** el de una pieza que deja la fase F4: `AppLogo`, en lugar del archivo suelto
       (`auth_screen.dart:255-261`), a 64 px de alto o más, para que "Ecotur" se lea;
     - **se cierra con una equis a la vista** (`Key('login_close')`, 48 px, icono `_outlined`, con nombre para el
       lector de pantalla), **con Escape y pulsando fuera,** y deja a la persona donde estaba. Cerrar no es iniciar
       sesión: quien lo abrió desde "Reservar" se queda en el detalle, con su fecha, y no sigue a la confirmación;
       abierto por su dirección, cerrar deja la portada. Con `go_router`: la página del mínimo 1 lleva
       `barrierDismissible: true`, y con ello la cierran el toque fuera y Escape.
- **Límites:** las reglas de validación y los nombres de las `Key` que ya usan las pruebas (`login_email`, `login_password`,
  `login_submit`, `auth_tab_login`, `register_error`, `verification_submit`) se conservan.
- **Pruebas:**
  - `LoginViewModel`: correcto (guarda la sesión y devuelve el rol); la API rechaza (mensaje, sin sesión); campos vacíos (mensaje
    en español, sin llamar al servicio).
  - `VerificationViewModel`: un 200 expone el `message` de la API; un fallo expone su mensaje y permite el reenvío; el reenvío
    correcto expone su `message`; el reenvío falla por red; un correo mal escrito no llama al servicio.
  - **De pantalla, con el tema y su propia sesión** (decisión 10; `test/auth_flow_test.dart`): **el inicio de sesión al reservar**
    (sin sesión, en el detalle con una fecha elegida, "Reservar" abre el inicio de sesión con el detalle debajo; una contraseña
    rechazada pinta `Key('login_error')` y no cierra; un inicio correcto cierra y abre la confirmación con esa fecha) y **la
    sesión vencida** (con sesión de turista en una pantalla que la pide, `expire()` sobre la sesión de la prueba lleva a la
    portada, que pinta `Key('session_ended_notice')` y ofrece iniciar sesión).
  - **Por el mínimo 7,** en `test/auth_flow_test.dart`, dentro del inicio de sesión al reservar: cerrar con la equis
    (`Key('login_close')`) deja el detalle debajo, con su fecha elegida, y no abre la confirmación.
  - `ui_render_test.dart`, pruebas 1 y 3: se adaptan a la forma nueva sin perder lo que comprueban.
- **Parada visual:** no.
- **Criterio de aceptación:** `grep -rn 'UIHelpers.showSnackBar' lib/screens/auth_screen.dart lib/screens/verification_screen.dart`,
  `grep -rn 'Verificación de seguridad' lib` y `grep -rn 'prado_splash' lib pubspec.yaml`, 0 líneas;
  `grep -c 'reenviar-verificacion' lib/services/auth_service.dart` da 1; `grep -c 'sessionExpired' lib/main.dart` da 1 o más;
  `grep -rnE 'import .*(screens|widgets)/|BuildContext|Navigator\.|go_router' lib/view_models`, 0 líneas; `grep -c
  'SessionService.shared' test/auth_flow_test.dart` da 0; la comprobación de interfaz da 0; compuerta en PASS.
- **Criterio que suma el mínimo 7:** `grep -rn '_BrandPhoto' lib | wc -l` da 0 (hoy 4);
  `grep -rn 'ECOTUR' lib | wc -l` da 0 (hoy 2); `grep -rl 'asoprado_logo' lib` da solo
  `lib/widgets/common/app_logo.dart` (hoy, también `lib/screens/auth_screen.dart`); `grep -rn 'AppLogo(' lib/screens
  lib/widgets/auth | wc -l` da 1 o más (hoy 0); y `grep -rn "Key('login_close')" lib | wc -l` da 1 o más (hoy 0). Lo
  que con la foto quede sin uso en `lib/theme/` (`AppColors.photoVeil`, `lib/theme/app_colors.dart:72`) sale del tema
  o el handoff lo declara.
- **Fuera de alcance de esta fase:** la recuperación de contraseña; la política de datos (FE-28); leer el vencimiento del token.
- **Commit:**
  ```text
  feat(auth): sign in over the page and handle ended sessions

  Signing in was a page of its own that sent everyone to the catalog, so a
  tourist who pressed "Reservar" lost the package and the date.
  - Sign-in and sign-up open over the current page and give it back: after
    signing in, the tourist continues to the confirmation.
  - Their errors are painted next to the form instead of floating at the
    bottom of the window.
  - The verification page shows what the API answers instead of promising
    access, and lets the person ask for another link, as the sign-in does.
  - When the API ends a session with a 401 the app goes back to the entry
    and says so.
  - The collage used behind the old sign-in goes away with it.
  - The dialog carries the one-piece logo and no photo, and it closes
    with a visible cross, with Escape or with a tap outside, leaving the
    person where they were.
  ```

### Fase I — Mostrar mis reservas y el perfil con los datos de la cuenta
**Encargo de diseño** (adenda, punto 6: pantallas 6 y 7; punto 2: el correo cambiado).
- **Archivos (previstos 14; 3 pantallas):** nuevos `lib/screens/my_reservations_screen.dart`,
  `lib/view_models/my_reservations_viewmodel.dart` y `lib/widgets/reservations/reservation_card.dart`;
  `lib/screens/profile_screen.dart`, `lib/view_models/profile_viewmodel.dart`, `lib/screens/password_screen.dart` (solo el marco),
  `lib/widgets/common/app_top_bar.dart`, `lib/app_router.dart`, `lib/screens/catalog_screen.dart` (solo si el aviso de la entrada
  necesita otro texto), `lib/theme/` (lo que falte); `test/my_reservations_viewmodel_test.dart` y
  `test/profile_viewmodel_test.dart` (nuevos), `test/ui_render_test.mocks.dart` y `test/app_router_test.dart`.
- **Mínimos:**
  1. **`/mis-reservas`** (turista con sesión): cuatro grupos, "Próximas" por defecto, "Pasadas", "Canceladas" y "Vencidas". Cada
     reserva: paquete, fecha larga, estado con su rótulo (el color no es la única señal), total y personas. Una pendiente muestra
     hasta cuándo se puede pagar y el `PaymentPanel` de G. De 20 en 20, con "Ver más" si la página llegó llena. Cuatro estados por
     grupo. La cuenta de la barra gana "Mis reservas".
  2. **`/perfil`** (cualquier sesión): los datos de `GET /usuarios/mi-perfil`, con carga y error con reintento. Editar nombres,
     apellidos, teléfono y correo con las reglas de `lib/utils/validators.dart`; `PATCH` envía solo lo que cambió; un 422 marca su
     campo; lo demás, junto al botón. **Si cambió el correo,** tras el 200 se cierra la sesión y la entrada lo dice. "Cerrar
     sesión". **"Eliminar mi cuenta",** solo para un turista: pide confirmación en un diálogo, llama a `DELETE`, cierra la sesión
     y la entrada muestra el `message` de la API.
  3. **Contraseña:** el mismo aviso y el mismo botón, dentro de `AppShell`.
  4. *Teléfono:* una columna. *Escritorio:* las reservas dentro de 1120 px; el perfil, en una columna de formulario.
- **Límites:** el aviso de la entrada viaja en `extra` de `context.go` hacia `/`, igual que el de la sesión terminada.
  `ProfileViewModel` recibe `UserService` y `SessionService` por constructor. `/perfil` tiene dirección desde D: esta fase rehace
  su pantalla; `/mis-reservas` es ruta hija de `/`.
- **Pruebas:**
  - `MyReservationsViewModel`: abre en `upcoming`; cambiar de grupo pide ese grupo; lista vacía; fallo de la API con reintento;
    una página de 20 ofrece más y la siguiente se pide con `offset` 20; una página corta no ofrece más.
  - `ProfileViewModel`: carga correcta y fallida; guardar envía solo los campos que cambiaron y no llama si no cambió ninguno; un
    422 con campo lo marca; cambiar el correo cierra la sesión y lo indica; eliminar la cuenta cierra la sesión y devuelve el
    mensaje; si eliminar falla, la sesión sigue.
- **Parada visual: sí** (Enmienda 10; David, 29 dic, 09:10). Con esta fase queda entero el camino del turista: David
  mira reservar y pagar (G), el inicio de sesión, la verificación y la sesión terminada (H), y mis reservas y el
  perfil (I), a 375 y a 1280 px, antes de que entre la administración (J, K y L).
- **Criterio de aceptación:** `grep -rn 'Future.delayed' lib/view_models` y `grep -rn 'Usuario del sistema' lib`, 0 líneas;
  `grep -c 'fetchMyProfile' lib/view_models/profile_viewmodel.dart` da 1 o más; `grep -rn 'reservas/mias' lib/services | wc -l` da
  1 o más; `git diff --stat <hash>~1 <hash> -- lib/screens/password_screen.dart` no toca sus textos (lo lee el auditor); la comprobación
  de interfaz da 0; compuerta en PASS.
- **Fuera de alcance de esta fase:** el detalle de una reserva con la referencia de su pago y el filtro por fechas (la API no los
  da: `docs/CONTEXT.md` §5); cancelar una reserva.
- **Commit:**
  ```text
  feat(account): add my reservations and a profile with real data

  "Reservas" led nowhere and the profile showed a fixed name.
  - My reservations lists the four groups of the API with the state that
    arrives, and lets the tourist pay a pending one before it expires.
  - The profile loads the account, edits it and signs out; a tourist can
    delete their account after confirming. Changing the e-mail ends the
    session, because the token carries the old one, and the app says so.
  - The password screen keeps its notice inside the shared frame.
  ```

### Antes de I2, I3 e I4: de dónde salen y su contrato
Añadidas el 30 dic 2026 por encargo de David, sobre `verificacion.md`, segunda adenda, punto 13 (A, C y E; donde chocan, manda E).
**Orden: I2, I3, I4, J, K, L. Si al terminar I3 la I4 sigue bloqueada, va después de L.** El PR a `develop` lo abre David al
terminar I4, o al terminar I3 si I4 espera. Línea base de I2: `develop` en `038d4a3`; formato 0, análisis 0, 356 pruebas (57
`testWidgets`). Una fase a la vez en la rama.

**Donde este apartado o una de sus tres fases contradiga lo escrito antes en el plan, manda esto:** la tabla "Contrato de la API"
y el "Fuera de alcance" de la fase I son anteriores a `group=all`, a los filtros y al detalle de una reserva.

**Contrato** (leído el 30 dic en el backend, `d924b62`, igual en código a `4a19778`: `docs/para-el-cliente.md`, bloques 1, 3, 4 y
10, y los routers y schemas de esas rutas). Un parámetro que no se usa no se envía: vacío responde 422.

| Ruta | Envía | Responde | Fase |
|---|---|---|---|
| `GET /usuarios/terminos` y `GET /usuarios/politica-de-datos` (públicas) | — | 200: `version`, `text` (texto plano, con una línea en blanco entre párrafos) | I2 |
| `POST /usuarios/registro` (pública) | `cedula`, `email`, `first_name`, `last_name`, `phone` (opcional), `password`, `accepted_terms_version`, `accepted_privacy_policy_version`. **Sin `data_consent`** | 201: la cuenta, con `is_active` en `false`. 422 con `raw_field` en una de las dos versiones: se marca esa casilla. 409: un texto cambió y no se creó la cuenta (si cambiaron los dos, el `detail` nombra solo los términos). 409 con las dos versiones vigentes, y 400: correo o cédula ya registrados | I2 |
| `GET /reservas/mias` (turista) | `group` (`upcoming`, `past`, `cancelled`, `expired`, `all`; sin él, `upcoming`), `status` (`pending`, `confirmed`, `cancelled`, `expired`), `date_from`, `date_to` (cada una puede ir sola; los dos extremos incluidos), `limit` (20; de 1 a 100), `offset` | las filas de hoy. Rango invertido: 422 con `raw_field` `query`. **Buscar por estado o por fecha en todo el historial pide `group=all`** | I3 |
| `GET /reservas/mias/{reservation_id}` (turista) | — | 200: la misma fila más `payments`, lista de `reference`, `gateway_transaction_id` (puede ser `null`), `settled_at` (puede ser `null`; UTC) y `refund_due`. **Solo pagos aprobados;** puede venir vacía, también en una `confirmed`. `refund_due` `false`: el pago que confirmó la reserva; `true`: dinero que llegó y está por devolver, también con la reserva `expired`. 404: ajena o inexistente, sin distinguirlas. 403: administrador. 422: id fuera de 1 a 2147483647 | I3 |
| `POST /servicios/{service_id}/vistas` (pública) | sin cuerpo | 204, sin contenido. 404, 409 (inactivo) y 422 no se muestran a nadie | I3 |
| `POST /reservas/{reservation_id}/pagos` (turista) | sin cuerpo | como en la tabla de arriba. Un 409 tras un rechazo puede ser que el pago ya confirmó la reserva: se lee la reserva antes de mostrar un error | I4 |

### Fase I2 — Registrar con las dos versiones, el logo del diálogo y la barra sobre el pie
**Para cerrarla, manda la Enmienda 13 (al final de este plan): puede tocar `test/ui_render_test.dart`.**

**Se ejecuta ya.** `verificacion.md`, punto 13: C (I2), A.1, A.5 y E; `(backlog FE-28)`. Hoy todo registro recibe 422.
- **Archivos (previstos 12; 2 pantallas):** `lib/services/user_service.dart`, `lib/view_models/register_viewmodel.dart`,
  `lib/widgets/auth/register_form.dart`, `lib/widgets/auth/terms_sheet.dart`, `lib/screens/auth_screen.dart`,
  `lib/widgets/common/app_shell.dart`, `lib/screens/details_screen.dart` y `lib/widgets/catalog/booking_card.dart` (solo si la
  barra lo pide); `test/register_viewmodel_test.dart`, `test/api_client_test.dart`, `test/booking_flow_test.dart` y
  `test/ui_render_test.mocks.dart` (se regenera).
- **Mínimos:**
  1. **Registro, los datos:** `UserService` gana la lectura de la política (`GET /usuarios/politica-de-datos`); `registerTourist`
     pierde `dataConsent` y gana la versión aceptada de la política. Cada versión sale del texto que la pantalla enseñó: ni se
     escribe fija ni se le muestra al turista.
  2. **Registro, las casillas:** siguen siendo dos y no viajan. La de datos conserva su frase letra por letra y gana al final un
     enlace, "Leer la política", que abre el texto en la hoja que ya usan los términos, con el título por parámetro. Los dos
     textos se piden a la vez; mientras falte uno se ve el marcador de carga, y si uno falla, el error con "Reintentar". Sin los
     dos textos no se marca ninguna casilla ni se crea la cuenta.
  3. **Registro, los rechazos:** 422 en una versión, bajo su casilla. 409: se vuelven a pedir los dos textos; se desmarca solo la
     casilla del que cambió y se dice debajo de ella (los dos, si cambiaron los dos); lo escrito en el formulario se conserva. 409
     con las dos versiones iguales, y 400: el mensaje de la API junto al botón, como hoy.
  4. **El logo del diálogo de ingreso** se queda en teléfono (menos de 600 px) y se va del diálogo de escritorio. La equis
     conserva su sitio, su clave (`login_close`) y su tamaño. La documentación de la clase deja de decir que el logo va en los
     dos.
  5. **La barra con el precio y "Reservar"** (menos de 900 px) acompaña mientras hay contenido por leer y, al llegar el pie, se
     detiene encima y sube con él. Ya no es el `bottomNavigationBar` del `Scaffold`. Nunca tapa el pie ni el final del contenido;
     hay un solo `booking_submit`; y tocar la fecha en la barra deja los días a la vista, no debajo de la barra. Con 900 px o más
     nada cambia.
- **Interfaz:** componentes `ConsentCheckbox`, `AppSkeleton`, `AppErrorState`, `AppNotice`, `AppButton`, `BookingBar`;
  separaciones de `AppSpacing`; ningún valor nuevo en el tema. *Teléfono:* el diálogo ocupa la pantalla, con logo; la barra, a lo
  ancho. *Escritorio:* el diálogo sin logo; sin barra.
- **Límites:** `lib/view_models/admin_user_form_viewmodel.dart` no se toca: crear una cuenta de administración sigue pidiendo
  `data_consent`. La composición de la barra es del ejecutor; `_PinnedInColumn` (`details_screen.dart`) es un precedente de mover
  solo al pintar.
- **Pruebas:**
  - `RegisterViewModel`: con los dos textos y las dos casillas envía las dos versiones; si falla la política no se puede enviar, y
    reintentar la trae; 409 con solo la política nueva desmarca solo su casilla; 409 con los dos nuevos, las dos; 409 con las
    mismas versiones, y 400, junto al botón; 422 en cada versión, bajo su casilla.
  - Sobre el cliente HTTP: el cuerpo exacto del registro, sin `data_consent`, y la ruta de la política.
  - De pantalla, en `booking_flow_test.dart` (reservar), a 375 px: al principio de la página la barra está a la vista abajo; al
    final queda encima del pie, sin taparlo; y "Reservar" con un día elegido abre la confirmación.
  - Las que envían `dataConsent` se ajustan al contrato nuevo; ninguna se borra.
- **Parada visual: no.** Se mira en la parada de I3.
- **Criterio de aceptación:** `grep -rnE "['\"]data_consent['\"]" lib` da 1 línea, la de `admin_user_form_viewmodel.dart` (hoy,
  3); `git diff --stat <hash>~1 <hash> -- lib/view_models/admin_user_form_viewmodel.dart`, vacío;
  `grep -rnE "['\"]accepted_privacy_policy_version['\"]" lib/services | wc -l` da 1 (hoy, 0);
  `grep -rn "_apiClient\." lib/services | wc -l` da 30 (hoy, 29); `grep -rn 'bottomNavigationBar' lib/widgets/common | wc -l` da 0
  (hoy, 1); `git diff 5eaae73 HEAD -- lib/widgets/auth | grep -cE '^[+-].*Acepto la política de privacidad'` da 0; la comprobación
  de interfaz da 0; compuerta en PASS.
- **Fuera de alcance de esta fase:** la creación de cuentas de administración; el texto de la política (lo sirve el backend); "Mis
  reservas".
- **Commit:**
  ```text
  feat(auth): sign up with the two accepted versions

  The API asks for the version of the data policy and rejects every
  sign-up without it, so nobody could create an account.
  - The sign-up reads the terms and the data policy from their routes,
    shows both and sends the version of each. data_consent leaves it;
    creating an administration account still sends it.
  - When a text changes, only its checkbox is cleared, and the page says so.
  - The sign-in dialog drops the logo on desktop, where the bar behind it
    already shows one.
  - Below 900 px the booking bar goes along with the content and stops on
    top of the footer, where it used to stay under it.
  ```

### Fase I3 — Completar "Mis reservas": filtros, detalle, la reserva sin pagar y las vistas
**Esta fase se ejecuta con la Enmienda 12 (al final de este plan): un solo "Total", dos arreglos de la auditoría de la fase I, un archivo más
y dos precisiones. Donde esta fase diga otra cosa, manda ella.**

**Se ejecuta ya, después de I2.** `verificacion.md`, punto 13: C (I3) y A.2; HU-09. Son **dos commits**, en este orden, y un solo
handoff.
- **Archivos (previstos 24, el tope es 25; 3 pantallas y una llamada en el detalle del paquete):**
  - *Primer commit (19):* `lib/models/reservation_model.dart`, `lib/services/reservation_service.dart`,
    `lib/view_models/my_reservations_viewmodel.dart`, `lib/view_models/checkout_viewmodel.dart`,
    `lib/screens/my_reservations_screen.dart`, `lib/screens/checkout_screen.dart`,
    `lib/widgets/reservations/reservation_card.dart`, `lib/app_router.dart`, `lib/utils/labels.dart`; nuevos
    `lib/view_models/reservation_detail_viewmodel.dart`, `lib/screens/reservation_detail_screen.dart` y
    `lib/widgets/reservations/reservation_filters.dart`; `test/models_test.dart`, `test/my_reservations_viewmodel_test.dart`,
    `test/checkout_viewmodel_test.dart`, `test/app_router_test.dart`, `test/booking_flow_test.dart`,
    `test/ui_render_test.mocks.dart` y, nuevo, `test/reservation_detail_viewmodel_test.dart`.
  - *Segundo commit (5 más, y otra vez los dobles):* `lib/services/catalog_service.dart`,
    `lib/view_models/details_viewmodel.dart`, `lib/screens/details_screen.dart` (solo si hace falta),
    `test/details_viewmodel_test.dart` y `test/catalog_service_test.dart`.
  - **Regla de parada:** si el primer commit ya necesita 21 archivos o más, el ejecutor lo cierra, deja la fase `partial` y se
    detiene antes del segundo.
- **Mínimos:**
  1. **Los filtros.** El selector gana un quinto grupo, "Todas" (`group=all`). Solo en él aparecen dos filtros: estado (los
     cuatro, con sus rótulos, y "Todos los estados") y fecha de la visita ("Desde" y "Hasta", cada una opcional, elegidas en un
     diálogo con `AppCalendar`, de 365 días atrás a 365 adelante, y "Quitar filtros"). "Hasta" no deja elegir un día anterior a
     "Desde", ni al revés: un rango invertido no existe. Cambiar un filtro pide la primera página; "Ver más" los conserva. En los
     otros cuatro grupos nada cambia.
  2. **Sin reservas o sin resultados** (HU-09): un mensaje que distingue "no tienes reservas en este grupo" de "ninguna coincide
     con estos filtros", y "Ver todas las experiencias", que lleva a la portada.
  3. **El detalle, `/mis-reservas/<id>`,** hija de `/mis-reservas` y solo para un turista con sesión (la guarda de hoy compara la
     dirección exacta: hay que ampliarla). Cada tarjeta lo abre. Muestra estado, paquete, fecha larga, personas, total y cuándo se
     reservó. Una `pending`, además, hasta cuándo se paga y el `PaymentPanel`. Cada pago: su referencia y su fecha en hora local
     (sin `settled_at`, la fila de la fecha no sale). Con `refund_due` en `true`: "Recibimos este pago y está pendiente de
     devolución. La devolución la hace ASOPRADO por fuera de esta aplicación." Sin pagos no se dice nada de pagos, tampoco en una
     `confirmed`.
  4. **Los estados del detalle:** cargando (`AppSkeletonList`), error con "Reintentar", y 404 o 422: "No encontramos esta reserva
     en tu cuenta.", con el camino a "Mis reservas". `AppBackButton` vuelve a la lista, y al volver la lista se pide otra vez con
     el mismo grupo y los mismos filtros: un pago hecho en el detalle ya se ve en ella.
  5. **La reserva sin pagar** (A.2). Tras un 409 al reservar, el cliente pide `group=all` con `status=pending`. Si hay una, quedan
     el aviso de la API y un solo botón, "Ver mi reserva", que abre su detalle: sustituye a "Confirmar reserva" y "Elegir otra
     fecha" se va. Si no hay ninguna, o esa consulta falla, queda como hoy. El texto de la API no se compara nunca. Mientras dura
     la consulta, el botón sigue deshabilitado.
  6. **Al crear la reserva,** su aviso añade: "Si sales de aquí, la encuentras en Mis reservas."
  7. **La vista de un paquete** (segundo commit): `POST /servicios/{id}/vistas`, una vez por apertura de la página del paquete,
     cuando ya se sabe que existe. No se envía con la sesión de un administrador o de un superadministrador, no se espera, un
     fallo no se muestra ni se reintenta, y "Reintentar" en la página no la cuenta otra vez. Las fotos, el visor y la confirmación
     no la envían por sí mismos; abiertos por su dirección montan debajo la página del paquete, y esa apertura sí cuenta (lectura
     del redactor, por confirmar).
- **Interfaz:** `AppPillSelector`, `AppDropdown`, `AppCalendar`, `AppCard`, `AppNotice`, `AppErrorState`, `AppEmptyState`,
  `AppSkeletonList`, `AppButton`, `AppBackButton`; colores, letra y separaciones de `lib/theme/`. *Teléfono:* filtros en columna,
  detalle en una columna. *Escritorio:* filtros en una fila; todo dentro de 1120 px.
- **Límites:** `fetchMine` gana `status`, `dateFrom` y `dateTo` opcionales; la lectura de una reserva devuelve la ausencia como un
  resultado y no como un error. El modelo del pago lleva los cuatro campos del contrato y ninguno más. Se navega con `context.go`.
  Que la lista se entere de que volvió a primer plano no se ha ensayado con `go_router`: si `state.uri` en el constructor de la
  ruta madre no basta, el handoff dice qué se usó. `lib/view_models/payment_viewmodel.dart` no se toca (es de I4).
- **Pruebas:**
  - `MyReservationsViewModel`: en "Todas", estado y fechas viajan con `group=all`; en otro grupo no viajan; un filtro sin elegir
    no viaja; "Ver más" los conserva con `offset` 20; quitarlos pide de nuevo; sin resultados; fallo con reintento.
  - `ReservationDetailViewModel`: la trae; 404; fallo y reintento; `payments` vacía en una `confirmed`; `settled_at` en `null`; un
    pago con `refund_due`.
  - `CheckoutViewModel`: 409 con una pendiente la expone; 409 sin ninguna, y 409 con la consulta caída, como hoy; 400 y 422 no
    consultan nada.
  - Modelo del pago; la guarda y la ruta del detalle (`/mis-reservas/abc` no tiene ruta).
  - De pantalla, en `booking_flow_test.dart`: el 409 con una pendiente deja un solo botón, que abre el detalle; pagar desde el
    detalle entrega la dirección exacta; el detalle pinta cargando, error y no encontrada; y volver del detalle pide la lista otra
    vez.
  - `DetailsViewModel` y `CatalogService`: una vista por apertura, también tras un fallo y su reintento; ninguna con un
    administrador ni si el paquete no existe; un fallo no cambia el estado; la ruta y el método.
- **Parada visual: sí.** Recoge I2, I3, el perfil y los 375 px, que la parada de la fase I dejó sin reportar. A 375 y a 1280 px:

  | Pantalla | Qué mirar | Estados |
  |---|---|---|
  | Crear cuenta (I2) | Las dos casillas y sus dos textos; crear una cuenta de verdad contra el backend local | Cargando; sin conexión, con "Reintentar"; una casilla sin marcar; correo ya registrado |
  | Diálogo de ingreso (I2) | Logo en teléfono; sin logo en escritorio; la equis en su sitio | — |
  | Paquete (I2) | A 375 px, la barra acompaña y se detiene encima del pie; tocar la fecha en ella deja los días a la vista | Con y sin día elegido; con un administrador, sin barra |
  | Mis reservas | Los cinco grupos; los filtros en "Todas"; "Quitar filtros" | Cargando, vacía, sin resultados, error, "Ver más" |
  | Detalle de una reserva | Abrirlo desde la tarjeta, recargar y volver | Pendiente, confirmada con su pago, vencida, cancelada; una dirección de otra cuenta |
  | Confirmar | Con una reserva sin pagar, reservar otra: un aviso y "Ver mi reserva" | Fecha ocupada sin ninguna pendiente: como hoy |
  | Perfil y las demás pantallas del turista | Lo que no se reportó en la parada de I, a 375 px | — |

- **Criterio de aceptación:** `grep -rn "_apiClient\." lib/services | wc -l` da 31 tras el primer commit y 32 tras el segundo;
  `grep -rn '/vistas' lib/services | wc -l` da 1 o más y `grep -rn '/vistas' lib/screens lib/view_models lib/widgets | wc -l`, 0;
  `grep -rn 'Ver experiencias' lib | wc -l` sigue en 0 (el rótulo es "Ver todas las experiencias"); `git diff --stat` de los dos
  commits, 25 archivos como mucho; la comprobación de interfaz da 0; compuerta en PASS.
- **Fuera de alcance de esta fase:** cancelar una reserva; afirmar un pago rechazado; cambiar cómo se abre el pago (I4); cambiar
  "Precio" o quitar un "Total" (decisión de David, D.2, sin responder); las vistas en el panel (J); los opcionales de la auditoría
  de la fase I.
- **Al terminar:** `current_target` queda en `Fase_I4`. Si I4 sigue bloqueada, David lo pasa a `Fase_J` cuando J, K y L estén
  reescritas.
- **Commits:**
  ```text
  feat(reservations): search my reservations and open one with its payment

  A tourist could not look for a reservation by state or date, nor see the
  date and reference of a payment, which HU-09 asks for.
  - "Todas" searches the whole history by state and by range of dates.
  - Each reservation has its own address, with the payments the API gives;
    one that waits to be refunded is told as such.
  - An empty list says why and leads to the catalog.
  - When booking is rejected and the tourist has an unpaid reservation,
    the page leads to it: no other date would work.
  ```
  ```text
  feat(catalog): tell the API when the page of a package is opened

  The panel of the administration counts views, and counts none until the
  client reports them. It is sent once per opening, never for an
  administrator, and its answer is neither awaited nor retried: a retry
  could count the same opening twice.
  ```

### Fase I4 — Pagar en la misma pestaña y volver a "Mis reservas"
**Antes va la fase I5, el retoque tras la parada de I3: está entera en la Enmienda 15 (al final de este plan).**

**Esta fase se ejecuta entera con la Enmienda 16 (al final de este plan): trae sus archivos, sus mínimos, sus textos, sus pruebas, su criterio, su commit y el
ADR-0010. Ya no está bloqueada. Lo que sigue en este apartado es la redacción anterior: se conserva y no manda.** Parada visual: sí.

**Lo que falta por transcribir al desbloquearla,** y que hoy nadie sabe:
- **La forma en que el detalle da las transacciones no aprobadas (A2).** El backend no la ha decidido. Se copia aquí del contrato
  publicado; el ejecutor no la supone.
- **La forma de la dirección de vuelta (A1) y dónde pone Wompi su `id`,** antes o después del `#`; si vuelve también tras un
  rechazo, y si vuelve solo o con un toque. El cliente lee solo la forma que salga de la prueba.

- **Archivos (previstos 21; 3 pantallas):** `lib/services/url_opener_service.dart`, `lib/services/reservation_service.dart`,
  `lib/models/reservation_model.dart`, `lib/view_models/payment_viewmodel.dart`, `checkout_viewmodel.dart`,
  `my_reservations_viewmodel.dart` y `reservation_detail_viewmodel.dart`, `lib/widgets/reservations/payment_panel.dart`,
  `lib/screens/checkout_screen.dart`, `my_reservations_screen.dart` y `reservation_detail_screen.dart`, `lib/app_router.dart`;
  `test/payment_viewmodel_test.dart`, `checkout_viewmodel_test.dart`, `my_reservations_viewmodel_test.dart`,
  `reservation_detail_viewmodel_test.dart`, `models_test.dart`, `app_router_test.dart`, `booking_flow_test.dart` y
  `ui_render_test.mocks.dart` (si cambia un servicio); y `docs/adr/0010-el-pago-se-abre-en-la-misma-pestana.md`, nuevo.
- **Mínimos:**
  1. **La misma pestaña.** `UrlOpenerService.open` usa `webOnlyWindowName: '_self'`; en Android sigue abriendo el navegador. La
     dirección se entrega tal como viene. Se corrige su documentación: en la web `launchUrl` responde `true` aunque nada se haya
     abierto.
  2. **Un toque.** "Confirmar y pagar" crea la reserva, pide el pago y abre la página. "Pagar", en "Mis reservas" y en el detalle,
     pide el pago y abre. Un segundo toque mientras dura no repite nada. Si pedir el pago falla, la reserva ya existe: la página
     lo dice, dice que está en "Mis reservas", y reintentar pide solo el pago. Si la página no se abre, el botón para abrirla
     queda a la vista.
  3. **Antes de ese toque** se leen el importe y el plazo: "Tendrás 30 minutos para pagarla." En una reserva que ya existe, la
     hora límite que da la API. El rótulo del importe es el que David decida en D.2; sin respuesta, el de hoy.
  4. **La vuelta con `id`,** a "Mis reservas". El cliente busca la reserva `pending` y lee su detalle. En este orden:
     - la reserva está `confirmed`: se muestra confirmada, diga lo que diga la transacción;
     - la API dice que **esa** transacción terminó sin aprobarse: "Este pago no fue aprobado.", y "Pagar" otra vez mientras no
       venza;
     - la API no conoce esa transacción: "Estamos confirmando tu pago", con "Actualizar estado" y, en segundo plano, volver a la
       página de pago;
     - ya no hay ninguna `pending`: la lista, con el estado real de cada reserva y sin afirmar nada del pago.
  5. **La vuelta sin `id`:** la lista, y no se afirma nada. El `id` se usa una sola vez: volver a abrir "Mis reservas" no repite
     el aviso.
  6. **Un 409 al pagar:** se lee la reserva antes de mostrar un error; si ya está confirmada, se muestra confirmada.
  7. **En Android,** la aplicación relee la reserva al volver a primer plano, como hoy, con las mismas reglas del mínimo 4, sin
     `id`: no afirma un rechazo.
  8. **Textos que dejan de ser ciertos:** "La página de pago se abre aparte. Cuando termines, vuelve aquí." (en la web) y "Al
     confirmar creamos tu reserva y te mostramos cómo pagarla.". `PaymentViewModel` busca su reserva por el detalle y no por los
     cuatro grupos.
- **Interfaz:** `PaymentPanel`, `AppNotice`, `AppButton` (un solo naranja), `AppSkeletonList`, `AppErrorState`; valores de
  `lib/theme/`. La vuelta pinta cargando, error con reintento y los casos del mínimo 4. *Teléfono:* el aviso, sobre la lista, a lo
  ancho. *Escritorio:* igual, dentro de 1120 px.
- **Límites:** `id` es un dato de la dirección, que cualquiera puede escribir: solo sirve para buscarlo en lo que la API responde,
  nunca para afirmar algo por sí mismo. El cliente no llama a Wompi. No se consulta en bucle.
- **Pruebas:**
  - `PaymentViewModel` y `CheckoutViewModel`: un toque crea, pide y abre, una vez cada cosa; si falla crear, no se pide; si falla
    pedir, no se abre y reintentar no crea otra; no se abrió; 409 con la reserva ya confirmada.
  - La vuelta: cada caso de los mínimos 4 y 5; una transacción rechazada **distinta** de la que vuelve no afirma nada; el `id` se
    usa una vez; fallo de la API con reintento.
  - De pantalla, en `booking_flow_test.dart`: confirmar entrega la dirección exacta con un solo toque; "Pagar" en "Mis reservas",
    también; volver con un `id` rechazado y con uno desconocido. **Las pruebas de los dos toques se reescriben** porque el
    ADR-0010 cambia ese comportamiento; el handoff las nombra una por una.
- **Parada visual: sí.** Con el backend local y el sandbox de Wompi, a 375 y a 1280 px: pagar y ser aprobado; ser rechazado y
  volver; ser rechazado, pagar otra vez en la misma página y volver (**no** debe decir "no fue aprobado"); volver con "atrás" del
  navegador; volver sin `id`; sin conexión al volver. En Android: abrir, pagar y volver a la aplicación.
- **Criterio de aceptación:** `grep -rn "'_blank'" lib | wc -l` da 0 (hoy, 1) y `grep -rn "'_self'" lib/services | wc -l`, 1;
  `grep -rn 'se abre aparte' lib | wc -l` da 0 (hoy, 1; el texto de Android es otro);
  `grep -rn "_apiClient\." lib/services | wc -l` sigue en 32; `docs/adr/0006-*.md`, sin cambios; la comprobación de interfaz da 0;
  compuerta en PASS.
- **Fuera de alcance de esta fase:** **cancelar una reserva** (`(backlog FE-32)`); devolver a la aplicación de Android desde el
  navegador; cambiar el backend.
- **Commit:**
  ```text
  feat(payments): pay in the same tab and come back to my reservations

  Paying took two taps and left the tourist in another tab, on a page of
  Wompi that led nowhere (ADR-0010).
  - One tap creates the reservation, asks for its payment and opens the
    page of Wompi, which returns to "Mis reservas".
  - A payment is told as not approved only when the API says so of the
    very transaction the tourist came back with. An unknown one is being
    confirmed, and a confirmed reservation rules over everything.
  ```

**ADR-0010, propuesto.** Es este texto; no existe en `docs/adr/` hasta que David lo acepte, y entra en el commit de esta fase.
```markdown
# ADR-0010 — El pago se abre en la misma pestaña, con un toque, y la vuelta solo afirma lo que dice la API

- **Estado:** propuesta. Cambia los puntos 2, 3 y 4 de ADR-0006; sus puntos 1 y 5 siguen vigentes.
- **Ámbito:** cómo lleva el cliente a un turista a pagar, cómo vuelve y qué se le dice al volver.

## Contexto
- David probó los dos toques el 29 dic 2026: tras el primero sale un aviso "pero no pasa nada hasta el siguiente clic". HU-04 pide llevar al
  turista al pago al crear la reserva.
- Los dos toques existían porque un navegador bloquea una pestaña nueva que nadie pidió con un toque. En la misma pestaña esa razón no existe.
- Con `redirect-url` (A1), Wompi devuelve al turista y añade a la dirección el `id` de su transacción.
- Wompi deja pagar otra vez en la misma página tras un rechazo. Una señal indirecta, como que cambie la referencia, llamaría "rechazado" a quien
  acaba de pagar.
- ADR-0006 dice que `launchUrl` responde `false` si el navegador bloquea la pestaña. En la web no es así: `url_launcher_web` 2.4.3 responde
  siempre `true`, salvo con esquemas prohibidos.

## Decisión
1. (Cambia el punto 2.) `checkout_url` se abre en la misma pestaña en la web (`webOnlyWindowName: '_self'`) y en el navegador en Android.
2. (Cambia el punto 3.) Pagar es un toque: crea la reserva si hace falta, pide el pago y abre la página. El importe y el plazo se leen antes.
3. (Cambia el punto 4.) Wompi devuelve a "Mis reservas". Un rechazo se afirma solo de la transacción cuyo `id` trae la vuelta, y solo si la API
   dice que terminó sin aprobarse. Si la API no la conoce, "Estamos confirmando tu pago". Sin `id` no se afirma nada. Una reserva confirmada
   manda sobre todo lo demás.

## Consecuencias
- El cliente se recarga al volver: lo que no está en la dirección ni en la sesión guardada se pierde.
- Depende de dos datos del backend: `redirect-url` (A1) y las transacciones no aprobadas en el detalle de la reserva (A2).
- En Android la vuelta cae en el cliente web del navegador, que puede no tener sesión. La aplicación relee la reserva al volver a primer plano.
- "30 minutos" queda escrito en el cliente: la API da la hora límite solo después de reservar. Si el backend cambia el plazo, el texto miente.
- La frase de ADR-0006 sobre el `false` de `launchUrl` queda corregida aquí.

## Alternativas descartadas
- Seguir con una pestaña nueva: pide el segundo toque y deja dos pestañas de la aplicación.
- Deducir el rechazo de un cambio de referencia: da falsos rechazos.
- Decir "rechazado" si la reserva sigue pendiente: el aviso de Wompi tardó unos siete segundos en las pruebas de David.
```

**Residuales de I2, I3 e I4**
- La "Verificación final" y la fase L cuentan 29 llamadas a `_apiClient.`; con I2 e I3 son 32 antes de J. Lo corrige el encargo
  que reescriba J, K y L.
- El `detail` del 409 al reservar puede nombrar otra causa aunque exista una reserva sin pagar: el backend comprueba antes el
  paquete, el día y la espera (`app/services/reservation_service.py:213-249`).
- HU-09 pide las reservas de la más reciente a la más antigua; la API da `upcoming` de la más próxima a la más lejana. El cliente
  no reordena.
- En Android, quien vuelve de Wompi a un navegador sin sesión abre "Mis reservas" y la guarda lo lleva a la portada sin
  explicación. Destino: `docs/backlog.md`, tras la prueba de David.

**Referencias de I2, I3 e I4** (Context7 no respondió el 30 dic; leído en la caché local de paquetes)
- `launchUrl` y `webOnlyWindowName` (`_self`) · `url_launcher` 6.3.2 (`lib/src/url_launcher_uri.dart:26-30`) ·
  https://pub.dev/packages/url_launcher
- `openNewWindow` responde siempre `true` salvo con un esquema prohibido · `url_launcher_web` 2.4.3
  (`lib/url_launcher_web.dart:66-94`) · https://pub.dev/packages/url_launcher_web
- Rutas hijas y `GoRouterState.uri` · `go_router` 17.5.0 · https://pub.dev/packages/go_router/versions/17.5.0

### Fase J — Dar el marco a la administración, contar las reservas y listarlas
**Antes van las fases I6 e I7, los retoques tras la primera parte de la parada de I4: están enteras en las Enmiendas 17 y 18 (al final de este plan). Parada visual: sí, las dos.** **Y después la I8, cancelar una reserva y los textos legales en el pie: entera en la Enmienda 19. Parada visual: sí.** **Y después la I9, recuperar la contraseña: entera en la Enmienda 20. Parada visual: sí.**

**Esta fase está entera en la Enmienda 21 (al final de este plan), que sustituye a todo lo que sigue en este apartado. Parada visual: sí.** El panel con números pasa a la fase J2, que se escribe después; **la J2 no se ejecuta hasta entonces.**
**Encargo de diseño** (adenda, punto 6: pantallas 8 y 12, y "el administrador navega con el mismo marco").
- **Archivos (previstos 14; 2 pantallas):** `lib/widgets/common/app_shell.dart` y `app_top_bar.dart` (los destinos del
  administrador), `lib/screens/admin_dashboard_screen.dart`, `lib/view_models/admin_dashboard_viewmodel.dart`; nuevos
  `lib/screens/admin_reservations_screen.dart` y `lib/view_models/admin_reservations_viewmodel.dart`;
  `lib/widgets/admin/admin_bottom_nav_bar.dart` (pierde "Ajustes"), `lib/utils/labels.dart`, `lib/app_router.dart`, `lib/theme/`
  (lo que falte); `test/admin_dashboard_viewmodel_test.dart` y `test/admin_reservations_viewmodel_test.dart` (nuevos),
  `test/ui_render_test.dart` y `test/app_router_test.dart`.
- **Mínimos:**
  1. **Marco:** el mismo `AppShell`, con los destinos del administrador (panel, paquetes, usuarios, reservas y auditoría) y su
     cuenta ("Mi cuenta", que abre `/perfil`, y "Cerrar sesión"). Todos llevan a algo. "Ajustes" se va.
  2. **Panel (`/admin`):** cuántas reservas hay en cada estado (`GET /reservas/por-estado`, sin período), con los rótulos de
     `labels.dart`, y el acceso a paquetes, usuarios, reservas y auditoría. Si el perfil no carga, saluda sin nombre: nunca
     "ADMIN". "V 0.2.0" se va. Cuatro estados para las cuentas. *Teléfono:* en columna. *Escritorio:* en fila, dentro de 1120 px.
  3. **Listado (`/admin/reservas`):** filtros por cédula, paquete (los de `GET /servicios/` y los inactivos), estado (los cuatro y
     "Vigentes"), día del servicio y día de creación (con `AppCalendar`). Un filtro vacío no se envía. Cada fila: paquete, fecha,
     estado, total, personas, cédula y, si `tourist_deleted_at` trae fecha, que la cuenta está en la papelera. De 20 en 20.
     Cuatro estados. *Teléfono:* filtros en columna y filas como tarjetas. *Escritorio:* filtros en fila.
- **Límites:** el tablero, la auditoría y los formularios siguen con su aspecto y su barra hasta K y L. El nombre y el correo del
  turista no se muestran: la API no los da en el listado.
- **Pruebas:**
  - `AdminDashboardViewModel`: las cuentas cargan; fallan (error con reintento); el perfil falla y las cuentas se ven igual, sin
    nombre inventado.
  - `AdminReservationsViewModel`: sin filtros no pasa ninguno; solo cédula pasa solo `cedula`; una cédula en blanco no se pasa; el
    estado `live`; las fechas van en `AAAA-MM-DD`; lista vacía; fallo de la API; la página siguiente usa `offset` 20.
  - `ui_render_test.dart`, prueba 4: se adapta al panel nuevo.
- **Parada visual:** no.
- **Criterio de aceptación:** `grep -rnE "Opciones adicionales|'Ajustes'|V 0\.2\.0" lib`, 0 líneas; `grep -rn 'por-estado'
  lib/services | wc -l` da 1 o más; `grep -cE 'MaterialPageRoute\(|UIHelpers\.showSnackBar'
  lib/screens/admin_dashboard_screen.dart` da 0; la comprobación de
  interfaz da 0; compuerta en PASS.
- **Fuera de alcance de esta fase:** las cuentas por paquete, el valor de lo confirmado y la búsqueda por nombre (la API no los
  da: `docs/CONTEXT.md` §5); elegir un período para las cuentas.
- **Commit:**
  ```text
  feat(admin): frame the admin area, count reservations and list them

  The dashboard was a greeting and three cards, and no screen showed a
  reservation to an administrator.
  - The admin area uses the shared frame with its own destinations;
    "Ajustes" led nowhere and is gone, and "Opciones adicionales" is named
    after what it opens.
  - The dashboard shows how many reservations are in each state.
  - The new list filters by tourist, package, state and dates; a filter that
    is not used is not sent, because the API rejects an empty one. Each row
    says whether the tourist's account is in the bin.
  ```

### Fase K — Enviar el contrato de hoy desde el formulario de paquete
**No se ejecuta hasta que otro encargo reescriba esta fase sobre el contrato de hoy** (`verificacion.md`, segunda adenda, punto 13, C y E.3).
**Encargo de diseño** (adenda, punto 6: pantalla 10; segunda adenda, punto 1.6: la lista de fotos se ve entera).
- **Archivos (previstos 8; 1 pantalla):** `lib/screens/admin_create_package_screen.dart`,
  `lib/view_models/admin_create_package_viewmodel.dart`, `lib/widgets/admin/admin_section_card.dart` (si hace falta),
  `lib/utils/labels.dart`, `lib/app_router.dart`, `lib/theme/` (lo que falte); `test/admin_create_package_viewmodel_test.dart` y
  `test/ui_render_test.dart`.
- **Mínimos:**
  1. El cuerpo lleva `party_size` (de 1 a 30) y deja de llevar `max_capacity`.
  2. **Cuándo se puede reservar:** "Siempre" (`always`, sin franjas: se envía la lista vacía) o "En fechas" (`date_ranges`, con
     al menos una franja de inicio y fin elegidos con `AppCalendar`; se añaden y se quitan; siempre se envía la lista completa).
     Una franja que termina antes de empezar no se envía.
  3. **Antelación mínima** en días (de 1 a 365), opcional: vacía, la clave no viaja.
  4. **Tras editar,** si `reservations_left_outside` trae filas, la pantalla las lista (cédula, fecha y estado) antes de volver.
  5. Los errores se pintan junto al formulario; un 422 marca su campo. Ordenar, añadir y quitar fotos sigue como hoy. Usa
     `AppShell` y tiene dirección: `/admin/paquetes/nuevo` y `/admin/paquetes/editar`, rutas hijas del tablero; editar recibe el
     paquete en `extra` y, sin él (recargado), la ruta lleva al tablero. El tablero las sigue abriendo como hoy hasta L.
     *Teléfono:* un campo por fila. *Escritorio:* columna centrada.
  6. **La lista de fotos se ve entera,** hasta las 10 que admite la API: sin alto máximo ni desplazamiento propio. Hoy la limita
     `_imageListMaxHeight`, de 300 px (`admin_create_package_screen.dart:58` y `:259-261`), y con cinco fotos la quinta sale
     cortada. La que se desplaza es la página.
- **Límites:** las `Key` que usan las pruebas 8 y 9 se conservan. La subida de imágenes no cambia.
- **Pruebas:** `AdminCreatePackageViewModel`: crear en "Siempre" (el cuerpo lleva `party_size` y `availability_mode`, no
  `max_capacity`, y ninguna franja); en "En fechas" sin franjas no llama al servicio; con franjas, cada una va con `start_date` y
  `end_date` en `AAAA-MM-DD`; una franja al revés se rechaza; la antelación vacía no viaja; un 422 con campo lo marca; editar con
  `reservations_left_outside` las expone, y vacía no. La prueba de hoy se adapta. `ui_render_test.dart`, pruebas 8 y 9: se adaptan.
- **Parada visual:** no.
- **Criterio de aceptación:** `grep -rnE 'max_capacity|maxCapacity' lib test`, 0 líneas; `grep -c 'availability_mode'
  lib/view_models/admin_create_package_viewmodel.dart` da 1 o más; `grep -rn 'reservations_left_outside' lib | wc -l` da 1 o más;
  `grep -c 'UIHelpers.showSnackBar' lib/screens/admin_create_package_screen.dart` da 0; `grep -c '_imageListMaxHeight'
  lib/screens/admin_create_package_screen.dart` da 0; la comprobación de interfaz da 0; compuerta en PASS.
- **Fuera de alcance de esta fase:** los límites que el formulario repite de la API y la categoría inicial (Residual 4); los
  nombres del CDN (FE-07); las imágenes huérfanas (FE-14).
- **Commit:**
  ```text
  feat(admin): send the current package contract from the form

  Creating or editing a package answered 422: the form sent max_capacity
  and no availability mode.
  - The form sends party_size, lets the admin choose when the package can be
    booked (always or in date windows) and the minimum lead days.
  - After an edit it lists the reservations that were left outside the new
    dates, as the API reports them.
  - Errors are painted next to the form, and a rejected value is flagged on
    its field.
  ```

### Fase L — Rehacer el tablero, el formulario de usuario y la auditoría
**No se ejecuta hasta que otro encargo reescriba esta fase sobre el contrato de hoy** (`verificacion.md`, segunda adenda, punto 13, C y E.3).
**Encargo de diseño** (adenda, punto 6: pantallas 9, 11 y 13; segunda adenda, puntos 1.5 y 1.6: las seis acciones de la auditoría
y las tarjetas de usuario; punto 7: BE-97 en el tablero de usuarios; punto 8.3: el nombre del paquete en su tarjeta).

**Esta fase se ejecuta con las enmiendas 1, 2 y 3 de "Enmiendas aprobadas" (al final de este plan): el filtro por rol, solo para el
superadministrador, y "Crear usuario" solo a quien puede crear. Donde esta fase diga otra cosa, mandan ellas.**
- **Archivos (previstos 20; 3 pantallas, y el tablero tiene dos direcciones):** `lib/screens/admin_kanban_screen.dart`,
  `lib/view_models/admin_kanban_viewmodel.dart`, `lib/services/user_service.dart` (los dos listados de cuentas),
  `lib/screens/admin_user_form_screen.dart`, `lib/view_models/admin_user_form_viewmodel.dart`, `lib/screens/audit_log_screen.dart`,
  `lib/view_models/audit_viewmodel.dart`, `lib/utils/labels.dart`, `lib/app_router.dart`, `lib/theme/app_theme.dart` (el tema del
  aviso flotante se va); se borran `lib/widgets/admin/admin_bottom_nav_bar.dart`, `lib/widgets/common/app_nav_bar.dart` y
  `lib/utils/ui_helpers.dart`; `test/admin_kanban_viewmodel_test.dart`, `test/audit_viewmodel_test.dart` y
  `test/labels_test.dart` (nuevos), `test/admin_user_form_viewmodel_test.dart` (si su ViewModel cambia),
  `test/ui_render_test.dart`, `test/ui_render_test.mocks.dart` (se regenera: cambia la forma de `UserService`) y
  `test/app_router_test.dart`. Widgets nuevos: en `lib/widgets/admin/`. Si el ejecutor parte el ViewModel del tablero en dos
  (paquetes y usuarios), el archivo nuevo y su prueba cuentan en los 25 y lo declara.
- **Mínimos:**
  1. **Tablero** de paquetes (`/admin/paquetes`) y de usuarios (`/admin/usuarios`), dentro de `AppShell`. El de paquetes hace lo
     que hoy hace; el de usuarios, lo del mínimo 2. La lupa de cada columna se va. Un fallo al cargar es un estado de error con
     reintento, no columnas vacías; el resultado de una acción, también cuando la API responde un error (activar puede dar 400),
     se pinta en la página. *Teléfono:* columnas que se deslizan de lado. *Escritorio:* las cuatro a la vez. **En las tarjetas,
     ningún nombre de usuario, correo ni nombre de paquete se corta sin señal:** o cabe entero o lleva puntos suspensivos. Hoy
     el nombre del usuario es un `SelectableText` con `maxLines: 1` (`admin_kanban_screen.dart:631-633`) y el del paquete, uno
     con `maxLines: 2` (`:581-585`): los dos cortan sin ellos.
  2. **El tablero de usuarios adopta entero el contrato de BE-97** (segunda adenda, punto 7; "Contrato de la API"):
     - **Por páginas, con "Ver más".** `UserService.fetchUsers` y `fetchDeletedUsers` reciben `search`, `limit` y `offset` y
       arman la consulta; el tablero envía siempre `limit` (20, constante con nombre) y `offset`. "Ver más" (`AppButton.secondary`
       o `AppButton.text`: el naranja es de "Crear usuario") se ofrece solo si la última página llegó llena, y se deshabilita
       mientras dura su petición. Si la página siguiente llega vacía, se retira. Si falla, lo cargado se queda y el error se
       pinta junto al botón (`AppNotice`), que sirve para reintentar.
     - **Dos listados, tres columnas.** "Eliminados" sale de `GET /usuarios/admin/eliminados`, con su "Ver más". "Por activar"
       y "Activos" salen de una sola lista (`GET /usuarios/`), repartida por `is_active`: **tienen un solo "Ver más" para las
       dos,** porque la página siguiente trae cuentas de cualquiera de ellas, o de una sola. Dónde se pinta lo resuelve el
       ejecutor, de modo que se entienda que alimenta a las dos, también en teléfono.
     - **Ningún número pasa por total.** La API no lo trae: mientras un listado tenga páginas por pedir, el número de sus
       columnas no se pinta, o dice que es lo cargado.
     - **Búsqueda por nombre o correo, contra la API.** Un campo (`AppTextField`; no admite más de 150 caracteres) sobre el
       tablero. Al escribir, tras una pausa corta (constante con nombre), se vuelven a pedir los dos listados con `search` y
       `offset` 0, y sustituyen lo cargado. Un texto en blanco no envía `search`. `role` no se envía. Una respuesta de una
       búsqueda anterior que llega tarde no pisa la más nueva.
     - **Estados:** cargando; sin cuentas; sin resultados para lo buscado, con la forma de quitar la búsqueda; error con
       reintento; y con datos. Ningún texto afirma cuántas cuentas hay ni que no haya ninguna en el sistema: a un
       administrador la API no le da administradores, superadministradores ni su propia cuenta.
     - **Tras una acción correcta,** el tablero vuelve a pedir la primera página de los dos listados, con la búsqueda puesta.
     - *Teléfono:* el campo a todo el ancho, sobre las columnas que se deslizan. *Escritorio:* sobre las cuatro columnas,
       dentro de 1120 px.
  3. **Formulario de usuario** (`/admin/usuarios/nuevo` y `/admin/usuarios/editar`, como el de paquete: el usuario viaja en
     `extra`): lo que hoy hace (ADR-0003), dentro de `AppShell`, con sus errores junto al formulario.
  4. **Auditoría** (`/admin/auditoria`): lo que hoy hace, con sus cuatro estados; el fallo al cargar es un estado con reintento.
     **Las seis acciones de la API salen en español:** `auditActionLabel` gana `ACTIVATE` ("Activación") y `DEACTIVATE`
     ("Desactivación"), que hoy salen en inglés y en mayúsculas (`lib/utils/labels.dart:17-23`); los dos rótulos los confirmó
     David (segunda adenda, punto 8.2). Quién hizo la acción se muestra como llega (`performed_by`: su cédula, o el actor del
     sistema): el nombre lo tiene que dar el backend (Residual 9).
  5. Ya no queda ninguna llamada a `UIHelpers.showSnackBar`, a `MaterialPageRoute(` ni a `Navigator.push` en `lib/`: el tablero abre
     sus formularios con `context.push<bool>` (espera el resultado para recargar, como hoy; ellos cierran con `context.pop(true)`),
     y la auditoría y la portada, con `context.go`. Se borran las dos barras inferiores y `ui_helpers.dart`.
- **Límites:** los textos que hoy se pueden seleccionar siguen siéndolo (FE-08). El mensaje que se muestra tras una acción es el
  de hoy (FE-19 no entra). Las `Key` de las columnas y de los campos que usan las pruebas 5, 6 y 7 se conservan. El tablero de
  paquetes no pagina ni busca (FE-10). En `UserService`, `fetchUsers` y `fetchDeletedUsers` conservan su nombre y cada uno su
  llamada a `_apiClient.get` (la "Verificación final" cuenta 29), y la consulta se arma con `Uri(queryParameters:)`, como en
  `ReservationService` (fase C): solo viaja lo que se le pasa, y codificado. El reparto por `is_active` lo hace el ViewModel,
  que no recibe un `BuildContext`; sus pruebas no esperan tiempo real, esté donde esté la pausa de la búsqueda. Las cuentas se
  pintan en el orden en que llegan.
- **Pruebas:**
  - `AdminKanbanViewModel`, paquetes: cargar falla (estado de error, y el reintento carga); una acción falla (su mensaje, y las
    columnas intactas); una acción correcta recarga.
  - `AdminKanbanViewModel`, usuarios (BE-97):
    - la primera carga pide los dos listados con `limit` 20 y `offset` 0, sin `search`; una página con cuentas activas y sin
      activar las reparte por `is_active`; lista vacía;
    - una página de 20 ofrece más, y "Ver más" pide `offset` 20 de ese listado, no del otro, y lo añade a lo cargado; una
      página corta no ofrece más; una página siguiente vacía retira "Ver más" y conserva lo cargado; si "Ver más" falla, lo
      cargado se queda y el error queda expuesto; una segunda pulsación mientras dura no pide otra vez;
    - buscar pasa `search` a los dos listados con `offset` 0 y sustituye lo cargado; un texto en blanco no pasa `search`; sin
      resultados, el estado es el de la búsqueda y no el de un tablero sin cuentas; una respuesta de una búsqueda anterior que
      llega después no pisa la más nueva;
    - cargar falla (estado de error, y el reintento carga con la búsqueda puesta); una acción falla (su mensaje, y las columnas
      intactas); una acción correcta vuelve a pedir la primera página con la búsqueda puesta.
  - `AuditViewModel`: cargar falla (error); lista vacía; "cargar más" falla y conserva lo cargado.
  - `auditActionLabel` (`test/labels_test.dart`): las seis acciones de la API dan su rótulo, y un valor que no conoce se devuelve
    tal cual.
  - `ui_render_test.dart`, pruebas 5, 6 y 7: se adaptan; la 5 y la 6 distinguen un tablero cargado de uno que carga. Los dobles
    se regeneran (`dart run build_runner build`).
- **Parada visual:** no; aquí termina el plan y se hace la revisión final.
- **Criterio de aceptación:** `grep -rn 'showSnackBar' lib`, `grep -rn 'en construcción' lib`, `grep -rnE
  'AdminBottomNavBar|AppNavBar\b' lib test` y `grep -rnE 'MaterialPageRoute\(|Navigator\.push' lib`, 0 líneas; `grep -cE
  "'(CREATE|UPDATE|SOFT_DELETE|RECOVER|ACTIVATE|DEACTIVATE)' =>" lib/utils/labels.dart` da 6; `grep -oE
  "['\"](search|limit|offset)['\"]" lib/services/user_service.dart | tr -d "'\"" | sort -u | wc -l` da 3; `grep -c
  'queryParameters' lib/services/user_service.dart` da 1 o más; `grep -cE "['\"]role['\"]" lib/services/user_service.dart` da 1 o
  más (enmienda 1 de "Enmiendas aprobadas"; antes de aprobarse, 0); `grep -rn "_apiClient\." lib/services | wc -l` da 29; la comprobación de interfaz da
  0; la "Verificación final" da sus números; compuerta en PASS. El handoff dice cómo quedó cada texto de las tarjetas (el
  nombre y el correo del usuario y el nombre del paquete: entero o con puntos suspensivos), dónde quedó el "Ver más" de las dos
  columnas vivas y qué dice el número de una columna.
- **Fuera de alcance de esta fase:** la búsqueda de paquetes (FE-10); el filtro por rol y dejar de ofrecer "Crear usuario" a
  quien no puede crear (sin confirmar: puntos 6 y 7 de "Lo que David confirma al aprobar"); decir cuántas cuentas hay (la API
  no trae el total); el orden del JSON (FE-15), el `message` de la API tras una acción (FE-19) y los filtros de la auditoría
  sin codificar (FE-27).
- **Commit:**
  ```text
  feat(admin): rebuild the board, the user form and the audit log

  - The board and the audit log painted a failed load as an empty list plus
    a floating notice; they now have an error state with a retry.
  - The users board asks for accounts 20 at a time, with "Ver más", and
    searches by name or e-mail against the API. The API now pages both
    account listings: asking without parameters would show 20 accounts and
    hide the rest. "Por activar" and "Activos" are split from one list,
    and no number is shown as a total, because the API sends none.
  - The search button of each column only announced that it did not exist
    and is gone; searching packages stays in FE-10.
  - On a card, a user's name and e-mail and a package's name are shown
    whole or end in an ellipsis instead of being cut without a sign.
  - The user form keeps what it did and shows its errors next to the form.
  - With no floating notice left, UIHelpers and the bottom bars go away.
  ```

## Verificación final
Base: `5eaae73`. Tras la fase L. Los números cuentan el texto que este plan dicta (las cadenas de la fase B, "Estamos confirmando
tu pago", "Mostrar todas las fotos", el aviso de la sesión terminada, y los cuatro textos de la portada y de la franja y
los cinco datos del pie de la fase F2; la frase de la portada de la fase E2 se va con F2); ningún comentario dictado
contiene un patrón que deba dar 0. De la fase F4 cuentan "Ecotur", "Atención", "Más información" y la
frase del diálogo, que no escribe el correo: lo lee de la constante del pie.
```bash
dart tool/check.dart                       # COMPUERTA: PASS, código 0, 0 issues; las 44 de la línea base y las de este plan
D="lib/screens lib/widgets"
# (1) entrada pública
git ls-files lib/screens/splash_screen.dart | wc -l                                      # 0
grep -rn 'SplashScreen' lib test | wc -l                                                 # 0
grep -c 'flutter-first-frame' web/index.html                                             # 1
# (2) y (10) navegación y nada muerto
grep -rnE 'CustomBottomNavBar|AdminBottomNavBar|AppNavBar\b' lib test | grep -v '\.mocks\.dart' | wc -l   # 0
grep -rnE 'Mapa|map_outlined' lib test | wc -l                                           # 0
grep -rnE "en construcción|Opciones adicionales|'Ajustes'|V 0\.2\.0" lib | wc -l          # 0
grep -rn 'Future.delayed' lib/view_models | wc -l                                        # 0
grep -rl 'asoprado_logo' lib                                                             # solo archivos de lib/widgets/common/
# (4) datos reales
grep -rnE 'max_capacity|maxCapacity' lib test | wc -l                                    # 0
grep -rnE 'party_size|availability_mode|availability_windows|min_lead_days' lib | wc -l  # 4 o más
grep -rnE 'toStringAsFixed|isAvailable' $D | wc -l                                       # 0
# (5) fotos
grep -rn 'Mostrar todas las fotos' lib | wc -l                                           # 1 o más
# (6) a (9) rutas consumidas: cada línea, 1 o más
for r in 'disponibilidad' '/reservas/' '/pagos' 'reservas/mias' 'por-estado' 'reenviar-verificacion'; do grep -rn -- "$r" lib/services | wc -l; done
grep -rn "_apiClient\." lib/services | wc -l                                             # 29 (las 22 de hoy y las 7 nuevas)
grep -rn 'Estamos confirmando tu pago' lib | wc -l                                       # 1 o más
grep -rl 'package:url_launcher' lib                                                      # solo lib/services/url_opener_service.dart
grep -cE 'url_launcher|intl:|flutter_localizations' pubspec.yaml                         # 1
grep -cE '^  go_router:' pubspec.yaml                                                    # 1
grep -A8 '^  go_router:' pubspec.lock | grep -c 'version: "17\.'                          # 1 (una 18 pide Dart 3.12)
# (8) cuenta y errores junto a su formulario
grep -rnE 'Usuario del sistema|Verificación de seguridad' lib | wc -l                    # 0
grep -rn 'showSnackBar' lib | wc -l                                                      # 0
grep -rnE "'(Unexpected|Please)[^']*'" lib | wc -l ; grep -rn 'Verifique su internet' lib | wc -l   # 0 y 0
grep -rn 'Revisa tu conexión' lib | wc -l                                                # 0
# (11) sistema de diseño
grep -rnE 'Color\(0x|fontSize:|fontFamily:|BorderRadius\.circular\(|Radius\.circular\(' $D | wc -l   # 0
grep -rnE '\bColors\.' $D | grep -v 'Colors\.transparent' | wc -l                        # 0
grep -rnoE 'Icons\.[a-z_0-9]+' lib | grep -v '_outlined' | wc -l                         # 0
grep -rl 'AppErrorState' lib/screens lib/widgets    # la alcanzan: portada, detalle, mis reservas, perfil, panel, listado, tablero y auditoría
# (12) sesión, direcciones y pruebas
grep -rnE '\bSessionService\(\)' lib | wc -l                                             # 1
grep -rl 'SharedPreferences' lib                                                         # solo lib/services/session_service.dart
grep -rnE 'MaterialPageRoute\(|Navigator\.push|onGenerateRoute|usePathUrlStrategy' lib | wc -l   # 0
grep -rl 'GoRouter(' lib                                                                 # solo lib/app_router.dart
grep -rnE 'import .*(screens|widgets)/|BuildContext|Navigator\.|go_router' lib/view_models | wc -l   # 0
grep -rl 'package:go_router' lib/services lib/models lib/abstractions lib/utils lib/theme | wc -l    # 0
grep -c 'SessionService.shared' test/booking_flow_test.dart test/auth_flow_test.dart     # 0 en los dos
grep -rnE 'package:http/|abstractions/' lib/screens lib/widgets lib/view_models | wc -l  # 0
grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l                               # 38 o más (las 19 que deja F, las 7 de la fase F2, las 8 de la fase F3 y las 4 del criterio 12)
grep -rn 'prado_splash' lib pubspec.yaml | wc -l                                         # 0
# segunda adenda: la auditoría y la lista de fotos
grep -cE "'(CREATE|UPDATE|SOFT_DELETE|RECOVER|ACTIVATE|DEACTIVATE)' =>" lib/utils/labels.dart   # 6
grep -c '_imageListMaxHeight' lib/screens/admin_create_package_screen.dart               # 0
# segunda adenda, punto 7: BE-97 en el tablero de usuarios
grep -oE "['\"](search|limit|offset)['\"]" lib/services/user_service.dart | tr -d "'\"" | sort -u | wc -l   # 3
grep -c 'queryParameters' lib/services/user_service.dart                                 # 1 o más
grep -cE "['\"]role['\"]" lib/services/user_service.dart                                  # 1 o más (enmienda 1 de "Enmiendas aprobadas"; antes, 0)
# segunda adenda, punto 11: el retoque de la portada y del catálogo (fase E2) y los datos del detalle (fase F)
grep -rn 'photoScrim' lib | wc -l ; grep -rn 'login_outlined' lib | wc -l                # 0 y 0
grep -c 'Conoce los paquetes turísticos de ASOPRADO y elige tu experiencia\.' lib/screens/catalog_screen.dart   # 0 (tras E2 daba 1; la fase F2 quita la frase)
grep -rn 'reúne los paquetes' lib | wc -l                                                # 0
grep -cE 'FLUTTER_TEST|Platform\.environment|Timer\(|Future\.delayed\(' lib/widgets/common/app_skeleton.dart   # 0
grep -rn 'minLeadDays' lib/screens/details_screen.dart lib/view_models/details_viewmodel.dart lib/widgets/catalog lib/utils/labels.dart | wc -l   # 1 o más
# segunda adenda, punto 12: el retoque tras la parada de F (fases F2 y F3) y los dos mínimos que gana la fase G
git ls-files assets/images/portada-01.jpg | wc -l ; grep -rn 'portada-01' lib pubspec.yaml | wc -l   # 0 y 0
grep -c 'portada-02' pubspec.yaml                                                        # 2
grep -rn 'coverVeil' lib | wc -l                                                         # 0
grep -rnE 'te.u00A0espera|Ver experiencias' lib | wc -l                                  # 0
for t in 'VIVE TU TERRITORIO' 'CONOCE TU PAÍS' 'DISFRUTA NUEVAS EXPERIENCIAS' 'QUE ASOPRADO TIENE PARA TI'; do grep -rn -- "$t" lib | wc -l; done   # cada línea, 1 o más
grep -rn 'PARA TÍ' lib | wc -l                                                           # 0
for t in 'Km 1 vía Prado - Purificación' 'asoprado2008@yahoo.es' '318 390 25 25' '318 415 20 37' '7:00 am - 12:30 pm y 2:00 pm - 6:00 pm' 'atencionalciudadanoasoprado@gmail.com'; do grep -c -- "$t" lib/widgets/common/app_footer.dart; done   # cada línea, 1 o más (los dos celulares, por separado: desde G cada uno es un enlace)
grep -c 'Ecotur ASOPRADO' lib/widgets/common/app_logo.dart                               # 1 o más
grep -c "'Ecotur ASOPRADO'" lib/widgets/common/app_footer.dart                           # 0
grep -c '_photoCountLabel' lib/screens/photo_gallery_screen.dart                         # 0
grep -c 'AppBackButton' lib/screens/details_screen.dart lib/screens/photo_gallery_screen.dart   # 1 o más en los dos
grep -rn 'Incluye:' lib | wc -l                                                          # 1 o más
grep -rnE 'FLUTTER_TEST|Platform\.environment|TickerMode\.of' lib | wc -l                # 0
grep -c 'packagePhoto(' lib/app_router.dart                                              # 1 o más
grep -rnE 'showDialog|Dialog\.fullscreen' lib/screens/photo_viewer_screen.dart lib/widgets/catalog/photo_viewer.dart | wc -l   # 0
grep -rn "Key('viewer_no_photo')" lib | wc -l ; grep -rn "Key('details_includes')" lib | wc -l   # 1 o más y 1 o más
git ls-files test/photo_strip_test.dart test/photo_viewer_test.dart test/catalog_service_test.dart test/package_addresses_test.dart | wc -l   # 4
grep -c 'mailto:' lib/view_models/shell_viewmodel.dart ; grep -c 'tel:' lib/view_models/shell_viewmodel.dart   # 1 o más y 1 o más
# segunda adenda, punto 12 G: el retoque del marco (fase F4) y lo que ganan con él las fases G y H
grep -cE "['\"]Ecotur['\"]" lib/widgets/common/app_logo.dart                             # 1 o más
grep -rn 'brandCompact' lib | wc -l                                                      # 0
git ls-files assets/images | wc -l                                                       # 3 (el logo y las dos fotos de portada: F4 no añade ninguna imagen y H quita el collage)
grep -c '_logoHeightCompact = 32' lib/widgets/common/app_top_bar.dart                    # 0
grep -cE "['\"](Dirección|Correo electrónico|Celular|Horario de atención)['\"]" lib/widgets/common/app_footer.dart   # 0
grep -cE "['\"]Atención['\"]" lib/widgets/common/app_footer.dart ; grep -c 'Quejas y reclamos' lib/widgets/common/app_footer.dart   # 1 o más y 1 o más
grep -rn 'SelectionArea' lib | wc -l                                                     # 0
grep -c 'Más información' lib/screens/details_screen.dart                                # 1 o más
grep -rn 'Quieres saber más' lib | wc -l ; grep -rn 'te responderemos' lib | wc -l       # 1 o más y 1 o más
grep -rn 'asoprado2008@yahoo.es' lib | wc -l                                             # 1 (escrito una vez: el pie y el diálogo leen la misma constante)
git ls-files lib/widgets/common/app_link.dart | wc -l ; grep -rn '_InlineLink' lib | wc -l   # 1 y 0
grep -rn '_BrandPhoto' lib | wc -l ; grep -rn 'ECOTUR' lib | wc -l                       # 0 y 0
grep -rl 'asoprado_logo' lib                                                             # solo lib/widgets/common/app_logo.dart
grep -rn "Key('login_close')" lib | wc -l                                                # 1 o más
# lo que no se toca
grep -c '^version: 0.2.0+1' pubspec.yaml                                                 # 1
git diff --stat 5eaae73 HEAD -- tool .azure-pipelines android web/manifest.json AGENTS.md CLAUDE.md .claude   # sin salida
git diff 5eaae73 HEAD -- lib/widgets/auth | grep -cE '^[+-].*Acepto la política de privacidad'   # 0 (la cadena no cambia)
```
**A mano, el criterio (9):** crear un paquete en "Siempre" y otro en "En fechas", y editar uno, contra `develop`: ninguno
responde 422. Y el tablero de usuarios, por páginas y con búsqueda, cuando la API de `develop` sirva BE-97 (fila "Tablero de
usuarios" de la revisión visual).

## Revisión visual
Con el cliente y el backend locales, en Chrome, a **375 px** y a **1280 px** (paquetes de la demostración, ids 83 a 88; los de
prueba anteriores, con una foto o ninguna). En todas: ningún desborde, nada pasa de 1120 px, un solo botón naranja, ningún texto
cortado, ningún control que no lleve a algo, y que todo se vea de la misma aplicación.

**Parada tras E** (lo demás sigue viejo: no lo juzgues)

| Qué | A 375 px | A 1280 px | Estados |
|---|---|---|---|
| Pantalla de carga | — | Recarga sin caché: fondo, icono e indicador en lugar de la página en blanco | Se retira sola |
| Marco | Navegación sin "Mapa", toques de 48 px | Barra arriba: logotipo en su placa, "Experiencias" y la cuenta; sin barra inferior ni tres rayas | Sin sesión y con sesión de turista y de administrador |
| Portada | Se entiende qué es y se llega a los paquetes | Foto a sangre con el texto legible | — |
| Catálogo | Una tarjeta por fila; el nombre entero | Varias por fila | Carga; con la API apagada, error y reintento; una categoría; "Próximamente" solo sin fechas; paquete sin foto |
| Dirección | — | Recargar en `/` se queda en la portada; `#/no-existe` abre la portada | — |

**Parada tras E2** (la portada y el catálogo, otra vez; lo demás sigue como en la parada de E)

| Qué | A 375 px | A 1280 px | Estados |
|---|---|---|---|
| Portada | El título y la frase nueva ("Conoce los paquetes turísticos de ASOPRADO y elige tu experiencia.") se leen sobre la foto; la foto se ve y ya no está oscurecida entera; debajo asoma el catálogo | Foto de borde a borde, con el velo solo detrás del texto y el resto de la foto limpia; el texto se lee | También en una ventana baja (375 × 667), donde el título sube más por la foto |
| Catálogo | Una tarjeta por fila; el nombre entero; el primero, como lo declare el handoff | El primer paquete, ancho, con la foto grande y hasta dos renglones de su descripción; los demás, de a dos por fila, con la foto más alta que antes y un renglón de descripción; nada pasa de 1120 px | Con datos (ids 83 a 88); una categoría elegida (el ancho es el primero de esa); una categoría con un solo paquete; una descripción larga termina en puntos suspensivos, y es el único texto cortado; "Próximamente" solo sin fechas |
| Marcador de carga | Con la forma de la composición nueva; un brillo lo recorre | Lo mismo: uno ancho y filas de a dos | Red lenta en DevTools; si la carga se alarga, el brillo se detiene y el bloque se queda; con "reducir movimiento" activado en el sistema, quieto desde el principio |
| Sin foto | Un paquete sin fotos (los de prueba anteriores) tiene su propio aspecto: se distingue del marcador de carga, no se mueve y no lleva icono de imagen rota | Lo mismo | Una foto que no descarga (con la red cortada después de cargar el catálogo) pinta ese mismo aspecto |
| Cuenta | Sin sesión, el icono de persona, que lleva al inicio de sesión; con sesión, el mismo icono abre el menú | Sin cambios: el botón "Iniciar sesión" y "Mi cuenta" | Sin sesión y con sesión de turista |

**Parada tras F**

| Qué | A 375 px | A 1280 px | Estados |
|---|---|---|---|
| Detalle | Carrusel con contador; barra inferior con precio y botón | Mosaico de cinco; tarjeta de reserva fija al lado | Cinco fotos, de una a cuatro y ninguna; descripción larga; la franja de datos (precio, personas, categoría y días de antelación); una descripción con saltos de línea se lee en párrafos |
| Todas las fotos | Se recorren y se vuelve | Igual | — |
| Fechas | El calendario cabe y se toca bien | En la tarjeta | Carga; error; "Próximamente"; un día elegido habilita "Reservar" (que aún no hace nada) |
| Dirección | — | Recargar en `#/paquetes/83` vuelve al mismo paquete; `#/paquetes/999999` dice que no está; "atrás" y "adelante" del navegador van y vuelven entre la portada y el paquete | — |

**Parada tras F3** (la portada y el marco, que hizo F2, y el detalle, las fotos y el visor, que hizo F3; F2 no tuvo
parada). **Antes de mirar:** reinicia el cliente local y carga en tu backend local los textos nuevos de los seis paquetes
(`actualizar_textos.py`, fuera del repositorio): sin el párrafo `Incluye:`, ningún paquete enseña "Qué incluye". La
portada mírala además en tu monitor de 2560 px.
**Hecha el 28 dic** (segunda adenda, punto 12 G): David dio por buenos la portada con el velo al 54 %, la franja, la
flecha de volver, la página de fotos, el visor y "qué incluye"; la placa del logo y el pie los rehace la fase F4
(tabla siguiente). Las celdas "Pie" y "Dirección del visor" se corrigieron en la sexta revisión, con las Enmiendas 8
y 7.

| Qué | A 375 px | A 1280 px | Estados |
|---|---|---|---|
| Portada | La foto ocupa el 84 % del alto y se ve nítida; "VIVE TU TERRITORIO" y "CONOCE TU PAÍS", centrados y enteros, sin partir una palabra. **Si la foto apaisada se ve mal en el teléfono, dilo:** la sesión hace una vertical | Foto de borde a borde, nítida también a 2560 px; velo negro parejo; los dos textos centrados a lo ancho y a lo alto; ningún botón | Al abrir, el texto sube y se aclara, una vez; al volver de un paquete no se repite. **¿El velo al 54 % o al 40 %?** (el handoff de F2 trae el contraste con los dos) |
| Franja de fotos | Bajo la portada; las letras caben; se pasa con el dedo; el control de pausa se toca bien | 400 px de alto; cambia sola cada 5 s deslizándose a la izquierda, con su texto; se detiene con el puntero encima | Con los seis paquetes, y tras la última vuelve la primera; el control la pausa y la reanuda; con la red lenta, un bloque de carga en su sitio; con la API apagada no aparece; al volver de un paquete sigue donde iba. **¿Se lee el texto sobre las fotos más claras?** |
| Primera vista | La portada | A 1280 × 800, la portada y el borde de la franja; el primer paquete queda a pantalla y media (lo aceptaste) | "Experiencias", en la barra, baja al catálogo |
| Placa del logo | El logo y "Ecotur ASOPRADO" dentro de la placa blanca; "Experiencias" entera y la cuenta, sin desbordes | Lo mismo, en la barra y en el pie | Sin sesión y con sesión |
| Pie | Centrado, en una columna: la placa, la frase y los cinco datos, sin cortar un correo | Centrado | Los cinco datos, letra a letra; **ya no se pueden seleccionar ni copiar** (Enmienda 8) y todavía no son enlaces (lo serán en G): mantener el dedo sobre un correo, o arrastrar el ratón sobre él, no selecciona nada; el mismo pie en la portada, en el detalle y en las fotos |
| Volver | La flecha, arriba a la izquierda, se lee sobre la foto del carrusel | Arriba a la izquierda | Del detalle, a la portada (**mira si conserva la categoría elegida y por dónde ibas: nadie lo ha visto en un navegador**); de las fotos, al paquete, con el día elegido puesto; también mientras carga, con error y con un paquete que no está |
| Página de fotos | Sin "5 fotos"; una sola forma de volver arriba; cada foto se puede pulsar | Lo mismo | Con cinco fotos y con una |
| Visor | La foto, ajustada al ancho, sobre negro, sin barra ni pie; se pasa con el dedo; "Cerrar" y el contador, arriba | La foto, ajustada a la ventana y sin recortar; una flecha a cada lado; "2 / 5" arriba; "Cerrar", arriba a la izquierda | Abrirlo por la tercera foto; las teclas de flecha y Escape; en la primera no hay anterior y en la última no hay siguiente; al cambiar el tamaño de la ventana la foto se reajusta; con una sola foto, ni flechas ni contador; "Cerrar" deja la página de fotos como estaba |
| Dirección del visor | — | Con la foto 3 abierta, la barra dice `#/paquetes/83/fotos/3`, y cambia al pasar de foto. **Recargar vuelve a abrir el visor en esa misma foto** (mientras llega el catálogo, su estado de carga). `#/paquetes/83/fotos/99` dice que esa foto no existe y lleva a la página de fotos; `#/paquetes/83/fotos/abc` abre la portada | **Tras pasar tres fotos, "atrás" del navegador sale del visor de una vez,** a la página de fotos (Enmienda 7; ADR-0008). "Adelante" lo vuelve a abrir. Con la API apagada, recargar en el visor: el error y su reintento. **Nadie lo probó en un navegador** |
| Qué incluye | El bloque "Qué incluye", bajo la franja de datos y antes de "Sobre esta experiencia", con sus etiquetas, todas a la vista y sin cortar | Lo mismo; **mira dónde queda la tarjeta de reserva** (el handoff de F3 dice en qué píxel empieza) | Los seis de la demostración; un paquete sin ese párrafo no enseña el bloque; "Sobre esta experiencia" ya no repite el párrafo; la última etiqueta no lleva punto. **Si no te gusta cómo se ve, dilo:** la otra forma son etiquetas fijas en el código |
| Peticiones | — | Con las herramientas del navegador abiertas en "Red" y el filtro `servicios`: recargar en `#/paquetes/83`, en `#/paquetes/83/fotos` y en `#/paquetes/83/fotos/2` deja, cada vez, **una sola petición de `servicios/` y una sola de `servicios/83/disponibilidad`** (más una de disponibilidad por cada uno de los otros paquetes, de la portada) | Desde una tarjeta de la portada no sale ninguna del catálogo (sí la disponibilidad de ese paquete, una); "Reintentar" sí vuelve a pedir; "adelante" del navegador hacia una página ya cerrada pide el catálogo una vez (propuesta (o)) |

**Parada tras F4** (el logo, la barra, el pie, la separación y "Más información"). **Antes de mirar:** reinicia el
cliente local; los seis paquetes de la demostración tienen que seguir con su párrafo `Incluye:`. Además de a 375 y a
1280 px, mira la barra y el pie en tu monitor de 2560 px. **Las medidas del logo vienen de una maqueta:** si la
palabra no cae donde la viste en ella, dilo.

| Qué | A 375 px | A 1280 px | Estados |
|---|---|---|---|
| Logo | Una sola pieza en la placa blanca de la barra: el logo de ASOPRADO entero y "Ecotur" dentro, en verde, sobre "SOPRADO", acabando donde acaba "ASOPRADO". Ya no hay "Ecotur ASOPRADO" debajo. **¿Se lee "Ecotur"?** | Lo mismo; ya no hay palabras a su derecha | En la barra y en el pie; sin sesión y con sesión; con la letra del sistema agrandada, la palabra no crece ni se sale del logo. **¿Cae la palabra como en la maqueta (la forma A)?** |
| Barra | Más alta que antes (88 px; eran 64), con el logo a 64 px; "Experiencias" entera y el icono de la cuenta, sin desbordes | Como estaba (88 px) | A 360 px, "Experiencias" entera; a 320 px sale cortada ("Exper…"), como antes. **¿Te vale ese alto en el teléfono, o quieres otro?** (punto 23) |
| Pie | Apilado y en el mismo orden: la placa con el logo; los dos celulares en un renglón, la dirección y el correo, sin rótulos; "Atención" con el horario y "Quejas y reclamos" con su correo; la frase, pequeña. Ningún correo cortado | De izquierda a derecha: la placa; el contacto sin rótulos; "Atención" y "Quejas y reclamos"; debajo, pequeña y centrada, la frase. Dentro de 1120 px, también a 2560 px | Los cinco datos, letra a letra; no se seleccionan ni son enlaces (lo serán en G); el mismo pie en la portada, en el detalle y en las fotos. **Con la letra del sistema al doble no se corta por abajo** (antes se salía 42 px a 1280 px) |
| Separación | Entre la portada y la franja, una banda de 48 px del color de la página | Lo mismo. **A 1280 × 800 la franja ya no asoma en la primera vista:** asoman 40 px de la banda | Con la red lenta, la banda está también sobre el bloque de carga de la franja; con la API apagada no hay franja ni banda, y el catálogo empieza donde antes. **¿48 px, o pruebas otro número?** |
| Más información | En "Qué incluye", tras la última etiqueta, un enlace subrayado "Más información"; si no cabe en el renglón, pasa al siguiente; se toca bien | Lo mismo, a la derecha de la última etiqueta | Abre un diálogo titulado "Más información", con "¿Quieres saber más sobre este paquete? Escríbenos a asoprado2008@yahoo.es y te responderemos." y el botón "Cerrar"; se cierra también con Escape y pulsando fuera; el correo todavía no es un enlace (lo será en G); un paquete sin "Qué incluye" no tiene enlace |
| Lo demás | La portada, la franja, el catálogo, el detalle y el registro (su casilla de datos, con el enlace de su frase) se ven como antes | Lo mismo | — |

**Al terminar, tras L**

| Pantalla | Qué mirar, a los dos anchos | Estados |
|---|---|---|
| Inicio de sesión y registro | Un diálogo solo, sobre la página, con el logo de una pieza y sin foto; se cierra con la equis, con Escape y pulsando fuera, y deja a la persona donde estaba; el registro conserva lo suyo | Contraseña equivocada: el error junto al formulario; una cuenta sin verificar ve el mensaje de la API (403) y el camino para pedir otro correo; "Reservar" sin sesión lleva a la confirmación tras entrar |
| Verificación | El mensaje es el de la API | Enlace usado dos veces; enlace caducado (400) y pedir otro; el mensaje del reenvío; tras verificar, la dirección ya no lleva el token |
| Confirmar y pagar | Resumen y un solo camino, en dos toques: confirmar y abrir la página de pago | Fecha ya tomada (409); tras confirmar, sin otro toque, se ven el importe, la hora límite y un solo botón, y el backend no deja nada de más (lo que David quería comprobar al conectar); el botón abre Wompi en otra pestaña; "Estamos confirmando tu pago"; tras pagar, "Confirmada" |
| Calendario en un teléfono estrecho (fase G) | A 360 px de ancho, y a 336, cada día del calendario del detalle mide 48 px y se toca bien. A 375 px y en escritorio, sin cambios | A 320 px los días miden menos de 48 px, de borde a borde (lo declara el handoff de G; punto 19 de "Lo que David confirma al aprobar") |
| Pie: enlaces (fase G) | Las dos direcciones de correo y los dos celulares son enlaces y se distinguen de un texto; la dirección y el horario siguen siendo texto. Los cinco datos dicen lo mismo, letra a letra. En el diálogo "Más información" del detalle, el correo también es un enlace | Un correo abre el programa de correo con esa dirección; un celular, en el teléfono, abre el marcador con ese número; en el navegador no queda una pestaña vacía; el mismo pie en todas las páginas del marco |
| Mis reservas | Los cuatro grupos | Vacío; una pendiente con "Pagar" y su hora límite; una vencida |
| Perfil | Los datos de la cuenta | Editar el teléfono; cambiar el correo cierra la sesión y lo dice; eliminar pide confirmación |
| Sesión terminada | Con un token caducado, cualquier acción lleva a la portada con el aviso | — |
| Contraseña | El aviso de siempre, dentro del marco | — |
| Panel | Las cuatro cuentas y los accesos | Carga; error |
| Listado de reservas | Los filtros; "cuenta en la papelera" | Sin resultados; cada filtro solo y varios juntos |
| Tablero de paquetes | Las cuatro columnas en escritorio; sin lupa | Error al cargar; una acción y su resultado en la página; un nombre de paquete largo, entero o con puntos suspensivos |
| Tablero de usuarios (con un backend que sirva BE-97) | Las cuatro columnas en escritorio; el campo de búsqueda; "Ver más"; ningún número que pase por total; sin lupa | Con más de 20 cuentas, "Ver más" trae las siguientes y se retira cuando no hay más; buscar por un trozo del nombre y por uno del correo, cambiando mayúsculas y acentos; una búsqueda sin resultados, y quitarla devuelve la lista; error al cargar y al pedir más; una acción y su resultado en la página, y el tablero vuelve a la primera página con la búsqueda puesta; con sesión de administrador no salen administradores ni la propia cuenta, y con superadministrador salen todas; un nombre y un correo largos, enteros o con puntos suspensivos |
| Formulario de paquete | "Siempre" y "En fechas"; las franjas | Guardar contra `develop` sin 422; editar y ver las reservas que quedaron fuera; con 10 fotos se ven las 10 |
| Formulario de usuario | Lo de hoy, con el error junto al formulario | Un administrador corriente ve el aviso de ADR-0003 |
| Auditoría | Filtros y "Ver cambios"; las seis acciones, en español | Carga; vacío; error |
| Direcciones | Recargar conserva la página; `#/mis-reservas` o una dirección de administración, sin sesión, abren la portada | — |

Además, las filas pendientes de FE-12 en `docs/revision-visual-pendiente.md` (4 a 8) quedan cubiertas por estas, sobre las
pantallas ya rehechas: se anotan allí.

## Residuales
1. **Límites de `go_router` que se aceptan** (ADR-0005): lo que se abre con `push` (el inicio de sesión, un formulario desde su
   tablero) no cambia la barra de direcciones; "atrás" en el navegador vuelve a la dirección del enlace de verificación, con su
   token ya usado; y la versión queda en la 17, porque la 18 pide Dart 3.12. Destino: fila nueva, baja, cuando se suba Flutter.
2. **El cliente no lee el vencimiento del token:** una sesión guardada y vencida se descubre en la primera petición, y la persona
   vuelve a la portada. Destino: fila nueva, baja.
3. **La pasarela no devuelve al turista a la aplicación** (sin `redirect-url`). Destino: el backend; ya es el cuarto texto de
   `docs/CONTEXT.md` §5.
4. **El formulario de paquete repite límites que la API ya valida** (nombre de 20 a 65, precio desde 40.000) y arranca en la
   categoría "metalmecanico" (`admin_create_package_viewmodel.dart:24`). Destino: fila nueva, baja.
5. **Sin un paquete de idiomas, lo que Material pinta por su cuenta sale en inglés** (el menú de copiar y pegar de un campo, por
   ejemplo). Destino: fila nueva, baja; pide `flutter_localizations`, que es del SDK.
6. **`web/manifest.json` conserva `background_color` `#FFFFFF`,** que era el fondo de la bienvenida. Destino: `(backlog FE-30)`,
   que ya toca lo instalable.
7. **`"data_consent": true` escrito fijo** al crear una cuenta de administrador. Destino: `(backlog FE-28)`, donde ya está.
8. **FE-10, FE-15, FE-19 y FE-27** siguen con su fila: sus pantallas se rehacen aquí sin resolverlas. De FE-10 entra la
   búsqueda de usuarios (fase L, con BE-97); la fila se queda con la de paquetes.
9. **El nombre de quien hizo una acción auditada no llega:** la API da `performed_by` (la cédula, o el actor del sistema), y un
   administrador corriente no puede resolverlo por su cuenta. Destino: el backend; es el texto del punto 3 de la segunda adenda,
   que lleva David. Mientras tanto se muestra la cédula.
10. **`AGENTS.md` §2 dice "navegación con `Navigator`".** Con el ADR-0005 aceptado, esa línea queda vieja. Destino: un PR de David
    (ningún agente edita `AGENTS.md`).
11. **El nombre de archivo de una foto se corta sin señal** en el formulario de paquete (`maxLines: 1`, con el nombre entero en
    un `Tooltip`, `admin_create_package_screen.dart:354-356`). No entra en el mínimo de las tarjetas del tablero (David, segunda
    adenda, punto 8.3). Destino: `(backlog FE-07)`, que quita ese nombre.
12. **La skill `design-system` queda vieja en lo que dice del marcador de carga.** El punto 11.3 de la segunda adenda recoge
    que la skill dice que el marcador no se mueve (cita su tabla de colores y su línea 55), y con la fase E2 se mueve. Leída el
    26 dic, no lo dice con esas palabras; lo que la fase E2 deja viejo en ella es: la línea 55 ("Una tarjeta sin foto cargada
    muestra su marcador de carga, no un icono de imagen rota": "sin foto" pasa a tener su propio aspecto); la regla 10 ("Una
    animación explica un cambio de estado o no existe"), que tiene que admitir el brillo; y la tabla de colores, que no lista
    lo que la fase añada al tema. Que el marcador está quieto "a propósito" lo dice hoy el comentario de
    `lib/widgets/common/app_skeleton.dart:8-11`, que la fase E2 reescribe. Destino: un PR de David (ningún agente edita
    `.claude/`).

13. **La skill `design-system` y la primera adenda quedan viejas con lo que David decidió en la parada de F** (punto 12 A).
    Leída el 28 dic: su línea 58 y su regla 9 no admiten mayúsculas sostenidas en una frase, y la portada y la franja
    llevan cuatro; su línea 54 pide "un velo de `forest` de abajo hacia arriba", y la portada y la franja llevan uno negro
    y parejo, que su tabla de colores no lista; su escala (líneas 43-46, regla 6) no tiene 60, 35 ni 17 px ni letras
    separadas; y su regla 10 ("una animación explica un cambio de estado o no existe") no admite la aparición de la
    portada ni la franja que cambia sola. La primera adenda descartaba además las "mayúsculas sostenidas con mucho espacio
    entre letras" (`verificacion.md:535-536`). David, al leer el retoque: "esta por encima de la skill mi criterio; si me
    gusta como se ve, se queda" (punto 12 D.5). Destino: un PR de David, con el Residual 12.
14. **"Qué incluye" es un marcador:** el cliente lee un dato de un párrafo de texto libre, y depende de que quien escribe
    el paquete siga esa forma. Destino: `(backlog FE-31)`, que ya tiene la fila, y el séptimo texto para el backend. **El
    ADR corto que lo recoge se escribe después de la parada de F3,** cuando David confirme que se queda con leerlo de la
    descripción (punto 12 D.3).
15. **La foto "móvil" de la portada es apaisada** (1600 × 1068 px) y la portada de un teléfono es más alta que ancha: con
    densidad 2 o más se estiraría, así que la fase F2 pinta ahí la de 3840 px (1,94 MB). Cuenta de la cuarta revisión: a
    375 × 667 px, 1,05 veces con densidad 2 y 1,57 con densidad 3. **David: no hay foto vertical por ahora** (punto 12
    D.3). Destino: la sesión Mentor, si en la parada de F3 se ve mal.
16. **El modelo toma como foto principal la primera de `images` y no lee `is_primary`**
    (`lib/models/tourist_service_model.dart:81-85` y `:115-117`). El contrato da ese campo; no se comprobó que la API
    ponga siempre la principal en primer lugar. La franja usa la misma que ya pinta la tarjeta. Destino: fila nueva, baja.
17. **`docs/CONTEXT.md` queda viejo en dos sitios.** Su §3 sigue diciendo que "el pie no lleva datos de contacto" (fila del
    26 dic, `docs/CONTEXT.md:128`), y lo mismo el punto 1.4 de la segunda adenda y el mínimo 1 de la fase E: el punto 12
    A.4 lo cambia. Y sus líneas 140 a 145 dicen que el retoque es una fase, F2, con parada tras ella: son dos, F2 y F3,
    y `/implementar-item` para tras F3. Destino: la sesión Mentor, al registrar la aprobación de F2 y F3.
18. **De lo que la auditoría de F dejó para la parada, lo que sigue sin decidir** (punto 19 de "Lo que David confirma al
    aprobar"): si `_PinnedInColumn` se queda o se quita; "$85.000" con "Para 4 personas" debajo; y la tabla de textos
    nuevos de `handoff-F.md`. El apartado D del punto 12 no los nombra. **Lo demás ya está decidido** (punto 12 D.3 y
    D.4): la semana del calendario desde el domingo y sin marcar hoy, y "Experiencias" en el detalle, se quedan como
    están; los días de menos de 48 px van a la fase G; y las peticiones repetidas se arreglan en F3. Destino: decisión
    de David; lo que diga que sí, a la fase que vuelva a tocar el detalle (G) o a una fila nueva.
19. **La tarjeta del catálogo pinta `description` tal cual** (`lib/widgets/catalog/tourist_card.dart:235-241`): en un
    paquete de descripción muy corta, el párrafo `Incluye:` puede asomar en sus renglones. Destino: decisión de David
    (punto 19); si entra, es de `(backlog FE-31)`.
20. **Compartir la petición en curso pide un ADR que nadie ha escrito** (propuesta (p) de la fase F3). `CatalogService`
    pasa a recordar una petición mientras dura, y la tabla de rutas crea un servicio para las páginas públicas: el punto
    11 del ADR-0005 dice que, sin `AppServices`, "cada pantalla usa su valor por defecto", y su consecuencia de las
    líneas 79-80 ("cada apertura directa de un paquete cuesta una petición del catálogo entero") solo es cierta desde
    F3. El redactor no lo escribió: este encargo solo le dejaba escribir en `docs/deuda/FE-29/`. Destino: la sesión
    Mentor o David, antes de ejecutar F3 o junto al ADR de "qué incluye"; el siguiente número libre es el 0007.
21. **"Atrás" y "adelante" del navegador hacia una página que ya se cerró vuelven a pedir el catálogo, una vez**
    (propuesta (o)): la página se monta de nuevo y el paquete que viajaba en `extra` no sobrevive al historial
    (`go_router` 17.5.0, `lib/src/match.dart:1012-1018`). Por el código, ya pasa hoy con la página de fotos; nadie lo
    vio en un navegador. Destino: se acepta, o fila
    nueva, baja (guardar el catálogo en memoria un tiempo, que pide decidir cuánto y qué pasa cuando un administrador
    cambia un paquete).
22. **Cada foto vista en el visor es una entrada del historial del navegador** (propuesta (m)). Destino: decisión de
    David en la aprobación o en la parada de F3; la otra forma (`Router.neglect`) está escrita en la fase.
23. **La fase G queda en el tope de archivos** con los dos mínimos del punto 12 D.3: 24 previstos y hasta 28, de 25.
    Lleva escrita su regla de parada (los enlaces del pie salen a un commit propio). Destino: decisión de David (punto
    19): dejarlo así o sacar los dos mínimos a una fase corta tras G.
24. **A 320 px de ancho los días del calendario no llegan a 48 px** ni cediendo todo el margen (45,7 px). Destino:
    decisión de David (punto 19); si no dice otra cosa, se acepta y se anota, como el corte de "Experiencias" a 320 px
    de la auditoría de E.
25. **Los celulares del pie no llevan prefijo de país** en su enlace `tel:` (David dio los diez dígitos). Desde un
    teléfono de fuera de Colombia no marcarían. Destino: David, si quiere `+57`; es un renglón del mínimo 8 de G.
26. **La página de confirmar la reserva (fase G) será otra hija del paquete** (`/paquetes/<id>/reservar`): abierta por
    su dirección, si pide el catálogo y no recibe el servicio que F3 deja en la tabla, repetiría la petición. El punto
    12 D.4 nombra el paquete, sus fotos y el visor, y esta revisión no toca la fase G más que en sus dos mínimos nuevos.
    Destino: decisión de David (punto 19); si dice que sí, es un renglón en el mínimo 2 de G (la ruta recibe ese mismo
    servicio).
27. **La tarjeta de reserva que se queda a la vista (`_PinnedInColumn`) y que empieza 36 px más abajo** desde F3 (a
    1280 px, en el píxel 814; antes, en el 778: `handoff-F3.md`, decisión 6). Las auditorías de F y de F3 lo dejaron
    para la parada y David no lo señaló (punto 12 G.9): se queda como está. Cierra, en esto, el Residual 18. Destino:
    ninguno; si molesta más adelante, fila nueva, baja (la otra forma es la flecha en el renglón del nombre).
28. **El precio con "Para N personas" debajo** ("$85.000" y "Para 4 personas"). Lo mismo (punto 12 G.9): se queda.
    Cierra, en esto, el Residual 18. Destino: ninguno.
29. **La tarjeta del catálogo pinta el párrafo `Incluye:`** cuando la descripción es muy corta (Residual 19). David no
    lo señaló (punto 12 G.9): se queda. Destino: `(backlog FE-31)`, que quita el marcador.
30. **La franja desborda con la letra del sistema al doble a 360 y a 375 px de ancho:** su texto pide 306 px en una
    franja de 280 (26 px; auditoría de F2, sexto hallazgo). No es de F4: el punto 12 G.9 solo pide que el pie nuevo
    la aguante. Destino: fila nueva, baja.
31. **La skill `design-system` queda más vieja con la fase F4** (punto 12 G.1): el logo lleva dentro una palabra del
    cliente (sus líneas 55-56 solo piden que vaya entero, y va entero); el verde de esa palabra no está en su tabla
    de colores y, sobre blanco, da 3,9:1 (cuenta del redactor con `#009614`), por debajo de su regla 8, que no
    distingue un logotipo; y su letra es un tamaño fuera de la escala (regla 6). David eligió el color y cuenta con
    el permiso de ASOPRADO. Destino: un PR de David, con los Residuales 12 y 13.
32. **La prueba 2 de `test/ui_render_test.dart` pasa por poco, y con F4 por menos** (auditoría de F2, primer hallazgo;
    sin decidir: punto 23 de "Lo que David confirma al aprobar"). Encuentra el mensaje del catálogo vacío porque
    asoma el borde de su caja en la ventana de 800 × 600 de las pruebas: 32 px hoy y 8 con la barra de 88 px
    (cuenta). Destino: decisión de David; el redactor propone que la fase H, que ya edita ese archivo, le dé una
    ventana más alta.
33. **A 320 px de ancho "Experiencias" sigue cortada en la barra** ("Exper…"), como desde F2 (su desviación de forma
    1; auditoría de F2, segundo hallazgo). David no lo señaló en la parada. Con la placa de F4 gana unos 3 px
    (cuenta), que no bastan. Destino: se acepta y se anota, como el corte de la auditoría de E; o fila nueva, baja.
34. **Lo que las auditorías de F2 y F3 mandaron a Residuales y este plan no recogía:** ninguna prueba fija los 5 s ni
    los 0,5 s de la franja (F2, quinto hallazgo); el visor dibuja sus propios controles, sin los componentes base,
    que están hechos para fondo claro (F3, cuarto opcional); una foto que falla al descargar mientras su página está
    tapada deja un error en la consola, y por eso `test/package_addresses_test.dart` deja pasar
    `NetworkImageLoadException` (F3, sexto opcional); y `test/catalog_service_test.dart` deja públicos cinco
    ayudantes que otra prueba importa (F3, quinto opcional). Destino: fila nueva, baja, o la fase que vuelva a tocar
    cada archivo.
35. **Residuales de este plan que ya tienen respuesta** (se dejan escritos como estaban): el 14 y el 20, porque los
    ADR 0009 (propuesta) y 0007 (aceptado) ya existen; el 22, porque "atrás" sale del visor de una vez (Enmienda 7;
    ADR-0008); el 23, el 24 y el 26, que cerró la Enmienda 7 (los dos mínimos se quedan en G, los 45,7 px a 320 px
    se aceptan y la página de confirmar comparte las peticiones); y el 18 y el 19, en los Residuales 27 a 29.
    `docs/CONTEXT.md` (líneas 151-152) sigue diciendo que el planificador tiene que escribir esta fase. Destino: la
    sesión Mentor, al registrar la aprobación de F4.

## Referencias
Flutter 3.38.9 (canal estable), Dart 3.10.8. Consultadas el 26 dic con Context7, salvo donde se dice.
- **`go_router` · 17.5.0** (no está en `pubspec.lock`: la fija la fase D) · https://pub.dev/packages/go_router/versions/17.5.0
  - **De dónde sale la versión.** Lista entera de versiones de pub.dev (`https://pub.dev/api/packages/go_router`, 26 dic): la
    17.5.0 (10 ago 2026) pide `sdk: ^3.10.0` y `flutter: ">=3.38.0"`; de la 18.0.0 a la 18.2.1, `sdk: ^3.12.0` y `flutter:
    ">=3.44.0"`. Y `flutter pub add go_router --dry-run` en este repositorio: "+ go_router 17.5.0 (18.2.1 available)".
  - **Context7 no sirve la documentación de esa versión.** Tiene una sola entrada del paquete
    (`/websites/pub_dev_packages_go_router`), la actual (su ejemplo importa `material_ui`, que es de la 18), y a las tres consultas
    hechas pidiendo la 17.5.0 respondió "whether it matches 17.5.0 is not known". De ella solo se tomó el registro de cambios
    (17.3.0 sube el mínimo a Dart 3.10; 17.5.0 añade `metadata` y documenta las expresiones regulares en los parámetros; 18.0.0
    pide Dart 3.12).
  - **Lo que el plan afirma se leyó en el paquete 17.5.0,** descargado de pub.dev (`go_router-17.5.0.tar.gz`, sha256
    `d7a3576c…51eef7ea`): `doc/navigation.md` (`go` sustituye la pila; `push` y `pop` con resultado; el `Navigator` se puede seguir
    usando para apilar y cerrar; `extra` y su `codec`), `doc/redirection.md`, `doc/web.md` (la estrategia de direcciones es la de
    Flutter), `doc/error-handling.md` (`onException`) y `doc/configuration.md` (rutas hijas, `initialLocation`);
    `lib/src/router.dart` (el constructor; `optionURLReflectsImperativeAPIs`, `:322-340`; cuándo cuenta `initialLocation`,
    `:607-625`), `lib/src/parser.dart:152-178` (el `redirect` también se aplica a lo empujado), `lib/src/configuration.dart:329`
    (`findMatch`), `lib/src/match.dart:1012-1013` (un `extra` que no es JSON se descarta al guardarlo en el historial),
    `lib/src/route.dart:363-371` (`:id(\d+)`) y `lib/src/pages/custom_transition_page.dart` (`opaque`, `barrierColor`). Su
    `README.md:79` lo declara completo.
  - **Reemplazar una página con el `Navigator`:** leído en el SDK local, `packages/flutter/lib/src/widgets/navigator.dart:5178-5193`
    (`pushReplacement` completa la ruta de arriba, sea o no una página del enrutador).
- Rutas con nombre, sus límites y la recomendación de un paquete de rutas · Flutter · https://docs.flutter.dev/ui/navigation
- Direcciones con `#` y sin él · Flutter · https://docs.flutter.dev/ui/navigation/url-strategies
- Pantalla de carga en `web/index.html` · Flutter · https://docs.flutter.dev/platform-integration/web/initialization y
  https://docs.flutter.dev/deployment/web. El evento `flutter-first-frame` no sale en esa documentación: leído en el SDK local,
  `bin/cache/flutter_web_sdk/lib/_engine/engine/platform_dispatcher.dart:557`
- `launchUrl`, `LaunchMode.externalApplication` y `<queries>` solo para `canLaunchUrl` · `url_launcher` (no está en
  `pubspec.lock`: la versión la fija la fase G; el ensayo en seco del 26 dic resuelve la 6.3.2) ·
  https://pub.dev/packages/url_launcher. `webOnlyWindowName` en `launchUrl`: leído en la caché local,
  `url_launcher-6.3.2/lib/src/url_launcher_uri.dart:26-58`
- `http.runWithClient`, con el que `test/api_client_test.dart` ya sustituye la red · `http` 1.6.0 · https://pub.dev/packages/http
- Dobles generados · `mockito` 5.6.4 · https://pub.dev/packages/mockito
- `AnimationController.repeat(count:)` (fase E2): con `count` la animación da esas pasadas y se detiene; sin él no termina
  nunca · Flutter 3.38.9 (el SDK; no está en `pubspec.lock`) · https://api.flutter.dev/flutter/animation/AnimationController/repeat.html.
  Context7 (`/websites/api_flutter_dev`, 26 dic) lo confirma y avisa de que no sabe si su página es la de la 3.38.9: leído
  además en el SDK local, `packages/flutter/lib/src/animation/animation_controller.dart:707-743`. Que `pumpAndSettle` espera
  10 minutos como mucho: `packages/flutter_test/lib/src/widget_tester.dart:692-695`

- **Fases F2 y F3** (consultadas el 28 dic con Context7, `/websites/api_flutter_dev`, que avisa de que no sabe si su página es
  la de la 3.38.9; cada línea, leída además en el SDK local, 3.38.9, `packages/flutter/lib/src/`, y las de `go_router`
  17.5.0, en la caché local):
  - **El visor, con dirección** (F3). `go_router` 17.5.0 (`pubspec.lock:283-290`) ·
    https://pub.dev/packages/go_router/versions/17.5.0 · leído en el paquete: la clave de una página sale del patrón de
    la ruta (`lib/src/match.dart:211`, `:231` y `:272`), así que cambiar de foto conserva la página y su `State`; una
    dirección que cambia con `go` es una entrada nueva del historial (`lib/src/information_provider.dart:118-125` y
    `:131-136`); un `extra` que no es JSON no se guarda en él (`lib/src/match.dart:1012-1018`); un parámetro se
    restringe con una expresión regular (`lib/src/route.dart:363-371`); y la dirección de arranque es la de la
    plataforma si no es `/` (`lib/src/router.dart:607-625`).
  - `Router.neglect`, solo si David elige que "atrás" salga del visor de una vez (propuesta (m)): sustituye la
    dirección sin añadir una entrada al historial · Flutter 3.38.9 (el SDK) ·
    https://api.flutter.dev/flutter/widgets/Router/neglect.html · Context7 lo confirma; leído en el SDK local,
    `widgets/router.dart:545-574`, y en `go_router` 17.5.0, `doc/navigation.md:52-62` y
    `lib/src/information_provider.dart:126-127`.
  - `defaultRouteNameTestValue`, para que una prueba abra la aplicación por una dirección ·
    `packages/flutter_test/lib/src/window.dart:462-469`. `http.runWithClient` dentro de una prueba de widget no se ha
    ensayado en este repositorio (`test/api_client_test.dart:63-64` lo usa en pruebas unitarias).
  - `CallbackShortcuts` con `SingleActivator`, para las teclas de flecha y Escape del visor: solo actúa si algo dentro de
    él tiene el foco · https://api.flutter.dev/flutter/widgets/CallbackShortcuts-class.html · `widgets/shortcuts.dart:1186`
    y `:436`.
  - `ModalRoute.isCurrentOf`, para saber si hay otra página o un diálogo encima de la franja (F2) ·
    `widgets/routes.dart:1305`. Una página tapada por otra opaca queda con sus animaciones en silencio
    (`widgets/overlay.dart:874-883`), pero un `Timer` sigue corriendo. **`TickerMode.of` no se usa:** la documentación
    actual lo marca obsoleto (https://api.flutter.dev/flutter/widgets/TickerMode/of.html); en el SDK local todavía no lo
    está (`widgets/ticker_provider.dart:59`).
  - `MediaQuery.devicePixelRatioOf` y `MediaQuery.sizeOf`, para elegir la foto de la portada · `widgets/media_query.dart:1405`
    y `:1319`. `PageController.animateToPage`, para el deslizamiento · `widgets/page_view.dart:202`.
  - Un `Timer` que sigue pendiente al desmontarse el árbol hace fallar la prueba ·
    `packages/flutter_test/lib/src/binding.dart:1617`.
  - **Ya no aplica:** `showDialog` con `Dialog.fullscreen` y que Escape cierre una ruta que se puede descartar eran del
    visor sin dirección de la cuarta revisión; el visor es ahora una página de la tabla.
- **Fase G, los dos mínimos del punto 12 D.3:** `url_launcher_web` 2.4.3 (en la caché local; no está en `pubspec.lock`:
  la versión la fija la fase G) · https://pub.dev/packages/url_launcher_web · `lib/url_launcher_web.dart:16` y `:81-87`:
  sin nombre de ventana, `mailto:`, `tel:` y `sms:` se abren en `_top` en Safari.
- **Fase F4, y lo que ganan con ella G y H** (28 dic; Flutter 3.38.9, leído en el SDK local,
  `packages/flutter/lib/src/`; Context7, `/websites/api_flutter_dev`, consultado para `Baseline` y para `showDialog`,
  dice lo mismo y no marca ninguno como obsoleto):
  - `Baseline`, para sentar la palabra del logo en su línea base sin conocer la altura de la letra · Flutter 3.38.9
    (el SDK; no está en `pubspec.lock`) · https://api.flutter.dev/flutter/widgets/Baseline-class.html ·
    `widgets/basic.dart:3816`.
  - Por qué el pie desbordaba: `RenderSliverFillRemaining` pide `getMaxIntrinsicHeight` con el ancho de la ventana
    (`rendering/sliver_fill.dart:150-166`); `RenderConstrainedBox` pasa ese ancho sin recortar
    (`rendering/proxy_box.dart:272-282`); `RenderPadding` sí descuenta sus lados (`rendering/shifted_box.dart:186-205`)
    · https://api.flutter.dev/flutter/widgets/SliverFillRemaining-class.html
  - `showDialog`: `barrierDismissible` es verdadero si no se dice otra cosa, y con él cierran el toque fuera y Escape ·
    https://api.flutter.dev/flutter/material/showDialog.html · `widgets/routes.dart:949-957`, `:1175` y `:1694-1697`;
    Escape es `DismissIntent` en los atajos por defecto (`widgets/app.dart:1268`).
  - Fase H, el diálogo que se cierra pulsando fuera: `CustomTransitionPage.barrierDismissible`, falso si no se dice
    otra cosa · `go_router` 17.5.0 (`pubspec.lock:283-290`) · https://pub.dev/packages/go_router/versions/17.5.0 ·
    leído en la caché local, `lib/src/pages/custom_transition_page.dart:23-26`.

## Enmiendas aprobadas

- **Aprobación.** David aprobó este plan el 26 dic a las 11:59 (hora de su mensaje a la sesión Mentor): "diooos
  paruebo el plan muevetee". La sesión le había listado antes (11:36 y 11:50) lo que confirmaba con ello, de "Lo
  que David confirma al aprobar": los tres ADR (puntos 1 a 3), que pasan a aceptados; con sesión abierta al
  arrancar, el turista a la portada y el administrador a su panel (4); que se van los 11 avisos flotantes (8);
  "Mi cuenta" y la salida de "V 0.2.0" (10); el borrado de los siete archivos nombrados (11); la foto de la portada
  (12); y el tablero de usuarios de 20 en 20, que vuelve a la primera página tras una acción (13). La vuelta de la
  pasarela (5) y las dos paradas visuales (9) se las llevó la sesión a las 09:40, con el primer plan, y no las
  objetó.
- **Enmienda 1 (decisión de David, 11:48: "1.) si"): el tablero de usuarios lleva el filtro por rol.** Se aplica el punto 6
  de "Lo que David confirma al aprobar" como está escrito, con la propuesta que trae: **se ofrece solo a un
  superadministrador,** y sus valores son los que la API ya devuelve en `role` y `labels.dart` traduce
  (`superadmin`, `admin` y `tourist`). En la fase L:
  1. el tablero de usuarios gana un selector de rol; "Todos" no envía `role` (vacío responde 422), y un rol lo
     envía a los dos listados, con `offset` otra vez en 0;
  2. `UserService.fetchUsers` y `fetchDeletedUsers` reciben también `role`;
  3. dos pruebas más del ViewModel: con "Todos" no pasa `role`; con un rol lo pasa y vuelve a la primera página;
  4. donde el mínimo 2 dice "`role` no se envía", vale lo anterior; el filtro sale de "Fuera de alcance";
  5. el criterio `grep -cE "['\"]role['\"]" lib/services/user_service.dart` pasa de 0 a **1 o más,** en la fase L
     y en la "Verificación final".
- **Enmienda 2 (decisión de David, 11:48: "2.) si"): "Crear usuario" no se ofrece a quien no puede crear.** Se aplica el
  punto 7 de esa sección como está escrito. En la fase L:
  1. el tablero de usuarios pinta "Crear usuario" solo a un superadministrador: su ViewModel recibe la sesión por
     constructor y lee el rol, como ya hace `AdminUserFormViewModel`
     (`lib/view_models/admin_user_form_viewmodel.dart:25` y `:66`); a un administrador ese tablero le queda sin
     botón naranja;
  2. el aviso "Solo un superadministrador puede crear cuentas" se queda para quien abra `/admin/usuarios/nuevo`
     por su dirección (ADR-0003, punto 2);
  3. dos pruebas más del ViewModel: a un superadministrador se le ofrece; a un administrador, no;
  4. sale de "Fuera de alcance", y en la "Revisión visual" la fila "Formulario de usuario" dice: un
     administrador corriente ve el aviso de ADR-0003 **al abrir el formulario por su dirección,** y en su tablero
     no hay "Crear usuario".
- **Enmienda 3 (contrato; responde la pregunta 14 de "Lo que David confirma al aprobar").** Leído por la sesión Mentor en
  el backend (segunda adenda de la verificación, punto 9): **un `offset` igual o mayor que el número de cuentas
  responde 200 y `[]`,** no 422; el 422 es solo para `limit` fuera de 1 a 100 y para un `offset` negativo o mayor
  que 2^63 - 1. Y **las cuentas llegan de la más nueva a la más antigua.** La fase L ya está escrita para ese
  caso (la página siguiente vacía retira "Ver más"); no cambia ningún archivo ni ninguna cifra.
- **Enmienda 4 (aviso 16).** BE-97 está en la API desplegada de `develop` desde el 26 dic a las 11:49 (segunda adenda,
  punto 10): el tablero de usuarios se puede mirar contra `develop`.
- **Por qué no vuelve al planificador.** Las enmiendas 1 y 2 son texto del propio plan ("si dices que sí, la fase L cambia
  así, y nada más del plan"); la 3 y la 4 son datos. La fase L sigue en 3 pantallas y dentro de los 25 archivos.
- **Enmienda 5 (parada visual tras la fase E; aprobada por David el 26 dic a las 15:43): la fase E2 y dos mínimos
  más en la fase F.** A la pregunta de la sesión Mentor, "¿Apruebas la fase E2 y los añadidos de la F, con las
  lecturas (a) a (d)?", David respondió: "APRUBO e2". Lo que decidió en la parada (14:44 y 14:54) está en el punto
  11 de la segunda adenda de la verificación; la fase E2 y los mínimos de F los redactó el planificador con ese
  punto, y están en el cuerpo de este plan. Con la aprobación quedan confirmadas las cuatro lecturas del redactor:
  (a) el brillo del marcador de carga da un número fijo de pasadas y se detiene solo; (b) una foto que falla al
  descargar se pinta como "sin foto"; (c) "fotos más altas" se comprueba a 1280 px contra los 238 px de hoy; y (d)
  "un par de líneas" son dos renglones como mucho. Los saltos de línea de `description`, de los que dependen los
  párrafos de F, la API los conserva (esquema sin normalizar, `app/schemas/service.py:81`; visto en el detalle de
  hoy, captura de David de las 14:35).
- **Enmienda 6 (parada visual tras la fase E2; decisión de David, 27 dic, 13:18: "si, sobre la ultima, que tambien
  vaya ancha"): en el catálogo, la tarjeta que queda sola en la última fila también va ancha.** Visto por David y
  por la sesión Mentor en la parada (capturas del 27 dic, 12:41): con cuatro paquetes a la vista ("Recreacional"),
  el último queda solo a media anchura, con el hueco a su derecha; con los seis de la demostración pasa lo mismo
  (uno ancho, dos, dos y uno). Lo ejecuta **la fase F,** que ya toca la tarjeta:
  1. **mínimo:** en escritorio (desde 900 px), cuando quitando el primero queda un número impar de paquetes, el
     último va ancho como el primero, con la foto a la derecha y el texto a la izquierda, para que la página
     cierre. Con un número par no cambia nada. Por debajo de 900 px tampoco: ahí no hay hueco que cerrar cuando va
     uno por fila, y entre 600 y 899 px lo decide el ejecutor y lo declara. Lleva lo mismo que cualquier tarjeta
     (foto, categoría, nombre entero, descripción, precio, personas y "Ver detalles"); nada lo llama "destacado";
  2. **archivos:** se suman `lib/screens/catalog_screen.dart` (hoy arma las filas en sus líneas 155 a 199, con
     `_CatalogRow`, `:393`) y la prueba del punto 3; `lib/widgets/catalog/tourist_card.dart` ya está en la fase
     (hoy distingue la primera con `isLead`, `:37-52`). La fase sigue por debajo de 25 archivos;
  3. **prueba:** qué tarjetas van anchas sale de una función pura, probada con 1, 2, 3, 4, 6 y 7 paquetes (con 2,
     4 y 6, la primera y la última; con 1, 3 y 7, solo la primera);
  4. **criterio y revisión:** el handoff dice dónde vive esa función; en la parada tras F, con una categoría de
     cuatro paquetes y con los seis de la demostración, la última tarjeta va ancha, con la foto a la derecha.
  David no señaló nada más en la parada de E2; relanzar la corrida es darla por cerrada. De lo que su auditoría
  dejaba, y según lo que la sesión Mentor le propuso en la parada: que "reducir movimiento"
  no detenga el brillo en la web (Flutter web no lee esa preferencia) y la portada al 66 % del alto se aceptan;
  el corte sin puntos suspensivos en un salto de línea queda como residual; **el brillo del marcador sigue sin
  verse en un navegador** (la prueba de David con la red lenta fue sobre el cliente de depuración, que tardó
  minutos en arrancar): se mira en la revisión final, sobre un cliente compilado.
- **Enmienda 7 (28 dic, 14:19): David aprueba las fases F2 y F3, con dos decisiones suyas dentro.** La sesión
  Mentor le llevó a las 14:04 las dos fases como las dejó la quinta revisión del plan, con lo que confirmaba al
  aprobarlas (puntos 17 a 20 de "Lo que David confirma al aprobar"), y a las 14:15, tras sus dos decisiones, se lo
  volvió a preguntar: "¿Apruebas las fases F2 y F3 como quedaron?". Respuesta de David, a las 14:19: **"si
  aprueo".** Queda así:
  1. **"Atrás" del navegador sale del visor de fotos de una vez** (14:15: "sobre el comportamiento al usar la
     flecha, prefiero la otra forma que sugieres"). De la propuesta (m) de la fase F3 vale la forma alternativa que
     la fase ya trae escrita: cambiar de foto navega dentro de `Router.neglect`, que sustituye la dirección sin
     añadir una entrada al historial; el criterio `grep -rn 'Router.neglect' lib | wc -l` da 1; y queda en el
     **ADR-0008,** aceptado. Abrir el visor y cerrarlo siguen siendo una entrada cada uno.
  2. **Los dos mínimos nuevos de la fase G se quedan en la fase G** (14:15: "que los dos minimos vayan en la misma
     fase de g"): los días del calendario de 48 px entre 336 y 367 px de ancho y el correo y los celulares del pie
     como enlaces. Si la fase llega a 25 archivos se detiene antes de los enlaces, como está escrita.
  3. **Confirmado con la aprobación,** como la sesión se lo listó: la dirección del visor,
     `/paquetes/<id>/fotos/<n>`, con `n` desde 1 (k); una foto que no existe se dice en pantalla, con el camino a
     la página de fotos, y no redirige sola (l); se comparte la petición en curso, sin guardar respuestas y solo
     entre las páginas públicas (n), que queda en el **ADR-0007,** aceptado (p); "atrás" o "adelante" hacia una
     página ya cerrada vuelve a pedir el catálogo una vez, y se acepta (o); en la fase G, los dos correos y cada
     celular son enlaces (q) y los días del calendario ceden margen (r); por debajo de 336 px de ancho los días
     quedan de borde a borde (45,7 px a 320 px), y se acepta; y **la página de confirmar la reserva, que nace en
     G, comparte también las peticiones** (punto 19 y Residual 26: la ruta recibe el mismo servicio).
  4. **Sigue sin decidir, para la parada de F3:** lo que la auditoría de F dejó y el apartado D no nombra
     (`_PinnedInColumn`; "$85.000" con "Para 4 personas" debajo; la tabla de textos de `handoff-F.md`; y si la
     tarjeta del catálogo se salta el párrafo `Incluye:`). Y, después de la parada, el ADR de "qué incluye".
  5. **Lo que la sesión leyó antes de pedir la aprobación:** el resumen, los puntos 17 a 20 y la fase F3 hasta sus
     propuestas; los mínimos de F2 los leyó en la cuarta revisión, cuando eran parte de una sola fase. No leyó las
     pruebas ni el criterio de F3, ni el detalle de los cambios de la fase G.
- **Enmienda 8 (28 dic, 15:58): los datos de contacto del pie pasan a texto corriente, y la fase F3 puede tocar el
  pie para cerrar.** La fase F3 quedó **parcial** en `2cd436b`: su ejecutor se detuvo porque no pudo añadir
  `test/package_addresses_test.dart` (`handoff-F3.md`, "Por qué se detuvo"). El pie que dejó F2 envuelve los cinco
  datos en un `SelectionArea` (`lib/widgets/common/app_footer.dart:65-83`), y ese componente lanza "RenderBox was
  not laid out" cuando una página del marco se monta por primera vez debajo de otra: al abrir o recargar por su
  dirección un paquete, sus fotos o el visor. Lo midió el ejecutor en el motor de pruebas (con F2 sola pasa; antes
  de F2, no); nadie lo ha visto en un navegador. La sesión Mentor le llevó a David dos formas de arreglarlo (texto
  corriente, o seguir dejando copiar con otro componente y rehacer el alto del pie) y recomendó la primera.
  Respuesta de David, a las 15:58: **"ok, nos vamos con la primera".** Queda así:
  1. **El arreglo, y nada más de F2.** En `app_footer.dart` se quitan el `SelectionArea` y el
     `DefaultSelectionStyle.merge` que lo envuelve (hoy, `:65-67`); la columna con los cinco datos queda como está:
     los mismos textos, letra a letra, los mismos estilos y la misma composición en teléfono y en escritorio. Los
     datos **no se pueden seleccionar ni copiar, y siguen sin ser enlaces;** el correo y los celulares lo serán en
     la fase G (Enmienda 7, punto 3). `AppColors.selectionOnForest` (`lib/theme/app_colors.dart:103`) sale del
     tema si no le queda uso. El alto del pie no cambia: el handoff lo mide a 375 y a 1280 px, antes y después.
  2. **Lo que deja sin efecto:** la lectura (i) de la cuarta revisión en lo de "texto que se copia" (segunda
     adenda, punto 12 D.3); la frase del mínimo 3 de F2 "son texto que se puede seleccionar y copiar"; y, en
     "Revisión visual", lo de seleccionar un correo del pie.
  3. **La prueba que faltaba.** Entra `test/package_addresses_test.dart`, la del anexo de `handoff-F3.md`, con sus
     cuatro casos (pruebas 21 a 24 de la fase), sin quitarle ni cambiarle ninguno. Lo que el ejecutor declaró de
     ella (deja pasar `NetworkImageLoadException`, y solo ese error, porque en una prueba ninguna foto de red
     descarga) se queda como está y lo juzga el auditor.
  4. **Criterio.** `grep -rn 'SelectionArea' lib | wc -l` da 0 (hoy 1) y `grep -rn 'selectionOnForest' lib | wc -l`
     da 0 (hoy 2); los cinco `grep -c` de los datos del pie que trae el criterio de F2 siguen dando 1 o más;
     `git diff --stat` de este commit sobre `lib/` toca solo `app_footer.dart` y, si hace falta, `app_colors.dart`;
     el criterio de F3 pasa entero, con sus tres archivos de prueba nuevos y sus 34 `testWidgets`; y la compuerta,
     en PASS (el handoff de F3 prevé 229 pruebas).
  5. **Commit:**
     ```text
     fix(ui): stop the footer from throwing under a covered page

     The footer wrapped ASOPRADO's contact data in a SelectionArea, which
     asks for the size of everything above it when it is mounted. A page
     first mounted under another one has never been laid out, so opening
     or reloading the address of a package, of its photos or of the photo
     viewer threw "RenderBox was not laid out", and the data could no
     longer be copied afterwards.
     - The contact data are plain text now. The e-mails and the phones
       become links in the checkout phase.
     - The tests that open the package pages by their address, which this
       kept out, are added.
     ```
  6. **Orden:** `/auditar FE-29 F3` (deja el bloqueante en `gaps.md` y audita el resto de la fase);
     `/implementar FE-29 F3`, que con un bloqueante registrado solo lo resuelve; `/auditar FE-29 F3` otra vez; y la
     parada visual, que David puede ir haciendo desde ya: el código de F3 está entero.
- **Enmienda 9 (28 dic, 18:06): David aprueba la fase F4 y lo añadido a la fase H.** La sesión Mentor le llevó a las
  17:54 la sexta revisión del plan: la fase F4 (el logo en una pieza, la barra del teléfono, el pie ordenado, la
  banda de 48 px y "Más información") y el mínimo 7 de la fase H (el inicio de sesión, un diálogo solo), con lo que
  confirmaba al aprobarlas (punto 22 de "Lo que David confirma al aprobar") y tres cosas por decidir (punto 23),
  cada una con su recomendación. Le preguntó: "¿Apruebas la fase F4 y lo añadido a la H, con las tres
  recomendaciones?". Respuesta de David, a las 18:06: **"de acuerdo con tus recomendaciones en las 3 desicines.
  apruebo la fase f4 y lo añadido a la H, con las 3 recoemdacionnes".** Queda así:
  1. **En teléfono, el logo a 64 px de alto y la barra de 88 px,** los de escritorio (propuesta (t)).
  2. **La prueba 2 de `test/ui_render_test.dart` gana una ventana más alta,** sin cambiar lo que comprueba. Lo hace
     la fase H, que ya edita ese archivo. **Añadido de la sesión, para que una corrida no se detenga por esto:** si
     la prueba deja de pasar ya en F4, con la barra más alta, F4 le da esa ventana y lo declara en su handoff, en
     lugar de detenerse (la fase decía "si deja de pasar, se detiene y lo dice"); entonces la fase H no tiene
     nada que hacer ahí. Si sigue pasando, F4 no la toca.
  3. **En teléfono el inicio de sesión lo compone el ejecutor de H,** siempre con la equis a la vista y sin foto;
     David lo juzga al verlo.
  4. **Confirmado con la aprobación,** como la sesión se lo listó: el logo se compone en el código, con la palabra
     como texto (s); el logo del pie, también a 64 px (u); el pie en teléfono, apilado en el mismo orden (v); la
     banda de 48 px, solo cuando hay franja (w); el correo, escrito una vez, en el pie (x); el enlace subrayado
     pasa a componente común (y); F4 no añade pruebas (z); los dos valores nuevos del tema y el que sale (aa); en
     G, el correo del diálogo se abre por el mismo camino que los del pie (ab); en H, `Key('login_close')` y su
     caso de prueba (ac); y F4 es una fase con su parada, antes de G (ad).
  5. **El ADR-0009** ("qué incluye" se lee de la descripción) pasa a aceptado: David dio por bueno cómo se ve
     (17:17) y la fase que lo completa con "Más información" queda aprobada.
  6. **Lo que la sesión leyó antes de pedir la aprobación:** los puntos 21 a 24, la cabecera y la lista de mínimos
     de F4, y el mínimo 7 de H. No leyó el texto de cada mínimo de F4, su criterio ni los cambios de la fase G.
- **Enmienda 10 (29 dic, 09:10): una parada visual tras la fase I.** Con la parada de F4 dada por buena (29 dic,
  09:05: "la verdad no tengo nada que decir"; segunda adenda de la verificación, punto 12, apartado H), quedaban
  seis fases, de la G a la L, sin ninguna parada. La sesión Mentor le llevó a David dos formas de correrlas (de
  corrido hasta la L, o con una parada tras la I, cuando el camino del turista queda entero) y recomendó la
  segunda. Respuesta de David, a las 09:10: **"ok, vamos con parada tras la I".** La fase I pasa a llevar "Parada
  visual: sí"; las fases G y H no paran, y lo suyo se mira en esa parada. Nada más cambia. Con ella las paradas son
  seis: tras E, E2, F, F3, F4 e I; y la revisión final, tras la L.
- **Enmienda 11 (29 dic, 11:36): la fase H puede tocar la barra para cerrar su mínimo 1.** La fase H quedó
  **parcial** en `d6d31fc`: todo lo suyo está hecho y probado salvo una entrada del mínimo 1 (`handoff-H.md`, "Por
  qué queda parcial"). "Iniciar sesión" de la barra abre el diálogo con `context.go(AppRoutes.login)`
  (`lib/widgets/common/app_top_bar.dart:214`; visto por la sesión Mentor), que sustituye la pila: desde un paquete o
  sus fotos el diálogo queda sobre la portada y, al cerrarlo, la persona queda en la portada, contra el mínimo 1,
  el punto 8 del ADR-0005 y la "Revisión visual". El ejecutor no lo tocó porque ese archivo no es de la fase H
  (lo nombran las fases I y J). La sesión le llevó a David dos sitios para esa línea (un commit propio de H, o la
  fase I) y recomendó el primero. Respuesta de David, a las 11:36: **"tienes mi sí".** Queda así:
  1. **El cambio, y nada más de ese archivo:** en `app_top_bar.dart`, "Iniciar sesión" abre el diálogo con
     `context.push(AppRoutes.login)` en lugar de `context.go`. Con un turista dentro la barra cambia sola (su
     ViewModel escucha la sesión), y a un administrador lo lleva a su panel el propio diálogo: la barra no hace
     nada con lo que el diálogo devuelve.
  2. **Criterio:** `grep -c 'context.go(AppRoutes.login)' lib/widgets/common/app_top_bar.dart` da 0 (hoy 1) y
     `grep -c 'context.push' lib/widgets/common/app_top_bar.dart` da 1 o más (hoy 0); el criterio de la fase H pasa
     entero; `git diff --stat` de este commit sobre `lib/` toca solo ese archivo; y la compuerta, en PASS. Si una
     prueba de pantalla de la fase puede comprobarlo sin tocar otro archivo de `lib/` (abrir el diálogo desde la
     barra en un paquete y cerrarlo deja el paquete), la gana; si no, el handoff lo dice y se mira en la parada.
  3. **Commit:**
     ```text
     fix(auth): open the sign-in from the bar over the current page

     "Iniciar sesión" in the bar replaced the page stack, so from a package
     or its photos the dialog sat over the cover, and closing it left the
     person on the cover instead of where they were. It is pushed over the
     current page now, as "Reservar" already does.
     ```
  4. **Orden:** `/implementar-item FE-29`, que retoma la fase H, la audita entera y sigue con la I, que lleva
     parada visual (Enmienda 10).
- **Enmienda 12 (30 dic, 10:23): David aprueba las fases I2 e I3, con tres decisiones suyas.** La sesión Mentor le llevó a las 10:22 las tres fases
  que escribió el planificador y le preguntó: "¿Apruebas I2 e I3 con 'un solo Total', los dos arreglos incluidos y `opus` como ejecutor?".
  Respuesta: **"ok, sobre 1.= : un solo total / 2.) incluirlos / 3.) ok, te autorizoa que cambis fable por opus 5.6".** I2 no cambia. **I4 no se
  aprueba todavía:** sigue bloqueada, y el ADR-0010 sigue siendo una propuesta. En la fase I3 queda así:
  1. **Un solo "Total"** (responde `verificacion.md`, punto 13, D.2). El resumen de la confirmación dice "Total" también antes de crear la reserva;
     hoy dice "Precio" (`lib/screens/checkout_screen.dart:405`). `PaymentPanel` deja de pintar "Total a pagar" y su monto
     (`lib/widgets/reservations/payment_panel.dart:276-283`) y conserva "Puedes pagar hasta el…" con su `Key('payment_deadline')`: el total lo
     dice ya la tarjeta, el detalle o el resumen que lo rodea, en todas las etapas del pago. `Key('payment_amount')` desaparece, y la prueba que la
     lee (`test/booking_flow_test.dart:282`) comprueba el mismo monto en el resumen. El "Precio" del detalle de un paquete no cambia: ahí es el
     precio del paquete.
  2. **Una reserva que llega repetida en la página siguiente no se pinta dos veces** (auditoría de la fase I, tercer opcional). "Ver más" descarta
     los `id` ya traídos y no crea otro pago para ellos. Si hay más páginas se decide con las filas que llegaron, no con las que quedaron. Una
     prueba en `test/my_reservations_viewmodel_test.dart`: una página de 20 que repite la última fila deja 39 reservas y sigue ofreciendo "Ver más".
  3. **Pagar desde "Mis reservas" gana su prueba de pantalla** (auditoría de la fase I, sexto opcional, el primero de sus cinco comportamientos), en
     `test/booking_flow_test.dart`: "Pagar" en una pendiente pide el pago una vez, y el botón que sigue entrega la dirección exacta.
  4. **Archivos:** se suma `lib/widgets/reservations/payment_panel.dart` al primer commit, que queda en 20; la fase, en 25, que es el tope. La regla
     de parada sigue igual: con 21 o más en el primer commit, se cierra y no se empieza el segundo.
  5. **El aviso de una vista no lanza nunca,** tampoco un `Error`: el doble de `CatalogService` lanza uno si el método no está preparado
     (`throwOnMissingStub`, `test/ui_render_test.mocks.dart:48`), y `test/auth_flow_test.dart` monta esa página y no está entre los archivos de la
     fase. Si aun así hiciera falta tocarla, el ejecutor se detiene y lo dice.
  6. **Quién mueve `current_target` a `Fase_J` si I4 sigue bloqueada:** el encargo que reescriba J, K y L. David no edita `progress.json`.
  7. **Criterio que se suma:** `grep -rn "'Total a pagar'" lib | wc -l` da 0 (hoy, 1); `grep -c "caption: 'Precio'" lib/screens/checkout_screen.dart`
     da 0 (hoy, 1); `grep -rn 'payment_amount' lib test | wc -l` da 0 (hoy, 2).
  8. **Confirmado con la aprobación,** como la sesión se lo listó: los filtros por estado y fecha salen solo en "Todas"; y abrir por su dirección las
     fotos de un paquete cuenta como una vista, porque su página se monta debajo.
  9. **El ejecutor corre con Opus 5.6:** `model: claude-opus-5-6` en `.claude/agents/fase-ejecutor.md:5`, cambiado por la sesión con permiso de David.
  10. **Lo que la sesión leyó antes de pedir la aprobación:** las tres fases enteras, el apartado que las precede, el ADR propuesto y
      `progress.json`; comprobó las siete cifras de partida de sus criterios que salen de un `grep` o de un `git diff`. No corrió la compuerta ni vio la
      respuesta del planificador en Claude Code.
- **Enmienda 13 (30 dic, 10:47): la fase I2 puede tocar `test/ui_render_test.dart` para cerrar su mínimo 4.** **La escribe la sesión Mentor y vale
  desde que David hace el commit que la trae;** hasta entonces es una propuesta. La fase quedó **parcial** en `5bb048f`: hechos los mínimos 1, 2, 3 y
  5. Falta el 4, quitar el logo del diálogo de ingreso en escritorio, porque la prueba 1 de ese archivo exige el logo a 800 px (`:80-81`) y el plan no lo
  nombraba entre los de la fase (`handoff-I2.md`, "Por qué queda parcial"). Que el logo se vaya lo decidió David el 29 dic (`verificacion.md`, punto
  13, A.1): la prueba comprueba lo que había antes. Queda así:
  1. **El cambio, y nada más:** el que `handoff-I2.md` trae escrito para `lib/screens/auth_screen.dart` y para la prueba 1 de
     `test/ui_render_test.dart` (el logo y la imagen pasan de "uno" a "ninguno", con su comentario). Lo midió el ejecutor en una copia: 365 pruebas en
     verde, y la equis en el mismo sitio con y sin logo. La sesión no lo corrió. Ninguna prueba se borra ni se añade.
  2. **Criterio:** el de la fase, entero; `git diff --stat` de este commit sobre `lib/` y `test/` toca solo esos dos archivos; compuerta en PASS, con 365
     pruebas y 59 `testWidgets`. La fase queda en 13 archivos.
  3. **El mensaje de `5bb048f` se acepta sin el punto del logo:** en ese commit habría sido falso.
  4. **Commit:**
     ```text
     fix(auth): keep the logo of the sign-in dialog only on a phone

     On desktop the dialog repeated the logo that the bar behind it already
     shows. On a phone the dialog covers that bar, so it keeps its own.
     - The cross keeps its place, its key and its size.
     - The test that asked for the logo at 800 px checks that it is gone.
     ```
  5. **Orden:** `/implementar-item FE-29`, que retoma I2, la audita entera y sigue con I3. **Línea base de I3:** 365 pruebas y 59 `testWidgets`.
- **Enmienda 14 (30 dic, 10:57): el turista vuelve de Wompi al detalle de la reserva que pagó. No aprueba la fase I4,** que sigue bloqueada: dice cómo
  se lee cuando se desbloquee. La sesión le preguntó a David si quería volver al detalle en lugar de a la lista; respuesta: **"bueno, probemos como
  queda asi".** Lo juzga en la parada visual de I4; si no le convence, se vuelve a la lista.
  1. **La dirección de vuelta:** `<cliente>/#/mis-reservas/<id de la reserva>`, y Wompi le añade al final `?id=<id de la transacción>&env=test`. Que
     lleve el id de la reserva está pedido al backend y **sin responder**: su plan de BE-105, propuesto y sin aprobar, vuelve hoy a `/mis-reservas`.
  2. **Por qué:** al volver, la página se carga de nuevo y el cliente solo conserva el token (`lib/services/session_service.dart:41-88`). Buscar "la
     reserva `pending`", como dice el mínimo 4, falla cuando el pago sale bien: el aviso tarda unos siete segundos y David volvió a los 35, así que la
     reserva ya está `confirmed`.
  3. **Mínimo 4, en su lugar:** se abre esa reserva con `GET /reservas/mias/{reservation_id}` y se busca el `id` de la vuelta entre los
     `gateway_transaction_id` de `payments` y de `unapproved_payments` (la lista que propone BE-105, con el id y el estado). Una reserva
     `confirmed` manda sobre todo; si el `id` está entre los no aprobados, "Este pago no fue aprobado."; si no está en ninguna y la reserva sigue
     `pending`, "Estamos confirmando tu pago"; en cualquier otro estado, el que dé la API, sin afirmar nada del pago. Se tolera `env`.
  4. **Mínimo 5:** sin `id`, el detalle como siempre.
  5. **"Lo que falta por transcribir", respondido por la prueba de David con el backend** (30 dic, 10:09 a 10:12; `docs/deuda/BE-105/verificacion.md` del
     backend, apartado D): el `id` llega detrás de la ruta, dentro del `#`; vuelve igual tras un rechazo, con el id de esa transacción; y no vuelve solo, sino con el
     botón "Volver al comercio". Quien cierra esa pestaña no vuelve. Falta la forma definitiva de A2, cuando BE-105 esté en `develop`.
  6. **Parada visual:** Wompi responde 403 si la vuelta es a `localhost` (medido por el backend). Se mira con el cliente en una dirección pública: un túnel o
     `develop`.
  7. **Por revisar con David al desbloquearla:** "Tendrás 30 minutos para pagarla" escribe un plazo que en el backend es un ajuste.
- **Enmienda 15 (30 dic, 14:16): fase I5, el retoque tras la parada de I3.** Va antes que I4, que sigue bloqueada. David miró I2 e I3 contra su backend local
  (12:00 a 12:12), la sesión Mentor las miró en un cliente compilado con datos inventados, y de las dos salieron seis cambios. La sesión se los listó y
  preguntó si los aprobaba; respuesta de David: **"si, apruebo".** Esta enmienda es la fase entera: no hay otro apartado de I5 en el plan.
  Sustituye a `verificacion.md`, "2. Consecuencias de lo decidido", y a la fase I, en lo que dicen de cambiar el propio correo.
  1. **El correo, de solo lectura en el perfil** (David, 14:05: "preferiria que un usuario no pueda de buenas a primeras cambiarse el correo, sino solicitar a
     asoprado por correo que a su cuenta le asignen un nuevo correo"). Deja de ser un campo y se lee como la cédula, para todas las cuentas. Debajo, solo a
     un turista: "Para cambiarlo, escríbenos a" y el correo de ASOPRADO (`AppFooter.contactEmail`) como `AppLink`, con `Key('profile_email_contact')`, que lo abre con `AppShell.emailOpenerOf`. Se van
     `ProfileField.email`, `ProfileSaveResult.emailChanged`, `EntryNotice.emailChanged` y el cierre de sesión que traían. `ProfileScreen` gana
     `urlOpenerService` y la tabla de rutas se lo pasa: sin eso, la prueba no puede ver qué se abre. ASOPRADO lo cambia desde el formulario de usuario del
     panel, que ya tiene el campo y no se toca.
  2. **El aviso al eliminar la cuenta** dice "No podrás volver a entrar ni crear otra cuenta con este correo o esta cédula. Si después quieres recuperarla,
     escríbenos a asoprado2008@yahoo.es.", en lugar de "Si la eliminas, cerraremos tu sesión en este dispositivo.". El correo sale de
     `AppFooter.contactEmail`, como texto y no como enlace. **Sigue siendo un solo diálogo:** David pidió (14:40) una confirmación que lo aclare "sin atiborrar",
     y ese diálogo ya es la pregunta antes de borrar; la sesión propuso no añadir otro, y David confirmó el texto (14:48).
     Comprobado por David en su backend local (14:31): tras eliminar una cuenta, registrarse con su correo responde "Este usuario ya se encuentra registrado.".
     Leído en el código: un administrador la recupera desde el tablero de usuarios; vuelve inactiva y hay que activarla.
     Cuando BE-85 decida qué pasa con las reservas de una cuenta eliminada, se revisa.
  3. **La verificación del correo, con una sola indicación a la vez.** Hoy ofrece pedir otro enlace ante cualquier fallo. Queda así:
     - Sin respuesta, o con un 5xx: el motivo y "Verificar mi cuenta". Sin formulario: el enlace puede servir todavía.
     - Con un 4xx: el motivo y el formulario, encabezado "¿Problemas con el enlace?", con "Pedir otro enlace" como botón principal. "Verificar mi cuenta" y
       la frase que lo anuncia se van: ese enlace ya no sirve.
     - En el inicio de sesión el formulario no cambia: conserva su encabezado y su botón secundario.
  4. **La barra de esa página lleva solo el logo,** que conduce a la portada; sin "Experiencias" ni la cuenta, también con una sesión abierta. `AppShell` y
     `AppTopBar` ganan un parámetro `showsNavigation`, que vale `true` en las demás páginas. El pie no cambia.
  5. **Una línea bajo la cabecera del diálogo de ingreso y registro:** `const Divider()`, como en la hoja de los términos, en teléfono y en escritorio. En
     escritorio el contenido empieza a 24 px de ella (`AppSpacing.xl`), como en teléfono; hoy, a 8, el selector quedaría pegado.
  6. **"Mis reservas" deja 48 px antes del pie** (`AppSpacing.section`; hoy, 24), y el registro dice **"Celular (opcional)"**, como el perfil.
  7. **Archivos (14).** Primer commit, 5: `lib/view_models/profile_viewmodel.dart`, `lib/screens/profile_screen.dart`, `lib/app_router.dart`,
     `test/profile_viewmodel_test.dart` y `test/auth_flow_test.dart`. Segundo, 10: `lib/view_models/verification_viewmodel.dart`,
     `lib/screens/verification_screen.dart`, `lib/widgets/auth/resend_verification_form.dart`, `lib/widgets/common/app_shell.dart`,
     `lib/widgets/common/app_top_bar.dart`, `lib/screens/auth_screen.dart`, `lib/widgets/auth/register_form.dart`, `lib/screens/my_reservations_screen.dart`,
     `test/verification_viewmodel_test.dart` y, otra vez, `test/auth_flow_test.dart`. `test/ui_render_test.dart` no hace falta tocarlo.
  8. **Pruebas.** En `profile_viewmodel_test.dart` **se van dos, y solo dos:** "a new e-mail address closes the session and says so" y "a new e-mail address the
     API rejects leaves the session open"; comprueban algo que deja de existir. Se añaden:
     - `VerificationViewModel`: sin respuesta y con un 500, el motivo queda y no se ofrece otro enlace.
     - De pantalla, en `auth_flow_test.dart`: en el perfil, el correo no está en un campo, y el enlace de un turista entrega `mailto:` con el correo de
       ASOPRADO; un administrador lee su correo y no ve esa frase; en la verificación, la barra solo tiene el logo con una sesión abierta; sin respuesta, queda el
       botón y no hay formulario; con un 400, queda el formulario y no hay botón.
  9. **Criterio de aceptación:** `grep -rn "emailChanged" lib test | wc -l` da 0 (hoy, 6); `grep -rn "ProfileField.email" lib test | wc -l` da 0 (hoy, 9);
     `grep -rn "cerraremos tu sesión" lib | wc -l` da 0 (hoy, 2); `grep -rn "asoprado2008" lib | wc -l` da 1, como hoy: el correo no se vuelve a escribir; `grep -rn "showsNavigation: false" lib/screens | wc -l` da 1 (hoy, 0);
     `grep -c "const Divider()" lib/screens/auth_screen.dart` da 1 (hoy, 0); `grep -c "Teléfono" lib/widgets/auth/register_form.dart` da 0 (hoy, 1);
     `grep -c "bottom: AppSpacing.section" lib/screens/my_reservations_screen.dart` da 1 (hoy, 0); la comprobación de interfaz da 0; y la compuerta, en PASS,
     con 422 pruebas y 72 `testWidgets` como mínimo (hoy, 418 y 67).
  10. **Fuera de alcance:** el formulario de usuario del panel; que un pago con 409 diga dos cosas a la vez (es de I4); "Experienc…" cortado a 320 px (la
      sesión propuso dejarlo así y no entró en la lista aprobada); y que la API rechace el cambio de correo, que se pide al backend (`docs/para-el-backend.md`, A8).
  11. **Parada visual: sí,** y ahí se detiene la corrida: I4 está bloqueada y sin aprobar. A 375 y a 1280 px: el perfil de un turista y su diálogo de eliminar;
      la verificación antes de tocar el botón, sin respuesta y con un enlace vencido; el ingreso y el registro, quietos y desplazados; y el final de "Mis reservas".
  12. **Medido por la sesión antes de escribirla,** en una copia fuera del repositorio con los seis cambios hechos: análisis sin nada que reportar; 422 pruebas en
      verde; ningún desborde a 320, 375, 599, 600, 899 y 1280 px, con la letra a 1,0 y a 2,0; y las pantallas, miradas en Chrome a 375 y 1280 px con datos
      inventados. No corrió `tool/check.dart` ni lo probó contra un backend.
  13. **Commits:**
      ```text
      feat(profile): show the e-mail address without letting it be changed

      Whoever held an open session could move the account to another address
      with no password and no proof of owning it.
      - The profile reads the address, as it does the ID number, and tells a
        tourist to write to ASOPRADO, who can change it from the panel.
      - The notice and the sign-out of an address changed there are gone.
      - Before an account is deleted, the dialog says that it cannot come
        back with the same address or ID number.
      ```
      ```text
      fix(auth): leave one thing to do on the page that verifies the e-mail

      After any failure the page asked to verify and to ask for another link
      at once, even when the link was still good.
      - Without an answer it only tries again; a rejected link leaves only
        the form that asks for another.
      - Its bar keeps the logo alone.
      - The sign-in dialog has a line under its header, where the content
        used to be cut against the logo.
      - "Mis reservas" leaves 48 px over the foot, and the sign-up calls the
        phone "Celular", as the profile does.
      ```
  14. **Orden:** `/implementar-item FE-29`. La fase está dada de alta en `progress.json`, antes de `Fase_I4`, y `current_target` es `Fase_I5`: lo escribió la sesión
      Mentor con autorización de David (14:48).
- **Enmienda 16 (30 dic, 17:23 a 17:31): la fase I4, al día y entera.** **La escribe la sesión Mentor y vale desde que David hace el commit que la trae;** hasta entonces es una
  propuesta, igual que el ADR-0010. Sustituye a todo el apartado "Fase I4", a su ADR y a la Enmienda 14 en lo que digan distinto. **Levanta el bloqueo:** A1 y A2 están en el `develop` del
  backend (`ce29502`, PR #137) y la vuelta de Wompi está probada. `last_handoff` de `progress.json` todavía dice "bloqueada" y "sin aprobar": manda esta enmienda.
  David decidió, de una en una (bitácora `2026-12-30`): quien vuelve sin sesión se queda en su reserva y entra ahí; el plazo, con número y con la frase; las dos pruebas de dinero entran; la
  parada visual, en dos partes; y la página pregunta sola tres veces.
  1. **Contrato** (backend, `docs/para-el-cliente.md`, bloque 11, y `app/schemas/reservation_detail.py`). Wompi vuelve a `/#/mis-reservas/<id de la reserva>?id=<id de la transacción>&env=test`;
     `env` puede cambiar o no venir, y no se lee. `GET /reservas/mias/{id}` trae además `unapproved_payments`, siempre: lista de `gateway_transaction_id` (puede ser `null`) y `status` (`declined`,
     `voided` o `error`). `payments` no cambia: solo aprobados. Un pago sin resultado no sale en ninguna.
  2. **La misma pestaña.** `UrlOpenerService.open` usa `'_self'`, y su comentario dice lo que pasa: en la web responde `true` aunque nada se abra. `openContact` no cambia.
  3. **Un toque.** `PaymentViewModel.pay()` pide el pago y abre la página; sustituye a `requestCheckout` y `openCheckout`. Repetido mientras dura, no hace nada. Sirve también para reintentar y para
     volver a la página de pago. Se van `amount`, `checkoutUrl`, `isOpening`, `openFailed` y la búsqueda por los cuatro grupos: la reserva se lee con `fetchOneOfMine`.
     `CheckoutViewModel.confirm()` crea la reserva y llama a `pay()`; sigue "confirmando" hasta que la página se abre o algo falla, y solo entonces expone la reserva, para que la pantalla cambie una
     vez. Si pedir el pago falla, la reserva ya existe: se dice, y reintentar pide solo el pago.
  4. **La vuelta,** en este orden: la reserva no está `pending` → el estado que dé la API, sin hablar del pago; la transacción de la dirección está en `unapproved_payments` → "Este pago no fue
     aprobado" y "Pagar"; si no → "Estamos confirmando tu pago", con "Actualizar estado" y "Volver a la página de pago". Sin transacción, el detalle como siempre.
     `PaymentViewModel` y `ReservationDetailViewModel` reciben `returnedTransactionId`; la ruta lo lee de la dirección (`AppRoutes.transactionParameter`).
  5. **Pregunta sola** solo en "Estamos confirmando" y con transacción: a los 3 segundos, 5 después y 8 después. Tres veces y no más; se cancela al cerrar la página.
  6. **La transacción se gasta** al tocar "Pagar" o "Volver a la página de pago": sale de la dirección con `Router.neglect`, sin entrada nueva en el historial, y deja de contar para el aviso. Si la
     dirección cambia a otra transacción con la página abierta, se empieza de nuevo.
  7. **Un 409 al pagar** lee la reserva antes de decir nada: si ya no está `pending`, se muestra su estado; si sigue `pending` o no se pudo leer, el mensaje de la API.
  8. **La sesión.** La guarda deja pasar `/mis-reservas/<id>` sin sesión (`AppRoutes.asksForSession`), y sigue mandando a la portada a un administrador y a quien abre `/mis-reservas` sin sesión.
     `ReservationDetailViewModel` recibe `SessionService` y la escucha: sin sesión no pide nada y expone `needsSignIn`; al entrar, carga; al cerrarse, olvida la reserva. La pantalla no lee la
     sesión por su cuenta (bloqueante de la auditoría de G). "Iniciar sesión" abre el diálogo con `context.push`. En `lib/main.dart`, un 401 no saca de esa página.
  9. **Al volver, en teléfono, el pago va antes que los datos de la reserva,** y no se mueve al tocar "Pagar". En escritorio, igual que hoy: al lado.
  10. **Textos:**

      | Dónde | Texto |
      |---|---|
      | Confirmar, antes del botón | Al continuar creamos tu reserva y te llevamos a pagarla. Tienes 30 minutos: si no la pagas a tiempo, vence y la fecha queda libre. |
      | Confirmar, botón | Confirmar y pagar |
      | Al salir a pagar, web | Te estamos llevando a la página de pago. |
      | Al salir a pagar, Android | Abrimos la página de pago en tu navegador. Cuando termines, vuelve a la aplicación. |
      | Los dos, botón secundario | Ir a la página de pago |
      | Vuelta, no aprobado | Este pago no fue aprobado · Tu reserva sigue pendiente. Puedes intentarlo de nuevo. |
      | Vuelta, sin aviso todavía | Estamos confirmando tu pago · Si ya pagaste, actualiza en un momento para ver el estado de tu reserva. (el de hoy; se va la línea "Estado de tu reserva", que ya está arriba) |
      | Reserva confirmada | Tu reserva está confirmada · Ya no tienes nada pendiente por pagar en esta reserva. |
      | Reserva cerrada sin confirmar | Esta reserva ya no está pendiente de pago. (sin título) |
      | Sin sesión | Inicia sesión con la cuenta que hizo esta reserva para ver cómo va. · Iniciar sesión |

  11. **Archivos (18; el tope es 25).** `lib/`: `app_router.dart`, `main.dart`, `models/reservation_model.dart`, `services/url_opener_service.dart`, `view_models/payment_viewmodel.dart`,
      `view_models/checkout_viewmodel.dart`, `view_models/reservation_detail_viewmodel.dart`, `screens/checkout_screen.dart`, `screens/reservation_detail_screen.dart` y
      `widgets/reservations/payment_panel.dart`. `test/`: `app_router_test.dart`, `auth_flow_test.dart`, `booking_flow_test.dart`, `checkout_viewmodel_test.dart`, `models_test.dart`,
      `payment_viewmodel_test.dart` y `reservation_detail_viewmodel_test.dart`. Y `docs/adr/0010-el-pago-se-abre-en-la-misma-pestana.md`, con el texto del punto 17. `reservation_service.dart`,
      `my_reservations_*` y `ui_render_test.mocks.dart` no hacen falta.
  12. **Pruebas que exigen lo que cambia.** Se reescriben: en `payment_viewmodel_test.dart`, los grupos `requestCheckout`, `openCheckout`, `refresh` y los dos casos sobre el servicio real; en
      `checkout_viewmodel_test.dart`, el grupo "the two taps" y el caso sobre el servicio real; en `booking_flow_test.dart`, el grupo "paying", la que pide el pago tras confirmar y las dos que pagan desde
      la lista y desde el detalle; en `app_router_test.dart`, la que manda a la portada a quien abre una reserva sin sesión; y en `reservation_detail_viewmodel_test.dart`, el constructor y el grupo
      que paga. **Se van porque lo que comprueban deja de existir:** buscar la reserva en los otros grupos, no abrir nada mientras no hay pago pedido, y seguir "confirmada" cuando falla la segunda
      lectura. `login_viewmodel`, `profile_viewmodel`, `verification_viewmodel` y `my_reservations_viewmodel` dejan de compilar mientras tanto, solo porque importan ayudantes de esos archivos.
  13. **Pruebas que se añaden:**
      - `PaymentViewModel`: un toque pide y abre una vez cada cosa, con la dirección exacta; no se abrió y se reintenta; 409 ya confirmada, vencida, y pendiente o sin poder leerse; la vuelta con cada
        caso del punto 4, una transacción no aprobada **distinta** de la que vuelve, y que tras pagar otra vez la vieja no diga nada.
      - `CheckoutViewModel`: sigue confirmando, sin nada que enseñar, hasta que la página se abre.
      - `ReservationDetailViewModel`: sin sesión no pide nada y al entrar carga; al cerrarse la sesión olvida la reserva.
      - Modelo de `unapproved_payments`; la guarda sin sesión.
      - De pantalla: volver con un rechazo, pagar y que la dirección quede limpia; volver con una desconocida y contar tres preguntas y ninguna más; que pase a confirmada sin tocar nada; volver sin
        transacción; y, en `auth_flow_test.dart`, entrar desde esa página y volver a la misma reserva, y un 401 que no saca de ella.
      - **Las dos de dinero:** el detalle de una confirmada pinta la referencia y la fecha de su pago; y una vencida con `refund_due` pinta el aviso de devolución.
  14. **Criterio de aceptación:** `grep -rn "'_blank'" lib | wc -l` da 0 (hoy, 1); `grep -rn "'_self'" lib/services | wc -l`, 1 (hoy, 0); `grep -rn 'se abre aparte' lib | wc -l`, 0 (hoy, 1);
      `grep -rn '30 minutos' lib | wc -l`, 1 (hoy, 0); `grep -rnE 'requestCheckout|openCheckout' lib | wc -l`, 0; `grep -rn 'Router.neglect(' lib | wc -l`, 2 (hoy, 1);
      `grep -rn "_apiClient\." lib/services | wc -l` sigue en 32; los ADR 0004, 0005, 0006 y 0008, sin cambios; la comprobación de interfaz da 0; compuerta en PASS, con 430 pruebas y 77 `testWidgets`
      como mínimo (hoy, 423 y 72).
  15. **Parada visual: sí, en dos partes** (decidida por David, 17:29).
      - **En local, antes del PR,** a 375 y a 1280 px, pegando la dirección de vuelta con los datos reales de su base (`GET /reservas/mias/{id}`, `gateway_transaction_id`): un id de
        `unapproved_payments`; uno de `payments`; uno inventado; sin sesión; y una reserva de otra cuenta. "Estamos confirmando" y "no fue aprobado" solo salen con la reserva `pending`: el id
        inventado se prueba con una reserva recién creada, y un rechazo viejo comprueba que una reserva cerrada no habla del pago. Además: confirmar y pagar con un toque, desde los tres sitios.
      - **En `develop`, apenas entre el PR y antes de J:** un pago rechazado y uno aprobado, tocando "Volver al comercio" en los dos. Se mira que el id de la dirección aparezca en su lista: es lo único
        que nadie ha visto.
  16. **Fuera de alcance:** cancelar una reserva `(backlog FE-32)`; recuperar la contraseña; volver a la aplicación de Android desde el navegador; cambiar el backend.
      **Medido por la sesión antes de escribirla,** con los cambios hechos en una copia: formato 0, análisis 0, 437 pruebas y 77 `testWidgets`; ningún desborde a 320, 375, 599, 600, 899, 900 y 1280 px, con la
      letra a 1,0 y a 2,0; y las pantallas miradas en Chrome a 375 y a 1280 px, con datos inventados y una página de pago neutra: un toque, una sola pestaña y la dirección intacta. No corrió
      `tool/check.dart`, ni lo probó contra un backend, Wompi o Android.
  17. **ADR-0010.** Este texto entra en el commit de la fase; el del apartado I4 queda sustituido:
      ```markdown
      # ADR-0010 — El pago se abre en la misma pestaña, con un toque, y la vuelta solo afirma lo que dice la API

      - **Estado:** aceptada (David, 30 dic 2026, al aprobar la fase I4 del plan de FE-29; bitácora `2026-12-30`).
      - **Cambia:** los puntos 2, 3 y 4 de ADR-0006 (el 1 y el 5 siguen vigentes); el punto 5 de ADR-0004 y el punto 5 de ADR-0005, solo para la página de una
        reserva; y el punto 3 de ADR-0008, que contaba un único uso de `Router.neglect`.
      - **Ámbito:** cómo lleva el cliente a un turista a pagar, cómo vuelve y qué se le dice al volver.

      ## Contexto

      - David probó los dos toques el 29 dic: tras el primero sale un aviso "pero no pasa nada hasta el siguiente clic". HU-04 pide llevar al turista al pago al crear la
        reserva. Los dos toques existían porque un navegador bloquea una pestaña nueva que nadie pidió con un toque; en la misma pestaña esa razón no existe.
      - Wompi devuelve al turista a `/#/mis-reservas/<reserva>?id=<transacción>&env=test`, con un botón y no solo, tras pagar y tras un rechazo (ADR-0046 del backend).
        La página se carga de nuevo: el cliente solo conserva la sesión guardada.
      - El aviso de Wompi llega al backend unos siete segundos después de terminar el pago.
      - Wompi deja pagar otra vez en la misma página tras un rechazo. Una señal indirecta llamaría "rechazado" a quien acaba de pagar.
      - La sesión dura 30 minutos por defecto, como el plazo para pagar: quien vuelve puede no tenerla, también en su propio navegador. Y quien paga desde Android vuelve
        al navegador del teléfono, donde quizá nunca la abrió. Hoy los dos acaban en la portada y pierden la dirección de su reserva.
      - ADR-0006 dice que `launchUrl` responde `false` si el navegador bloquea la pestaña. En la web no es así: `url_launcher_web` 2.4.3 responde siempre `true`, salvo con
        esquemas prohibidos.

      ## Decisión

      1. **La misma pestaña.** `checkout_url` se abre con `webOnlyWindowName: '_self'` en la web, y en el navegador en Android. Se entrega tal como viene.
      2. **Un toque.** Crea la reserva si hace falta, pide el pago y abre la página. El total y el plazo se leen antes.
      3. **Se vuelve al detalle de la reserva que se pagó,** y se dice solo lo que dice la API. Una reserva confirmada manda sobre todo. Un rechazo se afirma solo de la
         transacción que trae la dirección, y solo si la API la da por no aprobada. Si la API no la conoce, "Estamos confirmando tu pago". Sin transacción no se afirma nada.
      4. **Mientras no la conoce, la página pregunta sola tres veces** (3, 5 y 8 segundos después de la anterior) y se detiene. Después queda el botón.
      5. **La transacción se gasta al volver a pagar:** sale de la dirección en la misma entrada del historial (`Router.neglect`), para que "atrás" no repita un rechazo viejo.
      6. **La página de una reserva pide la sesión ella misma y conserva su dirección,** también cuando un 401 la cierra. Al entrar, aparece la reserva. Las demás páginas
         siguen llevando a la portada. Un administrador también va a la portada: no tiene reservas.

      ## Consecuencias

      - Al salir a pagar se pierde lo que no esté en la dirección ni en la sesión guardada.
      - Depende de dos datos del backend: `redirect-url` y `unapproved_payments` (BE-105).
      - "30 minutos" queda escrito en el cliente, en un solo sitio, porque la API da la hora límite solo después de reservar. Decidido por David: si el ajuste del backend
        cambia, se corrige ahí.
      - Quien abra la dirección de una reserva sin sesión lee que tiene que entrar, en lugar de la portada. No revela nada: la API no se consulta hasta que haya sesión, y
        responde lo mismo a una reserva ajena que a una que no existe.
      - En Android, la aplicación relee la reserva al volver a primer plano, sin transacción: no afirma un rechazo.
      - Ninguna prueba automática comprueba que se abre en la misma pestaña: `url_launcher` se sustituye por un doble. Se comprueba con un `grep` y mirándolo.

      ## Alternativas descartadas

      - **Seguir con una pestaña nueva:** pide el segundo toque y deja dos pestañas de la aplicación.
      - **Deducir el rechazo de un cambio de referencia, o de que la reserva siga pendiente:** da falsos rechazos.
      - **Volver a la lista:** no dice cuál se pagó.
      - **Llevar a la portada a quien vuelve sin sesión:** acaba de pagar y no ve nada de su reserva.
      - **Preguntar sin tope, o solo con el botón:** lo primero no termina nunca si el aviso no llega; lo segundo deja "confirmando" un pago que ya entró.
      - **Un plazo sin número:** no miente si el ajuste cambia, pero no dice cuánto tiempo hay. David prefirió el número.
      ```
  18. **Commit:**
      ```text
      feat(payments): pay in the same tab and come back to the reservation

      Paying took two taps and left the tourist in another tab, on a page of
      Wompi that led nowhere (ADR-0010).
      - One tap creates the reservation, asks for its payment and opens the
        page of Wompi, which returns to that reservation.
      - A payment is told as not approved only when the API says so of the
        very transaction the tourist came back with. An unknown one is being
        confirmed, and the page asks again three times by itself.
      - The page of a reservation asks for a session and keeps its address:
        whoever comes back without one used to land on the cover.
      ```
  19. **Orden:** `/implementar-item FE-29`, solo cuando David lo diga. Línea base: 423 pruebas y 72 `testWidgets`. Se detiene en su parada visual.
- **Enmienda 17 (31 dic, 10:20 y 10:44): fase I6, el retoque tras la primera parte de la parada de I4.** **La escribe la sesión Mentor y vale desde que David hace el commit que la trae.**
  Va antes que J. Esta enmienda es la fase entera: no hay otro apartado de I6 en el plan. **Dice qué tiene que pasar y con qué pruebas, y no dicta código:** la sesión no hizo estos cambios en
  una copia, por decisión de avanzar; lo mide el auditor. David aprobó el aviso del rechazo a las 10:20, el límite de espera y el icono a las 10:44, y el
  texto de quien vuelve sin transacción a las 10:56.
  **De dónde sale** (visto por David en su equipo; bitácora `2026-12-31`): le rechazaron un pago, volvió con la flecha del navegador y "Actualizar estado" no cambió nada. Con la flecha la dirección
  no lleva la transacción, porque Wompi la crea después de que la página se fue; y sin transacción el cliente callaba, aunque la API ya la diera por no aprobada.
  1. **Un intento rechazado se dice también sin transacción en la dirección (ADR-0011).** Solo con la reserva `pending`:
     - **Al abrir o recargar la reserva** sin transacción, si `unapproved_payments` trae alguno: el aviso nuevo, la hora límite, "Pagar" (principal) y "Actualizar estado" (secundario). No pregunta sola.
     - **Al volver a una página que sigue abierta** (la flecha, o volver a primer plano en Android) o al tocar "Actualizar estado": si la API trae un rechazo **que no estaba cuando se tocó pagar,** el
       aviso nuevo, con los mismos botones. Si no trae ninguno nuevo, el texto de "sin transacción" del punto 2, con los botones de hoy ("Actualizar estado" y "Volver a la
       página de pago"): quien acaba de pagar bien después de un rechazo no debe leer otra vez el viejo.
     - Un rechazo se reconoce como nuevo por comparación con los que tenía la reserva al tocar pagar. Uno con `gateway_transaction_id` en `null` también cuenta como rechazo.
     - "Actualizar estado" funciona también desde el aviso nuevo, y pasa a confirmada, o al estado que dé la API, en cuanto ella lo diga.
     - **Con transacción en la dirección, nada cambia:** rechazada, "Este pago no fue aprobado"; desconocida, "Estamos confirmando tu pago" aunque haya otro rechazo.
     - Una reserva que no está `pending` nunca habla de un rechazo. Vale en los tres sitios donde sale el panel: confirmar, "Mis reservas" y el detalle. **La lista no trae `unapproved_payments`:** en su
       tarjeta el aviso solo puede salir después de volver, y ahí un rechazo anterior contaría como nuevo; se acepta, porque el texto sigue siendo cierto.
  2. **Textos:**

     | Dónde | Texto |
     |---|---|
     | Aviso nuevo, de tipo error, con su propia `Key('payment_attempt_not_approved')` | Un intento de pago no fue aprobado · Puedes intentarlo de nuevo. Si ya pagaste otra vez, actualiza en un momento. |
     | Su botón principal, el de hoy (`Key('payment_request')`) | Pagar |
     | Su botón secundario (`Key('payment_refresh')`) | Actualizar estado |
     | Volver **sin transacción** y sin rechazo nuevo; conserva `Key('payment_confirming')` y su tipo | Tu reserva sigue pendiente de pago · Si ya pagaste, actualiza en un momento. Si no, vuelve a la página de pago. |
     | Volver **con transacción** que la API no conoce | Estamos confirmando tu pago · Si ya pagaste, actualiza en un momento para ver el estado de tu reserva. (el de hoy, sin cambios) |

     **Por qué cambia el de volver sin transacción:** sin ella el cliente no sabe si la persona pagó. David volvió con la flecha sin pagar y leyó que se confirmaba su pago (31 dic, 10:46).

  3. **Una petición sin respuesta termina a los 30 segundos.** En `ApiClient`, para `get`, `post`, `put`, `patch` y `delete`; la subida de fotos (`postMultipart`) queda sin límite. Al cumplirse, el
     resultado es el de hoy cuando no llega respuesta: el mismo mensaje y sin `statusCode`. El plazo es una constante con nombre. Las pantallas no cambian: ya pintan ese fallo con "Reintentar". No se
     reintenta solo: reservar otra vez tras una espera agotada recibe el 409 que ya lleva a "Ver mi reserva", y pagar otra vez devuelve el mismo intento.
  4. **El icono** de "Ir a la página de pago" y "Volver a la página de pago" pasa de `Icons.open_in_new_outlined` a `Icons.credit_card_outlined`: en la web ya no se abre otra pestaña.
  5. **Archivos (7).** Primer commit, 5: `lib/view_models/payment_viewmodel.dart`, `lib/widgets/reservations/payment_panel.dart`, `test/payment_viewmodel_test.dart`, `test/booking_flow_test.dart` y
     `docs/adr/0011-un-intento-rechazado-se-dice-tambien-sin-transaccion.md`. Segundo, 2: `lib/abstractions/api_client.dart` y `test/api_client_test.dart`. Si hace falta
     `test/reservation_detail_viewmodel_test.dart`, se permite y se declara. Ninguna pantalla, ningún paquete y ningún ADR anterior se tocan.
  6. **Pruebas que cambian,** porque exigen lo que se corrige: en `payment_viewmodel_test.dart`, "without a transaction claims no payment was not approved, also when the API lists one"; en
     `booking_flow_test.dart`, "without a transaction shows the reservation as always, and asks for nothing by itself". Ninguna otra se cambia ni se borra: las de la vuelta con transacción siguen igual.
  7. **Pruebas que se añaden:**
     - `PaymentViewModel`: abierta con un rechazo y sin transacción, lo dice y no pregunta sola; al volver con un rechazo nuevo, lo dice; al volver solo con los que ya estaban, no habla de ellos y sigue esperando; desde el
       aviso, actualizar lleva a confirmada y pagar abre la página una vez; confirmada, cancelada o vencida con rechazos y sin transacción, no habla de ellos.
     - De pantalla, en `booking_flow_test.dart`: abrir la reserva con un rechazo pinta el aviso y los dos botones, y en un minuto la API se consulta una sola vez; volver a la aplicación con un rechazo nuevo
       cambia el texto de espera por el aviso.
     - `ApiClient`: una petición que nunca contesta termina a los 30 segundos con el mensaje de hoy y sin `statusCode`; una que tarda 29 llega bien. Sin esperar tiempo real y sin paquete nuevo.
  8. **Criterio de aceptación:** `grep -rn "Un intento de pago no fue aprobado" lib | wc -l` da 1 (hoy, 0); `grep -rn "Este pago no fue aprobado" lib | wc -l` sigue en 1;
     `grep -rn "Tu reserva sigue pendiente de pago" lib | wc -l` da 1 (hoy, 0); `grep -rn "Estamos confirmando tu pago" lib | wc -l` sigue en 1; `grep -rn "open_in_new_outlined" lib | wc -l`
     da 0 (hoy, 1); `grep -rn "\.timeout(" lib | wc -l` da 1 o más, y solo en `api_client.dart` (hoy, 0); `grep -rn "_apiClient\." lib/services | wc -l` sigue en 32; los ADR 0001 a 0010, sin
     cambios; la comprobación de interfaz da 0 sobre `payment_panel.dart`; compuerta en PASS, con 462 pruebas y 85 `testWidgets` como mínimo (hoy, 456 y 84).
  9. **Parada visual: sí.** A 375 y a 1280 px, en el equipo de David con su túnel: pagar con la tarjeta que se rechaza y volver con la flecha (el aviso sale al volver o al tocar "Actualizar estado"); recargar
     (el aviso sigue, con "Pagar"); volver con la flecha sin pagar ("Tu reserva sigue pendiente de pago"); pagar bien y volver con la flecha (no repite el rechazo viejo, y queda confirmada); el icono nuevo; y, con el backend detenido a mitad de una carga o sin contestar, "Reintentar".
     La segunda parte de la parada de I4, en `develop`, no cambia: va apenas entre el PR.
  10. **Fuera de alcance:** cancelar una reserva `(backlog FE-32)`; que la página pregunte sola sin transacción; un límite para la subida de fotos; la pantalla de carga de `web/index.html`; cambiar el backend.
  11. **ADR-0011.** Este texto entra en el primer commit:
      ```markdown
      # ADR-0011 — Un intento de pago rechazado se dice también sin la transacción en la dirección

      - **Estado:** aceptada (David, 31 dic 2026, al aprobar la fase I6 del plan de FE-29; bitácora `2026-12-31`).
      - **Cambia:** el punto 3 de ADR-0010, solo en su última frase ("Sin transacción no se afirma nada"). Lo demás de ADR-0010 sigue vigente.
      - **Ámbito:** qué se le dice de un pago rechazado a quien vuelve de Wompi sin usar su botón.

      ## Contexto

      - Wompi escribe su transacción en la dirección de vuelta solo si el turista toca "Volver al comercio". Con la flecha del navegador se vuelve a la dirección de la que
        se salió, que es anterior a la transacción. El cliente no puede leer lo que pasa en la página de Wompi.
      - David lo hizo el 31 dic: pago rechazado, flecha, y "Actualizar estado" no cambiaba nada. Volver con la flecha es un camino normal.
      - La API ya lo sabe: el detalle de la reserva trae `unapproved_payments`.
      - Wompi deja pagar otra vez en la misma página tras un rechazo. Entre ese segundo pago y su aviso, unos siete segundos, la API trae el rechazo y la reserva sigue
        pendiente: decir "tu pago no fue aprobado" sería falso para quien acaba de pagar bien.

      ## Decisión

      1. **Con la reserva pendiente y sin transacción en la dirección, el cliente dice que un intento no fue aprobado** si la API trae alguno, y ofrece pagar otra vez y
         actualizar. Habla de un intento, no del último pago, y dice qué hacer a quien ya pagó de nuevo: es cierto en los dos casos.
      2. **Tras tocar pagar, solo cuenta un rechazo que no estaba antes.** El cliente recuerda los que había mientras la página siga abierta; si se recarga, los cuenta todos.
      3. **Sin transacción y sin rechazo nuevo, no se afirma que haya un pago:** se dice que la reserva sigue pendiente, y qué hacer si ya se pagó y si no.
      4. **Con transacción en la dirección, y en una reserva que ya no está pendiente, nada cambia.**

      ## Consecuencias

      - Quien recarga una reserva pendiente con un rechazo viejo lo lee otra vez, hasta que pague, venza o se cancele. Es cierto y le da la salida.
      - Quien pagó bien después de un rechazo y recarga antes de que llegue el aviso lee el rechazo viejo durante unos segundos, con "Actualizar estado" a la vista.
      - El rechazo se dice en la página de la reserva y al volver; la lista de "Mis reservas" no lo sabe, porque la API no lo da ahí.

      ## Alternativas descartadas

      - **Callar sin transacción,** como hasta ahora: deja a quien vuelve con la flecha sin saber que su pago falló.
      - **Decir "tu pago no fue aprobado":** es falso para quien pagó otra vez en la misma página.
      - **Escribir algo propio en la dirección antes de salir:** la transacción no existe todavía, y la API no dice a qué intento pertenece cada rechazo.
      ```
  12. **Commits:**
      ```text
      fix(payments): tell of a rejected attempt without its transaction

      Whoever came back from Wompi with the arrow of the browser had no
      transaction in the address, so a rejected payment was never told and
      "Actualizar estado" seemed to do nothing (ADR-0011).
      - A pending reservation says that an attempt was not approved whenever
        the API lists one, and offers to pay again and to ask again.
      - After paying again, only a rejection that was not there before counts:
        an old one is not told to whoever has just paid.
      - Without a transaction nobody knows whether there was a payment, so the
        page says that the reservation is still pending instead of confirming.
      - The way to the payment page no longer carries the icon of a new tab.
      ```
      ```text
      fix(api): give up on a request that gets no answer

      A request that never got an answer left its page loading for ever, with
      no error and no way to try again.
      - Every request but the upload of photos ends after 30 seconds, with the
        message the client already has for no answer.
      ```
  13. **Orden:** `/implementar-item FE-29`. La fase está dada de alta en `progress.json`, después de `Fase_I4`, y `current_target` es `Fase_I6`: lo escribió la sesión Mentor con esta enmienda. **Línea base:**
      456 pruebas y 84 `testWidgets`. Se detiene en su parada visual; **J, K y L siguen sin correrse.**
- **Enmienda 18 (31 dic, 14:39): fase I7, la flecha del navegador lleva a la reserva y no a confirmarla otra vez.** **La escribe la sesión Mentor y vale desde que David hace el commit que la trae.**
  Va antes que J. Esta enmienda es la fase entera. **Dicta la forma, y está medida:** la sesión hizo estos cambios en una copia de `a70b3eb`, con 473 pruebas en verde, y los miró en Chrome a 1280 y a 375 px con una API falsa.
  David aprobó la opción A a las 14:39.
  **De dónde sale** (parada de I6, 31 dic, 11:49 a 12:03; bitácora `2026-12-31`): David pagó, volvió con la flecha y la página se cargó de cero. **Medido después, con el cliente compilado:** en la dirección de confirmar, una
  carga de cero ofrece "Confirmar y pagar" como si no hubiera reserva. Al tocarlo, quien no ha pagado lee "Ya tiene una reserva sin pagar…", y **quien ya pagó lee "La fecha elegida ya está reservada para este paquete",
  y esa reserva es la suya.** La API impide reservar dos veces; lo que falla es lo que se lee. Tampoco sale ahí el aviso del rechazo de I6, que la página del detalle sí da al cargar de cero.
  1. **Qué cambia (ADR-0012).** "Confirmar y pagar" sigue siendo un toque. La página de confirmar solo crea la reserva; en cuanto la API la da, **el detalle de esa reserva ocupa su lugar en la misma entrada del historial**
     (`Router.neglect`), muestra la reserva sin volver a pedirla, pide el pago y abre Wompi. Ejemplo: de `/paquetes/84/reservar?fecha=2027-01-18` se pasa a `/mis-reservas/47`, y de ahí a Wompi. La flecha vuelve a
     `/mis-reservas/47`, y otra vez la flecha, a `/paquetes/84`.
  2. **Se paga una sola vez por toque.** El encargo de pagar viaja en el `extra` de la navegación, con un tipo propio, y se pierde al recargar y al volver: ni la flecha, ni recargar, ni "adelante" llevan otra vez a Wompi. Nunca va
     en la dirección.
  3. **Cómo, por archivo:**
     - `lib/app_router.dart`: `class NewReservation` con la `Reservation` creada, junto a `EntryNotice`; `_newReservationIn(Object? extra)`, como `_noticeIn`; el detalle recibe `newReservation`, y la página de confirmar deja de
       recibir `urlOpenerService`.
     - `lib/view_models/checkout_viewmodel.dart`: solo crea. Pierde `UrlOpenerService` y `payment`; `reservation` es la que dio la API. Creada la reserva, `isConfirming` sigue en `true`: el botón no vuelve a activarse
       mientras cambia la página. Lo de después de un 409, 400 o 422 no cambia.
     - `lib/screens/checkout_screen.dart`: el botón llama a un `_confirm()` que espera al ViewModel y, si hay reserva y la página sigue abierta, navega con `Router.neglect`. Se van el aviso verde "Tu reserva está creada…", el
       título "Tu reserva", la fila "Estado" y el panel de pago.
     - `lib/view_models/reservation_detail_viewmodel.dart`: parámetro opcional `newReservation`; con él, la reserva y su pago están desde el principio, y `load()` no la pide.
     - `lib/screens/reservation_detail_screen.dart`: parámetro opcional `newReservation`; si viene, `initState` llama una vez a `pay()`. `didUpdateWidget` no lo vuelve a usar.
  4. **Lo que se pierde, aceptado por David:** la página "Tu reserva" con su aviso verde. Quien vuelve lee "Pendiente de pago" y el aviso que toque.
  5. **Archivos (9), en un commit:** los cinco de `lib/` del punto 3; `test/checkout_viewmodel_test.dart`, `test/reservation_detail_viewmodel_test.dart` y `test/booking_flow_test.dart`; y
     `docs/adr/0012-al-reservar-la-direccion-pasa-a-ser-la-de-la-reserva.md`. Ningún paquete y ningún ADR anterior se tocan.
  6. **Pruebas que cambian:**
     - En `checkout_viewmodel_test.dart` se va el grupo "the only tap" (6 pruebas): el pago ya no es de ese ViewModel, y lo que comprobaba pasa al detalle y a las de pantalla. Las demás pierden lo del pago; la que
       crea la reserva exige ahora que siga confirmando, y la del servicio real, una sola petición.
     - En `booking_flow_test.dart`, tres buscan claves que se van (`checkout_reservation_created` y el total en `checkout_summary`): buscan las del detalle (`reservation_detail`, `reservation_data`) y, en la del toque único, la dirección
       nueva. Lo demás que exigen no se afloja.
  7. **Pruebas que se añaden (4):**
     - `ReservationDetailViewModel`: con una reserva recién creada, no la pide a la API ni paga por su cuenta; si pedir el pago falla, reintentar pide solo el pago.
     - De pantalla: tras confirmar, el navegador recibe una sola dirección, la del detalle, y como reemplazo; y abrir otra vez esa dirección no pide otro pago ni abre nada. Y quien sale antes de que la API responda no
       es llevado a pagar.
     - **Medido en la copia:** quitar `Router.neglect`, no pagar al llegar al detalle, o pagar siempre al abrirlo hace fallar alguna.
  8. **Criterio de aceptación** (los números, medidos en la copia): `grep -rn "Router.neglect(" lib | wc -l` da 3 (hoy, 2); `grep -rn "NewReservation(" lib | wc -l` da 2 (hoy, 0);
     `grep -rn "checkout_reservation_created" lib test | wc -l` da 0 (hoy, 3); `grep -rn "PaymentPanel(viewModel" lib | wc -l` da 2 (hoy, 3);
     `grep -n "UrlOpener" lib/screens/checkout_screen.dart lib/view_models/checkout_viewmodel.dart | wc -l` da 0 (hoy, 3); `grep -rn "_apiClient\." lib/services | wc -l` sigue en 32; los ADR 0001 a 0011, sin cambios; la comprobación de
     interfaz da 0 sobre las dos pantallas; compuerta en PASS, con 473 pruebas y 89 `testWidgets` como mínimo (hoy, 475 y 87: se van 6 y entran 4).
  9. **Parada visual: sí,** y sirve también para lo que falta de la de I6. En el equipo de David, con su túnel y con `flutter run --release -d web-server --web-port 3000`, a 1280 y a 375 px: "Confirmar y pagar" y volver con la flecha
     sin pagar; pagar con la tarjeta que se rechaza y volver con la flecha; recargar; pagar bien y volver con la flecha. En las cuatro la dirección es la de la reserva y nada lleva otra vez a Wompi.
     **Sin `--release` no se prueba esta vuelta:** `flutter run` deja de servir la página si se pasa un rato fuera de ella (medido: 60 segundos), y no es un fallo de la aplicación.
  10. **Fuera de alcance:** cancelar una reserva `(backlog FE-32)`; el texto de la API cuando la fecha está tomada; que la lista de "Mis reservas" hable de un rechazo; cambiar el backend.
  11. **ADR-0012.** Este texto entra en el commit:
      ```markdown
      # ADR-0012 — Al reservar, la dirección pasa a ser la de la reserva

      - **Estado:** aceptada (David, 31 dic 2026, al aprobar la fase I7 del plan de FE-29; bitácora `2026-12-31`).
      - **Cambia:** el punto 3 de ADR-0008, que contaba los usos de `Router.neglect` (ADR-0010 añadió el segundo; este es el tercero). Lo demás de ADR-0008, ADR-0010 y ADR-0011 sigue vigente.
      - **Ámbito:** qué dirección queda en el navegador cuando un turista confirma una reserva y sale a pagarla.

      ## Contexto

      - El pago se abre en la misma pestaña (ADR-0010). Con la flecha del navegador se vuelve a la dirección de la que se salió, que era la de confirmar.
      - El navegador a veces conserva la página en memoria y a veces la carga de cero, y el cliente no lo decide. De cero, la página de confirmar no sabe que ya hay una reserva y ofrece crearla otra vez.
      - La API no deja reservar dos veces, pero a quien acaba de pagar le contesta que la fecha ya está reservada, sin decir que es suya.

      ## Decisión

      1. **En cuanto la API crea la reserva, su página ocupa el lugar de la de confirmar,** en la misma entrada del historial (`Router.neglect`), y es ella la que lleva a pagar. Sigue siendo un toque.
      2. **El encargo de pagar viaja en el `extra` de la navegación, no en la dirección.** Se pierde al recargar y al volver: nadie es llevado a pagar dos veces por un solo toque.
      3. **La página de confirmar solo crea.** Lo que pasa con el pago se dice en un solo sitio, la página de la reserva, también cuando falla.

      ## Consecuencias

      - Volver con la flecha dice lo mismo con la página en memoria que cargada de cero.
      - "Atrás" desde la reserva lleva al paquete, y no a confirmarla. En Android, y con la flecha de la página, a "Mis reservas".
      - Se pierde la página "Tu reserva" con su aviso de reserva creada.
      - Quien cierra la página de confirmar antes de que la API conteste no es llevado a pagar: la reserva está en su lista.

      ## Alternativas descartadas

      - **Dejar la dirección y preguntar a la API, al abrir, si esa reserva ya existe:** añade una consulta cada vez y deja dos páginas que cuentan lo mismo.
      - **Escribir en la dirección que hay que pagar:** recargar o volver llevaría otra vez a Wompi.
      - **Impedir que el navegador cargue de cero:** no está en manos del cliente.
      ```
  12. **Commit:**
      ```text
      fix(payments): hand over to the reservation before paying it

      The payment page opens in the same tab, so the arrow of the browser led
      back to the address that confirms a booking. Loaded from scratch, that
      page offered to book again, and whoever had just paid was told that the
      day was taken: by themselves (ADR-0012).
      - The page of the new reservation takes the place of that one in the
        history of the browser, and is the one that takes the tourist to pay.
      - The order to pay travels with the navigation and not in the address:
        neither a reload nor coming back takes anyone to pay again.
      - The page that confirms only creates the reservation, so what happens to
        a payment is told in a single place.
      ```
  13. **Orden:** `/implementar-item FE-29`. La fase está dada de alta en `progress.json`, después de `Fase_I6`, y `current_target` es `Fase_I7`: lo escribió la sesión Mentor con esta enmienda, con el permiso de David. **Línea base:**
      475 pruebas y 87 `testWidgets`. Se detiene en su parada visual; **J, K y L siguen sin correrse.**
- **Enmienda 19 (31 dic, 16:50): fase I8, el turista cancela su reserva, y los dos textos legales en el pie.** **La escribe la sesión Mentor y vale desde que David hace el commit que la trae.** Va antes que J. Esta enmienda es la
  fase entera: `(backlog FE-32)` y `(backlog FE-37)`, las dos de severidad Media. **Dicta la forma, y está medida:** la sesión la hizo en una copia de `0ef1592`, con 491 pruebas en verde, y la miró en Chrome a 1280 y a 375 px con una API falsa.
  David decidió (16:50): que van como fase de FE-29 por enmienda; que con la reserva para hoy no se ofrece cancelar; y que los textos legales abren la hoja del registro. De antes: se cancela también una pagada, viendo cuánto se
  devuelve, y al eliminar la cuenta se pide cancelar primero (30 dic); y los enlaces van en el pie (31 dic, 15:44).
  **Ejemplo.** Una reserva para el 20 de enero, pagada, de $240.000. El turista la abre, toca "Cancelar reserva" y lee "Se te devolverá $192.000". Dice que sí: la reserva pasa a "Cancelada" y la página dice "Devolución pendiente", hasta que un
  administrador la marque. Esos $192.000 los da la API; el cliente no los calcula.
  1. **Contrato** (backend, `docs/para-el-cliente.md`, bloques 1 y 12; `app/schemas/reservation_detail.py`). `GET /reservas/mias/{id}` trae `can_cancel`, `refund_if_cancelled` (`"192000.00"`, `"0.00"` o `null`), `refund_amount` y `refunded_at`.
     La lista y la respuesta de crear una reserva no los traen. `PATCH /reservas/{id}/cancelar` con `{"expected_refund": "192000.00"}`: 200 con `id`, `status` y `refund_amount`; 409, no se canceló nada; 404, no es suya.
     `GET /usuarios/terminos` y `GET /usuarios/politica-de-datos`, sin sesión: `{version, text}`.
  2. **Criterios de aceptación de `(backlog FE-32)`,** que David confirma al aprobar esta enmienda:
     - (a) El detalle de una reserva ofrece "Cancelar reserva" cuando la API dice `can_cancel`, esté pagada o no. La lista no lo ofrece.
     - (b) Antes del sí se lee cuánto se devuelve, también si es $0. Es el valor de la API, y vuelve a ella tal como llegó: **se envía el que la persona leyó,** aunque la API haya dicho otro después.
     - (c) Tras el 200 se vuelve a pedir la reserva: "Cancelada", sin forma de pagarla. Si esa lectura falla, se dice que quedó cancelada y se puede reintentar.
     - (d) Ante un 409 se muestra el mensaje de la API y se vuelve a pedir la reserva. Sin respuesta, se dice y nada cambia.
     - (e) Una cancelada con devolución dice cuánto se debe y, cuando está hecha, desde cuándo. No promete un plazo ni dice que vuelve por la pasarela.
     - (f) Con la reserva para hoy (día de Colombia) no hay botón: una línea dice hasta cuándo se podía y da el correo de ASOPRADO como enlace. Una pasada no dice nada.
     - (g) **No se ofrece mientras un pago va en camino:** al salir a pagar, y en "Estamos confirmando tu pago" con transacción. Vuelve en cuanto la API dice qué pasó. Cancelar ahí dejaría un pago entero por devolver, que hoy nadie puede
       marcar como devuelto (BE-71 del backend).
     - (h) "Eliminar mi cuenta" mira antes `GET /reservas/mias`, sin `group`. Con una reserva de mañana en adelante no elimina: pide cancelarla y lleva a ella. Si no se pudieron leer, no elimina y lo dice.
     - (i) **Si las únicas reservas son para hoy, tampoco elimina:** dice que ya no se pueden cancelar y que podrá eliminar la cuenta a partir de mañana, sin ofrecer ir a cancelarlas. Decidido por David (17:25: "B"), frente a dejar eliminarla
       con un aviso: el costo es un día de espera, y nadie pierde el acceso a su reserva el día de la visita.
  3. **Criterios de aceptación de `(backlog FE-37)`:**
     - (a) El pie lleva "Términos y condiciones" y "Política de privacidad", como enlaces, en todas las páginas que tienen pie, con y sin sesión.
     - (b) Cada uno abre la hoja del registro con el texto de la API, con su carga y su error con "Reintentar". Ningún texto legal se escribe en el cliente, y la versión no se muestra.
  4. **Textos:**

     | Dónde | Texto |
     |---|---|
     | Botón del detalle y del sí; secundarios, de peligro | Cancelar reserva |
     | Pregunta | ¿Cancelar esta reserva? |
     | El no. **No dice "Cancelar":** en esa pregunta se entendería al revés | Conservarla |
     | Sin pagar | La fecha quedará libre. No hay ningún pago aprobado, así que no hay dinero que devolver. Si acabas de pagar, espera a que tu pago se confirme. |
     | Pagada: rótulo y valor, en `h2` | Se te devolverá · $192.000 |
     | Pagada, con devolución | De los $240.000 que pagaste. La devolución la hace ASOPRADO por fuera de esta aplicación. La fecha quedará libre y no podrás deshacerlo. |
     | Pagada, con $0 | Pagaste $240.000 y ya pasó el plazo para recibir una devolución. La fecha quedará libre y no podrás deshacerlo. |
     | Recién cancelada, sin devolución (éxito) | Tu reserva quedó cancelada · La fecha quedó libre. Ya puedes hacer otra reserva. |
     | Con devolución sin hacer (informativo) | Devolución pendiente · ASOPRADO te devolverá $192.000 por fuera de esta aplicación. Cuando quede hecha, lo verás aquí. |
     | Con devolución hecha (éxito); sin punto final, por el de "p. m." | Devolución hecha · ASOPRADO registró la devolución de $192.000 el 5 de enero de 2027, 10:30 a. m. |
     | Cancelada, y no se pudo volver a leer | Tu reserva quedó cancelada, pero no pudimos volver a cargarla. |
     | Para hoy | Una reserva se puede cancelar hasta el día anterior. Si necesitas ayuda, escríbenos a asoprado2008@yahoo.es (enlace; `AppFooter.contactEmail`) |
     | Eliminar la cuenta, con una | Primero cancela tu reserva · Tienes una para el 18 de enero de 2027. Eliminar tu cuenta no la cancela, y después ya no podrías hacerlo. · Ahora no · Ver mi reserva |
     | Con varias | Primero cancela tus reservas · Tienes reservas activas. Eliminar tu cuenta no las cancela, y después ya no podrías hacerlo. · Ahora no · Ver mis reservas |
     | Eliminar la cuenta, solo con reservas para hoy | Tienes una reserva para hoy · Las reservas del mismo día ya no se pueden cancelar. Podrás eliminar tu cuenta a partir de mañana. · Entendido |

  5. **Cómo, por archivo.** Primer commit:
     - `lib/models/reservation_model.dart`: `canCancel` (`false` si no llega), `refundIfCancelled` **como texto, sin convertirlo,** `refundAmount` y `refundedAt`.
     - `lib/services/reservation_service.dart`: `cancelReservation(id, expectedRefund)`. `lib/utils/date_formatter.dart`: `todayInColombia()` (UTC menos cinco horas, sin la zona del aparato).
     - `lib/view_models/reservation_detail_viewmodel.dart`: `canCancel`, `isTooLateToCancel`, `isCancelling`, `wasJustCancelled`, `cancelErrorMessage` y `cancel(expectedRefund)`. Repetido mientras dura, no hace nada. Al volver a leer la reserva cierra
       su `PaymentViewModel`, y con él la pregunta en espera. Si la sesión se cierra, lo olvida todo.
     - `lib/widgets/reservations/cancel_section.dart`, nuevo: el botón, su pregunta, la línea de hoy y los avisos. Al final de la página en teléfono, a todo el ancho; en escritorio, bajo los datos de la reserva, a la izquierda.
     - `lib/screens/reservation_detail_screen.dart` lo pinta. `lib/view_models/profile_viewmodel.dart` recibe `ReservationService` y gana `fetchActiveReservations()`, que da `null` si falla; `lib/screens/profile_screen.dart` pregunta antes de su
       diálogo, que no cambia; `lib/app_router.dart` le pasa el servicio.
     Segundo commit:
     - `lib/view_models/legal_text_viewmodel.dart` y `lib/widgets/common/legal_text_sheet.dart`, nuevos. `lib/widgets/auth/terms_sheet.dart` admite otro contenido mientras no hay texto; el registro no cambia lo que hace, y toma los dos
       títulos del mismo sitio (`lib/widgets/auth/register_form.dart`).
     - `lib/widgets/common/app_footer.dart`: los dos enlaces (`AppLink.onForest`, `Key('foot_terms')` y `Key('foot_privacyPolicy')`), centrados sobre la frase final. `lib/widgets/common/app_shell.dart` abre la hoja y recibe `userService`, opcional;
       `lib/screens/catalog_screen.dart` y `lib/app_router.dart` se lo pasan a la portada, para poder probarlo.
  6. **Archivos (23; el tope es 25):** los 16 de `lib/` del punto 5; `test/models_test.dart`, `test/reservation_detail_viewmodel_test.dart`, `test/profile_viewmodel_test.dart`, `test/booking_flow_test.dart`, `test/auth_flow_test.dart` y
     `test/ui_render_test.mocks.dart`, que se regenera (`dart run build_runner build`); y `docs/adr/0013-el-turista-cancela-desde-su-reserva-y-antes-de-eliminar-su-cuenta.md`. Ningún paquete y ningún ADR anterior se tocan.
  7. **Pruebas que cambian, dos:**
     - `profile_viewmodel_test.dart`: el constructor de `ProfileViewModel` recibe el servicio de reservas.
     - `booking_flow_test.dart`, "the bar is at the bottom of the window at the top of the page, and at its end it is on top of the foot": con el pie más alto, `BookingDates` queda fuera de la ventana y el buscador no lo encuentra. Pasa a
       `find.byType(BookingDates, skipOffstage: false)`. Lo que exige no cambia.
  8. **Pruebas que se añaden (17 en la copia):**
     - Modelo: las cuatro claves, y una reserva sin ellas no se puede cancelar.
     - `ReservationDetailViewModel`: envía el texto de la API, vuelve a leer y cierra el pago; un segundo toque no envía nada; envía lo que la persona leyó; 409; sin respuesta; cancelada y sin poder leerse, y el reintento; no se ofrece con un pago en
       camino y sí cuando la API lo da por no aprobado; y el día de hoy, frente a ayer y a una cancelada.
     - `ProfileViewModel`: da las reservas activas; si falla da `null`, y no una lista vacía.
     - De pantalla, en `booking_flow_test.dart`: una pagada enseña el valor antes del sí y envía ese mismo; "Conservarla" no envía nada, y cancelar una sin pagar quita el panel de pago. En `auth_flow_test.dart`: eliminar la cuenta con una reserva
       por delante lleva a ella y no elimina; con una para hoy, tampoco; sin ninguna, pregunta como siempre; y el pie abre los dos textos sin sesión, con su error y su reintento.
  9. **Criterio de aceptación** (medido en la copia; entre paréntesis, hoy): `grep -rn "/cancelar" lib | wc -l` da 1 (0); `grep -rn "refund_if_cancelled" lib | wc -l`, 1 (0); `grep -rn "_apiClient\." lib/services | wc -l`, 33 (32);
     `grep -rn "asoprado2008" lib | wc -l` sigue en 1; `grep -rn "borrador" lib | wc -l` sigue en 0; `grep -rnE "36 horas|80 ?%|0\.80?\b" lib | wc -l` sigue en 1: el cliente no calcula la devolución; `grep -rn "LegalText.values" lib | wc -l`, 1 (0);
     `grep -rnE "'(Términos y condiciones|Política de privacidad)'" lib | wc -l` sigue en 2; los ADR 0001 a 0012, sin cambios; la comprobación de interfaz da 0 sobre los archivos de `lib/screens/` y `lib/widgets/` que se tocan; compuerta en PASS, con
     491 pruebas y 95 `testWidgets` como mínimo (474 y 89).
  10. **Parada visual: sí,** a 1280 y a 375 px, en el equipo de David con su backend: cancelar una sin pagar y reservar otra enseguida; cancelar una pagada para dentro de tres días o más; la misma reserva en dos pestañas, cancelada en una y después en
      la otra; volver a la lista tras cancelar; una reserva para hoy; eliminar una cuenta con una reserva por delante; y los dos enlaces del pie, con y sin sesión. **En teléfono, mirar si el aviso de un 409 queda a la vista.**
  11. **Fuera de alcance, y declarado:**
      - Marcar una devolución como hecha: es de la J `(backlog FE-35)`. Hasta entonces, "Devolución hecha" solo se ve si se marca por la API.
      - Quien cancela una pagada y después elimina su cuenta deja de ver su devolución. El backend sugiere avisarlo; la lista no dice qué canceladas tienen una pendiente, y habría que pedir el detalle de cada una.
      - Una reserva recién creada no ofrece cancelar hasta que se vuelve a leer: la respuesta de crearla no trae `can_cancel`.
      - Enlazar los términos además desde pagar y desde cancelar: esas páginas ya tienen el pie.
      - Quien llame directo a la API puede eliminar su cuenta con reservas: el backend no lo impide (su BE-85).
  12. **Lo que la sesión no midió:** `tool/check.dart`, un backend de verdad, Wompi ni Android; y no rompió el código a propósito para ver si cada prueba falla. Ningún desborde a 320, 375, 599, 600, 899, 900 y 1280 px, con la letra a 1,0 y a 2,0, en el
      detalle y su pregunta; el perfil y la hoja legal, solo mirados a 1280 y a 375 px.
  13. **ADR-0013.** Este texto entra en el primer commit:
      ```markdown
      # ADR-0013 — El turista cancela desde su reserva, y antes de eliminar su cuenta

      - **Estado:** aceptada (David, 31 dic 2026, al aprobar la fase I8 del plan de FE-29; bitácora `2026-12-31`).
      - **Ámbito:** cuándo ofrece el cliente cancelar una reserva, qué envía y qué pide antes de eliminar una cuenta. La regla de la devolución es del backend (su ADR-0047).

      ## Contexto

      - La API dice en el detalle si una reserva se puede cancelar y cuánto se devuelve, y al cancelar exige recibir ese mismo valor: si cambió, responde 409.
      - Un pago tarda unos siete segundos en llegar a la API. Si se cancela en ese rato, el pago se debe entero, y hoy nadie puede marcar esa devolución.
      - Eliminar una cuenta no cancela sus reservas: siguen ocupando su fecha, y ya nadie puede entrar a cancelarlas. El backend no lo impide (David, 30 dic).
      - Una reserva para hoy sigue activa y ya no se puede cancelar.

      ## Decisión

      1. **Se cancela desde el detalle,** pagada o no, cuando la API lo permite, y viendo antes cuánto se devuelve, también si es cero.
      2. **El valor viaja como texto, tal como llegó, y es el que la persona leyó.** El cliente no lo calcula ni lo cambia por uno más nuevo.
      3. **No se ofrece mientras un pago va en camino.** Vuelve en cuanto la API dice qué pasó con él.
      4. **Eliminar la cuenta mira antes las reservas de hoy en adelante.** Con alguna que se pueda cancelar, lleva a ella y no elimina. Con solo una para hoy, pide esperar a mañana. Si no se pueden leer, tampoco elimina.

      ## Consecuencias

      - Nadie cancela creyendo que recibe otra cantidad.
      - Quien vuelve de Wompi con la flecha, sin transacción, sí puede cancelar aunque acabe de pagar: el cliente no lo sabe. La pregunta le pide esperar a que el pago se confirme.
      - Lo de la cuenta lo garantiza solo la pantalla: quien llame directo a la API se lo salta.
      - Quien quiera eliminar su cuenta el día de su reserva espera hasta el día siguiente.

      ## Alternativas descartadas

      - **Cancelar también desde la lista:** no trae si se puede ni cuánto se devuelve; habría que pedir cada detalle.
      - **Calcular la devolución en el cliente:** repite una regla del backend, y las dos pueden separarse.
      - **Eliminar la cuenta y avisar de que la reserva queda puesta:** deja una reserva que su dueño ya no puede ver.
      ```
  14. **Commits:**
      ```text
      feat(reservations): let a tourist cancel a reservation

      A tourist who changed their mind could only wait for the reservation to
      expire, and the API already told them to cancel it (ADR-0013).
      - The page of a reservation offers it when the API allows it, and shows
        what is given back before the yes, also when it is nothing.
      - The amount goes back as the API wrote it and as the person read it: if
        it is no longer that one nothing is cancelled, and the page shows the
        new one.
      - It is not offered while a payment is on its way.
      - A cancelled one says what is owed and when it was given back.
      - Deleting the account asks to cancel first: it cancels nothing, and
        nobody could do it afterwards.
      ```
      ```text
      feat(legal): link the terms and the data policy from the foot

      Only the sign-up opened the two texts, so whoever had an account, or
      was only looking, could not find them (RNF-01).
      - The foot of every page links to both, with or without a session.
      - They open the sheet of the sign-up with the text of the API, which now
        has a state while it arrives and one when it does not.
      ```
  15. **Orden:** `/implementar-item FE-29`. La fase está dada de alta en `progress.json`, después de `Fase_I7`, y `current_target` es `Fase_I8`: lo escribió la sesión Mentor con esta enmienda, por instrucción de David. **Línea base:** 474 pruebas y 89
      `testWidgets`. Se detiene en su parada visual; **J, K y L siguen sin correrse.**
- **Enmienda 20 (2 ene, 08:21): fase I9, recuperar la contraseña, y dos arreglos de la parada de I8.** **La escribe la sesión Mentor y vale desde que David hace el commit que la trae.** Va antes que J. Esta enmienda es la fase entera:
  `(backlog FE-36)`, Alta, con `(backlog FE-17)`, Baja. La sesión hizo un prototipo en una copia de `f0a7df0` para comprobar que la forma funciona; **el código y las pruebas los escribe el ejecutor.**
  David decidió: que va como fase de FE-29 por enmienda (31 dic, 16:50), y que entran los dos arreglos, el aviso de la pantalla del logo y la frase de "reservas activas" (2 ene, 08:21).
  **Ejemplo.** Una turista escribe su correo para entrar, no recuerda la contraseña y toca "¿Olvidaste tu contraseña?". Encuentra su correo ya puesto, toca "Enviar enlace" y lee que revise su buzón. El enlace del correo abre la página nueva;
  escribe la contraseña dos veces, lee que cambió e inicia sesión con ella.
  1. **Contrato** (backend, `docs/para-el-cliente.md`, bloque 13; `app/schemas/user.py`, sobre `92502db`). Las dos rutas van sin sesión y nunca responden 401.
     - `POST /usuarios/recuperar-contrasena` con `{"email"}`: siempre 200 con el mismo `message`, haya cuenta o no. Entre dos enlaces pasan 60 segundos, y la respuesta no lo distingue.
     - `POST /usuarios/restablecer-contrasena` con `{"token", "new_password"}`: 200 con `message`, sin token de sesión; 400, el enlace venció, se usó o es falso; 422 con `raw_field` `new_password`, y el enlace sigue sirviendo, o `token`.
     - El enlace del correo abre `/restablecer-contrasena?token=…`.
     - **Los espacios de los extremos.** El bloque 13 pide no recortarlos, y el registro de la misma API sí los recorta (`UserBase`, `str_strip_whitespace`; Residual 1 del plan de BE-110). Si el cliente dejara de recortarlos al entrar, quien se
       registró escribiendo un espacio de más no entraría. **Por eso el cliente los recorta en los tres sitios:** registro, recuperación e inicio de sesión.
  2. **Criterios de aceptación de `(backlog FE-36)` y `(backlog FE-17)`,** que David confirma al aprobar esta enmienda:
     - (a) `/recuperar-contrasena` pide el correo, envía la petición y muestra el `message` de la API como algo informativo. El cliente no dice si hay cuenta. El formulario se queda, para pedir otro enlace. Un correo mal escrito no se envía.
     - (b) Llega con el correo que la persona ya había escrito para iniciar sesión. Ese correo no va en la dirección.
     - (c) `/restablecer-contrasena?token=…` abre con y sin sesión, con solo el logo en la barra, y pide la contraseña dos veces con las reglas del registro a la vista. Sin token, lleva a `/recuperar-contrasena`.
     - (d) 200: se cierra la sesión guardada en ese aparato, sin el aviso de "Tu sesión terminó"; se muestra el `message` y "Iniciar sesión", que lleva a entrar y quita el token de la dirección.
     - (e) 400, o 422 del `token`: se muestra el motivo y, en lugar del formulario, el de pedir otro enlace. La sesión no se toca.
     - (f) 422 de `new_password`: el mensaje sale entero bajo su campo, también a 375 px, con el cursor ahí. No se reenvía la misma.
     - (g) Sin respuesta o con un 5xx: se dice y se puede reintentar con lo escrito. No se ofrece otro enlace: ese todavía sirve.
     - (h) Otro enlace abierto en la misma pestaña empieza de nuevo.
     - (i) Los espacios de los extremos no cuentan en ninguno de los tres sitios. Hay una prueba del inicio de sesión que lo fija.
     - (j) `web/index.html` declara `no-referrer` para todo el cliente, y las peticiones a la API siguen funcionando.
  3. **Criterios de aceptación de los dos arreglos:**
     - (a) Si a los 30 segundos la aplicación no ha arrancado, la pantalla del logo lo dice y ofrece "Reintentar", que recarga. La descarga sigue por detrás: si termina, la aplicación abre como siempre. En una carga normal no se ve nunca.
     - (b) Al eliminar la cuenta con varias reservas, el aviso dice que las pagadas también cuentan.
  4. **Textos:**

     | Dónde | Texto |
     |---|---|
     | Pedir el enlace: título, ayuda y botón | Recuperar contraseña · Escribe el correo de tu cuenta. Ahí te llegará un enlace para crear una contraseña nueva. · Enviar enlace |
     | Página del enlace: título, el mismo en todos sus estados | Restablecer contraseña |
     | Página del enlace: ayuda | Con ella volverás a iniciar sesión. Al cambiarla se cierran las sesiones abiertas de tu cuenta. |
     | Campos y botón | Contraseña nueva · Confirmar contraseña · Cambiar mi contraseña |
     | Cambiada: botón | Iniciar sesión |
     | Enlace rechazado, bajo el motivo | Pide otro enlace · Escribe el correo de tu cuenta. · Enviar enlace |
     | Logo, a los 30 segundos | Está tardando más de lo normal. Revisa tu conexión. · Reintentar |
     | Eliminar la cuenta, con varias | Tienes reservas activas, pagadas o por pagar. Eliminar tu cuenta no las cancela, y después ya no podrías hacerlo. |

  5. **Cómo.** Primer commit:
     - `lib/services/auth_service.dart`: `requestPasswordReset(email)` y `resetPassword(token:, newPassword:)`.
     - `lib/view_models/password_reset_viewmodel.dart`, nuevo: las dos peticiones y sus estados, para las dos páginas. Cierra la sesión con `destroySession()`.
     - `lib/widgets/auth/email_link_form.dart`, nuevo: el formulario "escribe tu correo y pide un enlace", sacado de `resend_verification_form.dart`, que pasa a usarlo y no cambia lo que hace ni sus claves. Así no hay dos copias.
     - `lib/screens/password_screen.dart`, rehecha; `lib/screens/new_password_screen.dart`, nueva, con el orden de `verification_screen.dart`. Al cambiar de estado la página vuelve a su inicio, con su margen: no repetir los 40 px de más de `(backlog FE-34)`.
     - `lib/app_router.dart`: la dirección, su guarda y el correo escrito, que viaja en `extra` con un tipo propio, como `EntryNotice`. `lib/screens/auth_screen.dart` lo manda.
     - `lib/view_models/login_viewmodel.dart`: solo un comentario que dice por qué recorta. `lib/theme/app_theme.dart`: `errorMaxLines` pasa de 2 a 6; con 2, el mensaje del 422 se corta a 375 px.
     - `web/index.html`: la etiqueta `referrer`.
     Segundo commit: `web/index.html`, el aviso de los 30 segundos, sin descargar nada y con la fuente del sistema; y la frase de `lib/screens/profile_screen.dart`.
  6. **Archivos (18; el tope es 21):** los 11 de `lib/` del punto 5; `web/index.html`; `test/password_reset_viewmodel_test.dart`, nuevo; `test/app_router_test.dart`, `test/auth_flow_test.dart`, `test/login_viewmodel_test.dart` y
     `test/ui_render_test.mocks.dart`, que se regenera; y el ADR-0014. Ningún paquete y ningún ADR anterior se tocan. Ninguna prueba de hoy tiene que cambiar lo que exige.
  7. **Pruebas que se añaden:** una por cada letra del punto 2, menos la (j), y por la (b) del punto 3. Y una que pide la auditoría de I8 `(backlog FE-34)`: si al eliminar la cuenta no se pueden leer las reservas, lo dice, no pregunta y no elimina.
  8. **Criterio de aceptación** (entre paréntesis, hoy): `grep -rn "contrasena" lib/services | wc -l` da 2 (0); `grep -rn "_apiClient\." lib/services | wc -l`, 35 (33); `grep -c "no-referrer" web/index.html`, 1 (0);
     `grep -rn "pagadas o por pagar" lib | wc -l`, 1 (0); los ADR 0001 a 0013, sin cambios; la comprobación de interfaz da 0; compuerta en PASS, con 510 pruebas y 99 `testWidgets` como mínimo (495 y 95).
  9. **Parada visual: sí,** a 1280 y a 375 px, en el equipo de David con su backend y un correo de verdad: pedir el enlace desde iniciar sesión; cambiar la contraseña y entrar con ella; abrir el enlace ya usado y pedir otro; hacerlo con la sesión abierta; y
     la pantalla del logo a los 30 segundos. Estas son las pruebas 7, 8 y 9 de las diez que pidió el backend, que después se repiten en `develop`.
  10. **Fuera de alcance, y declarado:** cambiar la contraseña con la sesión abierta (BE-52 del backend); avisar al administrador que cambia el correo de un turista, que es de la L; y los mensajes de la API, que tratan de usted. Quien ponga por la API,
      sin el cliente, una contraseña con espacios en los extremos no podrá entrar por el cliente.
  11. **ADR-0014.** Este texto entra en el primer commit, en `docs/adr/0014-la-contrasena-se-recupera-con-el-enlace-del-correo-y-sus-espacios-no-cuentan.md`:
      ```markdown
      # ADR-0014 — La contraseña se recupera con el enlace del correo, y los espacios de sus extremos no cuentan

      - **Estado:** aceptada (David, 2 ene 2027, al aprobar la fase I9 del plan de FE-29; bitácora `2027-01-02`).
      - **Ámbito:** qué hace el cliente con el enlace que recupera una contraseña, y cómo envía una contraseña. Las reglas del enlace son del backend (su ADR-0048).

      ## Contexto

      - La API responde lo mismo haya cuenta o no, y al cambiar la contraseña cierra todas las sesiones de esa cuenta.
      - El enlace trae un token en la dirección, y puede abrirse en un navegador con la sesión de otra persona.
      - La API quita los espacios de los extremos al registrar una cuenta, y no los quita al restablecer la contraseña ni al iniciar sesión.

      ## Decisión

      1. **La página del enlace abre con y sin sesión, y al cambiar la contraseña cierra la de ese aparato,** sea de quien sea. Después se inicia sesión.
      2. **El cliente no dice si un correo tiene cuenta:** muestra lo que responde la API.
      3. **Solo un enlace rechazado ofrece pedir otro.** Sin respuesta, ese enlace todavía sirve y se reintenta.
      4. **Los espacios de los extremos no cuentan** al registrarse, al recuperar la contraseña ni al iniciar sesión.
      5. **El cliente no dice a ningún otro sitio de qué dirección viene la persona** (`no-referrer`), porque dos de sus direcciones llevan un token.

      ## Consecuencias

      - Nadie se queda sin entrar por un espacio de más, ni quien se registró así antes de este cambio.
      - Se aparta del contrato, que pide no recortar: una contraseña con espacios en los extremos, puesta por la API sin el cliente, no sirve para entrar por él.
      - Quien cambia la contraseña de una cuenta en el navegador de otra persona le cierra la sesión.

      ## Alternativas descartadas

      - **No recortar en ningún sitio:** la API recorta al registrar, así que quien escriba el espacio en los dos no podría entrar.
      - **Rechazar los espacios con un mensaje:** una regla más en pantalla, y no ayuda a quien ya los escribe al entrar.
      - **Iniciar sesión al cambiar la contraseña:** la API no devuelve una sesión; habría que pedirla aparte.
      ```
  12. **Commits:**
      ```text
      feat(auth): let whoever forgot their password set a new one

      The page to recover it only said that it was not available, and the
      link the API sends by e-mail opened the cover and lost its token
      (ADR-0014).
      - The sign-in leads to a page that asks for the link, with the address
        already typed, and shows what the API answers: the same for everyone.
      - The link opens with or without a session. Once the password changes,
        the session of the device is closed and the way on is the sign-in.
      - A rejected link offers to ask for another; without an answer the same
        one can be tried again.
      - The spaces around a password do not count anywhere, as the API already
        does at the sign-up.
      - No other site is told the address the person comes from (FE-17).
      ```
      ```text
      fix(ui): say when the client takes long to open, and which bookings count

      Two things David ran into at the visual stop of phase I8.
      - The loading screen had no time limit: after 30 seconds it says so and
        offers to start again, while the download goes on.
      - Deleting an account with several reservations asked to cancel the
        "active" ones, which reads as the unpaid ones: the paid ones count too.
      ```
  13. **Orden:** `/implementar-item FE-29`. La fase está dada de alta en `progress.json`, después de `Fase_I8`, y `current_target` es `Fase_I9`: lo escribió la sesión Mentor con esta enmienda, por instrucción de David. **Línea base:** 495 pruebas y 95
      `testWidgets`. Se detiene en su parada visual; **J, K y L siguen sin correrse.**
- **Enmienda 21 (2 ene, 10:50): fase J, las reservas y las devoluciones para quien administra.** **La escribe la sesión Mentor y vale desde que David hace el commit que la trae.** Sustituye entero al apartado "Fase J" de este plan, escrito sobre un contrato
  viejo. Cierra `(backlog FE-35)` y la sección de reservas de HU-10. **Dice qué tiene que pasar y con qué pruebas; el código lo escribe el ejecutor.** No hay prototipo: nada de esto está medido en pantalla.
  David decidió: que las devoluciones van en la J (30 dic, 16:43), y que ASOPRADO **no** cancela reservas desde la aplicación en esta entrega (2 ene, 10:50: "sobre B1, vamos con A"). **El panel con números** (HU-08 y la sección de paquetes de HU-10) pasa
  a una fase nueva, la **J2**, que se escribe después de esta. K y L siguen esperando a que se reescriban.
  **Ejemplo.** Un turista canceló una reserva de $180.000 para el 27 de enero, y se le deben $144.000. Quien administra abre "Reservas", toca "Devoluciones pendientes" y la encuentra. Le envía el dinero por Nequi, por fuera; entra a la reserva, escribe
  "Nequi M-48213", lee que no se puede deshacer y dice que sí. La página pasa a "Devolución hecha", y el turista lee lo mismo en la suya.
  1. **Contrato** (backend, `docs/para-el-cliente.md`, bloques 8, 9 y 12; `app/schemas/reservation.py` y `app/schemas/reservation_detail.py`, sobre `92502db`). Todas piden sesión de administrador o superadministrador; para las dos responden lo mismo.
     - `GET /reservas/`: los filtros que ya envía `ReservationFilters`, y además `search` (150 caracteres como mucho; más, 422) y `sort` (`newest`, el que vale sin enviarlo, o `service_day`). `status` admite también `live` y `refund_pending`.
       Un filtro vacío no se envía. Cada fila gana `first_name`, `last_name`, `email`, `refund_amount`, `refunded_at` y `refund_receipt`. 20 filas si no se envía `limit`; no dice cuántas hay en total.
     - `GET /reservas/{id}`: la fila, y `payments` y `audit_trail`. De cada pago: `id`, `status` (`pending`, `approved`, `declined`, `voided`, `error`), `amount`, `payment_method`, `reference`, `gateway_transaction_id`, `settled_at`, `created_at` y
       `refund_due`; pueden venir en `null` el medio, el número de la pasarela y `settled_at`. `audit_trail`, de lo más antiguo a lo más nuevo, con la forma de `AuditLogModel`; en una edición, `changes` es `{campo: {"old", "new"}}`; `performed_by` es una
       cédula o `system`. 404, no existe; 422, el número no puede ser de una reserva.
     - `PATCH /reservas/{id}/devolucion` con `{"refund_receipt"}`, de 1 a 100 caracteres: 200 con `id`, `refund_amount`, `refunded_at` y `refund_receipt`; 409, no se debe nada o ya estaba hecha; 404; 422 con `raw_field` `refund_receipt`. **No se puede
       deshacer ni corregir.**
     - `GET /reservas/por-paquete`: de aquí la J solo lee `id`, `name`, `is_available` y `deleted_at` de cada paquete, para el filtro. Trae todos, también los inactivos y los de la papelera. Las cifras son de la J2.
  2. **Criterios de aceptación del marco,** que David confirma al aprobar esta enmienda:
     - (a) `/admin`, `/admin/reservas` y `/admin/reservas/<id>` usan `AppShell`. En lugar de "Experiencias", la barra lleva Panel, Reservas, Paquetes, Usuarios y Auditoría, y la cuenta, como siempre. Se distingue en cuál se está, y no solo por el color.
     - (b) Desde 900 px van escritas; por debajo, en un botón de menú con las cinco. Donde escritas no quepan (900 px justos, o letra grande), también van al menú: nada se corta ni se desborda.
     - (c) En la portada y las demás páginas públicas, quien administra ve la barra de hoy.
     - (d) El panel saluda por el nombre. Si el perfil no llega, saluda sin nombre, y no avisa: nunca "ADMIN". Lleva a Reservas, Paquetes, Usuarios y Auditoría. Se van "Opciones adicionales", "V 0.2.0" y el aviso flotante.
     - (e) `/admin/auditoria` tiene dirección y abre la pantalla de hoy. En la barra inferior del tablero, que sigue hasta la L, "Ajustes" deja su sitio a "Reservas".
     - (f) Las direcciones de `/admin/…` siguen cerradas a un turista y a quien no tiene sesión.
  3. **Criterios del listado** (HU-10):
     - (a) Las reservas de todos, las más recientes primero, de 20 en 20 con "Ver más". Cada una: nombre y correo del turista, paquete, personas, día de la visita, total, estado y cuándo se hizo. Un nombre o un correo largo se ve entero o acaba en puntos
       suspensivos.
     - (b) Si se debe una devolución, la fila lo dice con su valor; si ya se hizo, también. Si la cuenta está en la papelera, dice "Cuenta eliminada".
     - (c) Se busca por nombre o correo mientras se escribe, tras una pausa corta. Un texto en blanco no se envía, y una respuesta vieja que llega tarde no pisa la nueva.
     - (d) Dos grupos, con el selector de "Mis reservas": "Todas" y "Devoluciones pendientes". En "Todas", el estado se elige (los cuatro y "Vigentes"). En los dos: paquete, desde, hasta y orden. Se combinan, y se quitan de una vez.
     - (e) Si los paquetes del filtro no llegan, ese filtro no sale y lo demás funciona.
     - (f) Cargando; vacío, distinto si es por los filtros, si no hay ninguna reserva o si no hay devoluciones pendientes; error con reintento; y "Ver más" que falla sin perder lo cargado.
     - (g) Al volver de una reserva, los filtros y la búsqueda siguen puestos, y lo que se ve está al día.
  4. **Criterios del detalle y de la devolución** (HU-10 y `(backlog FE-35)`):
     - (a) Los datos de la fila, más la cédula; todos los pagos, también los rechazados y los que no tienen resultado; y el historial. Una que no existe, o un número imposible, lo dice y lleva al listado.
     - (b) De cada pago: su resultado en español, el valor, la fecha, la referencia y, si los hay, el medio y el número de la pasarela. Uno con `refund_due` dice que se debe entero y que aquí no se puede marcar.
     - (c) El historial enseña los tres cambios más recientes, el último arriba, y "Ver todo" despliega el resto sin otra petición. Cada uno: qué pasó, cuándo y quién ("Sistema", "El turista" si es su cédula, o la cédula). Los estados, en español. Nunca se
       ve el JSON.
     - (d) Con una devolución pendiente, dice cuánto se debe y pide el comprobante. En blanco no se envía, y lo dice bajo el campo. Sin devolución, o ya hecha, no hay campo.
     - (e) Antes de enviar pregunta, con el valor, el turista y el comprobante a la vista, y dice que no se puede deshacer ni corregir. El no conserva lo escrito.
     - (f) 200: "Devolución hecha", con la fecha y el comprobante, y el historial al día. Si no se puede volver a leer la reserva, se pinta con lo que respondió la API: nunca se ofrece marcarla otra vez.
     - (g) 409: el mensaje de la API, y la reserva se vuelve a pedir. 422: el mensaje bajo el campo. Sin respuesta o con un 5xx: se dice, lo escrito sigue ahí y se puede reintentar; si la primera sí había llegado, el 409 lo aclara.
     - (h) Un segundo toque mientras dura no envía nada.
  5. **Textos:**

     | Dónde | Texto |
     |---|---|
     | Barra, y su botón de menú en teléfono | Panel · Reservas · Paquetes · Usuarios · Auditoría · (botón) Administración |
     | Panel, sin nombre | Hola |
     | Listado: título, grupos y buscador | Reservas · Todas · Devoluciones pendientes · Buscar por nombre o correo |
     | Filtros | Paquete: Todos los paquetes · Estado: Todos los estados, los cuatro de `reservationStatusLabel` y Vigentes · Desde · Hasta · Orden: Más recientes, Fecha de la visita · Quitar filtros |
     | Paquete que no está a la venta, en el filtro | Su nombre, y detrás (inactivo) o (en la papelera) |
     | En una fila | Devolución pendiente: $144.000 · Devolución hecha · Cuenta eliminada |
     | Vacíos | Todavía no hay reservas. · Ninguna reserva coincide con estos filtros. · No hay devoluciones pendientes. |
     | Detalle, no existe | No encontramos esta reserva. · Ir a Reservas |
     | Resultado de un pago | Sin resultado · Aprobado · Rechazado · Anulado · Con error |
     | Pago con `refund_due` | Este pago se debe entero. Por ahora, su devolución no se puede registrar aquí. |
     | Historial | Reserva creada · Pago iniciado · Reserva: Pendiente de pago → Confirmada · Pago: Sin resultado → Aprobado · Devolución registrada · Ver todo |
     | Devolución pendiente | Devolución pendiente · Se le deben $144.000 al turista. Regístrala cuando ASOPRADO ya le haya enviado el dinero. |
     | Su campo, su ayuda y su botón | Comprobante · Por ejemplo, Nequi M-48213 · Registrar devolución |
     | Comprobante en blanco | Escribe el comprobante. |
     | La pregunta; el sí y el no | ¿Registrar esta devolución? · $144.000 para Ana Ruiz, con el comprobante "Nequi M-48213". No podrás deshacerlo ni corregirlo. · Registrar devolución · Volver |
     | Hecha; sin punto final si acaba en "p. m." | Devolución hecha · Comprobante: Nequi M-48213 · Registrada el 2 de enero de 2027, 3:10 p. m. |

  6. **Cómo.** Primer commit, el marco:
     - `lib/widgets/common/app_shell.dart` recibe la sección de la administración en la que está la página, o ninguna; `app_top_bar.dart` pinta los destinos. `lib/widgets/admin/admin_bottom_nav_bar.dart`: "Reservas" en lugar de "Ajustes".
     - `lib/screens/admin_dashboard_screen.dart` y `lib/view_models/admin_dashboard_viewmodel.dart`: el punto 2 (d). Conserva las `Key` `dashboard_packages`, `dashboard_users` y `dashboard_greeting`. Las cifras que trae la J2 ocuparán el sitio de los accesos:
       no gastar aquí más de lo que piden los criterios.
     - `lib/app_router.dart`: `/admin/auditoria`, `/admin/reservas` y, bajo ella, `/admin/reservas/:id`, solo con dígitos, como `/mis-reservas/:id`.
     Segundo commit, las reservas:
     - `lib/models/reservation_model.dart`: lo nuevo de la fila; `search` y `sort` en `ReservationFilters`; el detalle de quien administra, con sus pagos y su historial, en una clase aparte que lleva dentro la `Reservation`; y el paquete del filtro.
     - `lib/services/reservation_service.dart`: pedir una, marcar la devolución y pedir los paquetes. `lib/utils/labels.dart`: "Vigentes", los resultados de un pago, y Reserva y Pago en `auditEntityLabel`.
     - Nuevos: `lib/screens/admin_reservations_screen.dart`, `lib/screens/admin_reservation_detail_screen.dart`, sus dos ViewModels y `lib/widgets/admin/refund_section.dart`. Qué dice cada cambio del historial lo decide el ViewModel, no la vista.
     - `lib/widgets/common/app_day_field.dart`, nuevo: el campo de fecha con su calendario, sacado de `lib/widgets/reservations/reservation_filters.dart`, que pasa a usarlo sin cambiar lo que hace ni sus claves. Así no hay dos copias.
     - *Escritorio:* las filas, con sus columnas en línea; los filtros, en una o dos filas; el detalle, en dos columnas como el del turista. *Teléfono:* tarjetas; los filtros, en columna; la devolución, antes que los pagos.
  7. **Archivos (23; el tope es 25):** los 16 de `lib/` del punto 6, contando los dos ViewModels; `test/admin_reservations_viewmodel_test.dart`, `test/admin_reservation_detail_viewmodel_test.dart` y `test/admin_flow_test.dart`, nuevos;
     `test/models_test.dart`, `test/app_router_test.dart` y `test/ui_render_test.mocks.dart`, que se regenera; y el ADR-0015. Ningún paquete y ningún ADR anterior se tocan. **Regla de parada:** si el primer commit necesita más de 9 archivos, el ejecutor lo
     cierra, deja la fase `partial` y lo dice, sin empezar el segundo.
  8. **Pruebas que se añaden:**
     - Modelo: la fila y el detalle de quien administra, con y sin devolución, y con los `null` del contrato. `ReservationFilters`: `search` en blanco no viaja; `sort` sí.
     - Listado: los dos grupos; los filtros combinados, y quitarlos; buscar tras la pausa, sin esperar tiempo real; la respuesta vieja que llega tarde; la página siguiente con `offset` 20, y su fallo; y los paquetes que no llegan.
     - Detalle: no existe; cada frase del historial, quién la hizo y su orden; 200, y 200 sin poder releer; 409; 422; sin respuesta; en blanco; y el segundo toque.
     - Direcciones: las tres nuevas, para administrador, superadministrador, turista y sin sesión.
     - De pantalla: la barra escrita y en menú, sin desbordes a 320, 375, 899, 900 y 1280 px con la letra a 1,0 y a 2,0; el panel sin nombre; buscar, filtrar, abrir una y volver con los filtros puestos; registrar una devolución de principio a fin; que "Volver"
       no envía nada; y "Ver todo".
     - Las de hoy no cambian lo que exigen.
  9. **Criterio de aceptación** (entre paréntesis, hoy): `grep -rnE "Opciones adicionales|'Ajustes'|V 0\.2\.0|'ADMIN'" lib | wc -l` da 0 (5); `grep -rn "/devolucion" lib | wc -l`, 1 (0); `grep -rn "por-paquete" lib/services | wc -l`, 1 (0);
     `grep -rn "_apiClient\." lib/services | wc -l`, 38 (35); `grep -c "showSnackBar" lib/screens/admin_dashboard_screen.dart`, 0 (1); los ADR 0001 a 0014, sin cambios; la comprobación de interfaz da 0 sobre los archivos de `lib/screens/` y `lib/widgets/` de
     la fase; compuerta en PASS, con 550 pruebas y 114 `testWidgets` como mínimo (525 y 106).
  10. **Parada visual: sí,** a 1280 y a 375 px, en el equipo de David con su backend: la barra y el panel; buscar y filtrar; el detalle de una con un pago rechazado y otro aprobado; registrar la devolución de la que canceló esta mañana y verla hecha desde la
      cuenta del turista; y la misma en dos pestañas, para ver el 409.
  11. **Fuera de alcance, y declarado:**
      - Las cifras del panel, las vistas y las reservas de un paquete por fecha: J2.
      - Que ASOPRADO cancele una reserva (BE-71 del backend): no entra en esta entrega. Si no puede prestar un servicio, el turista cancela, a más tardar el día anterior, y lo que pase del valor que anota la aplicación se arregla por fuera.
      - Filtrar por cédula y por el día en que se hizo la reserva: la API los admite y HU-10 no los pide.
      - Cuántas devoluciones hay pendientes: la API no da el total, y no se dice un número que sería el de lo cargado.
      - El nombre de quien hizo un cambio: la API da su cédula (B4 de `docs/para-el-backend.md`).
      - Marcar un pago con `refund_due`: la API no lo permite.
  12. **ADR-0015.** Este texto entra en el segundo commit, en `docs/adr/0015-la-devolucion-se-registra-desde-la-reserva-y-no-se-deshace.md`:
      ```markdown
      # ADR-0015 — La devolución se registra desde la reserva, y no se deshace

      - **Estado:** aceptada (David, 2 ene 2027, al aprobar la fase J del plan de FE-29; bitácora `2027-01-02`).
      - **Ámbito:** cómo navega quien administra, y cómo registra el cliente que se devolvió un dinero. La regla es del backend (su ADR-0047).

      ## Contexto

      - El dinero lo devuelve ASOPRADO por fuera de la aplicación. La API solo anota que se hizo, con un comprobante, y no deja deshacerlo ni corregirlo.
      - En cuanto se anota, el turista lo lee como hecho.
      - La administración tenía su propia barra, con un destino que no llevaba a nada, y ninguna pantalla enseñaba una reserva.

      ## Decisión

      1. **La administración usa el marco común,** con sus cinco destinos en lugar de "Experiencias".
      2. **Una devolución se registra desde el detalle de su reserva,** no desde el listado.
      3. **Antes se pregunta, con el valor, el turista y el comprobante a la vista,** y se dice que no se puede deshacer.
      4. **Tras un 200 no se vuelve a ofrecer,** aunque la reserva no se pueda volver a leer. Sin respuesta, sí: si la primera llegó, la API responde 409 y la página lo muestra.
      5. **ASOPRADO no cancela reservas desde la aplicación en esta entrega.**

      ## Consecuencias

      - Quien se equivoca de comprobante necesita al equipo de desarrollo.
      - Registrar varias devoluciones seguidas pide abrir cada reserva.
      - Si ASOPRADO no puede prestar un servicio, el turista cancela, y la diferencia con lo que pagó se arregla por fuera.

      ## Alternativas descartadas

      - **Registrar desde el listado:** más rápido, pero sin ver los pagos ni el historial antes de algo que no se deshace.
      - **Dejar la barra inferior y añadirle destinos:** seis no caben en un teléfono, y el resto del cliente ya navega por arriba.
      ```
  13. **Commits:**
      ```text
      feat(admin): give the administration the shared frame

      It had a bar of its own with "Ajustes", which led nowhere, and a home
      that greeted "ADMIN" when the profile did not arrive.
      - The bar of the client carries the five places of the administration,
        written out on a desktop and in a menu on a phone.
      - The home greets without a name when there is none, and every card
        leads somewhere.
      - The audit log has an address.
      ```
      ```text
      feat(admin): list the reservations and record their refunds

      No screen showed a reservation to an administrator, and a tourist who
      cancelled a paid one read "pending" forever: nobody could record the
      refund (ADR-0015).
      - The list searches by name or e-mail and filters by package, state and
        day of the visit; the pending refunds have a group of their own.
      - A reservation shows all its payments and its history in words.
      - A refund is recorded with its receipt, after a question that says it
        cannot be undone.
      ```
  14. **Orden:** `/implementar-item FE-29`. La fase ya está en `progress.json` y `current_target` es `Fase_J`; la sesión Mentor le puso descripción nueva y dio de alta `Fase_J2` detrás, por instrucción de David. **Línea base:** 525 pruebas y 106
      `testWidgets`. Se detiene en su parada visual; **J2, K y L no se corren hasta que se escriban.**
