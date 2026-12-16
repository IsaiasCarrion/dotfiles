# Knowledge Rules

## Information status

- VERIFIED: supported by command output, tests or reliable evidence.
- ASSUMED: plausible but not confirmed.
- PROPOSED: suggested but not implemented.
- OBSOLETE: no longer represents the current state.
- PENDING: requires investigation or validation.

## Documentation
- One document should have one primary purpose.
- Include dates when recording changing system state.
- Identify the source of important technical claims.
- Commands must specify their execution context.
- Mark destructive operations clearly.
- Include verification and rollback steps when appropriate.

## Decision integrity
- Accepted decisions must not be silently rewritten.
- Superseding decisions must reference previous decisions.
- Preserve the reason behind important choices.

## Security
- Never store passwords, tokens, private keys or recovery codes.
- Sanitize logs and command output before documenting them.
- Do not publish private infrastructure details without review.

## Promotion
- Drafts are not verified knowledge.
- Research must be validated before becoming an accepted decision.
- Only reviewed documents may be promoted to permanent Obsidian.
