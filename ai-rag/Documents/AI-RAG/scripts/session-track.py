#!/usr/bin/env python3
"""Runtime session state, finalization and recovery for AI-RAG.

The runtime state is intentionally separate from Markdown document frontmatter.
Defaults: ~/.local/state/ai-rag (override with AI_RAG_STATE_DIR or --state-dir).
"""

from __future__ import annotations

import argparse
import fcntl
import json
import os
import re
import secrets
import subprocess
import sys
import unicodedata
from contextlib import contextmanager
from datetime import date, datetime, timedelta, timezone
from pathlib import Path

SOURCE = Path.home() / "dotfiles" / "ai-rag" / "Documents" / "AI-RAG"
DOTFILES = Path.home() / "dotfiles"
DEFAULT_STATE = Path.home() / ".local" / "state" / "ai-rag"
DEFAULT_CONTEXT_FILE = DEFAULT_STATE / "context.json"
STATUSES = {"ACTIVE", "COMPLETED", "INTERRUPTED", "NEEDS_REVIEW"}
SLUG_RE = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
SESSION_SECTIONS = [
    "Identificación",
    "Estado inicial",
    "Trabajo realizado",
    "Resultados",
    "Decisiones",
    "Problemas",
    "Estado final",
    "Suposiciones",
    "Handoff",
    "Fuentes",
]
HANDOFF_SECTIONS = [
    "Proyecto",
    "Objetivo",
    "Estado actual",
    "Cambios realizados",
    "Evidencia",
    "Problemas conocidos",
    "Próximas acciones",
    "Archivos relevantes",
]
SECRET_PATTERNS = [
    re.compile(r"(?i)(password|passwd|token|secret|api[_-]?key|authorization)\s*[:=]\s*\S+"),
    re.compile(r"sk-[A-Za-z0-9_-]{16,}"),
    re.compile(r"ghp_[A-Za-z0-9]{20,}"),
    re.compile(r"AKIA[0-9A-Z]{16}"),
    re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----"),
]


def now_iso() -> str:
    return datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def parse_ts(value: str | None) -> datetime | None:
    if not value:
        return None
    try:
        return datetime.fromisoformat(value.replace("Z", "+00:00"))
    except ValueError:
        return None


def resolve_state_dir(args_state: Path | None = None) -> Path:
    raw = args_state or os.environ.get("AI_RAG_STATE_DIR") or DEFAULT_STATE
    return Path(raw).expanduser().resolve()


def validate_project(value: str | None) -> str:
    project = (value or "").strip() or "general"
    if not SLUG_RE.fullmatch(project):
        raise SystemExit(f"ERROR: proyecto inválido (usa kebab-case): {project}")
    return project


def slugify(value: str) -> str:
    value = unicodedata.normalize("NFKD", value).encode("ascii", "ignore").decode("ascii")
    value = re.sub(r"[^a-zA-Z0-9]+", "-", value.lower()).strip("-")
    return value or "sesion"


def redact(text: str, limit: int = 600) -> str:
    clean = str(text or "")
    for pattern in SECRET_PATTERNS:
        clean = pattern.sub("[REDACTADO]", clean)
    clean = re.sub(r"\s+", " ", clean).strip()
    return clean[:limit]


@contextmanager
def locked(state_dir: Path):
    state_dir.mkdir(parents=True, exist_ok=True)
    lock_path = state_dir / "state.lock"
    with open(lock_path, "a+", encoding="utf-8") as handle:
        fcntl.flock(handle.fileno(), fcntl.LOCK_EX)
        try:
            yield
        finally:
            fcntl.flock(handle.fileno(), fcntl.LOCK_UN)


def sessions_dir(state_dir: Path) -> Path:
    path = state_dir / "sessions"
    path.mkdir(parents=True, exist_ok=True)
    return path


def session_path(state_dir: Path, runtime_id: str) -> Path:
    if not re.fullmatch(r"[A-Za-z0-9._-]+", runtime_id):
        raise SystemExit(f"ERROR: runtime ID inválido: {runtime_id}")
    return sessions_dir(state_dir) / f"{runtime_id}.json"


def load_session(state_dir: Path, runtime_id: str) -> dict:
    path = session_path(state_dir, runtime_id)
    if not path.is_file():
        raise SystemExit(f"ERROR: sesión de runtime no encontrada: {runtime_id}")
    return json.loads(path.read_text(encoding="utf-8"))


def save_session(state_dir: Path, data: dict) -> None:
    path = session_path(state_dir, data["session_id"])
    tmp = path.with_suffix(f".json.tmp.{os.getpid()}")
    tmp.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    os.replace(tmp, path)


def find_by_agent_session(state_dir: Path, agent: str, agent_session_id: str) -> dict | None:
    if not agent_session_id:
        return None
    for path in sessions_dir(state_dir).glob("*.json"):
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        if data.get("agent") == agent and data.get("agent_session_id") == agent_session_id:
            return data
    return None


def relative_to_root(root: Path, value: str) -> str:
    path = Path(value)
    if not path.is_absolute():
        path = root / path
    try:
        return path.resolve().relative_to(root.resolve()).as_posix()
    except ValueError:
        return str(path)


