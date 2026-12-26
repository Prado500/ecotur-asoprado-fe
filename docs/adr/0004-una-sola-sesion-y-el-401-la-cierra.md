# ADR-0004 — Una sola sesión, compartida, y una respuesta 401 la cierra

- **Estado:** aceptada (David, 26 dic 2026, 11:59, al aprobar el plan de FE-29; bitácora `2026-12-26`).
- **Ámbito:** cómo guarda el cliente la sesión y quién lee el token. No cambia el backend.

## Contexto

- Cada pantalla crea su `SessionService()`: hay cuatro (`lib/screens/auth_screen.dart:94`,
  `catalog_screen.dart:52`, `profile_screen.dart:36` y `admin_user_form_screen.dart:65`). Nadie fuera del
  servicio lee `isAuthenticated`.
- El cliente HTTP lee el token por su cuenta (`lib/abstractions/api_client.dart:11, 40-41, 131-132`), contra
  `AGENTS.md` §3: "ninguna otra clase lee ni escribe el token".
- Una respuesta 401 devuelve su mensaje y la sesión sigue abierta: cada acción posterior vuelve a fallar
  `(backlog FE-01)`.
- FE-29 necesita saber en cualquier pantalla si hay sesión: la barra común la pinta, "Reservar" la pide y
  las direcciones con sesión la exigen (ADR-0005).
- Decidido por David (26 dic, 09:03): la sesión vencida va dentro de FE-29; "una respuesta 401 cierra la
  sesión y lleva a la entrada con un aviso". La sesión Mentor propuso (adenda de la verificación, punto 4)
  una instancia creada al arrancar y pasada por constructor, sin gestor de estado.

## Decisión

1. **Hay una sola sesión:** `SessionService.shared`. `main()` la restaura antes del primer cuadro.
2. **Se sigue inyectando por constructor.** Toda clase que la usa la acepta como parámetro, para que una
   prueba pase la suya; el valor por defecto es la compartida (`widget.sessionService ??
   SessionService.shared`), nunca `SessionService()`.
3. **Solo `SessionService` toca el almacenamiento del token.** El cliente HTTP se lo pide en cada petición.
4. **Un 401 a una petición que llevaba token cierra la sesión** (`SessionService.expire()`): borra el token y
   deja la marca `sessionExpired`. Un 401 a una petición sin token (una contraseña equivocada) no cambia nada.
5. **Quien lleva a la entrada es la raíz de la aplicación,** que escucha la sesión: ni el cliente HTTP ni un
   ViewModel navegan (`AGENTS.md` §3). La entrada pinta el aviso.
6. **No entra un gestor de estado ni un inyector de dependencias.**

## Consecuencias

- La barra común escucha la sesión con `ListenableBuilder` y cambia sola al iniciar o cerrar sesión.
- Una instancia compartida es estado global: una dependencia que no se ve en la firma de quien usa el valor
  por defecto. Lo acota el punto 2, y que lo que guarda (un token en el almacenamiento del navegador) ya es
  único por naturaleza.
- El cliente HTTP pasa a conocer un servicio. Se acepta porque la alternativa es que siga leyendo el token
  él, que es lo que `AGENTS.md` §3 prohíbe.
- **El cliente no distingue por qué llegó el 401** (token vencido, cuenta desactivada o correo cambiado): el
  aviso dice que la sesión terminó, no que "venció".
- **El vencimiento no se lee del token:** una sesión guardada y ya vencida se descubre en la primera petición
  con token, no al arrancar.
- Un doble de `SessionService` hecho con mockito no avisa a quien lo escucha. Las pruebas que montan la
  aplicación entera usan la `SessionService` real sobre `SharedPreferences.setMockInitialValues`.

## Alternativas descartadas

- **Crear la instancia en `main()` y pasarla por constructor a todo** (la propuesta de la adenda). Obliga a
  cambiar el constructor de los cinco servicios y de las doce pantallas en una sola fase, antes de rediseñar
  ninguna (más de 25 archivos, ADR-0001), y deja sin valor por defecto el `widget.x ?? X()` de `AGENTS.md` §3.
  Lo que aporta, que una prueba pueda pasar su sesión, lo conserva el punto 2.
- **Un paquete de estado o de inyección** (`provider`, `get_it`). Un paquete nuevo para un solo objeto.
- **Un `InheritedWidget`.** El cliente HTTP no tiene `BuildContext`.
- **Dejarlo como está.** La barra no puede saber si hay sesión y el 401 sigue sin manejar.

## Evidencia

- `docs/deuda/FE-29/verificacion.md`: "Rincones", puntos 1 y 2; adenda, puntos 1, 2 y 4.
- `docs/deuda/FE-29/plan.md`, fases B y H.
- Fila FE-01 de `docs/backlog.md`.
