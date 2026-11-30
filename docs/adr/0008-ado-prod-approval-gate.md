# ADR-0008: ADO environment approval for prod

## Status

Accepted

## Context

Production promotion needs a human gate that fits a solo builder without heavy PR reviewer overhead.

## Decision

Require Azure DevOps environment approval before production overlay updates. Stage uses manual Argo sync only (no Azure DevOps gate).

## Consequences

- **Positive:** A simple, auditable production gate inside Azure DevOps.
- **Negative:** No Git-level CODEOWNERS enforcement for production changes.
