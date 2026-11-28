# Examples

## Purpose

Runnable demos isolated from production GitOps paths.

## Contents

| Path | When |
|------|------|
| [`csi-secret-test/`](csi-secret-test/README.md) | After Topic 07 — confirm Key Vault → CSI mount |

## Quick run (CSI test)

From repo root, after Topic 07 and the `csi-test` pod is scheduled:

```bash
kubectl get pods -n csi-test
kubectl exec -n csi-test csi-test-pod -- cat /mnt/secrets/csi-test-secret
```

Full prerequisites and cleanup: [csi-secret-test/README.md](csi-secret-test/README.md) · [docs/guides/setup/07-secrets-csi.md](../docs/guides/setup/07-secrets-csi.md)

## Docs

Setup authority: [`docs/guides/setup/`](../docs/guides/setup/README.md) (topics 00–13). Phase map: [`implementation-plan`](../docs/guides/implementation-plan.md).
