# ADR-0005 — Las pantallas tienen dirección: `go_router`

- **Estado:** aceptada (David, 26 dic 2026, 11:59, al aprobar el plan de FE-29; bitácora `2026-12-26`). Segunda redacción: la
  decisión de fondo es de David (26 dic, 09:03, "si, con dirección"; 10:02, "va go_router"), conociendo los
  límites de las rutas con nombre; este ADR dice cómo se usa y qué límites tiene. La primera redacción ("rutas
  con nombre sobre el `Navigator`") nunca se aceptó.
- **Enmendado por:** el ADR-0007 (28 dic 2026: las páginas públicas comparten la petición en curso; cambia el
  punto 11 y hace cierta la consecuencia sobre el coste de abrir un paquete por su dirección) y el ADR-0008
  (28 dic 2026: el visor de fotos usa `Router.neglect` al cambiar de foto; es la única excepción a la
  consecuencia que dice que esa llamada "no se hace").
- **Ámbito:** cómo navega el cliente y qué muestra la barra de direcciones del navegador. Es el ADR que
  `AGENTS.md` §2 pide para añadir un enrutador.

## Contexto

- Las 21 rutas de `lib/` se crean con `MaterialPageRoute(` sin `settings`: no tienen nombre. La única
  dirección que el cliente entiende es la del enlace de verificación, y solo al arrancar
  (`lib/main.dart:50-68`).
- Por eso la dirección conserva `#/usuarios/verificar-email?token=…` después de iniciar sesión, y recargar
  la página en el detalle de un paquete vuelve a la entrada.
- La API no tiene ruta pública de un solo paquete (fila FE-29).
- El correo de verificación que envía el backend ya enlaza a `/#/usuarios/verificar-email?token=…`.
- Con rutas con nombre, el botón "adelante" del navegador no funciona y una dirección escrita a mano con la
  aplicación abierta apila una pantalla; la documentación de Flutter propone un paquete de rutas
  (https://docs.flutter.dev/ui/navigation, leída el 26 dic por la sesión Mentor: segunda adenda, punto 1).
- El repositorio está en Dart 3.10.8 (Flutter 3.38.9, fijado). `go_router` 18 pide Dart 3.12 y Flutter 3.44; la
  más nueva que admite Dart 3.10 es la **17.5.0** (pub.dev, lista de versiones entera, 26 dic), y es la que
  resuelve `flutter pub add go_router` (ensayo en seco, 26 dic). Lo publica flutter.dev y se declara completo:
  recibe correcciones, no funciones nuevas (su `README.md`).

## Decisión

1. **Entra `go_router`, en la 17.5.0.** Con `url_launcher` (ADR-0006) son los dos paquetes nuevos de FE-29.
2. **Una sola tabla,** `lib/app_router.dart`: es el único archivo que crea el `GoRouter`, y `EcoturApp` lo
   monta con `MaterialApp.router`. Las direcciones son constantes y funciones de `AppRoutes`; ninguna pantalla
   escribe una dirección a mano ni construye otra pantalla para navegar.
3. **Se conserva la estrategia de direcciones con `#`,** la que Flutter trae por defecto y `go_router` no
   cambia: el enlace del correo sigue valiendo y el servidor no necesita reglas de reescritura. No se llama a
   `usePathUrlStrategy`.
4. **Se navega con `context.go(dirección)`.** La pila sale de cómo se anidan las rutas: una dirección que no
   es `/` ni `/admin` es ruta hija, así que al abrirla debajo queda su madre y "volver" tiene adónde ir.
   `context.push<T>(dirección)` queda para lo que devuelve un resultado a quien lo abrió: el inicio de sesión
   sobre la página y los formularios que abre un tablero. Se cierra con `context.pop(resultado)`.
5. **Qué dirección corresponde según la sesión lo decide una función pura,** `AppRoutes.redirect`: recibe la
   dirección pedida, si hay sesión y el rol, y devuelve la dirección a la que hay que ir o `null`. El
   `redirect` del enrutador solo la llama con lo que dice `SessionService` (ADR-0004). Una dirección que pide
   sesión, o un rol que la persona no tiene, abre la entrada (`/`); una dirección sin ruta, también
   (`onException`). Se prueba sin montar pantallas.
6. **No se usa `refreshListenable`.** La sesión cambia en cuatro sitios (iniciar sesión, cerrarla, el 401 y el
   perfil al cambiar el correo o eliminar la cuenta) y en los cuatro quien la cambia ya navega; así el aviso
   de la entrada viaja con esa navegación. Tras un 401 navega la raíz de la aplicación, que escucha la sesión
   (ADR-0004, punto 5): ni el cliente HTTP ni un ViewModel importan `go_router`.
7. **Salir de la verificación o del inicio de sesión es un `context.go`,** que sustituye la pila y la
   dirección: deja de llevar el token.
8. **El inicio de sesión se abre sobre la página en la que está la persona:** su ruta pinta una página no
   opaca (`CustomTransitionPage` con `opaque: false`), quien la abre espera `context.push<bool>` y continúa:
   desde "Reservar", a la confirmación con la fecha elegida. Abierto por su dirección, debajo queda la portada.
9. **Lo que viaja en memoria va en `extra`** (el paquete que ya se tenía, el aviso de la entrada). `extra` es
   de toda la pila que arma una dirección, no de una ruta: cada ruta lee el suyo comprobando el tipo. No se
   añade un `extraCodec`: al recargar se pierde, y cada ruta dice qué hace sin él (un paquete se carga por su
   `id`; un formulario de edición vuelve a su tablero).
10. **Abrir un paquete por su dirección** carga `GET /servicios/` y busca el `id`; si no está, la pantalla lo
    dice.
11. **La tabla recibe los servicios que entrega a cada pantalla** (`AppServices`, todos opcionales, y con
    ellos la sesión): una prueba monta la aplicación entera con dobles y con su propia sesión, y sin ellos cada
    pantalla usa su valor por defecto.
12. **Mientras dura FE-29 conviven dos formas de abrir una pantalla.** Una pantalla que aún no pasó por su
    fase puede seguir apilando otra con `Navigator.push` y cerrándola con `Navigator.pop`, que `go_router`
    admite. Lo que no se hace sobre una página del enrutador es reemplazarla con el `Navigator`
    (`pushReplacement`, `pushAndRemoveUntil`): el enrutador seguiría creyéndola puesta. Al terminar el ítem no
    queda ningún `MaterialPageRoute(` en `lib/`.

## Consecuencias

- La portada, un paquete, su reserva, mis reservas, el perfil y las pantallas de administración se pueden
  recargar y enlazar, y los botones "atrás" y "adelante" del navegador recorren lo visitado.
- **Lo que se abre con `push` no cambia la barra de direcciones:** sigue la de la página de debajo
  (`GoRouter.optionURLReflectsImperativeAPIs` es falso por defecto, y su documentación desaconseja subirlo).
  Con el inicio de sesión es lo que se quiere; con un formulario abierto desde su tablero, recargar vuelve al
  tablero.
- "Atrás" en el navegador vuelve a la dirección anterior, también a la del enlace de verificación, cuyo token
  ya está usado. Quitarla del historial (`Router.neglect`) no hace falta y no se hace.
- Cada apertura directa de un paquete cuesta una petición del catálogo entero. Con seis paquetes no pesa; el
  catálogo no se pagina (decisión del 23 dic).
- La versión queda atada a la de Dart: la 18 no entra sin subir Flutter, que está fijado en 3.38.9. El paquete
  solo recibe correcciones, así que quedarse en la 17 no deja atrás funciones.
- Las vistas (`lib/screens/`, `lib/widgets/`) importan `go_router` para navegar; los ViewModels, los
  servicios, los modelos y el cliente HTTP, no.
- **`AGENTS.md` §2 dice "navegación con `Navigator`".** Con este ADR aceptado esa línea queda vieja; la
  cambia David en un PR (ningún agente edita `AGENTS.md`).
- Las direcciones son texto que la persona ve: van en español y sin datos sensibles.
- **Sin ensayar:** nada de esto se ha corrido. Context7 no sirve la documentación de la 17.5.0 (sirve la de la
  18); lo que aquí se afirma del paquete se leyó en el propio paquete 17.5.0 (`doc/` y `lib/src/`).

## Alternativas descartadas

- **Rutas con nombre sobre el `Navigator`.** Era la primera redacción de este ADR: sin paquete nuevo, pero sin
  botón "adelante" y apilando una pantalla por cada dirección escrita a mano. David la cambió por `go_router`.
- **La API `Router` a mano.** Más código del que este proyecto puede sustentar para trece pantallas.
- **`go_router` 18.** Pide Dart 3.12 y Flutter 3.44; obligaría a subir Flutter en los dos pipelines a mitad
  del ítem.
- **`refreshListenable` con la sesión.** Reevalúa la pila en cada cambio de la sesión, también con el inicio
  de sesión abierto encima y esperando su resultado, y no deja pasar el aviso de la entrada.
- **Direcciones sin `#`** (`usePathUrlStrategy`). Pide una regla de reescritura en el servidor y cambiar el
  enlace del correo en el backend.
- **Rutas con tipo generadas** (`go_router_builder`). Otro paquete y código generado para una docena de
  direcciones.
- **Seguir sin direcciones.** Es el defecto que la fila describe.

## Evidencia

- `docs/deuda/FE-29/verificacion.md`: tabla A (la dirección que conserva el token), "Rincones", punto 4;
  adenda, puntos 1 y 4; segunda adenda, puntos 1 y 2 ("Lo que la navegación tiene que seguir cumpliendo").
- `docs/deuda/FE-29/plan.md`: "Análisis del redactor" (cómo cumple la navegación esa lista), fase D y
  "Referencias".
- `go_router` 17.5.0 (pub.dev): `pubspec.yaml` (`sdk: ^3.10.0`, `flutter: ">=3.38.0"`), `doc/navigation.md`,
  `doc/redirection.md`, `doc/web.md`, `doc/error-handling.md`, `lib/src/router.dart` y
  `lib/src/pages/custom_transition_page.dart`.