def parse_frontmatter(text: str) -> dict:
    if not text.startswith("---\n"):
        return {}
    end = text.find("\n---\n", 4)
    if end == -1:
        return {}
    data: dict[str, str] = {}
    for line in text[4:end].splitlines():
        if ":" in line and not line.startswith((" ", "-")):
            key, value = line.split(":", 1)
            data[key.strip()] = value.strip().strip('"').strip("'")
    return data


def headings(text: str) -> set[str]:
    return {m.group(1).strip() for m in re.finditer(r"^##\s+(.+?)\s*$", text, re.M)}


def next_id(folder: Path, prefix: str, day: str) -> str:
    pattern = re.compile(rf"^id:\s*{re.escape(prefix)}-{re.escape(day)}-(\d{{3}})\s*$", re.M)
    highest = 0
    folders = [folder]
    if prefix == "session" and folder.parent.name == "sessions":
        folders = [folder.parent / "active", folder.parent / "archive"]
    for base in folders:
        if not base.is_dir():
            continue
        for path in base.rglob("*.md"):
            try:
                match = pattern.search(path.read_text(encoding="utf-8"))
            except OSError:
                continue
            if match:
                highest = max(highest, int(match.group(1)))
    return f"{prefix}-{day}-{highest + 1:03d}"


def apply_stow(root: Path) -> None:
    if root.resolve() != SOURCE.resolve():
        return
    try:
        result = subprocess.run(["stow", "-v", "ai-rag"], cwd=DOTFILES, text=True, capture_output=True)
    except OSError as exc:
        print(f"ADVERTENCIA: no se pudo ejecutar Stow: {exc}", file=sys.stderr)
        return
    if result.returncode != 0:
        print(result.stderr.strip(), file=sys.stderr)
        print("ADVERTENCIA: Stow falló; ejecuta 'cd ~/dotfiles && stow -v ai-rag'", file=sys.stderr)


def action_lines(data: dict) -> tuple[list[str], list[str], list[str], list[str], list[str]]:
    actions = data.get("actions") or []
    commands: list[str] = []
    files: list[str] = list(data.get("modified_files") or [])
    successes: list[str] = []
    failures: list[str] = []
    for action in actions:
        status = action.get("status")
        summary = redact(action.get("summary") or "", 300)
        line = f"- `{action.get('timestamp', '')}` — {summary}"
        if status:
            line += f" (estado: `{status}`)"
        if action.get("tool"):
            line += f" [herramienta `{action['tool']}`]"
        if status == "error":
            failures.append(line)
        else:
            successes.append(line)
        if action.get("kind") == "command" and action.get("command"):
            commands.append(
                "~~~bash\n"
                + redact(action["command"], 500)
                + "\n~~~\n\n**Resultado capturado:** `"
                + str(status or "no registrado")
                + "` (la salida completa no se captura automáticamente)."
            )
        path = action.get("path")
        if path and path not in files:
            files.append(path)
    return actions, commands, files, successes, failures


def render_session(data: dict, title: str, objective: str) -> str:
    day = date.today().isoformat()
    runtime_id = data["session_id"]
    project = data.get("project") or "general"
    agent = data.get("agent") or "desconocido"
    actions, commands, files, successes, failures = action_lines(data)
    status = data.get("status", "ACTIVE")
    started = data.get("started_at", day)
    ended = data.get("ended_at") or "en curso / no registrado"
    last = data.get("last_activity_at") or started
    id_line = f"session-{day}-001"
    action_text = "\n".join(
        f"{i}. `{a.get('timestamp', '')}` — {redact(a.get('summary') or '', 300)}"
        + (f" (estado: `{a.get('status')}`)" if a.get("status") else "")
        for i, a in enumerate(actions, 1)
    ) or "Sin acciones técnicas capturadas automáticamente."
    commands_text = "\n\n".join(commands) or "No se capturaron comandos automáticamente."
    files_text = "\n".join(f"| `{p}` | Registrado por captura automática |" for p in files) or "| — | Ninguno registrado |"
    success_text = "\n".join(successes) or "- No registrado automáticamente."
    failure_text = "\n".join(failures) or "- Ninguna registrada automáticamente."
    error_text = redact(data.get("last_error") or "", 400) or "Ninguno registrado automáticamente."
    handoff_path = data.get("handoff")
    handoff_text = f"- **Handoff operativo:** `{handoff_path}`" if handoff_path else "- **Handoff operativo:** no generado en esta finalización."
    return f'''---
id: {id_line}
title: {json.dumps(title, ensure_ascii=False)}
type: session
status: PENDING
created: {day}
updated: {day}
project: {project}
tags:
  - session
  - runtime-capture
tools:
  - {agent}
confidence: medium
---

# {title}

## Identificación

- **ID de sesión:** `{id_line}`
- **ID de runtime:** `{runtime_id}`
- **Fecha:** {day}
- **Proyecto:** `{project}`
- **Agente / herramienta:** `{agent}`
- **Objetivo:** {objective or "No registrado automáticamente."}

## Estado inicial

- **Entorno:** Registrado por captura de runtime; completar detalles del host si son relevantes.
- **Configuración existente:** Espacio de trabajo `{data.get("workspace") or SOURCE}`.
- **Condiciones de partida:** Inicio de runtime `{started}`.

## Trabajo realizado

### Acciones

{action_text}

### Comandos ejecutados

{commands_text}

### Archivos creados o modificados

| Ruta | Cambio |
| --- | --- |
{files_text}

### Servicios y configuración afectados

- No registrado automáticamente.

## Resultados

### Operaciones exitosas

{success_text}

### Operaciones fallidas

{failure_text}

### Pruebas y validación

| Verificación | Comando | Resultado |
| --- | --- | --- |
| Validación de documentos | `python3 scripts/validate.py` | Pendiente de completar por el agente |
| Recordatorio de documentación | `python3 scripts/check-docs.py --strict` | Pendiente de completar por el agente |

### Evidencia de verificación

```text
Runtime session: {runtime_id}
Agent: {agent}
Estado de runtime: {status}
Inicio: {started}
Última actividad: {last}
Fin: {ended}
Último error: {error_text}
```

## Decisiones

| Decisión | Justificación | Alternativas consideradas |
| --- | --- | --- |
| No registradas automáticamente. | — | — |

## Problemas

| Problema | Causa raíz | Solución o estado |
| --- | --- | --- |
| {error_text if data.get('last_error') else 'Ninguno registrado automáticamente.'} | No determinada automáticamente. | Revisar evidencia y completar. |

## Estado final

- **Estado actual:** Runtime `{status}`; finalización `{data.get('finalization_status', 'pending')}`.
- **Funcionando:** No verificado automáticamente.
- **No funcionando / no resuelto:** {error_text if data.get('last_error') else 'No registrado automáticamente.'}
- **Tareas pendientes:** Completar la revisión humana o del agente y validar el espacio de trabajo.

## Suposiciones

- El registro refleja únicamente eventos capturados por el mecanismo de runtime. Los resultados de comandos no observados no se afirman.

## Handoff

- **Próximos pasos recomendados:** Revisar las acciones capturadas, completar la evidencia faltante y cerrar el estado del documento.
{handoff_text}
- **Archivos relevantes:** [INDEX.md](../../INDEX.md), [AGENTS.md](../../AGENTS.md).
- **Dependencias:** Python 3 estándar; scripts locales de `scripts/`.
- **Información necesaria para continuar:** Consultar el estado de runtime y los documentos modificados antes de continuar.

## Fuentes

- Estado de runtime `{runtime_id}` en `~/.local/state/ai-rag/sessions/{runtime_id}.json`, consultado el {day}.
- Acciones y archivos modificados capturados por `scripts/session-track.py`.
'''


