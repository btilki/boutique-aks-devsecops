# Getting started

Short path to **rebuild** this DevSecOps platform. The last run was **torn down**—you create Azure resources again. System map: [architecture](../architecture.md). Controls: [security](../security.md).

**Full steps:** follow [`docs/guides/setup/`](setup/README.md) topics **00 → 13**. That is the path used for the closed reference. This page is only the overview; setup has the CLI details.

Security spine on the rebuild path: Topics **04** (OIDC), **07** (CSI), **08** (Kyverno), **09** (mirror → Trivy → cosign), **12** (promote + ADO prod approval).

Optional: why the work was ordered that way — [implementation plan](implementation-plan.md) (phase map only; not a rebuild guide).

## Prerequisites

| Need | Notes |
|------|--------|
| Azure subscription | Region: `germanywestcentral` |
| CLI tools | Terraform ≥ 1.6, `kubectl`, `helm`, `az`, Docker |
| Azure DevOps | Org/project for pipelines + OIDC (Topic 04) |
| GitHub repo | Source of truth for Argo CD |
| DNS | Zone `biroltilki.art` (or your zone) delegatable to Azure DNS |
| Local checks | Root [`Makefile`](../../Makefile) — `make help`, `make lint`, `make docs-check` |

## Bootstrap order

1. [00 Prerequisites](setup/00-prerequisites.md)
2. [01 Terraform bootstrap](setup/01-terraform-bootstrap.md)
3. [02 Azure foundation](setup/02-azure-foundation.md)
4. [03 Cluster resources](setup/03-cluster-resources.md)
5. [04 ADO OIDC](setup/04-ado-oidc.md)
6. [05 GitOps bootstrap](setup/05-gitops-bootstrap.md)
7. [06 Ingress + TLS](setup/06-ingress-tls.md)
8. [07 Secrets CSI](setup/07-secrets-csi.md)
9. [08 Admission policies](setup/08-admission-policies.md)
10. [09 CI pipeline](setup/09-ci-pipeline.md)
11. [10 Boutique dev](setup/10-boutique-dev.md)
12. [11 Observability](setup/11-observability.md)
13. [12 Promotion stage/prod](setup/12-promotion-stage-prod.md)
14. [13 Teardown](setup/13-teardown.md)

Index: [setup/README.md](setup/README.md). Main supply-chain decision: [ADR-0005](../adr/0005-cosign-key-based-signing.md).

## Verify

| Check | Where |
|-------|--------|
| Topic gates | Exit checks inside each setup topic |
| Argo health | Apps Synced/Healthy in `argocd` |
| Digests | `gitops/apps/boutique/overlays/<env>/` |
| Ingress | Hostnames in [architecture](../architecture.md) |

Next: [deployment](deployment.md). Phase story: [implementation plan](implementation-plan.md). Day-2: [operations](../operations.md).
