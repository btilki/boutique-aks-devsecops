# ADR-0004: Argo CD GitOps

## Status

Accepted

## Context

Platform and application delivery must be declarative, auditable, and driven by digest promotion.

## Decision

Use Argo CD with an app-of-apps pattern. Dev uses automatic sync; stage and prod use manual sync.

## Consequences

- **Positive:** Drift detection and Git as the source of truth.
- **Negative:** Bootstrap is more complex, and upper environments require intentional manual sync.
