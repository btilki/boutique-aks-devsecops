# Online Boutique (GitOps)

## Purpose

Kustomize packaging for [Online Boutique v0.10.5](https://github.com/GoogleCloudPlatform/microservices-demo/releases/tag/v0.10.5).

## Contents

- `base/` — upstream-derived manifests; ACR image refs; patches for redis/busybox policy compliance; **NetworkPolicies** (`base/networkpolicies/`, optional NetworkPolicies (ADR-0013)); **hardening** quotas (`base/hardening/`, optional hardening (ADR-0016))
- `overlays/dev/` — `dev-boutique.biroltilki.art`, auto-sync, digest-pinned images
- `overlays/stage/` — `stage-boutique.biroltilki.art`, manual sync
- `overlays/prod/` — `boutique.biroltilki.art`, manual sync + ADO approval before Git update

## Prerequisites

- Signed images in ACR (Phase 9)
- Ingress + TLS (Phase 6)
- Kyverno policies (Phase 8)

## Usage

[docs/guides/setup/10-boutique-dev.md](../../../docs/guides/setup/10-boutique-dev.md)

## Timing

Topic 10: `base/`, `overlays/dev/`, `dev-application.yaml`, smoke test.
Topic 12: `overlays/stage/`, `overlays/prod/`, promotion pipeline, smoke tests.
optional NetworkPolicies (ADR-0013): NetworkPolicies in `base/networkpolicies/` (enforce with AKS `network_policy=azure`).
optional hardening (ADR-0016): PSA labels on namespaces + ResourceQuota/LimitRange; optional KV ACL/purge.

## Docs

Setup authority: [`docs/guides/setup/`](../../../docs/guides/setup/README.md) (topics 00–13). Phase map: [`implementation-plan`](../../../docs/guides/implementation-plan.md).
