# Document Conventions

Formatting and structure rules for documents in this workspace.
Status labels are defined in [RULES.md](RULES.md); agent behaviour in [AGENTS.md](AGENTS.md). This file only defines *how a document looks*.

Applies to every file except the six core governance documents at the workspace root (`AGENTS.md`, `INDEX.md`, `CONTEXT.md`, `RULES.md`, `CONVENTIONS.md`, `CHANGELOG.md`), `README.md` files, and the live queue in [handoff/TO-REVIEW.md](handoff/TO-REVIEW.md), which use their own fixed layout.

## 1. Frontmatter

Every document starts with YAML frontmatter:

```yaml
---
title: Short descriptive title
type: runbook
status: verified
created: 2026-01-31
updated: 2026-02-14
source: command output on host, YYYY-MM-DD
related:
  - ../architecture/backend.md
---
```

Required fields:

| Field | Content |
| --- | --- |
| `title` | Human-readable title, matching the H1. |
| `type` | One of: `architecture`, `decision`, `concept`, `reference`, `technical`, `project`, `research`, `runbook`, `session`, `draft`. |
| `status` | Lifecycle value from [RULES.md](RULES.md) §2. |
| `created` | `YYYY-MM-DD`, first creation date. Never changed afterwards. |
| `updated` | `YYYY-MM-DD`, date of the last substantive change. |

Optional fields:

| Field | Content |
| --- | --- |
| `source` | How the content was obtained, when it is uniform for the whole document. |
| `related` | List of relative paths to related documents. |
| `tags` | Short lowercase keywords. Use sparingly. |

Do not add fields that no document consumes. Do not put frontmatter in the core governance documents or in `README.md` files: they describe stable structure rather than a single dated finding.

## 2. File naming

- Lowercase, ASCII, `kebab-case`, `.md`. No spaces, no accents, no dates in directory names.
- Descriptive and specific: `pve-backup-job-layout.md`, not `notes2.md`.
- Decisions: `decisions/ADR-0001-short-title.md`. Zero-padded, sequential, never reused.
- Runbooks: `<action>-<object>.md` — `deploy-docker-service.md`, `rotate-ssh-keys.md`, `diagnose-dns-resolution.md`.
- Research notes: `<question-slug>.md`.
- Session notes: `sessions/archive/YYYY-MM-DD-<topic>.md`.
- One subject per file. If a filename needs "and", it is probably two documents.

## 3. Dates and time

- Dates: `YYYY-MM-DD`. Timestamps, when needed: `YYYY-MM-DD HH:MM` with the timezone stated.
- Versions and hashes are copied verbatim.
- "Current" statements carry an `Observed:` date.

## 4. Links

- Relative Markdown links only, with the target path resolved from the file's own location. Wikilinks (`[[...]]`) are not used, so that links work outside Obsidian.
- Include the `.md` extension.
- Link to the target file, not to a heading, unless the heading is stable.
- Every link must resolve. A link to a nonexistent file is a defect, not a placeholder.
- Add bidirectional discoverability: a new document is linked from its directory README or from a related document.

## 5. Structure

- Exactly one H1, identical to `title`.
- H2 for main sections, H3 for subsections. Do not skip levels.
- Short paragraphs, lists for enumerations, tables for comparisons of options or states.
- Use stable section names where a template exists (§7), so documents can be scanned predictably.
- Put open questions in an `## Open questions` section, not inline in prose.
- Put evidence in a final `## Sources` section.

## 6. Code blocks and commands

- Always fence code blocks with a language: `bash`, `yaml`, `ini`, `text`, `json`, `nftables`.
- Commands are written without prompt characters, one command per line.
- Expected output goes in a separate `text` block labelled "Expected output", never mixed with the command.
- Placeholders use angle brackets: `<host>`, `<interface>`, `<api-token>`. Explain each placeholder once.
- No real secrets, tokens, hashes of secrets or personal data in code blocks.
- Mark destructive commands with an explicit warning line immediately above the block.

## 7. Templates

### Technical procedure / runbook

```markdown
# <Title>

## Purpose
What this procedure achieves, in one or two sentences.

## Scope
Host, service or environment it applies to. What it does not cover.

## Prerequisites
Access level, installed packages, backups taken, maintenance window.

## Procedure
1. Step, with the command and why it is needed.

## Verification
Commands and expected results proving the procedure succeeded.

## Failure modes
Symptom → cause → action. Include the rollback path.
```

### Decision record

```markdown
# ADR-000N: <Decision>

## Context
The situation and constraints at decision time.

## Decision
What was decided, in the present tense.

## Consequences
Positive, negative, and accepted trade-offs.

## Alternatives considered
Each option and why it was not chosen.

## Status
accepted | proposed | superseded by ADR-000M
```

### Research note

```markdown
# <Question>

## Question
What is being decided or investigated.

## Findings
Facts, each with a status label and source.

## Options
Alternatives with trade-offs.

## Recommendation
Proposed next step and the evidence required to confirm it.

## Open questions
What remains unknown.
```

## 8. Commands and procedures

A document that tells someone to run something must contain: purpose, execution context (host, user, privileges, working directory), prerequisites, the exact command, expected result, verification, known failure conditions, and rollback when state is changed. See [AGENTS.md](AGENTS.md) §8.

- Commands actually executed are marked `Tested: YYYY-MM-DD on <host>`.
- Commands not executed are marked `Untested — derived from <source>` and are not described as a verified procedure.
- Never present invented output. If the exact output is unknown, describe the success criterion instead.

## 9. Sources section

End substantial documents with:

```markdown
## Sources
- `systemctl status <unit>` on `<host>`, 2026-02-14.
- `<repo-relative-path>`, lines 10–42.
- <Title>, <url> (accessed 2026-02-14).
```

## 10. Updating a document

- Update `updated:` on every substantive edit. Typo fixes do not count.
- Add a short `## Change notes` section only for decisions, architecture documents and runbooks; append one dated line per significant change.
- Never rewrite accepted historical statements: supersede them (see [RULES.md](RULES.md) §8).
- When content is split, moved, or merged, leave a pointer in the old location or mark it OBSOLETE.
- Keep documents under roughly 300 lines. Past that, split by subject, not by page number.
