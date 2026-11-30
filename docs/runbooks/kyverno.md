# Runbook — Kyverno admission

Audience: Operator
Setup: Topic [08](../guides/setup/08-admission-policies.md) · Policies: `policies/`

## Purpose

Unblock pods denied by Kyverno, or confirm that a deny is correct.

## Hard rules

| Do | Do not |
|----|--------|
| Fix the image (ACR digest + signature) in Git | Disable Enforce permanently to “get green” |
| Check which ClusterPolicy denied the request | Expand allowlists without a clear reason |

## Quick triage

```bash
kubectl get clusterpolicy
kubectl get policyreport -A
kubectl describe clusterpolicy <name>
kubectl logs -n kyverno -l app.kubernetes.io/component=admission-controller --tail=50
```

## Common denies

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| Non-ACR image | Registry allowlist | Mirror into ACR; update the overlay digest |
| `:latest` or tag-only | Deny latest / require digest | Pin `@sha256:…` in the overlay |
| Signature verify fail | Unsigned or wrong key | Re-run Topic 09 sign; confirm the public key in the policy |
| Platform pod blocked | Allowlist too strict | Confirm platform namespace excludes in the policy |

## Dry-run a known deny

```bash
kubectl apply -f policies/tests/resources/deny-non-acr-image.yaml --dry-run=server
```

Expect: denied by registry allowlist.

## Related

- [security](../security.md) · [setup 08](../guides/setup/08-admission-policies.md) · [setup 09](../guides/setup/09-ci-pipeline.md)
