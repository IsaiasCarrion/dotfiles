#!/usr/bin/env python3
"""Read-only validation for the portable AI-RAG knowledge workspace."""

from __future__ import annotations

import os
import re
import sys
from datetime import date
from pathlib import Path
from urllib.parse import unquote

import yaml

WORKSPACE = Path.home() / "Documents" / "AI-RAG"
SOURCE = Path(__file__).resolve().parent.parent
MANDATORY = ["AGENTS.md", "INDEX.md", "CONTEXT.md", "RULES.md", "CONVENTIONS.md", "CHANGELOG.md"]
MANDATORY_DIRS = ["agents", "architecture", "decisions/ADR", "handoff/pending", "knowledge", "projects", "research", "runbooks", "scripts", "templates"]
ROOT_EXEMPT = set(MANDATORY)
TYPES = {"project", "decision", "architecture", "knowledge", "research", "runbook", "handoff"}
STATUSES = {"VERIFIED", "ASSUMED", "PROPOSED", "PENDING", "OBSOLETE"}
CONFIDENCE = {"high", "medium", "low"}
REQUIRED = ["id", "title", "type", "status", "created", "updated", "project", "tags", "confidence"]
DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}$")
LINK_RE = re.compile(r"!?\[[^\]]*\]\(([^)]+)\)")
H1_RE = re.compile(r"^#\s+(.+?)\s*$", re.M)
REMOVED_PATHS = [
    ".opencode",
    "drafts",
    "sessions",
    "handoff/approved",
    "handoff/TO-REVIEW.md",
    "research/pending",
    "research/validated",
    "scripts/new-session.py",
    "scripts/__pycache__",
    "templates/session.md",
]
REMOVED_REF_RE = re.compile(
    r"(?<![\w/.-])(?:\.opencode/|drafts/|sessions/(?:active|archive)(?:/|\b)|"
    r"handoff/approved(?:/|\b)|handoff/TO-REVIEW(?:\.md)?|"
    r"research/(?:pending|validated)(?:/|\b)|templates/session\.md|scripts/new-session\.py)"
)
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
    return rel.parts[0] == "templates"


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
        return candidate.resolve()
    candidate_root = root / clean
    if candidate_root.exists():
        return candidate_root.resolve()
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

    # Removed structures must not return
    for rel in REMOVED_PATHS:
        check(not (root / rel).exists(), f"removed path is present: {rel}")
    for rel in MANDATORY_DIRS:
        check((root / rel).is_dir(), f"mandatory directory is missing: {rel}")

    # Temporary or editor artefacts must not live in the workspace
    for p in sorted(root.rglob("*")):
        rel = p.relative_to(root)
        if any(part == "__pycache__" for part in rel.parts) or p.suffix in {".pyc", ".pyo"}:
            check(False, f"temporary file or cache present: {rel}")
        elif p.name in {".DS_Store", "Thumbs.db"} or p.name.endswith(("~", ".swp", ".swo", ".tmp")):
            check(False, f"temporary file present: {rel}")

    # Symlinks and Stow consistency
    for dirpath, dirnames, filenames in os.walk(root, followlinks=False):
        d = Path(dirpath)
        for name in list(dirnames) + filenames:
            p = d / name
            if p.is_symlink():
                check(p.exists(), f"broken symlink: {p.relative_to(root)} -> {os.readlink(p)}")
    if root == WORKSPACE.resolve() and SOURCE.is_dir():
        for src_file in sorted(SOURCE.rglob("*")):
            if not src_file.is_file() or "__pycache__" in src_file.parts:
                continue
            rel = src_file.relative_to(SOURCE)
            tgt = root / rel
            check(tgt.is_symlink(), f"Stow target is not a symlink: {rel}")
            if tgt.is_symlink():
                check(tgt.resolve() == src_file.resolve(), f"Stow target points elsewhere: {rel}")
        source_files = {
            p.relative_to(SOURCE) for p in SOURCE.rglob("*")
            if p.is_file() and "__pycache__" not in p.parts
        }
        for tgt in sorted(root.rglob("*")):
            if tgt.is_dir():
                continue
            rel = tgt.relative_to(root)
            check(rel in source_files, f"Stow target has file not in source: {rel}")

    # Scripts executable
    scripts = root / "scripts"
    if scripts.is_dir():
        for p in sorted(scripts.iterdir()):
            if p.suffix not in {".py", ".sh"} or not p.is_file():
                continue
            check(os.access(p, os.X_OK), f"script is not executable: {p.relative_to(root)}")
            first = p.read_text(errors="replace").splitlines()[:1]
            check(bool(first and first[0].startswith("#!")), f"script missing shebang: {p.relative_to(root)}")

    # Removed path references outside the validator itself
    for p in sorted(root.rglob("*")):
        if not p.is_file() or p.is_symlink():
            continue
        if p.suffix not in {".md", ".py", ".sh"}:
            continue
        rel = p.relative_to(root)
        if rel == Path("scripts/validate.py"):
            continue
        try:
            text = p.read_text()
        except OSError:
            continue
        match = REMOVED_REF_RE.search(text)
        check(not match, f"{rel}: reference to removed path or structure: {match.group(0) if match else ''}")

    # Metadata, links, secrets, orphans
    seen_ids: dict[str, Path] = {}
    linked_targets: set[Path] = set()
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
                h1s = H1_RE.findall(body)
                check(len(h1s) == 1, f"{rel}: expected exactly one H1, found {len(h1s)}")
                if len(h1s) == 1 and isinstance(data.get("title"), str):
                    check(h1s[0].strip() == data["title"].strip(), f"{rel}: H1 does not match title")

        body = strip_code(text)
        for raw in LINK_RE.findall(body):
            target = raw.strip().split()[0].strip("<>")
            if not target or target.startswith(("#", "http://", "https://", "mailto:")):
                continue
            target_path = unquote(target.split("#", 1)[0])
            if not target_path:
                continue
            if rel.parts[0] == "templates":
                continue
            check(not Path(target_path).is_absolute(), f"{rel}: absolute Markdown link: {target}")
            resolved = (p.parent / target_path).resolve()
            check(resolved.exists(), f"{rel}: broken Markdown link: {target}")
            if resolved.exists():
                linked_targets.add(resolved)

    for p in md_files:
        rel = p.relative_to(root)
        if len(rel.parts) >= 3 and rel.parts[:2] == ("handoff", "pending") and p.name != "README.md":
            continue
        if p.resolve() not in linked_targets:
            check(False, f"{rel}: orphan Markdown file (not linked from any document)")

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
