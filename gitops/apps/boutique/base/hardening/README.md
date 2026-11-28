# Namespace hardening helpers (ADR-0016)

| File | Role |
|------|------|
| `limit-range.yaml` | Default/max container CPU/memory |
| `resource-quota.yaml` | Namespace pod/CPU/memory caps |

PSA labels are on `overlays/*/namespace.yaml` (`pod-security.kubernetes.io/*`).

Setup: [docs/adr/0016-namespace-kv-hardening.md](../../../../../docs/adr/0016-namespace-kv-hardening.md)

## Docs

Setup authority: [`docs/guides/setup/`](../../../../../docs/guides/setup/README.md) (topics 00–13). Phase map: [`implementation-plan`](../../../../../docs/guides/implementation-plan.md).