def render_handoff(data: dict, title: str, objective: str) -> str:
    day = date.today().isoformat()
    runtime_id = data["session_id"]
    project = data.get("project") or "general"
    agent = data.get("agent") or "desconocido"
    actions, commands, files, successes, failures = action_lines(data)
    status = data.get("status", "ACTIVE")
    error_text = redact(data.get("last_error") or "", 400) or "Ninguno registrado automáticamente."
    changes = "\n".join(f"- `{p}`" for p in files) or "- Sin archivos modificados registrados."
    evidence = "\n".join(f"- {redact(a.get('summary') or '', 250)}" for a in actions[-12:]) or "- Sin acciones capturadas."
    if data.get("session_document"):
        evidence += f"\n- Sesión relacionada: `{data['session_document']}`"
    next_steps = "1. Revisar el estado de runtime y los archivos modificados.\n2. Completar la documentación pendiente o cerrar la revisión."
    if status in {"INTERRUPTED", "NEEDS_REVIEW"}:
        next_steps = "1. Revisar la interrupción o el fallo registrado y confirmar el estado real.\n2. Completar la sesión y validar con `scripts/validate.py` y `scripts/check-docs.py --strict`."
    return f'''---
id: handoff-{day}-001
title: {json.dumps(title, ensure_ascii=False)}
type: handoff
status: PENDING
created: {day}
updated: {day}
project: {project}
tags:
  - handoff
  - runtime-capture
tools:
  - {agent}
confidence: medium
related:
  - ../INDEX.md
  - ../AGENTS.md
---

# {title}

## Proyecto

- **Proyecto:** `{project}`

## Objetivo

{objective or "Continuar el trabajo registrado en la sesión de runtime."}

## Estado actual

Runtime `{runtime_id}` con estado `{status}` (última actividad: `{data.get("last_activity_at") or "no registrada"}`). El handoff fue generado automáticamente a partir de la evidencia capturada y requiere revisión antes de cerrar la continuidad.

## Cambios realizados

{changes}

## Evidencia

{evidence}

## Problemas conocidos

- {error_text}
- La salida completa de comandos y las decisiones humanas no se capturan automáticamente.

## Próximas acciones

{next_steps}

## Archivos relevantes

- [INDEX.md](../INDEX.md)
- [AGENTS.md](../AGENTS.md)

## Fuentes

- Estado de runtime `{runtime_id}` en `~/.local/state/ai-rag/sessions/{runtime_id}.json`, consultado el {day}.
'''


def write_unique(folder: Path, day: str, slug: str, render, prefix: str, day_data: dict) -> Path:
    folder.mkdir(parents=True, exist_ok=True)
    candidate = folder / f"{day}-{slug}.md"
    counter = 2
    while candidate.exists():
        candidate = folder / f"{day}-{slug}-{counter}.md"
        counter += 1
    text = render(day_data)
    # Assign the actual unique document ID into the rendered text after choosing folder/day state.
    doc_id = next_id(folder, prefix, day)
    text = re.sub(rf"^id:\s*{re.escape(prefix)}-{re.escape(day)}-001\s*$", f"id: {doc_id}", text, count=1, flags=re.M)
    if prefix == "session":
        text = text.replace(f"`session-{day}-001`", f"`{doc_id}`")
    candidate.write_text(text, encoding="utf-8")
    return candidate


