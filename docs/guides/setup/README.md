# Setup Guide — boutique-aks-devsecops

Audience: Implementer
Authority: This directory is the **single source of truth** for bootstrap. If README, chat, or scripts conflict with `docs/guides/setup/`, this guide wins.

[Architecture](../../architecture.md) · [Security](../../security.md) · [Getting started](../getting-started.md) · [Implementation plan](../implementation-plan.md)

> **Status:** Setup Topics **00–13** were completed once; Azure resources from that run were destroyed.
> No live AKS, ACR, Key Vault, or Terraform-managed platform remains.
> Follow **00 → 13** in order unless you abort early (still run Topic 13 teardown).
> A complete Git repository does not mean a cluster exists.

---

## Overview

This sequence bootstraps an Azure DevSecOps platform for Online Boutique **v0.10.5** on one AKS cluster in `germanywestcentral`:

1. Remote Terraform state and Azure foundation (VNet, DNS, AKS, ACR, Key Vault)
2. Azure DevOps OIDC federation (no long-lived CI secrets)
3. GitOps platform (Argo CD, ingress, TLS, CSI, Kyverno, monitoring)
4. Secure supply chain (mirror → Trivy → cosign → Kyverno verify)
5. Boutique across the `dev` / `stage` / `prod` namespaces
6. Observability, promotion gates, and teardown

### Estimated time and cost

| Scope | Time (solo) | Cost impact |
|-------|-------------|-------------|
| Topics 00–05 (foundation + GitOps) | ~8–12 hours | Low until AKS (Topic 03) |
| Topics 06–10 (platform + CI + dev app) | ~10–14 hours | AKS + ACR + Loki PVC ~€150–250/mo |
| Topics 11–12 (observability + promotion) | ~6–8 hours | Same cluster |
| Topic 13 (teardown) | ~1–2 hours | Destroys billable resources |

### Environments

| Logical env | K8s namespace | Ingress hostname | Argo sync | Prod gate |
|-------------|---------------|------------------|-----------|-----------|
| dev | `boutique-dev` | `dev-boutique.biroltilki.art` | Automatic | — |
| stage | `boutique-stage` | `stage-boutique.biroltilki.art` | Manual | — |
| prod | `boutique-prod` | `boutique.biroltilki.art` | Manual | ADO environment approval |

Physical platform: one AKS cluster from `terraform/environments/dev/`.

---

## Topic sequence (00–13)

Security-critical path (OIDC → secrets → admission → supply chain → promote): Topics **04, 07, 08, 09, 12**.

| # | Topic | Guide | Status |
|---|-------|-------|--------|
| 00 | Prerequisites | [00-prerequisites.md](00-prerequisites.md) | ✅ |
| 01 | Terraform bootstrap | [01-terraform-bootstrap.md](01-terraform-bootstrap.md) | ✅ |
| 02 | Azure foundation | [02-azure-foundation.md](02-azure-foundation.md) | ✅ |
| 03 | Cluster resources (AKS, ACR, KV) | [03-cluster-resources.md](03-cluster-resources.md) | ✅ |
| 04 | ADO OIDC federation | [04-ado-oidc.md](04-ado-oidc.md) | ✅ |
| 05 | GitOps bootstrap | [05-gitops-bootstrap.md](05-gitops-bootstrap.md) | ✅ |
| 06 | Ingress + TLS | [06-ingress-tls.md](06-ingress-tls.md) | ✅ |
| 07 | Secrets Store CSI | [07-secrets-csi.md](07-secrets-csi.md) | ✅ |
| 08 | Admission policies (Kyverno) | [08-admission-policies.md](08-admission-policies.md) | ✅ |
| 09 | CI pipeline (mirror, scan, sign) | [09-ci-pipeline.md](09-ci-pipeline.md) | ✅ |
| 10 | Boutique dev deploy | [10-boutique-dev.md](10-boutique-dev.md) | ✅ |
| 11 | Observability | [11-observability.md](11-observability.md) | ✅ |
| 12 | Promotion (stage + prod) | [12-promotion-stage-prod.md](12-promotion-stage-prod.md) | ✅ |
| 13 | Teardown | [13-teardown.md](13-teardown.md) | ✅ |

Dependency chain: `00 → 01 → 02 → 03 → 04 → 05 → 06 → 07` and `03 → 09 → 08 → 10 → 11 → 12 → 13`

Topic 08 note: Kyverno installs after GitOps bootstrap (05). Signature verification is validated after CI (09) produces signed digests.

---

## Conventions

- Shell: bash or zsh on macOS or Linux (WSL2 is fine)
- Working directory: repository root unless a step says otherwise
- Commands are copy-paste ready; do not shorten flags when you run them

| Setting | Value |
|---------|-------|
| Cloud | Azure only |
| Region | `germanywestcentral` |
| DNS zone | `biroltilki.art` (Azure DNS) |

Version control: Git lives on GitHub only. `<ADO_ORG>` / `<ADO_PROJECT>` are the Azure DevOps org and project for pipelines and OIDC — not a Git remote.

Pins: [`versions.yaml`](../../../versions.yaml). Day-2: [operations](../../operations.md) · [runbooks](../../runbooks/README.md).
