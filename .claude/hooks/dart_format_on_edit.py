"""Hook PostToolUse: formatea con `dart format` el archivo .dart recién editado.

Claude Code envía por stdin un JSON con `tool_input.file_path`. Si el archivo es Dart, se formatea
(determinista: el formato nunca se discute). Si `dart format` no puede formatearlo (error de sintaxis),
salimos con código 2 y el error en stderr: Claude Code se lo muestra al agente, que debe corregirlo antes
de seguir. Cualquier otro fallo del hook sale con 0 para no bloquear el trabajo por un problema del hook.
"""

from __future__ import annotations

import json
import shutil
import subprocess
import sys


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except Exception:
        return 0
    path = (payload.get("tool_input") or {}).get("file_path") or ""
    if not path.endswith(".dart"):
        return 0
    dart = shutil.which("dart")
    if dart is None:
        return 0
    try:
        result = subprocess.run([dart, "format", path], capture_output=True, text=True)
    except Exception:
        return 0
    if result.returncode == 0:
        return 0
    sys.stderr.write(f"dart format no pudo formatear {path}:\n{result.stdout}{result.stderr}")
    return 2


if __name__ == "__main__":
    sys.exit(main())
