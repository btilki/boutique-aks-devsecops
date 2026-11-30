# Deployment

This guide explains how images reach **prod** in this repository: CI updates digests in Git, and Argo CD syncs the cluster. Pipelines do not call `kubectl` or `argocd sync`.

Security gates on that path include Trivy and cosign before a digest lands in Git, Kyverno at admission, and an Azure DevOps environment approval before production. Details: [security](../security.md).

More context: [architecture](../architecture.md) · [operations](../operations.md). Full rebuild: [setup topics 00–13](setup/README.md). Phase map: [implementation plan](implementation-plan.md).

## Paths to production

| Step | How it works |
|------|----------------|
| Mirror / scan / sign | `pipelines/azure-pipelines.yml` → ACR + cosign ([ADR-0005](../adr/0005-cosign-key-based-signing.md)) |
| Dev digest | Overlay `gitops/apps/boutique/overlays/dev/` · Argo auto-sync |
| Promote | `pipelines/azure-pipelines-promote.yml` + `templates/promote-digest.yml` |
| Stage / prod apply | Manual Argo sync; prod also needs **ADO environment approval** ([ADR-0008](../adr/0008-ado-prod-approval-gate.md)) |

The Makefile does **not** deploy workloads. Use [`make lint` / `make docs-check`](../../Makefile) for local checks only.

## Promotion model

1. Run (or reuse) the supply-chain pipeline so signed digests exist in ACR and land in the **dev** overlay.
2. Confirm `boutique-dev` is **Synced** / Healthy ([argo-sync](../runbooks/argo-sync.md)).
3. Promote the **same** digests to stage, then prod — digest-only overlay edits.
4. **Stage:** merge → manual Sync in Argo CD.
5. **Prod:** wait for ADO environment approval → merge/job → manual Sync.

Hard rules: keep the same digest across environments, do not skip stage on the happy path, and do not retag images.

## Rollback

Desired state lives in Git. Prefer `git revert` of the digest commit, then sync Argo if the environment uses manual sync.

| Anti-pattern | Why |
|--------------|-----|
| `kubectl rollout undo` only | The next Argo sync puts the bad digest back |
| Hot-patch digests outside Git | Breaks the CI and GitOps contract |

Procedure: [promotion-rollback](../runbooks/promotion-rollback.md).

## Validation

| Area | Action |
|------|--------|
| CI | Mirror → Trivy CRITICAL → cosign verify |
| Admission | Kyverno — [kyverno runbook](../runbooks/kyverno.md) |
| Edge | HTTPS / DNS — [ingress runbook](../runbooks/ingress.md) |
| Digest check | Compare overlay digests to running pods before calling production done |

## Teardown pointer

When you finish a paid reference run, use [setup topic 13](setup/13-teardown.md) and the [teardown runbook](../runbooks/teardown.md). ACR is destroyed on teardown, so a rebuild must re-mirror.
