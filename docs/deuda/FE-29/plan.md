# PLAN — FE-29: Rehacer las trece pantallas sobre una base común, del turista al administrador

## Resumen para aprobación
- **Qué es esto:** el plan del 26 dic (09:35), revisado dos veces con la segunda adenda de la verificación: con sus puntos 1 a 6
  y, ahora, con el 7 y el 8. Siguen sus doce fases, su orden, sus dos paradas visuales y sus textos; cambiaron las direcciones
  (`go_router`), el pago (dos toques), cuatro mínimos y el contrato, y en esta revisión, el tablero de usuarios (BE-97, fase L) y
  los mensajes de red (fase B). **Tercera revisión (26 dic, tras la parada visual de E; segunda adenda, punto 11):** entra la
  fase E2, de retoque de la portada y del catálogo, con su propia parada, y la fase F gana dos mínimos. Las fases A a E, ya
  hechas, no cambian. Con ella son trece fases y tres paradas. **Cuarta revisión (28 dic, tras la parada visual de F;
  segunda adenda, punto 12):** entra la fase F2, que reforma la portada y retoca el marco, el detalle y la página de
  fotos, con su propia parada. Las fases A a F, ya hechas, no cambian; de G a L cambia una frase de la H. Con ella son
  catorce fases y cuatro paradas.
- **Qué se hará:** catorce fases, un commit cada una. A pone una pantalla de carga en `web/index.html`. B, C y D son la base, sin
  pantallas nuevas: una sola sesión que un 401 cierra, los datos con el contrato de hoy (paquete, reservas, disponibilidad) y
  direcciones propias con `go_router`, sin bienvenida. E hace el marco común y la portada con el catálogo; E2 las retoca tras
  la parada de E; F, el detalle con sus fotos y fechas; F2 reforma la portada y retoca el marco, el detalle y las fotos tras
  la parada de F. **Tras E, tras E2, tras F y tras F2 se para y miras.** G confirma y paga en dos
  toques; H trae el inicio de sesión sobre la página,
  la verificación y la sesión vencida; I, mis reservas y el perfil. J, K y L son la administración: marco, panel y listado;
  formulario de paquete; tablero, formulario de usuario y auditoría.
- **Por qué:** las pantallas funcionan y no se ven profesionales, y el cliente no reserva, no paga ni muestra una reserva.
- **Riesgo principal:** el tamaño (13 pantallas, 7 rutas nuevas, entrega el 11 de enero) y que ningún agente ve una pantalla. Lo
  acotan las cuatro paradas, que fijan la dirección visual antes de las otras diez pantallas. Se suma un enrutador nuevo, sin ensayar:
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
- **Lo que confirmas al aprobar la fase F2** (puntos 17 a 21 de esa sección): lo que ya decidiste en la parada de F (punto 12
  A) se aplica sin volver a preguntarlo; confirmas lo que propuso la sesión Mentor (punto 12 B) y diez lecturas del redactor,
  tres de ellas porque el punto 12 no se sostiene tal cual contra el código (la seminegrita, el velo del 49 % de la franja y
  la foto "móvil"); y queda por decidir, fuera de la fase, lo que la auditoría de F dejó sin juzgar. Las dos fotos nuevas ya
  están en el repositorio (`178cef3`); los textos nuevos de los seis paquetes los cargas tú antes de la parada.
- **Qué NO se toca:** la paleta y las fuentes (la fase F2 añade al tema, por decisión de David, dos velos negros y los
  tamaños de letra de la portada y de la franja), la pantalla de contraseña (solo su marco), la casilla de la política de datos, el
  número de versión, `AGENTS.md`, los pipelines, ni las filas FE-10 (se queda con la búsqueda de paquetes), FE-15, FE-19, FE-27
  y FE-28.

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
  tres rayas; en teléfono, sin desbordes y con zonas de toque de 48 px; "Mapa" no aparece. **Fase: E, E2 y F2 (turista; F2,
  la placa del logo y la flecha de volver), J (administración) y L (se van las últimas barras inferiores). De forma.**
- (3) **"Experiencias":** lista las categorías de la API que tienen algún paquete activo, y elegir una deja solo sus paquetes.
  **Fase: E. De forma.**
- (4) **catálogo y detalle con datos reales:** la tarjeta muestra foto, nombre, precio con separador de miles y personas, y el
  detalle deja de decir "Máx. 0 personas". **Fase: C (modelo y formato), E y E2 (tarjeta) y F (detalle).**
- (5) **fotos del detalle:** mosaico con cinco fotos o más y "Mostrar todas las fotos"; carrusel con menos; un estado propio sin
  fotos; en teléfono, carrusel con contador. **Fase: F y F2 (el visor de la página de fotos). De forma.**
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
  parada visual. **Fase: paradas tras E, tras E2, tras F y tras F2; lo demás, al terminar L ("Revisión visual"). Ningún agente lo cumple.**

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
  cuatro paradas mira David; la sesión Mentor, lo que no pide datos y, tras el merge, el cliente desplegado.
- **(1), tras la fase F2:** el criterio dice "una portada con el catálogo". Con la portada al 84 % del alto y la franja de
  400 px, el primer paquete queda a pantalla y media de desplazamiento; David lo aceptó (segunda adenda, punto 12 C), y
  "Experiencias" sigue en la barra.
- **(11), tras la fase F2:** el criterio pide "la paleta y las fuentes de 'Arrozal'". Lo que David decidió en la parada de
  F (punto 12 A) añade un velo negro que no está en esa paleta, textos en mayúsculas sostenidas y tamaños de letra fuera
  de la escala. Manda su decisión; los valores van al tema, una vez, y la skill la pone al día él (Residual 13).
- **Lo que la fase F2 añade y ningún criterio de la fila nombra:** la franja de fotos, el visor, "qué incluye" y el pie
  con los datos de contacto. Salen de la parada visual de F (punto 12) y se comprueban con el criterio de la fase.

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

**Cuarta revisión (28 dic): la fase F2, tras la parada visual de F** (segunda adenda de la verificación, punto 12). Aprobar
la fase F2 es confirmar los puntos 18 y 19. El 17 ya lo decidiste; el 20 no entra en la fase mientras no lo digas.

