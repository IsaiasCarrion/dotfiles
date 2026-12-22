#!/usr/bin/env python3
"""Read-only validation for the AI-RAG knowledge workspace."""

from __future__ import annotations

import os
import re
import sys
from datetime import date
from pathlib import Path
from urllib.parse import unquote

import yaml

WORKSPACE = Path.home() / "Documents" / "AI-RAG"
SOURCE = Path.home() / "dotfiles" / "ai-rag" / "Documents" / "AI-RAG"
MANDATORY = ["AGENTS.md", "INDEX.md", "CONTEXT.md", "RULES.md", "CONVENTIONS.md", "CHANGELOG.md"]
ROOT_EXEMPT = set(MANDATORY)
TYPES = {"session", "project", "decision", "architecture", "knowledge", "research", "runbook", "handoff", "draft"}
STATUSES = {"VERIFIED", "ASSUMED", "PROPOSED", "PENDING", "OBSOLETE"}
CONFIDENCE = {"high", "medium", "low"}
REQUIRED = ["id", "title", "type", "status", "created", "updated", "project", "tags", "confidence"]
DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}$")
LINK_RE = re.compile(r"!?\[[^\]]*\]\(([^)]+)\)")
SECRET_RES = [
    re.compile(r"-----BEGIN (?:RSA |OPENSSH |EC |DSA )?PRIVATE KEY-----"),
    re.compile(r"ghp_[A-Za-z0-9]{20,}"),
    re.compile(r"sk-[A-Za-z0-9]{20,}"),
    re.compile(r"AKIA[0-9A-Z]{16}"),
]

errors: list[str] = []
checks = 0


def check(condition: bool, message: str) -> None:
    global checks
    checks += 1
    if not condition:
        errors.append(message)


def exempt(rel: Path) -> bool:
    if rel.name == "README.md":
        return True
    if len(rel.parts) == 1 and rel.name in ROOT_EXEMPT:
        return True
    if rel.parts[0] == "templates":
        return True
    return rel == Path("handoff/TO-REVIEW.md")


def strip_code(text: str) -> str:
    return re.sub(r"```.*?```", "", text, flags=re.S)


def parse_frontmatter(text: str, rel: Path):
    if not text.startswith("---\n"):
        return None, f"{rel}: missing YAML frontmatter"
    end = text.find("\n---\n", 4)
    if end == -1:
        return None, f"{rel}: unterminated YAML frontmatter"
    try:
        data = yaml.safe_load(text[4:end])
    except yaml.YAMLError as exc:
        return None, f"{rel}: invalid YAML: {exc}"
    if not isinstance(data, dict):
        return None, f"{rel}: frontmatter is not a mapping"
    return data, None


def resolve_doc_path(value: str, doc: Path, root: Path) -> Path | None:
    if not isinstance(value, str) or "://" in value:
        return None
    clean = unquote(value.split("#", 1)[0].strip())
    if not clean:
        return None
    candidate = doc.parent / clean
    if candidate.exists():
        return candidate
    candidate_root = root / clean
    if candidate_root.exists():
        return candidate_root
    return None


