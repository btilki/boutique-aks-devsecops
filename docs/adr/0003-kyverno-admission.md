# ADR-0003: Kyverno for admission control

## Status

Accepted

## Context

Workload admission must enforce a registry allowlist, deny `:latest`, verify cosign signatures, and apply a Pod Security baseline.

## Decision

Use Kyverno ClusterPolicy `verifyImages` and validation rules. Do not enable Azure Policy for Kubernetes in v1.

## Consequences

- **Positive:** Kubernetes-native policies and `kyverno test` in local or CI checks.
- **Negative:** No subscription-level guardrails; Kyverno and policy versions must stay aligned.
