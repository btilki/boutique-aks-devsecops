# ADR-0010: Destroy ACR on teardown

## Status

Accepted

## Context

Reference cost must stop cleanly when the project is not in use.

## Decision

Topic 13 teardown **destroys ACR** along with AKS and other billable resources.

## Consequences

- **Positive:** No ongoing registry storage cost.
- **Negative:** A full rebuild requires re-running the Topic 09 mirror and sign pipeline.
