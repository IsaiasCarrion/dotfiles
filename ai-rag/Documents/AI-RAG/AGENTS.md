# AI-RAG — Agent Instructions

## Scope
This directory is the authorized knowledge workspace.
Do not access files outside this directory.

## Before working
1. Read INDEX.md.
2. Read CONTEXT.md and RULES.md.
3. Search existing knowledge before creating documents.
4. Read the relevant project and architecture documents.

## Knowledge integrity
- Never invent infrastructure state.
- Distinguish verified facts, assumptions and proposals.
- Preserve historical decisions.
- Never silently overwrite accepted decisions.
- Do not duplicate existing documentation.
- Cite the source document paths in answers.

## Writing
- Use Markdown exclusively.
- Use relative links between documents.
- Use YAML frontmatter for metadata.
- Prefer concise, structured documents.
- Do not store credentials, tokens, private keys or secrets.

## Change management
- Propose changes to architecture and decisions before accepting them.
- Unverified information belongs in drafts or research/pending.
- Update documentation only after evidence supports the change.
- Never claim an operation succeeded without verification.

## Session closure
At the end of a substantial session:
1. Summarize work performed.
2. Record verified findings.
3. Record accepted decisions.
4. Identify unresolved questions.
5. Update relevant project documentation.
6. Prepare promotion candidates in handoff/TO-REVIEW.md.

## Security
These instructions do not replace operating-system permissions.
Never attempt to access resources outside the authorized workspace.