def cmd_context(args: argparse.Namespace) -> int:
    project = validate_project(args.project)
    workspace = str(Path(args.workspace).expanduser().resolve())
    state_dir = resolve_state_dir(args.state_dir)
    context_file = Path(args.context_file).expanduser() if args.context_file else DEFAULT_CONTEXT_FILE
    context_file.parent.mkdir(parents=True, exist_ok=True)
    data = {
        "workspace": workspace,
        "project": project,
        "state_dir": str(state_dir),
        "updated_at": now_iso(),
    }
    tmp = context_file.with_suffix(".json.tmp")
    tmp.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    os.replace(tmp, context_file)
    print(context_file)
    return 0


def cmd_start(args: argparse.Namespace) -> int:
    state_dir = resolve_state_dir(args.state_dir)
    project = validate_project(args.project)
    root = Path(args.root).expanduser().resolve()
    workspace = str(Path(args.workspace).expanduser().resolve()) if args.workspace else str(root)
    agent = (args.agent or "desconocido").strip() or "desconocido"
    with locked(state_dir):
        existing = find_by_agent_session(state_dir, agent, args.agent_session_id)
        if existing:
            existing["status"] = "ACTIVE"
            existing["last_activity_at"] = now_iso()
            if args.objective:
                existing["objective"] = args.objective
            save_session(state_dir, existing)
            print(existing["session_id"])
            return 0
        while True:
            stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
            runtime_id = f"rt-{stamp}-{secrets.token_hex(3)}"
            if not session_path(state_dir, runtime_id).exists():
                break
        started = now_iso()
        data = {
            "session_id": runtime_id,
            "agent": agent,
            "project": project,
            "status": "ACTIVE",
            "started_at": started,
            "last_activity_at": started,
            "ended_at": None,
            "agent_session_id": args.agent_session_id or None,
            "workspace": workspace,
            "session_document": None,
            "document_id": None,
            "handoff": None,
            "objective": args.objective or None,
            "title": args.title or None,
            "actions": [],
            "modified_files": [],
            "possible_change": False,
            "documentation_required": False,
            "finalization_status": "pending",
            "last_error": None,
            "review_reason": None,
            "interruption_reason": None,
            "exit_code": None,
        }
        if args.doc:
            doc_path = Path(args.doc)
            if not doc_path.is_absolute():
                doc_path = root / doc_path
            if not doc_path.exists():
                raise SystemExit(f"ERROR: no existe el documento: {doc_path}")
            rel = relative_to_root(root, str(doc_path))
            data["session_document"] = rel
            fm = parse_frontmatter(doc_path.read_text(encoding="utf-8"))
            data["document_id"] = fm.get("id")
            if fm.get("project") and SLUG_RE.fullmatch(fm["project"]):
                data["project"] = fm["project"]
            data["documentation_required"] = True
            data["finalization_status"] = "done"
        save_session(state_dir, data)
        print(runtime_id)
    return 0


def cmd_activity(args: argparse.Namespace) -> int:
    state_dir = resolve_state_dir(args.state_dir)
    with locked(state_dir):
        data = load_session(state_dir, args.runtime)
        timestamp = now_iso()
        summary = redact(args.summary or "")
        action = {
            "timestamp": timestamp,
            "kind": args.kind or "note",
            "summary": summary,
        }
        if args.tool:
            action["tool"] = redact(args.tool, 80)
        if args.path:
            action["path"] = relative_to_root(Path(data.get("workspace") or SOURCE), args.path)
        if args.command:
            action["command"] = redact(args.command, 500)
        if args.status:
            action["status"] = args.status
        data.setdefault("actions", []).append(action)
        data["actions"] = data["actions"][-200:]
        data["last_activity_at"] = timestamp
        if action.get("tool") in {"write", "edit", "apply_patch", "patch", "multiedit"}:
            data["possible_change"] = True
        if args.possible_change:
            data["possible_change"] = True
        for path in args.modified_file or []:
            rel = relative_to_root(Path(data.get("workspace") or SOURCE), path)
            if rel not in data.setdefault("modified_files", []):
                data["modified_files"].append(rel)
        if args.path and action.get("tool") in {"write", "edit", "apply_patch", "patch", "multiedit"}:
            rel = action["path"]
            if rel not in data.setdefault("modified_files", []):
                data["modified_files"].append(rel)
        if args.status == "error" and args.summary:
            data["last_error"] = summary
        if data.get("status") != "ACTIVE" and args.reopen:
            data["status"] = "ACTIVE"
            data["ended_at"] = None
        if not data.get("status"):
            data["status"] = "ACTIVE"
        save_session(state_dir, data)
    print(data["session_id"])
    return 0


