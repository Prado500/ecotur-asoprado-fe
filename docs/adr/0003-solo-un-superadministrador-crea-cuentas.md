# ADR-0003 — Solo un superadministrador crea cuentas, y nadie acepta los términos por otra persona

- **Estado:** aceptada (David, 24 dic 2026, 17:23; bitácora `2026-12-24`). Escrita al cerrar FE-12, el 25 dic.
- **Ámbito:** quién crea una cuenta desde el cliente y qué envía el cliente al crearla. Las reglas del backend
  no cambian: este ADR dice cómo las respeta el cliente.

## Contexto

- El backend guarda, por cada turista, qué versión de los términos aceptó. Su regla es que nadie los acepta
  por otro (ADR-0037 del backend, citado en `app/schemas/user.py`).
- `POST /usuarios/registro` es público y exige la versión aceptada. `POST /usuarios/admin` es solo de
  superadministrador y no lleva ese campo.
- Antes de FE-12, el formulario de administración mandaba a un administrador corriente por el registro
  público. Con los términos obligatorios, esa llamada responde 422.
- David pidió primero (24 dic, 16:56) que el cliente enviara la aceptación al crear la cuenta de un turista.
  La sesión Mentor no lo puso en el plan: el backend guardaría una aceptación que el turista no dio.

## Decisión

Dicho por David (24 dic, 17:23): "solo el superdmin crea; el admin sigue pudiendo editar info de los clientes,
pero los clientes solo nacen registrandose o de seeds para pruebas".

1. **Solo un superadministrador crea cuentas desde el cliente,** y solo de administrador o de
   superadministrador: al crear, el selector de rol no ofrece "Turista".
2. **Un administrador corriente edita las cuentas que existen.** Si abre el formulario de crear, ve un aviso
   que se lo dice y la forma de volver.
3. **Una cuenta de turista nace porque su dueño se registra,** o de los datos de prueba.
4. **El cliente nunca envía la aceptación de los términos en nombre de otra persona.**

## Consecuencias

- Lo que el backend guarda como aceptado lo aceptó quien dice.
- Un administrador corriente no puede dar de alta a un turista por teléfono o en persona: el turista se
  registra él mismo.
- El formulario de administración ya no llama al registro público (`AdminUserFormViewModel.saveUser`).
- **Lo garantiza la pantalla, no el ViewModel:** `AdminUserFormViewModel.setRole` acepta cualquier rol
  (`lib/view_models/admin_user_form_viewmodel.dart:99`). Hoy solo lo llama el selector.
- **Abierto, del lado del backend:** el formulario del superadministrador envía `"data_consent": true` escrito
  fijo (`lib/view_models/admin_user_form_viewmodel.dart:124`). Va con la fila de la política de datos
  `(backlog FE-28)`.

## Alternativas descartadas

- **Que el cliente envíe la aceptación al crear un turista.** Guarda un registro falso.
- **Dejar el selector con "Turista" para el superadministrador.** `POST /usuarios/admin` crearía una cuenta
  de turista sin términos aceptados.

## Evidencia

- `docs/deuda/FE-12/plan.md`, E3 y E4; `docs/deuda/FE-12/gaps.md`, auditorías de las fases E y Ebis.
- Pruebas: `test/admin_user_form_viewmodel_test.dart`.
- Bitácora `2026-12-24` (16:56, 17:13 y 17:23).
