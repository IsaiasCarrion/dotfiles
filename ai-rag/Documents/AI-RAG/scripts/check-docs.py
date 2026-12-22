#!/usr/bin/env python3
"""Read-only reminder check for active sessions and open agent handoffs."""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

WORKSPACE = Path.home() / "Documents" / "AI-RAG"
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


def headings(text: str) -> set[str]:
    return {m.group(1).strip() for m in re.finditer(r"^##\s+(.+?)\s*$", text, re.M)}


def missing_sections(path: Path, required: list[str]) -> list[str]:
    present = headings(path.read_text())
    return [name for name in required if name not in present]


def has_placeholders(path: Path) -> bool:
    return bool(re.search(r"<[^<>\n]+>", path.read_text()))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=WORKSPACE, help="raíz del espacio de trabajo")
    parser.add_argument("--strict", action="store_true", help="salir con código 1 si hay documentos incompletos")
    args = parser.parse_args()

    root = args.root.expanduser().resolve()
    if not root.is_dir():
        print(f"ERROR: workspace not found: {root}")
        return 1

    issues: list[str] = []
    active = root / "sessions" / "active"
    if active.is_dir():
        for path in sorted(active.glob("*.md")):
            if path.name == "README.md":
                continue
            if not path.exists():
                issues.append(f"{path.relative_to(root)}: symlink roto o archivo ilegible")
                continue
            miss = missing_sections(path, SESSION_SECTIONS)
            if miss:
                issues.append(f"{path.relative_to(root)}: faltan secciones de sesión: {', '.join(miss)}")
            if has_placeholders(path):
                issues.append(f"{path.relative_to(root)}: quedan marcadores de plantilla sin completar")
    handoff = root / "handoff"
    if handoff.is_dir():
        for path in sorted(handoff.glob("*.md")):
            if path.name in {"README.md", "TO-REVIEW.md"}:
                continue
            if not path.exists():
                issues.append(f"{path.relative_to(root)}: symlink roto o archivo ilegible")
                continue
            miss = missing_sections(path, HANDOFF_SECTIONS)
            if miss:
                issues.append(f"{path.relative_to(root)}: faltan secciones de handoff: {', '.join(miss)}")
            if has_placeholders(path):
                issues.append(f"{path.relative_to(root)}: quedan marcadores de plantilla sin completar")

    if issues:
        print("Recordatorio de documentación incompleta:")
        for issue in issues:
            print(f"  - {issue}")
        return 1 if args.strict else 0
    print("OK: sesiones activas y handoffs abiertos tienen las secciones obligatorias.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