def latest_session(state_dir: Path, agent: str | None, workspace: Path | None,
                   min_mtime_ns: int = 0) -> dict | None:
    candidates: list[dict] = []
    for path in sessions_dir(state_dir).glob("*.json"):
        try:
            if path.stat().st_mtime_ns < min_mtime_ns:
                continue
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        if agent and data.get("agent") != agent:
            continue
        if workspace and Path(data.get("workspace") or "").resolve() != workspace.resolve():
            continue
        candidates.append(data)
    if not candidates:
        return None
    return max(candidates, key=lambda d: d.get("last_activity_at") or d.get("started_at") or "")


def cmd_record_files(args: argparse.Namespace) -> int:
    state_dir = resolve_state_dir(args.state_dir)
    root = Path(args.root).expanduser().resolve()
    marker = Path(args.since_marker).expanduser()
    if not marker.exists():
        raise SystemExit(f"ERROR: no existe el marcador: {marker}")
    runtime = args.runtime
    if not runtime:
        found = latest_session(state_dir, args.agent, root, marker.stat().st_mtime_ns)
        if not found:
            print("(sin sesión de runtime nueva para registrar archivos)", file=sys.stderr)
            return 0
        runtime = found["session_id"]
    modified: list[str] = []
    for path in root.rglob("*"):
        if not path.is_file() or path.is_symlink():
            continue
        if path.stat().st_mtime_ns <= marker.stat().st_mtime_ns:
            continue
        if ".git" in path.parts:
            continue
        modified.append(path.relative_to(root).as_posix())
    with locked(state_dir):
        data = load_session(state_dir, runtime)
        data.setdefault("modified_files", [])
        for rel in sorted(modified):
            if rel not in data["modified_files"]:
                data["modified_files"].append(rel)
        if modified:
            data["possible_change"] = True
            data.setdefault("actions", []).append({
                "timestamp": now_iso(),
                "kind": "filesystem-snapshot",
                "summary": f"Archivos modificados detectados: {', '.join(sorted(modified)[:20])}",
                "status": "completed",
            })
            data["actions"] = data["actions"][-200:]
        data["last_activity_at"] = now_iso()
        save_session(state_dir, data)
    print("\n".join(sorted(modified)))
    return 0


def cmd_set_doc(args: argparse.Namespace) -> int:
    state_dir = resolve_state_dir(args.state_dir)
    root = Path(args.root).expanduser().resolve()
    doc = Path(args.doc)
    if not doc.is_absolute():
        doc = root / doc
    if not doc.is_file():
        raise SystemExit(f"ERROR: no existe el documento: {doc}")
    fm = parse_frontmatter(doc.read_text(encoding="utf-8"))
    with locked(state_dir):
        data = load_session(state_dir, args.runtime)
        data["session_document"] = relative_to_root(root, str(doc))
        data["document_id"] = fm.get("id")
        if fm.get("project") and SLUG_RE.fullmatch(fm["project"]):
            data["project"] = fm["project"]
        data["documentation_required"] = True
        data["finalization_status"] = "done"
        data["last_activity_at"] = now_iso()
        save_session(state_dir, data)
    print(data["session_document"])
    return 0


def cmd_set_handoff(args: argparse.Namespace) -> int:
    state_dir = resolve_state_dir(args.state_dir)
    root = Path(args.root).expanduser().resolve()
    handoff = Path(args.handoff)
    if not handoff.is_absolute():
        handoff = root / handoff
    if not handoff.is_file():
        raise SystemExit(f"ERROR: no existe el handoff: {handoff}")
    with locked(state_dir):
        data = load_session(state_dir, args.runtime)
        data["handoff"] = relative_to_root(root, str(handoff))
        data["last_activity_at"] = now_iso()
        save_session(state_dir, data)
    print(data["handoff"])
    return 0


def _close_session(state_dir: Path, runtime_id: str, status: str, args: argparse.Namespace,
                   reason_key: str | None = None, reason: str | None = None) -> dict:
    with locked(state_dir):
        data = load_session(state_dir, runtime_id)
        timestamp = now_iso()
        data["status"] = status
        data["last_activity_at"] = timestamp
        if status in {"COMPLETED", "INTERRUPTED"}:
            data["ended_at"] = timestamp
        if getattr(args, "exit_code", None) is not None:
            data["exit_code"] = args.exit_code
        if reason_key and reason:
            data[reason_key] = redact(reason, 400)
        if status == "NEEDS_REVIEW" and reason:
            data["last_error"] = data.get("last_error") or redact(reason, 400)
        if getattr(args, "summary", None):
            data.setdefault("actions", []).append({
                "timestamp": timestamp,
                "kind": "finalization",
                "summary": redact(args.summary, 400),
                "status": "completed" if status == "COMPLETED" else "error",
            })
            data["actions"] = data["actions"][-200:]
        if status == "NEEDS_REVIEW":
            data.setdefault("actions", []).append({
                "timestamp": timestamp,
                "kind": "review",
                "summary": redact(reason or "requiere revisión", 400),
                "status": "error",
            })
            data["actions"] = data["actions"][-200:]
        if status == "INTERRUPTED":
            data.setdefault("actions", []).append({
                "timestamp": timestamp,
                "kind": "interruption",
                "summary": redact(reason or "interrupción explícita", 400),
                "status": "interrupted",
            })
            data["actions"] = data["actions"][-200:]
        if data.get("session_document"):
            data["documentation_required"] = True
            data["finalization_status"] = "done"
        elif getattr(args, "no_doc", False):
            data["documentation_required"] = False
            data["finalization_status"] = "not_required"
        elif data.get("modified_files") or data.get("possible_change") or getattr(args, "require_doc", False):
            data["documentation_required"] = True
            if status == "COMPLETED":
                data["finalization_status"] = "pending"
        else:
            data["documentation_required"] = False
            data["finalization_status"] = "not_required"
        save_session(state_dir, data)
    return data