17. **Ya decidido por ti (punto 12 A y C): la fase lo aplica y no lo vuelve a preguntar.**
    - **A.1, la portada entera:** foto nueva y nítida, velo negro parejo al 54 % (si no te convence al verlo, el 40 %),
      "VIVE TU TERRITORIO" y "CONOCE TU PAÍS" centrados, sin botón, y aparición de abajo hacia arriba. Mínimo 1.
    - **A.2, la franja de fotos** bajo la portada, con "DISFRUTA NUEVAS EXPERIENCIAS" y "QUE ASOPRADO TIENE PARA TI", sin
      botón y con las fotos de los paquetes. Mínimo 2.
    - **A.3, la flecha de volver** en el detalle y en la página de fotos. Mínimo 5.
    - **A.4, el pie centrado** y con los cinco datos de ASOPRADO. Mínimo 3.
    - **A.5, "Ecotur ASOPRADO"** dentro de la placa del logo. Mínimo 4.
    - **A.6, fuera el rótulo "5 fotos".** Mínimo 6.
    - **A.7, el visor de fondo oscuro.** Mínimo 7.
    - **A.8, "qué incluye"** con un marcador en el cliente. Mínimo 8.
    - **A.9 y A.10, fuera de la fase:** los festivos son del backend; los nombres y los textos de los seis paquetes son
      contenido, fuera del repositorio, y las fotos de archivo no llevan rótulo.
    - **C, el primer paquete queda a pantalla y media:** aceptado. Por eso la fase H gana una frase: el aviso de la sesión
      terminada va arriba, donde se ve sin bajar.
    - **`git rm assets/images/portada-01.jpg`** (F2) se suma a las rutas del punto 11: la foto que la sustituye la
      aprobaste a las 10:09.
18. **Propuesto por la sesión Mentor (punto 12 B): lo confirmas al aprobar la fase.**
    - **B.1, de dónde sale "qué incluye":** del último párrafo de la descripción que empieza por `Incluye:`. Ya dijiste
      que sí, con una condición: si no te gusta cómo se ve, etiquetas fijas en el código. Eso sería otro retoque. Mínimo 8.
    - **B.2, las dos fotos,** `portada-02.jpg` y `portada-02-movil.jpg`: aprobadas y en el repositorio. Mínimo 1, con la
      lectura (b).
    - **B.3, las medidas de FR Hotel,** que son de la sesión Mentor: la portada al 84 % del alto, 60 y 17 px y 1,25 s; la
      franja de 400 px, 35 y 17 px, cada 5 s, 0,5 s y quieta bajo el puntero. Mínimos 1 y 2. **En dos puntos la fase no
      las aplica tal cual:** la seminegrita (lectura (a)) y el velo del 49 % (lectura (c)).
    - **B.4, la franja:** una foto por paquete, no se pinta sin fotos, quieta con "menos movimiento" y con un control para
      pausarla. Mínimo 2, con las lecturas (d) y (e).
    - **B.5, el visor** con las teclas de flecha, Escape y el dedo. Mínimo 7. Lo que B.5 dejaba al plan, si tiene
      dirección propia: no la tiene (lectura (f)).
    - **B.6, el contraste:** se mide en la foto nueva, y la tabla trae también el 40 %. Mínimo 1.
19. **Diez lecturas del redactor,** de la (a) a la (j), escritas en la fase F2. Las que más pesan: (a) el título va en
    negrita y no en seminegrita, que el cliente no empaqueta; (b) la foto pequeña solo se pinta donde no se estira, así
    que casi todos los teléfonos bajan la de 1,94 MB; (c) el velo de la franja va al 54 % y no al 49 %, porque con el 49 %
    el subtítulo no llega a 4,5:1 sobre una foto clara; y (f) el visor no tiene dirección propia.
20. **Por decidir. Nada de esto entra en F2 mientras no lo digas:**
    - **Los cuatro hallazgos de la auditoría de F que no has juzgado** (punto 12, último párrafo; `gaps.md`): la semana
      del calendario empieza en domingo y no marca el día de hoy; por debajo de 368 px de ancho cada día mide menos de
      48 px (46,9 a 360 px); "Experiencias", en el detalle y en la página de fotos, lleva a la portada sin desplegar las
      categorías; y abrir un paquete por su dirección pide el catálogo dos veces (tres con la página de fotos).
    - **Lo que esa auditoría dejó para la parada y el punto 12 no nombra:** si `_PinnedInColumn` (la tarjeta de reserva
      que se queda a la vista, y que con los textos de hoy nunca llega a actuar) se queda o se quita; "$85.000" con "Para
      4 personas" debajo; y la tabla de textos nuevos de `handoff-F.md`. La fase F2 no los toca.
    - **Si los datos de contacto del pie pasan a ser enlaces** (abrir el correo, llamar) cuando `url_launcher` entre en G.
    - **Si la tarjeta del catálogo debe saltarse el párrafo `Incluye:`** cuando la descripción es tan corta que asoma en
      sus uno o dos renglones (`lib/widgets/catalog/tourist_card.dart:235-241`).
    - **Si quieres una foto de portada vertical para teléfono** (lectura (b)): la "móvil" de hoy es apaisada y casi
      ningún teléfono la usaría.
    - **Si "qué incluye" pide un ADR** (`AGENTS.md` §8): el cliente lee un dato de un texto libre, y es lo que un jurado
      puede preguntar. El redactor lo recomienda, corto; no lo escribió porque este encargo solo le dejaba escribir en
      `docs/deuda/FE-29/`.
