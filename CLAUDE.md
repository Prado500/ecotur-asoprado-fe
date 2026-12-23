@AGENTS.md

# Específico de Claude Code

- **Subagentes** (`.claude/agents/`): `deuda-verificador`, `plan-redactor`, `fase-ejecutor`, `handoff-auditor`.
  Cada uno corre en contexto propio; solo su informe final vuelve a la conversación.
- **Comandos** (`.claude/commands/`): `/deuda-verificar`, `/deuda-planear`, `/implementar`, `/auditar`,
  `/implementar-item <ID>` (encadena las fases pendientes y sus auditorías, con paradas),
  `/revisar <ID> <artefacto>` (segunda opinión senior, sin tocar nada), `/duda <pregunta>` (modo profesor) y
  `/pr` (título, descripción y mensaje de merge con las skills `commit-author` y `pr-author`).
- **Hooks** (`.claude/settings.json`): tras cada edición de un `.dart`, `dart format` sobre ese archivo; si el
  archivo no se puede formatear (error de sintaxis), el error vuelve al agente. La compuerta completa
  (`dart tool/check.dart`, AGENTS §7) la corren `fase-ejecutor` y `handoff-auditor`.
- **Permisos** (`.claude/settings.json`): `git push/pull/merge/rebase/checkout`, `rm -rf` y la lectura de
  `.env` están denegados. Es la versión ejecutable de la sección 10 de AGENTS.md.
- **Skills del proyecto** (`.claude/skills/`): `design-system` (toda pantalla o widget), `flutter-test-sanitizer`
  (toda prueba), `commit-author`, `pr-author` y `5-whys`.
- **Plugins que no viajan con el repositorio** (los instala David en su Claude Code): el oficial de Flutter,
  `dart-flutter@dart-flutter`, y el de Anthropic, `frontend-design@claude-plugins-official`. Ninguna regla de
  este repositorio depende de que estén instalados.
- Lee `docs/CONTEXT.md` al iniciar una sesión larga; es el estado del mundo.