def cmd_complete(args: argparse.Namespace) -> int:
    data = _close_session(resolve_state_dir(args.state_dir), args.runtime, "COMPLETED", args)
    print(f"{data['session_id']} COMPLETED finalization={data.get('finalization_status')} documentation_required={data.get('documentation_required')}")
    return 0


def cmd_interrupt(args: argparse.Namespace) -> int:
    data = _close_session(resolve_state_dir(args.state_dir), args.runtime, "INTERRUPTED", args,
                          reason_key="interruption_reason", reason=args.reason)
    print(f"{data['session_id']} INTERRUPTED finalization={data.get('finalization_status')}")
    return 0


def cmd_needs_review(args: argparse.Namespace) -> int:
    data = _close_session(resolve_state_dir(args.state_dir), args.runtime, "NEEDS_REVIEW", args,
                          reason_key="review_reason", reason=args.reason)
    print(f"{data['session_id']} NEEDS_REVIEW finalization={data.get('finalization_status')}")
    return 0


def cmd_finalize(args: argparse.Namespace) -> int:
    state_dir = resolve_state_dir(args.state_dir)
    root = Path(args.root).expanduser().resolve()
    runtime_id = args.runtime
    with locked(state_dir):
        data = load_session(state_dir, runtime_id)
        if args.complete and data.get("status") == "ACTIVE":
            timestamp = now_iso()
            data["status"] = "COMPLETED"
            data["ended_at"] = timestamp
            data["last_activity_at"] = timestamp
            if args.summary:
                data.setdefault("actions", []).append({
                    "timestamp": timestamp,
                    "kind": "finalization",
                    "summary": redact(args.summary, 400),
                    "status": "completed",
                })
        if args.summary:
            data["objective"] = redact(args.summary, 400)
        if args.doc:
            doc = Path(args.doc)
            if not doc.is_absolute():
                doc = root / doc
            if not doc.is_file():
                raise SystemExit(f"ERROR: no existe el documento: {doc}")
            data["session_document"] = relative_to_root(root, str(doc))
            fm = parse_frontmatter(doc.read_text(encoding="utf-8"))
            data["document_id"] = fm.get("id")
        if args.create_doc and not data.get("session_document"):
            title = args.title or data.get("title") or f"Sesión {data.get('agent', 'agente')} {date.today().isoformat()}"
            slug = args.slug or slugify(title)
            objective = args.objective or data.get("objective") or "No registrado automáticamente."
            day = date.today().isoformat()
            doc = write_unique(
                root / "sessions" / "active",
                day,
                slug,
                lambda _: render_session(data, title, objective),
                "session",
                data,
            )
            data["session_document"] = doc.relative_to(root).as_posix()
            fm = parse_frontmatter(doc.read_text(encoding="utf-8"))
            data["document_id"] = fm.get("id")
            if not args.no_stow:
                apply_stow(root)
        if args.handoff:
            handoff = Path(args.handoff)
            if not handoff.is_absolute():
                handoff = root / handoff
            if not handoff.is_file():
                raise SystemExit(f"ERROR: no existe el handoff: {handoff}")
            data["handoff"] = relative_to_root(root, str(handoff))
        if args.create_handoff and not data.get("handoff"):
            title = args.handoff_title or args.title or data.get("title") or f"Continuación {data.get('agent', 'agente')} {date.today().isoformat()}"
            slug = args.handoff_slug or slugify(title)
            objective = args.objective or data.get("objective") or "Continuar el trabajo registrado en la sesión de runtime."
            day = date.today().isoformat()
            handoff = write_unique(
                root / "handoff",
                day,
                slug,
                lambda _: render_handoff(data, title, objective),
                "handoff",
                data,
            )
            data["handoff"] = handoff.relative_to(root).as_posix()
            if not args.no_stow:
                apply_stow(root)
        if data.get("session_document"):
            data["documentation_required"] = True
            data["finalization_status"] = "done"
        elif args.no_doc:
            data["documentation_required"] = False
            data["finalization_status"] = "not_required"
        elif data.get("modified_files") or data.get("possible_change") or args.require_doc:
            data["documentation_required"] = True
        else:
            data["documentation_required"] = False
            data["finalization_status"] = "not_required"
        data["last_activity_at"] = now_iso()
        save_session(state_dir, data)
    print(json.dumps({
        "session_id": runtime_id,
        "status": data.get("status"),
        "session_document": data.get("session_document"),
        "handoff": data.get("handoff"),
        "finalization_status": data.get("finalization_status"),
        "documentation_required": data.get("documentation_required"),
    }, ensure_ascii=False))
    return 0