21. **Tres avisos.**
    - **Lo que decidiste en el punto 12 A se aparta de la skill `design-system` y de la primera adenda en cuatro cosas:**
      mayúsculas sostenidas con las letras separadas (skill, línea 58 y regla 9; primera adenda, "lo que no se toma de
      ellas", `verificacion.md:535-536`); un velo negro que no está en la paleta "Arrozal" (skill, línea 54); tres tamaños
      de letra fuera de la escala (regla 6); y movimiento que no explica un cambio de estado (regla 10). Manda tu
      decisión; la skill la pones al día tú, en un PR (Residual 13).
    - **Para la parada hacen falta los textos nuevos cargados en tu backend local** (`actualizar_textos.py`, fuera del
      repositorio): sin el párrafo `Incluye:`, ningún paquete enseña "Qué incluye".
    - **En la web, "reducir movimiento" no detiene nada** (Flutter web no lee esa preferencia; lo aceptaste en la enmienda
      6): ahí la franja se detiene con el puntero o con su control.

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

**Qué se leyó para la fase F2 (cuarta revisión, 28 dic, sobre `ee4a40a`) y qué arrastra.** La portada, el pie, la placa del
logo, el detalle, la página de fotos y sus pruebas; las rutas y las líneas están en "Leído para esta fase" de F2. **Cabe en
una fase:** 3 pantallas (la portada, el detalle y la página de fotos) y 19 archivos previstos, 22 como mucho, de 25
(ADR-0001). El margen es de 3 archivos y la fase crea dos piezas que se mueven: si llega a 25, se detiene. Lo que el
ejecutor tiene delante: una franja que cambia sola, montada también debajo del detalle (que es ruta hija de `/`) y, desde
H, debajo del inicio de sesión; pruebas de pantalla que esperan con `pumpAndSettle`; una placa del logo más ancha en una
barra que a 375 px deja 190 px a "Experiencias"; y tres cosas del punto 12 que no se sostienen tal cual contra el código
(lecturas (a), (b) y (c) de la fase). El punto 12 A contradice la skill `design-system` en cuatro reglas: manda David, y la
skill queda vieja (Residual 13).

**Orden y dependencias.**
- A no toca Dart: es la de menor riesgo y sustituye a la bienvenida, que D quita.
- B antes que D: la función que guarda las direcciones decide con la sesión. C antes que E: la tarjeta necesita `party_size`, el precio con formato y
  la disponibilidad. D antes que E: la portada pasa a ser `/`.
- E crea el marco (`AppShell`) que usan todas las demás; F crea el calendario (`AppCalendar`) que reutiliza K.
- F2 después de F y antes de G: retoca el detalle y la página de fotos que F creó, y G construye sobre ese detalle. Deja
  el catálogo a pantalla y media de la primera vista: por eso el aviso de la sesión terminada, que es de H, va arriba.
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
- En F2, `test/catalog_viewmodel_test.dart`, `test/catalog_layout_test.dart` y `test/details_viewmodel_test.dart` ganan
  casos y no pierden ninguno; la prueba 2 de `test/ui_render_test.dart`, sin editarse, comprueba que la portada nueva
  termina de pintarse.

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

### Fase F2 — Reformar la portada y retocar el marco, el detalle y la página de fotos
**Encargo de diseño,** como E (decisión bloqueada 2; segunda adenda de la verificación, punto 12, apartados A, B y C: léelo
entero antes de empezar, con `handoff-F.md` y el bloque "Auditoría Fase F" de `gaps.md`). Sale de la parada visual de F (28
dic). **Donde el punto 12 y una fase anterior no coincidan, manda el punto 12:** sustituye lo que E y E2 fijaron de la portada
(la foto `portada-01.jpg`, el velo de `forest`, el título, la frase, el botón y que la portada deje asomar el catálogo) y del
pie ("sin datos de contacto"; segunda adenda, punto 1.4). Las medidas de FR Hotel que aparecen aquí son de la sesión Mentor
(punto 12 B.3, tomadas a 1280 × 800): el redactor no las midió.
- **Antes de empezar:** `git ls-files assets/images/portada-02.jpg assets/images/portada-02-movil.jpg` lista los dos archivos.
  Si falta alguno, **BLOQUEO: la fase no arranca.** El handoff dice cuál falta y que lo deja la sesión Mentor en un commit
  propio (el 28 dic están los dos, desde `178cef3`). No se sigue con `portada-01.jpg` ni con otra foto.
- **Leído para esta fase** (28 dic, sobre `ee4a40a`; cada ruta y cada línea, comprobadas ese día):
  - *Portada.* `_CoverHero` (`lib/screens/catalog_screen.dart:229-346`) pinta `portada-01.jpg` (`:235`) al 66 % del alto de
    la ventana, entre 360 y 560 px (`:239-241`), con `AppColors.coverVeil` solo detrás del texto (`:289-292`;
    `lib/theme/app_colors.dart:78-101`), y el título (`:252`), la frase (`:255-256`) y el botón "Ver experiencias"
    (`:330-334`) abajo y a la izquierda. `coverVeil` y `coverVeilTextFraction` no tienen otro uso (7 líneas en `lib`).
    `portada-01.jpg` mide 1600 × 1067 px y está declarada en `pubspec.yaml:35`.
  - *Las fotos nuevas.* `portada-02.jpg` mide 3840 × 2563 px (1,94 MB) y `portada-02-movil.jpg`, 1600 × 1068 px (349 kB);
    las dos son apaisadas y `pubspec.yaml` todavía no las declara.
  - *Letra.* `pubspec.yaml` empaqueta Bricolage Grotesque en 700 y 800 y DM Sans en 400, 500 y 700
    (`lib/theme/app_text_style.dart:6-8`): **no hay seminegrita (600).** La escala no tiene 60, 35 ni 17 px (tiene 64, 36 y
    16), y ningún estilo separa las letras (`grep -rn letterSpacing lib`, 0 líneas).
  - *Catálogo.* `CatalogViewModel.visibleServices` aplica la categoría elegida (`lib/view_models/catalog_viewmodel.dart:27-31`)
    y la lista entera, `_services`, es privada (`:18`). La foto principal de un paquete es la primera de `images`
    (`lib/models/tourist_service_model.dart:115-117`), la que ya pinta su tarjeta (`lib/widgets/catalog/tourist_card.dart:98`).
  - *Marco.* `AppLogo` (`lib/widgets/common/app_logo.dart:29-46`) lo usan la barra (`app_top_bar.dart:118`; el logo mide 64
    px de alto desde 900 px y 44 por debajo, `:52-53`) y el pie (`app_footer.dart:31`). El pie es una fila
    (`app_footer.dart:29-54`): la placa a la izquierda y, a su lado, "Ecotur ASOPRADO" (`:38-43`) y una frase (`:45-50`),
    alineados a la izquierda; su comentario dice que no lleva contacto (`:11`). A 375 px la barra deja 190 px a
    "Experiencias": 343 de contenido, menos 85 de la placa, 48 de la cuenta y 20 de separación (cuenta del redactor con
    las constantes de `app_top_bar.dart`, `app_logo.dart` y `app_content.dart`; no medido en pantalla).
  - *Volver.* `AppBackButton` ya existe (`lib/widgets/common/app_back_button.dart:7-23`: `Icons.arrow_back_outlined`, 48 px,
    texto de ayuda "Volver" y `Navigator.maybePop`, `:20`), y lo usan seis pantallas viejas. El detalle no tiene flecha
    (`lib/screens/details_screen.dart:183-284`; en teléfono lo primero que pinta es el carrusel, `:242`). **La página de
    fotos ya tiene un camino de vuelta:** el botón "Volver al paquete", arriba a la izquierda
    (`lib/screens/photo_gallery_screen.dart:157-162`, `Key('gallery_back')`), que navega con `context.go` (`:103-105`).
  - *Página de fotos.* El rótulo sale de `_photoCountLabel` (`photo_gallery_screen.dart:27`) y se pinta en `:174-178`. Una
    foto no se puede pulsar (`_GalleryPhoto`, `:210-235`). `AppPhoto` admite cómo se ajusta la foto
    (`lib/widgets/common/app_photo.dart:21-24`).
  - *Descripción.* `descriptionParagraphs` (`lib/view_models/details_viewmodel.dart:36-39`) y `_Description`
    (`details_screen.dart:488-526`), con cuatro pruebas (`test/details_viewmodel_test.dart:317-341`). **Los seis textos de
    la demostración terminan el párrafo con un punto** ("Incluye: guía, chaleco salvavidas, refrigerio."; leído en
    `paquetes.json`, fuera del repositorio): partido solo por comas, la última etiqueta saldría con su punto.
  - *Movimiento.* "Reducir movimiento" se pregunta hoy en tres sitios (`catalog_screen.dart:93`, `details_screen.dart:120`
    y `app_skeleton.dart:65`), y en `lib` no hay ningún `Timer`. El detalle es ruta hija de `/`
    (`lib/app_router.dart:221-253`): con un paquete abierto, la portada sigue montada debajo. La prueba 2 de
    `test/ui_render_test.dart` (`:71-98`) monta la portada con un catálogo vacío y espera con `pumpAndSettle`.
  - *Línea base:* formato 0, análisis 0, 186 pruebas, 19 de ellas `testWidgets` (la que declara `handoff-F.md`; el redactor
    contó las pruebas y no corrió la compuerta).
- **Archivos (previstos 19, y hasta 22; 3 pantallas y el marco):** `lib/screens/catalog_screen.dart`,
  `lib/view_models/catalog_viewmodel.dart`, nuevo `lib/widgets/catalog/photo_strip.dart`, `lib/theme/app_colors.dart`,
  `lib/theme/app_text_style.dart`, `pubspec.yaml`, `assets/images/portada-01.jpg` (se borra),
  `lib/widgets/common/app_footer.dart`, `lib/widgets/common/app_logo.dart`, `lib/widgets/common/app_back_button.dart`,
  `lib/screens/details_screen.dart`, `lib/view_models/details_viewmodel.dart`, `lib/screens/photo_gallery_screen.dart` y nuevo
  `lib/widgets/catalog/photo_viewer.dart`; `test/catalog_viewmodel_test.dart`, `test/catalog_layout_test.dart` y
  `test/details_viewmodel_test.dart` (ganan casos), y nuevos `test/photo_strip_test.dart` y `test/photo_viewer_test.dart`.
  Solo si hacen falta: `lib/theme/app_dimens.dart`, `lib/widgets/common/app_top_bar.dart` (si la placa nueva no cabe en la
  barra de un teléfono sin tocarla) y un widget nuevo en `lib/widgets/catalog/` para "qué incluye". **Si la fase llega a 25
  archivos, se detiene y lo dice** (la línea por donde se partiría: la portada y el marco por un lado, y las dos páginas
  del paquete por otro).
- **Mínimos:**
  1. **La portada se reforma entera** (punto 12 A.1; B.2, B.3 y B.6).
     - *Foto.* `portada-02.jpg` y `portada-02-movil.jpg` entran en `pubspec.yaml`; `portada-01.jpg` sale de `pubspec.yaml` y
       del repositorio (`git rm`). Va a sangre, con `BoxFit.cover`. **Cuál de las dos se pinta lo decide una función pura,
       probada:** la de 1600 px solo donde no se estira (la caja de la portada, en píxeles físicos, cabe en 1600 × 1068);
       en cualquier otro caso, la de 3840 px. Nunca se elige la pequeña para ahorrar peso ("no negociable").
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
       nuevos de `lib/theme/app_text_style.dart`, con nombre por uso. El peso del título es 700 (lectura (a)). Cuánto se
       separan las letras y los tamaños de teléfono no los trae el punto 12: los fija el ejecutor en el tema y los declara.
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
     - *Estados.* Mientras el catálogo carga, su sitio lo guarda el marcador de carga (lectura (d)). Si el catálogo falla,
       llega vacío o ningún paquete tiene foto, la franja no se pinta. Una foto que no descarga pinta lo que ya pinta
       `AppPhoto`.
     - *Velo.* Un valor propio del tema, distinto del de la portada (que puede bajar en la parada), con el que el texto
       blanco da 4,5:1 sobre cualquier foto, también una blanca: el 54 % (lectura (c)).
     - *De dónde salen las fotos.* De un dato nuevo de `CatalogViewModel`, con sus pruebas: no depende de la categoría
       elegida (lectura (e)). La franja recibe la lista y no llama a nada.
     - **No impide que una prueba termine:** entre un cambio y el siguiente no queda ningún cuadro pedido. El avance lo
       lleva un `Timer` que se cancela al desmontarse, no una animación que se repite, y nada en `lib/` pregunta si corre
       dentro de una prueba.
  3. **El pie, centrado y con los datos de ASOPRADO** (punto 12 A.4; deja sin efecto el punto 1.4 de la segunda adenda).
     La placa del logo, la frase "Paquetes turísticos de ASOPRADO en Prado, Tolima." y los cinco datos van centrados. Los
     datos, letra a letra, como los dio David (de una captura que dice tomada de la página de ASOPRADO):
     - "Dirección": "Km 1 vía Prado - Purificación"
     - "Correo electrónico": "asoprado2008@yahoo.es"
     - "Celular": "318 390 25 25 - 318 415 20 37"
     - "Horario de atención": "7:00 am - 12:30 pm y 2:00 pm - 6:00 pm"
     - "Quejas y reclamos": "atencionalciudadanoasoprado@gmail.com"

     Se pueden seleccionar y copiar; no son enlaces (lectura (i)). El "Ecotur ASOPRADO" suelto del pie se va: lo dice la
     placa (lectura (j)). *Teléfono:* una columna centrada, sin cortar un correo. *Escritorio:* como lo componga el
     ejecutor, centrado y dentro de 1120 px. Sigue siendo el mismo pie en todas las páginas del marco.
  4. **"Ecotur ASOPRADO" dentro de la placa del logo** (punto 12 A.5). `AppLogo` pinta, dentro de la misma placa `surface`,
     el logo entero y las palabras "Ecotur ASOPRADO", como texto y con un estilo del tema: no se dibuja un logotipo nuevo.
     Vale para la barra y para el pie, que usan ese componente. **A 375 px la barra no desborda y "Experiencias" se lee
     entera;** a 320 px no desborda. Cómo van las palabras (al lado o debajo, en uno o dos renglones) lo decide el
     ejecutor; el handoff trae el ancho de la placa y el que le queda a "Experiencias" a 375 y a 320 px. Un lector de
     pantalla oye el nombre una vez.
  5. **Una flecha de volver, arriba a la izquierda, en el detalle y en la página de fotos** (punto 12 A.3), en teléfono y
     en escritorio y en todos los estados de las dos páginas. Es `AppBackButton`, el componente que ya existe: un solo
     botón de volver en todo el cliente. Lleva a la página madre con `context.go` y las direcciones de `AppRoutes`
     (ADR-0005, punto 4): del detalle a la portada (`Key('details_back')`) y de las fotos al paquete, con el paquete en
     `extra` como hoy (`Key('gallery_back')`, que se conserva). `AppBackButton` gana para eso una acción opcional; sin
     ella hace lo de hoy, y las seis pantallas viejas no cambian. En la página de fotos sustituye al botón "Volver al
     paquete" (lectura (g)). En teléfono, donde el carrusel va de borde a borde, la flecha se lee sobre cualquier foto.
  6. **La página de fotos pierde el rótulo "5 fotos"** (punto 12 A.6): se van `_photoCountLabel` y su texto. El nombre
     para el lector de pantalla ("Foto 2 de 5") se queda.
  7. **Un visor de fondo oscuro** (punto 12 A.7; B.5), como el de Airbnb. Componente nuevo (`PhotoViewer`), que recibe las
     direcciones de las fotos y en cuál abrir, y no sabe nada de paquetes ni de direcciones.
     - Pulsar una foto de la página de fotos abre esa foto, grande, sobre negro: cubre toda la ventana, también la barra,
       y la foto se ajusta a lo que la ventana deja (`BoxFit.contain`, sin tamaño fijo; al cambiar la ventana, se
       reajusta).
     - Arriba, a la izquierda, "Cerrar" con su equis; arriba, el contador ("2 / 5"); y una flecha a cada lado. En la
       primera foto no hay anterior y en la última no hay siguiente. Con una sola foto, ni flechas ni contador.
     - Cambia también con las teclas de flecha, sin haber pulsado antes dentro; se cierra con Escape y con "Cerrar"; en
       teléfono se pasa con el dedo. Cerrar devuelve a la página de fotos como estaba.
     - **No tiene dirección propia** (lectura (f)): se abre sobre la página de fotos como un diálogo a ventana completa
       (`showDialog` con `Dialog.fullscreen`; "Referencias"), y `lib/app_router.dart` no cambia.
     - El negro, y el blanco de lo que va encima, son valores del tema; los iconos, `_outlined`, con zonas de 48 px y
       nombre para el lector de pantalla. Las fotos del mosaico y del carrusel del detalle siguen abriendo la página de
       fotos, no el visor.
  8. **"Qué incluye", a la vista en el detalle** (punto 12 A.8; B.1).
     - *De dónde sale.* Del último párrafo de `description`, cuando empieza por `Incluye:`. Lo que sigue se parte por
       comas y cada trozo es una etiqueta. Ese párrafo deja de pintarse en "Sobre esta experiencia". Lo decide una función
       pura, probada, en `details_viewmodel.dart`, junto a `descriptionParagraphs`, que no cambia.
     - *Bordes* (lectura (h)): `Incluye:` vale en mayúsculas o en minúsculas; el punto final del párrafo no entra en la
       última etiqueta; un trozo vacío no es una etiqueta; un párrafo `Incluye:` que no es el último, o que no deja
       ninguna etiqueta, se queda como texto. La etiqueta se pinta como está escrita: el cliente no la recorta a cinco
       palabras ni le cambia las mayúsculas.
     - *Cómo se ve.* Un bloque con el título "Qué incluye" (`Key('details_includes')`) y las etiquetas, todas a la vista
       sin un toque, a 375 y a 1280 px; si no caben en un renglón, pasan al siguiente, sin cortarse. No son botones: ni
       tinta ni foco. Sin etiquetas, el bloque no se pinta, tampoco su título. Dónde va lo decide el ejecutor (David lo
       pidió primero "en la franja de datos"; el punto 12 lo deja "a la vista en el detalle") y lo declara.
     - Es provisional: cuando la API dé las etiquetas, se leen de ahí `(backlog FE-31)`. El comentario de la función lo
       dice.
- **Lecturas del redactor, que David confirma al aprobar esta fase** (el punto 12 no las trae, o no se sostienen como
  están contra el código):
  - (a) **"Seminegrita" pasa a negrita (700).** El título de FR Hotel es seminegrita; el cliente no empaqueta ese peso, y
    la skill prohíbe pedir uno que no esté empaquetado (regla 5).
  - (b) **La foto pequeña, solo donde no se estira.** Las dos fotos son apaisadas y la portada de un teléfono es más alta
    que ancha: a 375 × 667 px con densidad 3, la de 1600 px se estiraría 1,57 veces (lo mismo que molestó en el monitor
    de 2560 px), y con densidad 2, 1,05. Con esta regla, casi todos los teléfonos pintan la de 3840 px (1,94 MB), y la
    "móvil" queda para ventanas pequeñas de densidad 1 (a 1280 × 800, 0,8). Cuenta del redactor, no vista en pantalla.
  - (c) **El velo de la franja, al 54 % y no al 49 % de FR Hotel.** Las fotos de la franja las da la API y pueden ser
    cualesquiera. Con el 49 %, el texto blanco sobre una foto blanca da 3,8:1, y el subtítulo de 17 px pide 4,5:1 (skill,
    regla 8); con el 54 % da 4,6:1. Cuenta del redactor.
  - (d) **Mientras el catálogo carga, la franja guarda su sitio** con el marcador de carga, para que el catálogo no baje
    de golpe cuando llegan las fotos. El punto 12 B.4 solo dice cuándo no se pinta.
  - (e) **La franja enseña todos los paquetes,** aunque abajo se haya elegido una categoría.
  - (f) **El visor no tiene dirección propia.** Recargar con el visor abierto vuelve a la página de fotos, y "atrás" del
    navegador sale de la página de fotos. Con dirección propia haría falta otra ruta, con sus estados de carga, de error
    y de foto que no existe, y una petición más del catálogo al abrirla; el punto 12 B.5 deja la elección al plan.
  - (g) **La flecha sustituye a "Volver al paquete"** en la página de fotos (no quedan dos caminos de vuelta arriba) y
    **lleva a la página madre,** no a la última visitada: del detalle, a la portada.
  - (h) **Los bordes de "Incluye:"** del mínimo 8.
  - (i) **Los datos de contacto son texto que se puede copiar, no enlaces:** `url_launcher` entra en G, y el punto 12 no
    pide que abran el correo ni el teléfono.
  - (j) **El "Ecotur ASOPRADO" suelto del pie se va,** para no decirlo dos veces junto a la placa.
- **Límites:**
  - Ningún color, tamaño de letra, peso, separación de letras, radio ni espaciado a mano (`AGENTS.md` §4): los dos velos,
    el negro del visor y los estilos nuevos son valores de `lib/theme/`, con nombre por uso, y el contraste de cada par
    nuevo se mide y se declara. Los únicos textos en mayúsculas sostenidas son los cuatro que fijó David.
  - Ningún paquete nuevo: `pubspec.yaml` cambia solo en sus líneas de imágenes y `pubspec.lock` no cambia.
  - Capas (`AGENTS.md` §3): la franja y el visor reciben datos y no llaman a un servicio; qué fotos van en la franja lo
    dice `CatalogViewModel`; `DetailsViewModel` no importa nada de la vista.
  - `descriptionParagraphs` conserva lo que hace y sus cuatro pruebas no se editan.
  - No se usa `TickerMode.of`: la documentación actual lo marca obsoleto ("Referencias").
  - La portada no lleva ningún botón naranja, y el detalle sigue con uno solo, "Reservar".
  - No se tocan `AppShell`, `ShellViewModel`, `lib/app_router.dart`, `tourist_card.dart`, `booking_card.dart`,
    `app_calendar.dart`, `image_carousel.dart`, `photo_mosaic.dart`, `_PinnedInColumn`, la composición del catálogo,
    "Experiencias", `AppColors.photoVeil` (lo usa el inicio de sesión), `_book` (es de G) ni ninguna pantalla vieja.
- **Pruebas** (`AGENTS.md` §6: se prueba donde hay lógica, y las dos piezas nuevas que se mueven o atienden al teclado
  ganan la suya, como `AppSkeleton` y `AppCalendar`). En los tres archivos que ya existen se añaden casos; ninguno se
  borra ni se cambia.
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
  - `test/details_viewmodel_test.dart`, "qué incluye": (16) un último párrafo "Incluye: a, b, c." da tres etiquetas, sin
    el punto, y los demás párrafos sin él; (17) una descripción sin ese párrafo no da etiquetas y conserva sus párrafos;
    (18) un párrafo `Incluye:` que no es el último se queda como texto; (19) "incluye:" en minúsculas vale; (20) un trozo
    vacío no es etiqueta, y `Incluye:` sin nada detrás no da etiquetas y se queda como texto.
  - `test/photo_viewer_test.dart` (nuevo): (21) se abre en la foto pedida, con su contador; (22) las flechas y las
    teclas de flecha pasan de foto y no pasan de la primera ni de la última; (23) Escape y "Cerrar" lo cierran, y lo que
    había debajo sigue ahí; (24) con una sola foto no hay flechas ni contador.
  - **Las 186 de hoy siguen pasando sin tocar una espera.** `test/ui_render_test.dart` no se edita: su prueba 2 es la
    comprobación de que la portada, con su aparición, termina. Si se cuelga, se arregla la portada, no la prueba.
  - La portada, el pie, la placa y la flecha solo cambian el aspecto: se miran a mano en la parada. Se busca por `Key` o
    por tipo; el único texto que se afirma es el contador del visor, que es todo lo que esa pieza escribe.
- **Parada visual: sí.** David vuelve a mirar la portada, el marco, el detalle y las fotos antes de que entre el dinero
  (G). Es una sola parada para todo el retoque.
- **Criterio de aceptación:** la comprobación de interfaz da 0 en `lib/screens/catalog_screen.dart`,
  `lib/screens/details_screen.dart`, `lib/screens/photo_gallery_screen.dart` y en los archivos de `lib/widgets/catalog/` que
  la fase toque o cree; en los de `lib/widgets/common/` que toca, `grep -nE
  'Color\(0x|\bColors\.|fontSize:|fontFamily:|circular\(|FontWeight\.|broken_image' lib/widgets/common/app_footer.dart
  lib/widgets/common/app_logo.dart lib/widgets/common/app_back_button.dart lib/widgets/common/app_top_bar.dart | grep -v
  'Colors\.transparent'`, 0 líneas (hoy 0);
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
  `grep -c 'AppBackButton' lib/screens/details_screen.dart` y `grep -c 'AppBackButton' lib/screens/photo_gallery_screen.dart`
  dan 1 o más (hoy 0 y 0); `grep -c '_photoCountLabel' lib/screens/photo_gallery_screen.dart` da 0 (hoy 2),
  `grep -cE "'1 foto'|fotos'" lib/screens/photo_gallery_screen.dart` da 0 (hoy 1) y
  `grep -c 'Volver al paquete' lib/screens/photo_gallery_screen.dart` da 0 (hoy 1);
  `grep -rn 'Incluye:' lib | wc -l` y `grep -rn "Key('details_includes')" lib | wc -l` dan 1 o más (hoy 0 y 0);
  `grep -rnE 'FLUTTER_TEST|Platform\.environment|TickerMode\.of' lib | wc -l` da 0 (hoy 0);
  `grep -rn 'MaterialPageRoute(' lib | wc -l` sigue en 5 y `grep -rnE 'Navigator\.push' lib | wc -l` sigue en 5;
  `grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l` da 30 o más (las 19 de hoy y las 11 de la fase);
  `git diff --stat <hash>~1 <hash> -- lib/app_router.dart test/app_router_test.dart test/ui_render_test.dart
  test/ui_render_test.mocks.dart pubspec.lock lib/widgets/common/app_shell.dart lib/view_models/shell_viewmodel.dart
  lib/widgets/catalog/tourist_card.dart lib/widgets/catalog/booking_card.dart lib/widgets/catalog/image_carousel.dart
  lib/widgets/catalog/photo_mosaic.dart lib/widgets/common/app_calendar.dart lib/services lib/models lib/abstractions`
  no da salida; compuerta en PASS. El handoff trae: la tabla de contraste de la portada (con el 54 % y con el 40 %) y la
  de qué foto se elige y cuánto se estira; el velo de la franja y su contraste sobre una foto blanca; cada valor nuevo
  del tema con su contraste; el ancho de la placa y de "Experiencias" a 375 y a 320 px; dónde quedó "Qué incluye"; los
  textos nuevos y los que se van; y las desviaciones de forma.
- **Fuera de alcance de esta fase:** los festivos cerrados en el calendario (punto 12 A.9: son del backend); los nombres
  y los textos de los seis paquetes (punto 12 A.10: contenido, fuera del repositorio; los carga David); que la tarjeta del
  catálogo deje de enseñar el párrafo `Incluye:` cuando la descripción es corta (`tourist_card.dart:235-241`); que una foto
  de la franja lleve a su paquete; que los datos del pie sean enlaces; un selector de etiquetas en el formulario de paquete
  `(backlog FE-31)`; los cuatro hallazgos de la auditoría de F que David no ha juzgado (punto 20 de "Lo que David confirma
  al aprobar"); y poner al día la skill `design-system` (Residual 13, de David).
- **Commit:**
  ```text
  feat(ui): rework the cover and retouch the package pages after the stop

  At the visual stop after the package page the cover looked dated (a
  small photo stretched on a wide monitor, under a green veil), the frame
  gave no way to reach ASOPRADO, and the package pages had no way back,
  no large view of a photo and nothing about what a package includes.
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
    phones and opening hours; the logo plate reads "Ecotur ASOPRADO".
  - The package page and its photo page get a back arrow. The photo page
    drops its photo count, and a tap on a photo opens it large on a dark
    viewer with a counter, arrows, the arrow keys and Escape. The viewer
    has no address of its own.
  - The package page shows what it includes as labels, read from a last
    paragraph of the description that starts with "Incluye:". It is a
    stopgap until the API serves them (FE-31).

  "Reservar" is wired in the next commit.
  ```

### Fase G — Confirmar una reserva y llevar al turista a pagar
**Encargo de diseño** (adenda, punto 6: pantalla 5; punto 3: "Reservar", "Pagar" y "Volver de la pasarela"; segunda adenda,
punto 1.3: pagar son dos toques).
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

  Without a session "Reservar" still opens the old sign-in page; the dialog
  that returns to the reservation comes next. See ADR-0006.
  ```

### Fase H — Iniciar sesión sobre la página, verificar el correo y avisar de la sesión terminada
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
  - `ui_render_test.dart`, pruebas 1 y 3: se adaptan a la forma nueva sin perder lo que comprueban.
- **Parada visual:** no.
- **Criterio de aceptación:** `grep -rn 'UIHelpers.showSnackBar' lib/screens/auth_screen.dart lib/screens/verification_screen.dart`,
  `grep -rn 'Verificación de seguridad' lib` y `grep -rn 'prado_splash' lib pubspec.yaml`, 0 líneas;
  `grep -c 'reenviar-verificacion' lib/services/auth_service.dart` da 1; `grep -c 'sessionExpired' lib/main.dart` da 1 o más;
  `grep -rnE 'import .*(screens|widgets)/|BuildContext|Navigator\.|go_router' lib/view_models`, 0 líneas; `grep -c
  'SessionService.shared' test/auth_flow_test.dart` da 0; la comprobación de interfaz da 0; compuerta en PASS.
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
- **Parada visual:** no.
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

### Fase J — Dar el marco a la administración, contar las reservas y listarlas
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
contiene un patrón que deba dar 0.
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
grep -rnE '^\s*testWidgets\(' test | grep -v mocks | wc -l                               # 34 o más (las 19 que deja F, las 11 de la fase F2 y las 4 del criterio 12)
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
# segunda adenda, punto 12: el retoque tras la parada de F (fase F2)
git ls-files assets/images/portada-01.jpg | wc -l ; grep -rn 'portada-01' lib pubspec.yaml | wc -l   # 0 y 0
grep -c 'portada-02' pubspec.yaml                                                        # 2
grep -rn 'coverVeil' lib | wc -l                                                         # 0
grep -rnE 'te.u00A0espera|Ver experiencias' lib | wc -l                                  # 0
for t in 'VIVE TU TERRITORIO' 'CONOCE TU PAÍS' 'DISFRUTA NUEVAS EXPERIENCIAS' 'QUE ASOPRADO TIENE PARA TI'; do grep -rn -- "$t" lib | wc -l; done   # cada línea, 1 o más
grep -rn 'PARA TÍ' lib | wc -l                                                           # 0
for t in 'Km 1 vía Prado - Purificación' 'asoprado2008@yahoo.es' '318 390 25 25 - 318 415 20 37' '7:00 am - 12:30 pm y 2:00 pm - 6:00 pm' 'atencionalciudadanoasoprado@gmail.com'; do grep -c -- "$t" lib/widgets/common/app_footer.dart; done   # cada línea, 1 o más
grep -c 'Ecotur ASOPRADO' lib/widgets/common/app_logo.dart                               # 1 o más
grep -c "'Ecotur ASOPRADO'" lib/widgets/common/app_footer.dart                           # 0
grep -c '_photoCountLabel' lib/screens/photo_gallery_screen.dart                         # 0
grep -c 'AppBackButton' lib/screens/details_screen.dart lib/screens/photo_gallery_screen.dart   # 1 o más en los dos
grep -rn 'Incluye:' lib | wc -l                                                          # 1 o más
grep -rnE 'FLUTTER_TEST|Platform\.environment|TickerMode\.of' lib | wc -l                # 0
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

**Parada tras F2** (la portada, el marco, el detalle y las fotos, otra vez). **Antes de mirar:** reinicia el cliente local y
carga en tu backend local los textos nuevos de los seis paquetes (`actualizar_textos.py`, fuera del repositorio): sin el
párrafo `Incluye:`, ningún paquete enseña "Qué incluye". La portada mírala además en tu monitor de 2560 px.

| Qué | A 375 px | A 1280 px | Estados |
|---|---|---|---|
| Portada | La foto ocupa el 84 % del alto y se ve nítida; "VIVE TU TERRITORIO" y "CONOCE TU PAÍS", centrados y enteros, sin partir una palabra | Foto de borde a borde, nítida también a 2560 px; velo negro parejo; los dos textos centrados a lo ancho y a lo alto; ningún botón | Al abrir, el texto sube y se aclara, una vez; al volver de un paquete no se repite. **¿El velo al 54 % o al 40 %?** (el handoff trae el contraste con los dos) |
| Franja de fotos | Bajo la portada; las letras caben; se pasa con el dedo; el control de pausa se toca bien | 400 px de alto; cambia sola cada 5 s deslizándose a la izquierda, con su texto; se detiene con el puntero encima | Con los seis paquetes, y tras la última vuelve la primera; el control la pausa y la reanuda; con la red lenta, un bloque de carga en su sitio; con la API apagada no aparece; al volver de un paquete sigue donde iba. **¿Se lee el texto sobre las fotos más claras?** |
| Primera vista | La portada | A 1280 × 800, la portada y el borde de la franja; el primer paquete queda a pantalla y media (lo aceptaste) | "Experiencias", en la barra, baja al catálogo |
| Placa del logo | El logo y "Ecotur ASOPRADO" dentro de la placa blanca; "Experiencias" entera y la cuenta, sin desbordes | Lo mismo, en la barra y en el pie | Sin sesión y con sesión |
| Pie | Centrado, en una columna: la placa, la frase y los cinco datos, sin cortar un correo | Centrado | Los cinco datos, letra a letra; un correo se puede seleccionar y copiar; el mismo pie en la portada, en el detalle y en las fotos |
| Volver | La flecha, arriba a la izquierda, se lee sobre la foto del carrusel | Arriba a la izquierda | Del detalle, a la portada (**mira si conserva la categoría elegida y por dónde ibas: nadie lo ha visto en un navegador**); de las fotos, al paquete, con el día elegido puesto; también mientras carga, con error y con un paquete que no está |
| Página de fotos | Sin "5 fotos"; una sola forma de volver arriba; cada foto se puede pulsar | Lo mismo | Con cinco fotos y con una |
| Visor | La foto, ajustada al ancho, sobre negro; se pasa con el dedo; "Cerrar" y el contador, arriba | La foto, ajustada a la ventana y sin recortar; una flecha a cada lado; "2 / 5" arriba; "Cerrar", arriba a la izquierda | Abrirlo por la tercera foto; las teclas de flecha y Escape; en la primera no hay anterior y en la última no hay siguiente; al cambiar el tamaño de la ventana la foto se reajusta; con una sola foto, ni flechas ni contador; recargar vuelve a la página de fotos. **"Atrás" del navegador con el visor abierto: mira dónde cae** (nadie lo probó) |
| Qué incluye | El bloque "Qué incluye" con sus etiquetas, todas a la vista y sin cortar | Lo mismo, donde lo declare el handoff | Los seis de la demostración; un paquete sin ese párrafo no enseña el bloque; "Sobre esta experiencia" ya no repite el párrafo; la última etiqueta no lleva punto. **Si no te gusta cómo se ve, dilo:** la otra forma son etiquetas fijas en el código |

**Al terminar, tras L**

| Pantalla | Qué mirar, a los dos anchos | Estados |
|---|---|---|
| Inicio de sesión y registro | Se abren sobre la página y la devuelven; el registro conserva lo suyo | Contraseña equivocada: el error junto al formulario; una cuenta sin verificar ve el mensaje de la API (403) y el camino para pedir otro correo; "Reservar" sin sesión lleva a la confirmación tras entrar |
| Verificación | El mensaje es el de la API | Enlace usado dos veces; enlace caducado (400) y pedir otro; el mensaje del reenvío; tras verificar, la dirección ya no lleva el token |
| Confirmar y pagar | Resumen y un solo camino, en dos toques: confirmar y abrir la página de pago | Fecha ya tomada (409); tras confirmar, sin otro toque, se ven el importe, la hora límite y un solo botón, y el backend no deja nada de más (lo que David quería comprobar al conectar); el botón abre Wompi en otra pestaña; "Estamos confirmando tu pago"; tras pagar, "Confirmada" |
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
    entre letras" (`verificacion.md:535-536`). Destino: un PR de David, con el Residual 12.
14. **"Qué incluye" es un marcador:** el cliente lee un dato de un párrafo de texto libre, y depende de que quien escribe
    el paquete siga esa forma. Destino: `(backlog FE-31)`, que ya tiene la fila, y el séptimo texto para el backend.
15. **La foto "móvil" de la portada es apaisada** (1600 × 1068 px) y la portada de un teléfono es más alta que ancha: con
    densidad 2 o más se estiraría, así que la fase pinta ahí la de 3840 px (1,94 MB). Cuenta del redactor: a 375 × 667 px,
    1,05 veces con densidad 2 y 1,57 con densidad 3. Destino: la sesión Mentor, si David quiere un recorte vertical para
    teléfono; si no, se acepta.
16. **El modelo toma como foto principal la primera de `images` y no lee `is_primary`**
    (`lib/models/tourist_service_model.dart:81-85` y `:115-117`). El contrato da ese campo; no se comprobó que la API
    ponga siempre la principal en primer lugar. La franja usa la misma que ya pinta la tarjeta. Destino: fila nueva, baja.
17. **`docs/CONTEXT.md` §3 sigue diciendo que el pie no lleva datos de contacto** (fila del 26 dic), y lo mismo el punto
    1.4 de la segunda adenda y el mínimo 1 de la fase E. El punto 12 A.4 lo cambia. Destino: la sesión Mentor, al
    registrar la aprobación de F2.
18. **Lo que David no ha juzgado de la auditoría de F** (punto 20 de "Lo que David confirma al aprobar"): la semana del
    calendario desde el domingo y sin marcar hoy; los días de menos de 48 px por debajo de 368 px de ancho;
    "Experiencias" en el detalle; las dos peticiones del catálogo al abrir un paquete por su dirección; y si
    `_PinnedInColumn` se queda. Destino: decisión de David; lo que diga que sí, a la fase que vuelva a tocar el detalle
    (G) o a una fila nueva.
19. **La tarjeta del catálogo pinta `description` tal cual** (`lib/widgets/catalog/tourist_card.dart:235-241`): en un
    paquete de descripción muy corta, el párrafo `Incluye:` puede asomar en sus renglones. Destino: decisión de David
    (punto 20); si entra, es de `(backlog FE-31)`.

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

- **Fase F2** (consultadas el 28 dic con Context7, `/websites/api_flutter_dev`, que avisa de que no sabe si su página es la
  de la 3.38.9; leídas además en el SDK local, `packages/flutter/lib/src/`):
  - `showDialog` con `Dialog.fullscreen`, para el visor · Flutter 3.38.9 (el SDK) ·
    https://api.flutter.dev/flutter/material/Dialog/Dialog.fullscreen.html · Context7 no devolvió la página del
    constructor: leído en el SDK local, `material/dialog.dart:91` y `:1483-1497` (`barrierDismissible` y `useRootNavigator`
    valen `true` si no se dice otra cosa).
  - Escape cierra una ruta que se puede descartar · https://api.flutter.dev/flutter/widgets/RawDialogRoute/barrierDismissible.html
    · `widgets/routes.dart:949-964` y `widgets/app.dart:1268`.
  - `CallbackShortcuts` con `SingleActivator`, para las teclas de flecha: solo actúa si algo dentro de él tiene el foco ·
    https://api.flutter.dev/flutter/widgets/CallbackShortcuts-class.html · `widgets/shortcuts.dart:1186` y `:436`.
  - `ModalRoute.isCurrentOf`, para saber si hay otra página o un diálogo encima · `widgets/routes.dart:1305`. Una página
    tapada por otra opaca queda con sus animaciones en silencio (`widgets/overlay.dart:874-883`), pero un `Timer` sigue
    corriendo. **`TickerMode.of` no se usa:** la documentación actual lo marca obsoleto
    (https://api.flutter.dev/flutter/widgets/TickerMode/of.html); en el SDK local todavía no lo está
    (`widgets/ticker_provider.dart:59`).
  - `MediaQuery.devicePixelRatioOf` y `MediaQuery.sizeOf`, para elegir la foto de la portada · `widgets/media_query.dart:1405`
    y `:1319`. `PageController.animateToPage`, para el deslizamiento · `widgets/page_view.dart:202`.
  - Un `Timer` que sigue pendiente al desmontarse el árbol hace fallar la prueba ·
    `packages/flutter_test/lib/src/binding.dart:1617`.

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
