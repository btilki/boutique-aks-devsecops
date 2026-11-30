# Runbook — Argo CD sync stuck / OutOfSync

Audience: Operator
Setup: Topic [05](../guides/setup/05-gitops-bootstrap.md)

## Purpose

Get Git and the cluster back in sync while keeping Git as the source of truth.

## Hard rules

| Do | Do not |
|----|--------|
| Fix Git, then sync | Use `kubectl apply` for lasting fixes that drift from Git |
| Manual sync stage/prod only when you mean it | Turn on automated sync for prod “just for now” |
| Read Application conditions / events | Force replace without checking hooks / waves |

## Quick triage

```bash
kubectl get pods -n argocd
kubectl get applications -n argocd
argocd app list
argocd app get <APP>
kubectl -n argocd logs -l app.kubernetes.io/name=argocd-application-controller --tail=100
```

## Checks (in order)

| # | Check | Action |
|---|--------|--------|
| 1 | Repo reachable | Application `spec.source` repoURL; GitHub PAT/SSH in Argo |
| 2 | Path exists | Confirm `path` under `gitops/` |
| 3 | Sync wave / order | Platform apps Healthy before workloads |
| 4 | Diff reason | Argo UI DIFF — leftover edits? Missing CRD? |
| 5 | Stage / prod policy | Manual sync — click SYNC or `argocd app sync` |
| 6 | Kyverno deny | Pods blocked → [kyverno.md](kyverno.md) |

## Repository connection

```bash
argocd repo list
# Private GitHub: Settings → Repositories, or:
# argocd repo add "https://github.com/<ORG>/<REPO>" --username <user> --password <pat>
```

## Prod / stage

After a digest promote merge:

```bash
argocd app sync boutique-stage
argocd app sync boutique-prod   # only after ADO approval + merge
argocd app get boutique-prod
```

## Related

- [operations](../operations.md) · [deployment](../guides/deployment.md) · [promotion-rollback](promotion-rollback.md)
