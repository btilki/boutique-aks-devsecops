# Operations

Day-2 guide for the **boutique-aks-devsecops** reference platform. This page explains **how to operate** when a cluster exists. For step-by-step symptom fixes, use [`docs/runbooks/`](runbooks/README.md).

**Current state:** The closed reference was **torn down**, so there is no live AKS today. The steps below describe the intended lifecycle. To build again, start with [getting-started](guides/getting-started.md) and [setup 00–13](guides/setup/README.md). Phase map: [implementation plan](guides/implementation-plan.md).

Related: [architecture](architecture.md) · [security](security.md) · [guides/deployment.md](guides/deployment.md).

## Day-2 overview

**In the repo**

| Topic | How it works |
|-------|----------------|
| Who deploys | Argo CD applies `gitops/`; pipelines update Git digests only |
| Environments | One cluster; namespaces `boutique-dev`, `boutique-stage`, `boutique-prod` ([ADR-0002](adr/0002-single-cluster-multi-namespace.md)) |
| Prod gate | Azure DevOps environment approval plus manual Argo sync ([ADR-0008](adr/0008-ado-prod-approval-gate.md)) |
| Stage sync | Manual Argo sync after the digest commit |

**Daily rhythm:** Merge to Git, check Argo health, sync when the environment allows it, confirm digests and ingress, then use monitoring and runbooks if something breaks.

Admission denials: [kyverno runbook](runbooks/kyverno.md). Pipeline OIDC failures: [ado-oidc runbook](runbooks/ado-oidc.md).

## Deploy and promote

This is the short path only. Full detail lives in [guides/deployment.md](guides/deployment.md).

1. **Images:** Azure DevOps mirrors Boutique into ACR, runs the Trivy CRITICAL gate, and cosign-signs digests (Topic [09](guides/setup/09-ci-pipeline.md)).
2. **Dev pin:** The pipeline updates `gitops/apps/boutique/overlays/dev/`; Argo auto-syncs `boutique-dev`.
3. **Promote:** The same digests move into stage, then prod overlays through the promote pipeline or digest commits.
4. **Stage / prod:** Manual Sync in Argo CD after Git updates; production waits for Azure DevOps approval.

**Do not** rely on `kubectl set image` or Argo History Rollback alone for lasting fixes. Git will win on the next sync.

## Rollback

Prefer **`git revert`** (or a new commit with known-good digests) so Git remains the record of truth.

| Situation | Short action | More steps |
|-----------|--------------|------------|
| Bad digest in an environment | Revert the promote commit; sync Argo if the app is manual | [promotion-rollback.md](runbooks/promotion-rollback.md) |
| Production is not on the new digest | Confirm merge and Azure DevOps approval; **Sync** prod by hand | [argo-sync.md](runbooks/argo-sync.md) |
| Policy blocked the deploy | Fix the image (digest, registry, signature) in Git | [kyverno.md](runbooks/kyverno.md) |

After rollback, confirm that digests in Git match Argo and that pods pass admission.

## Observability

**In the repo** ([ADR-0012](adr/0012-loki-in-cluster-logging.md))

| Piece | Location |
|-------|----------|
| Metrics / dashboards / alerts | `gitops/platform/monitoring/` (kube-prometheus-stack) |
| Logs | Loki + Promtail in-cluster |
| Host (when live) | `grafana-boutique.biroltilki.art` |

**Triage order:** Grafana/Loki → Prometheus rules → Argo app status → Kyverno events.

This reference uses in-cluster alerting only. There is no paging SaaS wired in the tree.

## Incident response

This is a light flow for a single-cluster reference, not a full incident program.

1. **Classify:** User-facing (ingress/TLS), deploy (Argo OutOfSync), policy (Kyverno deny), CI/OIDC, or monitoring.
2. **Stop the bleed:** Hold stage and prod sync; revert bad digest commits before deep debugging.
3. **Trust Git:** Compare Boutique overlays to the Argo diff. Use `kubectl` to **read**, not to leave lasting fixes that never land in Git.
4. **Collect evidence:** Argo sync history, Azure DevOps run, Kyverno events, ingress and certificate status.
5. **Where to go next:** [runbooks](runbooks/README.md).

## Disaster recovery / rebuild

**After teardown:** Terraform state and Azure objects from the reference run are **gone** unless you create them again. Recovery means **rebuild from Git**, not failover to a warm standby. Teardown destroys ACR ([ADR-0010](adr/0010-destroy-acr-on-teardown.md)), so a rebuild must re-mirror images.

| Phase | Entry |
|-------|--------|
| Stand up Azure + cluster | [setup 00–13](guides/setup/README.md) · [getting-started](guides/getting-started.md) |
| Bootstrap Argo + platform | Topics 05–08 |
| Restore digests / workloads | Topics 09–10 · 12 |
| Tear down again | Topic 13 · [teardown runbook](runbooks/teardown.md) |

This reference does **not** claim formal multi-region RTO/RPO numbers. A solo rebuild is typically hours, not minutes.

## Runbooks index

| Runbook | One-line description |
|---------|----------------------|
| [`runbooks/README.md`](runbooks/README.md) | Index |
| [`runbooks/argo-sync.md`](runbooks/argo-sync.md) | OutOfSync / stuck apps; manual stage/prod sync |
| [`runbooks/ingress.md`](runbooks/ingress.md) | HTTPS, NGINX, cert-manager DNS-01 |
| [`runbooks/kyverno.md`](runbooks/kyverno.md) | Admission denials (ACR, latest, signature) |
| [`runbooks/ado-oidc.md`](runbooks/ado-oidc.md) | Pipeline auth / federation failures |
| [`runbooks/promotion-rollback.md`](runbooks/promotion-rollback.md) | Digest promote and Git revert |
| [`runbooks/teardown.md`](runbooks/teardown.md) | Ordered destroy when a cluster exists again |

Keep full procedures in the runbook files. Do not copy those steps into this page.
