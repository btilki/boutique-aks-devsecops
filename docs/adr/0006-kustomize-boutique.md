# ADR-0006: Kustomize for Online Boutique

## Status

Accepted

## Context

Online Boutique v0.10.5 ships Kubernetes manifests. The reference needs digest-pinned images and environment-specific ingress without forking Helm charts.

## Decision

Use a Kustomize base (from upstream v0.10.5) plus overlays for `dev`, `stage`, and `prod`.

## Consequences

- **Positive:** Native Argo CD support and clear per-environment patches.
- **Negative:** Upstream manifest upgrades require a manual base refresh.