def cmd_show(args: argparse.Namespace) -> int:
    data = load_session(resolve_state_dir(args.state_dir), args.runtime)
    if args.json:
        print(json.dumps(data, ensure_ascii=False, indent=2))
    else:
        for key in ("session_id", "agent", "agent_session_id", "project", "status",
                    "started_at", "last_activity_at", "ended_at", "session_document",
                    "handoff", "finalization_status", "documentation_required",
                    "modified_files", "last_error", "interruption_reason"):
            print(f"{key}: {data.get(key)}")
        print(f"actions: {len(data.get('actions') or [])}")
    return 0


def cmd_list(args: argparse.Namespace) -> int:
    state_dir = resolve_state_dir(args.state_dir)
    rows = []
    for path in sorted(sessions_dir(state_dir).glob("*.json")):
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        if args.status and data.get("status") != args.status:
            continue
        rows.append(data)
    if args.json:
        print(json.dumps(rows, ensure_ascii=False, indent=2))
        return 0
    print("ID\tAGENTE\tPROYECTO\tESTADO\tINICIO\tÚLTIMA\tDOCUMENTO")
    for data in rows:
        print("\t".join(str(x or "-") for x in (
            data.get("session_id"), data.get("agent"), data.get("project"),
            data.get("status"), data.get("started_at"), data.get("last_activity_at"),
            data.get("session_document"),
        )))
    if not rows:
        print("(sin sesiones de runtime)")
    return 0


def incomplete_handoffs(root: Path) -> list[str]:
    issues: list[str] = []
    folder = root / "handoff"
    if not folder.is_dir():
        return issues
    for path in sorted(folder.glob("*.md")):
        if path.name in {"README.md", "TO-REVIEW.md"}:
            continue
        try:
            text = path.read_text(encoding="utf-8")
        except OSError:
            continue
        fm = parse_frontmatter(text)
        if fm.get("status") not in {"PENDING", "ASSUMED", "PROPOSED"}:
            continue
        missing = [s for s in HANDOFF_SECTIONS if s not in headings(text)]
        if missing:
            issues.append(f"{path.relative_to(root)}: faltan secciones de handoff: {', '.join(missing)}")
        if re.search(r"<[^<>\n]+>", text):
            issues.append(f"{path.relative_to(root)}: quedan marcadores de plantilla sin completar")
    return issues