def main() -> int:
    if len(sys.argv) > 1:
        root = Path(sys.argv[1]).expanduser().resolve()
    else:
        root = WORKSPACE

    if not root.is_dir():
        print(f"ERROR: workspace not found: {root}")
        return 1

    # Mandatory files readable
    for name in MANDATORY:
        p = root / name
        check(p.is_file() and os.access(p, os.R_OK), f"mandatory file missing or unreadable: {name}")
        if p.is_file() and os.access(p, os.R_OK):
            try:
                check(bool(p.read_text().strip()), f"mandatory file is empty: {name}")
            except OSError as exc:
                errors.append(f"cannot read {name}: {exc}")

    # Symlinks and Stow consistency
    for dirpath, dirnames, filenames in os.walk(root, followlinks=False):
        d = Path(dirpath)
        for name in list(dirnames) + filenames:
            p = d / name
            if p.is_symlink():
                check(p.exists(), f"broken symlink: {p.relative_to(root)} -> {os.readlink(p)}")
    if root == WORKSPACE.resolve() and SOURCE.is_dir():
        for src_file in sorted(SOURCE.rglob("*")):
            if not src_file.is_file():
                continue
            rel = src_file.relative_to(SOURCE)
            tgt = root / rel
            check(tgt.is_symlink(), f"Stow target is not a symlink: {rel}")
            if tgt.is_symlink():
                check(tgt.resolve() == src_file.resolve(), f"Stow target points elsewhere: {rel}")

    # Metadata, links, secrets
    seen_ids: dict[str, Path] = {}
    md_files = sorted(root.rglob("*.md"))
    for p in md_files:
        rel = p.relative_to(root)
        try:
            text = p.read_text()
        except OSError as exc:
            errors.append(f"{rel}: cannot read: {exc}")
            continue

        for pattern in SECRET_RES:
            check(not pattern.search(text), f"{rel}: possible secret detected ({pattern.pattern})")

        if not exempt(rel):
            data, err = parse_frontmatter(text, rel)
            if err:
                errors.append(err)
            else:
                for field in REQUIRED:
                    check(field in data, f"{rel}: missing required frontmatter field '{field}'")
                check(isinstance(data.get("id"), str) and bool(re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", str(data.get("id", "")))), f"{rel}: invalid id format")
                doc_id = data.get("id")
                if isinstance(doc_id, str):
                    if doc_id in seen_ids:
                        errors.append(f"{rel}: duplicate id '{doc_id}' (also in {seen_ids[doc_id]})")
                    seen_ids[doc_id] = rel
                check(data.get("type") in TYPES, f"{rel}: invalid type '{data.get('type')}'")
                check(data.get("status") in STATUSES, f"{rel}: invalid status '{data.get('status')}'")
                check(data.get("confidence") in CONFIDENCE, f"{rel}: invalid confidence '{data.get('confidence')}'")
                check(isinstance(data.get("title"), str) and bool(str(data.get("title", "")).strip()), f"{rel}: missing title")
                check(isinstance(data.get("project"), str) and bool(re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", str(data.get("project", "")))), f"{rel}: invalid project slug")
                check(isinstance(data.get("tags"), list), f"{rel}: tags must be a list")
                for field in ("created", "updated"):
                    val = data.get(field)
                    ok = isinstance(val, date) or (isinstance(val, str) and bool(DATE_RE.fullmatch(val)))
                    check(ok, f"{rel}: {field} is not an ISO date: {val!r}")
                    if ok:
                        try:
                            parsed = val if isinstance(val, date) else date.fromisoformat(val)
                        except ValueError:
                            check(False, f"{rel}: invalid calendar date in {field}: {val!r}")
                related = data.get("related", [])
                if related is not None:
                    check(isinstance(related, list), f"{rel}: related must be a list")
                    for item in related if isinstance(related, list) else []:
                        check(resolve_doc_path(item, p, root) is not None, f"{rel}: related path does not resolve: {item}")
                source = data.get("source", [])
                if source is not None:
                    check(isinstance(source, list), f"{rel}: source must be a list")
                    for item in source if isinstance(source, list) else []:
                        if isinstance(item, dict) and "path" in item:
                            check(resolve_doc_path(item["path"], p, root) is not None, f"{rel}: source path does not resolve: {item['path']}")
                        elif isinstance(item, str) and item.endswith(".md") and " " not in item:
                            check(resolve_doc_path(item, p, root) is not None, f"{rel}: source path does not resolve: {item}")

        body = strip_code(text)
        for raw in LINK_RE.findall(body):
            target = raw.strip().split()[0].strip("<>")
            if not target or target.startswith(("#", "http://", "https://", "mailto:")):
                continue
            target_path = unquote(target.split("#", 1)[0])
            if not target_path:
                continue
            check(not Path(target_path).is_absolute(), f"{rel}: absolute Markdown link: {target}")
            check((p.parent / target_path).resolve().exists(), f"{rel}: broken Markdown link: {target}")

    print(f"Workspace: {root}")
    print(f"Markdown files checked: {len(md_files)}")
    print(f"Document IDs checked: {len(seen_ids)}")
    print(f"Checks run: {checks}")
    if errors:
        print(f"FAILED ({len(errors)} errors):")
        for err in errors:
            print(f"  - {err}")
        return 1
    print("PASS: all checks succeeded")
    return 0


if __name__ == "__main__":
    sys.exit(main())
