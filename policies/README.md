# Policies

## Purpose

**Admission gate** for Boutique workloads: block non-ACR registries, `:latest`, and unsigned images (plus PSS baseline). Kyverno policies and test fixtures, separated from GitOps install manifests.

## Contents

- `kyverno/cluster/` — registry allowlist, deny `:latest`, verifyImages, PSS baseline
- `kyverno/namespace/` — documented exceptions (if any)
- `tests/` — `kyverno test` resources

## Prerequisites

- Kyverno controller running (Phase 8)

## Usage

[docs/guides/setup/08-admission-policies.md](../docs/guides/setup/08-admission-policies.md)

## Timing

SETUP_REQUIRED — Phase 8 (controller + policies).

## Docs

Setup authority: [`docs/guides/setup/`](../docs/guides/setup/README.md) (topics 00–13). Phase map: [`implementation-plan`](../docs/guides/implementation-plan.md).