def cmd_recover(args: argparse.Namespace) -> int:
    state_dir = resolve_state_dir(args.state_dir)
    root = Path(args.root).expanduser().resolve()
    now = datetime.now(timezone.utc)
    threshold = now - timedelta(hours=args.stale_hours)
    stale: list[str] = []
    interrupted: list[str] = []
    review: list[str] = []
    missing_docs: list[str] = []
    broken_docs: list[str] = []
    for path in sorted(sessions_dir(state_dir).glob("*.json")):
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        rid = data.get("session_id", path.stem)
        last = parse_ts(data.get("last_activity_at") or data.get("started_at"))
        stamp = f"{rid} ({data.get('agent')}/{data.get('project')})"
        if data.get("status") == "ACTIVE" and last and last < threshold:
            stale.append(f"{stamp}: última actividad {data.get('last_activity_at')} (> {args.stale_hours} h); NO se declara interrumpida automáticamente")
            if args.mark_needs_review:
                with locked(state_dir):
                    current = load_session(state_dir, rid)
                    current["status"] = "NEEDS_REVIEW"
                    current["review_reason"] = f"sin actividad reciente (> {args.stale_hours} h); requiere revisión humana"
                    current["last_activity_at"] = now_iso()
                    current.setdefault("actions", []).append({
                        "timestamp": current["last_activity_at"],
                        "kind": "recovery",
                        "summary": current["review_reason"],
                        "status": "error",
                    })
                    current["actions"] = current["actions"][-200:]
                    save_session(state_dir, current)
                review.append(f"{stamp}: marcada NEEDS_REVIEW por recuperación (sin actividad reciente)")
        elif data.get("status") == "INTERRUPTED":
            interrupted.append(f"{stamp}: interrumpida explícitamente ({data.get('interruption_reason') or 'sin motivo'})")
        elif data.get("status") == "NEEDS_REVIEW":
            review.append(f"{stamp}: requiere revisión ({data.get('review_reason') or 'sin motivo'})")
        needs_doc = bool(data.get("modified_files") or data.get("possible_change") or data.get("documentation_required"))
        doc = data.get("session_document")
        if needs_doc and not doc:
            missing_docs.append(f"{stamp}: cambios registrados sin documento de sesión vinculado (estado: {data.get('status')})")
        if doc and not (root / doc).exists():
            broken_docs.append(f"{stamp}: documento vinculado inexistente: {doc}")
    handoffs = incomplete_handoffs(root)
    sections: list[tuple[str, list[str]]] = [
        ("Sesiones ACTIVE sin actividad reciente", stale),
        ("Sesiones INTERRUPTED explícitas", interrupted),
        ("Sesiones NEEDS_REVIEW", review),
        ("Sesiones con cambios sin documentación", missing_docs),
        ("Documentos vinculados inexistentes", broken_docs),
        ("Handoffs operativos incompletos", handoffs),
    ]
    total = sum(len(items) for _, items in sections)
    if total == 0:
        print("OK: no se detectaron sesiones pendientes ni handoffs incompletos.")
        return 0
    print("Recuperación de sesiones AI-RAG (solo lectura; no declara interrupciones por tiempo):")
    for title, items in sections:
        if not items:
            continue
        print(f"\n{title}:")
        for item in items:
            print(f"  - {item}")
    return 1 if args.strict else 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)

    def add_root(p: argparse.ArgumentParser) -> None:
        p.add_argument("--root", type=Path, default=SOURCE, help="raíz del espacio de trabajo")

    p = sub.add_parser("context", help="escribe contexto para el plugin de OpenCode")
    p.add_argument("--workspace", required=True)
    p.add_argument("--project", default="ai-rag")
    p.add_argument("--state-dir", type=Path, default=None)
    p.add_argument("--context-file", default=None)
    p.set_defaults(func=cmd_context)

    p = sub.add_parser("start", help="inicia o reutiliza una sesión de runtime")
    add_root(p)
    p.add_argument("--workspace", default=None)
    p.add_argument("--agent", default="desconocido")
    p.add_argument("--agent-session-id", default=None)
    p.add_argument("--project", default="general")
    p.add_argument("--objective", default=None)
    p.add_argument("--title", default=None)
    p.add_argument("--doc", default=None)
    p.add_argument("--state-dir", type=Path, default=None)
    p.set_defaults(func=cmd_start)

    p = sub.add_parser("activity", help="registra una acción técnica significativa")
    add_root(p)
    p.add_argument("--runtime", required=True)
    p.add_argument("--kind", default="note")
    p.add_argument("--summary", default="")
    p.add_argument("--tool", default=None)
    p.add_argument("--path", default=None)
    p.add_argument("--command", default=None)
    p.add_argument("--status", default=None)
    p.add_argument("--modified-file", action="append", default=[])
    p.add_argument("--possible-change", action="store_true")
    p.add_argument("--reopen", action="store_true")
    p.add_argument("--state-dir", type=Path, default=None)
    p.set_defaults(func=cmd_activity)

    p = sub.add_parser("record-files", help="registra archivos modificados desde un marcador")
    add_root(p)
    p.add_argument("--runtime", default=None)
    p.add_argument("--agent", default=None)
    p.add_argument("--since-marker", required=True)
    p.add_argument("--state-dir", type=Path, default=None)
    p.set_defaults(func=cmd_record_files)

    p = sub.add_parser("set-doc", help="vincula el documento de sesión")
    add_root(p)
    p.add_argument("--runtime", required=True)
    p.add_argument("--doc", required=True)
    p.add_argument("--state-dir", type=Path, default=None)
    p.set_defaults(func=cmd_set_doc)

    p = sub.add_parser("set-handoff", help="vincula un handoff operativo")
    add_root(p)
    p.add_argument("--runtime", required=True)
    p.add_argument("--handoff", required=True)
    p.add_argument("--state-dir", type=Path, default=None)
    p.set_defaults(func=cmd_set_handoff)

    for name, func in (("complete", cmd_complete), ("interrupt", cmd_interrupt), ("needs-review", cmd_needs_review)):
        p = sub.add_parser(name, help=f"marca la sesión de runtime como {name}")
        p.add_argument("--runtime", required=True)
        p.add_argument("--summary", default=None)
        p.add_argument("--exit-code", type=int, default=None)
        p.add_argument("--reason", default=None)
        p.add_argument("--no-doc", action="store_true")
        p.add_argument("--require-doc", action="store_true")
        p.add_argument("--state-dir", type=Path, default=None)
        p.set_defaults(func=func)

    p = sub.add_parser("finalize", help="crea o vincula documento de sesión y handoff")
    add_root(p)
    p.add_argument("--runtime", required=True)
    p.add_argument("--title", default=None)
    p.add_argument("--slug", default=None)
    p.add_argument("--objective", default=None)
    p.add_argument("--summary", default=None)
    p.add_argument("--doc", default=None)
    p.add_argument("--handoff", default=None)
    p.add_argument("--create-doc", action="store_true")
    p.add_argument("--create-handoff", action="store_true")
    p.add_argument("--handoff-title", default=None)
    p.add_argument("--handoff-slug", default=None)
    p.add_argument("--complete", action="store_true")
    p.add_argument("--no-doc", action="store_true")
    p.add_argument("--require-doc", action="store_true")
    p.add_argument("--no-stow", action="store_true")
    p.add_argument("--state-dir", type=Path, default=None)
    p.set_defaults(func=cmd_finalize)

    p = sub.add_parser("show", help="muestra una sesión de runtime")
    p.add_argument("--runtime", required=True)
    p.add_argument("--json", action="store_true")
    p.add_argument("--state-dir", type=Path, default=None)
    p.set_defaults(func=cmd_show)

    p = sub.add_parser("list", help="lista sesiones de runtime")
    p.add_argument("--status", choices=sorted(STATUSES), default=None)
    p.add_argument("--json", action="store_true")
    p.add_argument("--state-dir", type=Path, default=None)
    p.set_defaults(func=cmd_list)

    p = sub.add_parser("recover", help="detecta sesiones incompletas, sin documentar o inactivas")
    add_root(p)
    p.add_argument("--stale-hours", type=float, default=24.0)
    p.add_argument("--mark-needs-review", action="store_true")
    p.add_argument("--strict", action="store_true")
    p.add_argument("--state-dir", type=Path, default=None)
    p.set_defaults(func=cmd_recover)
    return parser


def main() -> int:
    parser = build_parser()
    args = parser.parse_args()
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main())
