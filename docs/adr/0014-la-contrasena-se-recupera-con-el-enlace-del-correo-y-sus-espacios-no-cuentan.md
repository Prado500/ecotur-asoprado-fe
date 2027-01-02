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
