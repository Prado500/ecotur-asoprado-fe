# Handoff — FE-29, fase I5: el retoque tras la parada de I3

**Estado: COMPLETA, en dos commits.** Fecha: 2026-12-30. Rama `item/fe-29`. La fase es la Enmienda 15 del plan.
- `34f6bd7` (`feat(profile): show the e-mail address without letting it be changed`): puntos 1 y 2.
- `2f08889` (`fix(auth): leave one thing to do on the page that verifies the e-mail`): puntos 3 a 6.

`current_target` pasa a `Fase_I4`, que sigue bloqueada y sin aprobar: la corrida se detiene aquí. **Parada visual: SÍ, pendiente de David.**
**Ningún agente vio estas pantallas en un navegador.**

## Arranque
- `git status --short`, limpio. `git fetch origin`, bien. `Base develop`, `origin/develop` y el `merge-base`: `038d4a3` los tres.
- Compuerta antes de tocar nada: formato 0, análisis 0, 418 pruebas; 67 `testWidgets`. Es la línea base de I5.

## Leído, y no leído
- **Leído:** `AGENTS.md`; del plan, los objetivos y decisiones, los criterios del ítem, la regla de alcance, las fases H, I e I2, el apartado previo a I2,
  la verificación final, los residuales 1 a 12 y las enmiendas 9 a 15; `progress.json`; `handoff-I3.md`; el final de `verificacion.md`; A8 de
  `docs/para-el-backend.md`; las dos skills.
- **No leído:** el resto del plan (las demás fases, casi todo el resumen, "Lo que David confirma" y el contrato) y de la verificación.
- Context7 no conectó. No hizo falta: ninguna API ni paquete nuevos.

## Archivos (14; los previstos)
`git show --stat --format= 34f6bd7`:
```
 lib/app_router.dart                    | 19 +++----
 lib/screens/profile_screen.dart        | 95 +++++++++++++++++++++-------------
 lib/view_models/profile_viewmodel.dart | 40 +++++---------
 test/auth_flow_test.dart               | 53 +++++++++++++++++++
 test/profile_viewmodel_test.dart       | 43 ++-------------
 5 files changed, 135 insertions(+), 115 deletions(-)
```
`git show --stat --format= 2f08889`:
```
 lib/screens/auth_screen.dart                   | 19 +++----
 lib/screens/my_reservations_screen.dart        |  5 +-
 lib/screens/verification_screen.dart           | 76 +++++++++++++++----------
 lib/view_models/verification_viewmodel.dart    | 27 +++++++--
 lib/widgets/auth/register_form.dart            |  2 +-
 lib/widgets/auth/resend_verification_form.dart | 52 ++++++++++++-----
 lib/widgets/common/app_shell.dart              |  6 ++
 lib/widgets/common/app_top_bar.dart            | 44 +++++++++------
 test/auth_flow_test.dart                       | 77 ++++++++++++++++++++++++++
 test/verification_viewmodel_test.dart          | 36 +++++++++++-
 10 files changed, 266 insertions(+), 78 deletions(-)
```

## Compuerta al terminar (`dart tool/check.dart`, con el código de `2f08889`, justo antes de su commit)
```
==================== RESUMEN ====================
format    PASS  (0 files need formatting)
analysis  PASS  (0 issues: 0 errors, 0 warnings, 0 infos)
tests     PASS  (423 passed, 0 failed)
=================================================
COMPUERTA: PASS
```
Con el código de `34f6bd7`, antes de su commit: PASS, 418 pruebas (se van dos y entran dos). Sobre los 14 archivos: `dart format`, "0 changed";
`flutter analyze`, "No issues found!".

## Criterio de aceptación (salida real, con el código de los dos commits)
| Comprobación | Esperado | Salida |
|---|---|---|
| `emailChanged` en `lib` y `test` | 0 | 0 |
| `ProfileField.email` en `lib` y `test` | 0 | 0 |
| `cerraremos tu sesión` en `lib` | 0 | 0 |
| `asoprado2008` en `lib` | 1 | 1 |
| `showsNavigation: false` en `lib/screens` | 1 | 1 |
| `const Divider()` en `auth_screen.dart` | 1 | 1 |
| `Teléfono` en `register_form.dart` | 0 | 0 |
| `bottom: AppSpacing.section` en `my_reservations_screen.dart` | 1 | 1 |
| Comprobación de interfaz (tres `grep`) sobre las cuatro pantallas y los dos widgets de `lib/widgets/auth/` | 0 | 0, 0 y 0 |
| Pruebas; `testWidgets` | 422 y 72 como mínimo | 423; 72 |

## Cómo se resolvió lo que el plan dejaba abierto
- **Qué cuenta como un 4xx:** `statusCode` de 400 a 499. Todo lo demás deja "Verificar mi cuenta", también una respuesta que llegó y no se pudo leer
  (un 200 con un cuerpo ilegible).
