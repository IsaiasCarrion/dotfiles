#!/usr/bin/env python3
"""Create a pending AI-RAG session record from templates/session.md."""

from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
import unicodedata
from datetime import date
from pathlib import Path

SOURCE = Path.home() / "dotfiles" / "ai-rag" / "Documents" / "AI-RAG"
DOTFILES = Path.home() / "dotfiles"


def slugify(value: str) -> str:
    value = unicodedata.normalize("NFKD", value).encode("ascii", "ignore").decode("ascii")
    value = re.sub(r"[^a-zA-Z0-9]+", "-", value.lower()).strip("-")
    if not value:
        raise SystemExit("ERROR: el título no produce un slug válido; usa --slug")
    return value


def next_id(root: Path, day: str) -> str:
    pattern = re.compile(rf"^id:\s*session-{re.escape(day)}-(\d{{3}})\s*$", re.M)
    highest = 0
    for folder in (root / "sessions" / "active", root / "sessions" / "archive"):
        if folder.is_dir():
            for path in folder.glob("*.md"):
                match = pattern.search(path.read_text())
                if match:
                    highest = max(highest, int(match.group(1)))
    return f"session-{day}-{highest + 1:03d}"


def apply_stow(root: Path) -> None:
    if root.resolve() != SOURCE.resolve() or not shutil.which("stow"):
        return
    result = subprocess.run(["stow", "-v", "ai-rag"], cwd=DOTFILES, text=True, capture_output=True)
    if result.returncode != 0:
        print(result.stdout, file=sys.stderr)
        print(result.stderr, file=sys.stderr)
        raise SystemExit("ERROR: Stow falló; el archivo fuente existe pero el destino no se actualizó")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=SOURCE, help="raíz del espacio de trabajo")
    parser.add_argument("--title", required=True, help="título de la sesión")
    parser.add_argument("--slug", help="slug ASCII kebab-case; por defecto se deriva del título")
    parser.add_argument("--project", default="general", help="slug del proyecto")
    parser.add_argument("--agent", default="opencode", help="agente o herramienta principal")
    parser.add_argument("--objective", default="Por definir.", help="objetivo de la sesión")
    parser.add_argument("--status", default="PENDING", choices=["VERIFIED", "ASSUMED", "PROPOSED", "PENDING", "OBSOLETE"])
    parser.add_argument("--no-stow", action="store_true", help="no ejecutar Stow al crear en la fuente canónica")
    args = parser.parse_args()

    root = args.root.expanduser().resolve()
    template = root / "templates" / "session.md"
    if not template.is_file():
        raise SystemExit(f"ERROR: falta la plantilla {template}")
    day = date.today().isoformat()
    slug = args.slug or slugify(args.title)
    doc_id = next_id(root, day)
    target = root / "sessions" / "active" / f"{day}-{slug}.md"
    if target.exists():
        raise SystemExit(f"ERROR: ya existe {target}")

    text = template.read_text()
    replacements = [
        ("id: session-YYYY-MM-DD-001", f"id: {doc_id}"),
        ('title: "<Título breve y descriptivo de la sesión>"', f"title: {json.dumps(args.title, ensure_ascii=False)}"),
        ("status: VERIFIED", f"status: {args.status}"),
        ("created: YYYY-MM-DD", f"created: {day}"),
        ("updated: YYYY-MM-DD", f"updated: {day}"),
        ("project: general", f"project: {args.project}"),
        ("tools:\n  - opencode", f"tools:\n  - {args.agent}"),
        ("# <Título breve y descriptivo de la sesión>", f"# {args.title}"),
        ("`session-YYYY-MM-DD-001`", f"`{doc_id}`"),
        ("YYYY-MM-DD", day),
        ("`<slug-del-proyecto>`", f"`{args.project}`"),
        ("`<opencode | hermes | humano | terminal ...>`", f"`{args.agent}`"),
        ("<Qué se propuso lograr esta sesión.>", args.objective),
    ]
    for old, new in replacements:
        text = text.replace(old, new)
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(text)
    if not args.no_stow:
        apply_stow(root)
    print(target)
    return 0


if __name__ == "__main__":
    sys.exit(main())
