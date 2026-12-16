# handoff/

## Purpose

The human review gate. Nothing passes from working notes to permanent knowledge or to Obsidian without going through this directory.

## Contents

| Item | Role |
| --- | --- |
| [TO-REVIEW.md](TO-REVIEW.md) | Live queue of candidates awaiting validation, with a fixed entry schema. |
| [approved/](approved/README.md) | Candidates a human has approved, awaiting promotion or Obsidian sync. |

## Belongs here

- Candidates for promotion that need a human decision.
- Unresolved contradictions between documents.
- Security-relevant content that must be reviewed before being recorded as current.
- Proposals to delete, merge or rename an existing document.

## Does not belong here

- Permanent knowledge. This directory holds pointers and decisions about content, not the content itself.
- Fully verified, non-controversial insertions into an existing document: those can be written directly with an evidence note.
- Open technical questions → [research/pending/](../research/pending/README.md).
- Secrets. A review entry about a secret references its location, never its value.

## When to create an entry

Whenever [RULES.md](../RULES.md) §11 requires review, or whenever an agent is not confident that a claim is true, current, or safe to publish.

## Structure

Follow the entry format in [TO-REVIEW.md](TO-REVIEW.md): subject, status, submitted date, source, reason for review, evidence, uncertainties, proposed destination, required validation, reviewer decision. Move the whole entry, unedited except for the decision fields, into `approved/` once approved.

## Relations

Upstream: any directory can produce a candidate. Downstream: `approved/` then the permanent directory, then optionally Obsidian. The lifecycle is defined in [AGENTS.md](../AGENTS.md) §11 and [RULES.md](../RULES.md) §11.

## Validation required

Human only. Agents may create, complete and update entries in `TO-REVIEW.md`; they must not write approval, move entries to `approved/`, or promote content on their own authority.