- **El orden en el perfil:** Cédula, Tipo de cuenta, Correo electrónico y, a un turista, la frase con el enlace; después, el formulario.
- **A quién se le dice:** `ProfileViewModel` gana `isTourist`, y `canDeleteAccount` pasa a leerlo.
- **El formulario de otro enlace** gana `title` y `isMainAction`. Sin ellos es el del inicio de sesión, igual que antes.

## Añadido que el plan no pide (para juzgar)
Con un enlace rechazado, la página vuelve a su principio, como ya hacía al verificar: el botón que la persona había tocado desaparece, y el motivo
está arriba.

## Desviaciones de forma
Ninguna. Los dos mensajes son los del plan, más la línea `Co-Authored-By`.

## Pruebas
- 418 → 423; `testWidgets`, 67 → 72. Se fueron las dos que nombra la enmienda, y solo esas. Entran siete: dos del `VerificationViewModel` (sin respuesta;
  con un 500) y cinco de pantalla (dos del perfil y tres de la verificación).
- **Ajustadas sin borrarse:** en `profile_viewmodel_test.dart`, la del 422 mira `firstName` donde miraba `email`; en `verification_viewmodel_test.dart`, la
  del 400 cambia de nombre.
- **Fallan cuando deben** (7 cambios en una copia fuera del repositorio, los 7 en rojo): ofrecer otro enlace ante cualquier fallo; contar un 500 como
  rechazo; dejar el botón con un enlace rechazado; la barra con su navegación; la frase para todas las cuentas; la tabla de rutas sin entregar
  `urlOpenerService`; el correo otra vez en un campo.
- **Sin prueba propia:** la línea del diálogo, los 48 px, "Celular" y el texto del aviso de eliminar. Son aspecto o rótulos (`AGENTS.md` §6).

## Medido en el motor de pruebas (temporal, fuera del repositorio; no es un navegador)
A 320, 375, 599, 600, 899 y 1280 px, con la letra a 1,0 y a 2,0 (12 casos): el perfil, su diálogo de eliminar, la verificación (antes, sin respuesta y
rechazada), el ingreso y el registro. Ningún desborde. "Mis reservas" no entró en esa medida. El selector del diálogo empieza 24 px debajo de la línea, más
su borde, en los dos tamaños.

## Textos nuevos que lee la persona (los fija la enmienda)
| Dónde | Texto |
|---|---|
| Perfil, un turista | Para cambiarlo, escríbenos a asoprado2008@yahoo.es |
| Diálogo de eliminar la cuenta | No podrás volver a entrar ni crear otra cuenta con este correo o esta cédula. Si después quieres recuperarla, escríbenos a asoprado2008@yahoo.es. |
| Verificación, enlace rechazado | ¿Problemas con el enlace? |
| Registro | Celular (opcional) |

## Qué mirar a mano (parada visual; a 375 y a 1280 px)
| Pantalla | Qué mirar | Estados |
|---|---|---|
| Perfil de un turista | El correo como dato, su frase debajo y el enlace, que abre el programa de correo; guardar un nombre sigue funcionando | Con un administrador: el correo, sin la frase |
| Diálogo de eliminar | El texto nuevo, entero, y los dos botones | — |
| Verificación | La barra con el logo solo, que lleva a la portada; el pie, igual | Antes de tocar; con la API apagada: motivo y botón; con un enlace vencido: motivo y formulario, con "Pedir otro enlace" en naranja; con sesión y sin ella |
| Ingreso y registro | La línea bajo la cabecera, quietos y desplazados. En teléfono el logo queda a 4 px de ella; en la hoja de los términos hay 8. En escritorio, la equis queda justo encima | "¿No te llegó el correo de verificación?": su formulario no cambia |
| Mis reservas | El aire antes del pie, al final de la lista | Con lista y vacía |

## Residuales y dudas
1. **La API sigue aceptando que un turista cambie su correo** (`docs/para-el-backend.md`, A8). El cliente ya no lo envía; quien tenga el token puede
   hacerlo sin él.
2. **`EntryNotice.sessionEnded` no cambia:** cuando ASOPRADO cambie el correo de una cuenta con la sesión abierta, su dueño leerá "Tu sesión terminó.".
3. **Un 4xx que no habla del enlace** (un 429, por ejemplo) también quita el botón: es lo que dice la enmienda. Recargar la página lo devuelve.

## Qué no pude comprobar
Nada en un navegador, en Android ni contra un backend: tampoco que el enlace abra de verdad el programa de correo, ni qué código da hoy la API a un
enlace vencido (las pruebas suponen 400).

## Para seguir
Línea base de lo que venga: formato 0, análisis 0, 423 pruebas, 72 `testWidgets`.
