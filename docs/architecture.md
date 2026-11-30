# Architecture

## Context and goals

This repository is a **DevSecOps** reference for [Online Boutique](https://github.com/GoogleCloudPlatform/microservices-demo) **v0.10.5** on Azure AKS. It shows how signed digests, admission policy, and GitOps work together on one cluster.

Images are pinned by **digest** (`sha256:…`) rather than floating tags such as `:latest`. Azure DevOps mirrors Boutique into ACR, scans and cosign-signs those digests, then updates the GitOps overlays. **Argo CD** applies what is recorded in Git. Pipelines do not call `kubectl` or `argocd sync`.

Hard rule: **unsigned or floating tags should not reach the cluster.** Kyverno enforces that rule for Boutique workloads.

Security boundaries for identity, supply chain, admission, and secrets are documented in [security](security.md).

This is a **closed reference architecture**. Setup Topics **00–13** ran end to end, after which the paid Azure resources were destroyed. There is no live AKS, ACR, or Key Vault left from that run. What remains in Git is the design and the reusable configuration.

## System overview

Three parts work together:

| Part | In the repo | Job |
|------|-------------|-----|
| Foundation | `terraform/` | Remote state, VNet, AKS, ACR, Key Vault, Azure DNS, ADO OIDC |
| Control | `gitops/` | Argo CD install, platform charts, Boutique overlays |
| Policy / CI | `policies/` · `pipelines/` | Kyverno ClusterPolicies; ADO mirror → scan → sign → promote |

`boutique-dev`, `boutique-stage`, and `boutique-prod` are **namespaces on one cluster** ([ADR-0002](adr/0002-single-cluster-multi-namespace.md)). Public HTTPS uses NGINX Ingress and cert-manager with Let's Encrypt DNS-01.

| Env | Namespace | Hostname | Argo sync | Prod gate |
|-----|-----------|----------|-----------|-----------|
| dev | `boutique-dev` | `dev-boutique.biroltilki.art` | Automatic | — |
| stage | `boutique-stage` | `stage-boutique.biroltilki.art` | Manual | — |
| prod | `boutique-prod` | `boutique.biroltilki.art` | Manual | ADO environment approval ([ADR-0008](adr/0008-ado-prod-approval-gate.md)) |

Platform hostnames after a rebuild: `argocd-boutique.biroltilki.art`, `grafana-boutique.biroltilki.art`.

### Component diagram

```mermaid
graph TB
  subgraph External
    GIT[GitHub]
    ADO[Azure DevOps]
    GAR[Google Artifact Registry]
    LE[Let's Encrypt]
  end

  subgraph Azure["Azure germanywestcentral"]
    TF[(TF state)]
    ACR[(ACR)]
    KV[(Key Vault)]
    DNS[Azure DNS]

    subgraph AKS["AKS — Workload Identity"]
      ARGO[Argo CD]
      KY[Kyverno]
      NGX[NGINX Ingress]
      CM[cert-manager]
      CSI[Secrets Store CSI]
      PROM[Prometheus]
      LOKI[Loki]
      GRAF[Grafana]

      subgraph apps["boutique-dev / stage / prod"]
        FE[frontend]
        SVC[catalog cart checkout …]
      end
    end
  end

  ADO -->|OIDC mirror scan sign| ACR
  ADO -->|digest commit| GIT
  ARGO -->|git pull| GIT
  LE --> DNS
  NGX --> FE
  KY --> apps
  CSI --> KV
  apps --> ACR
```

### Supply-chain flow

```mermaid
flowchart LR
  ADO[Azure DevOps] -->|OIDC mirror scan sign| ACR[ACR]
  ADO -->|digest commit| Git[(GitHub)]
  Git -->|pull| Argo[Argo CD]
  Argo --> Dev[boutique-dev]
  Argo --> Stage[boutique-stage]
  Argo --> Prod[boutique-prod]
  Users((Users)) -->|HTTPS NGINX + cert-manager| Dev & Stage & Prod
```

Promotion moves the same signed digest from `dev → stage → prod`. Stage and prod need a manual Argo sync; prod also needs an Azure DevOps environment approval.

## Layers and repo paths

| Layer | Components | Path |
|-------|------------|------|
| Infrastructure | VNet, AKS, ACR, KV, DNS, OIDC | `terraform/` |
| Platform | Argo CD, NGINX, cert-manager, CSI, Kyverno, monitoring | `gitops/bootstrap/` · `gitops/platform/` |
| Applications | Online Boutique overlays | `gitops/apps/boutique/` |
| Policy | Kyverno cluster policies | `policies/` |
| CI | Mirror / scan / sign / promote | `pipelines/` |

Node pools are locked to system `Standard_D2s_v6` and user `Standard_D4s_v6` (autoscaler 1–3) — see [ADR-0011](adr/0011-aks-node-vm-sku.md).

Logging stays in-cluster with Loki ([ADR-0012](adr/0012-loki-in-cluster-logging.md)). Log Analytics stays off on the default reference path.

## Component → setup

| Component | Repo path | Setup topic |
|-----------|-----------|-------------|
| Remote state | `terraform/bootstrap/` | [01](guides/setup/01-terraform-bootstrap.md) |
| VNet, DNS | `terraform/modules/networking/`, `dns/` | [02](guides/setup/02-azure-foundation.md) |
| AKS, ACR, KV | `terraform/modules/aks/`, `acr/`, `key-vault/` | [03](guides/setup/03-cluster-resources.md) |
| ADO OIDC | `terraform/modules/ado-federation/` | [04](guides/setup/04-ado-oidc.md) |
| Argo CD | `gitops/bootstrap/` | [05](guides/setup/05-gitops-bootstrap.md) |
| Ingress + TLS | `gitops/platform/ingress-nginx/`, `cert-manager/` | [06](guides/setup/06-ingress-tls.md) |
| CSI | `gitops/platform/secrets-store-csi/` | [07](guides/setup/07-secrets-csi.md) |
| Kyverno | `gitops/platform/kyverno/`, `policies/` | [08](guides/setup/08-admission-policies.md) |
| CI | `pipelines/` | [09](guides/setup/09-ci-pipeline.md) |
| Boutique | `gitops/apps/boutique/` | [10](guides/setup/10-boutique-dev.md) · [12](guides/setup/12-promotion-stage-prod.md) |
| Monitoring | `gitops/platform/monitoring/` | [11](guides/setup/11-observability.md) |
| Teardown | `scripts/operations/teardown.sh` | [13](guides/setup/13-teardown.md) |

## Tradeoffs

| Decision | Chosen | Cost of choice |
|----------|--------|----------------|
| Single cluster | Three namespaces | Shared blast radius |
| Kyverno only | Admission in-cluster | No Azure Policy duplicate |
| Key-based cosign | `--tlog-upload=false` | Key rotation duty ([ADR-0005](adr/0005-cosign-key-based-signing.md)) |
| Mirror upstream | Pin v0.10.5 | Not a build-from-source demo ([ADR-0009](adr/0009-mirror-upstream-images.md)) |
| Destroy ACR on teardown | Clean cost stop | Re-mirror on rebuild ([ADR-0010](adr/0010-destroy-acr-on-teardown.md)) |
| No service mesh | Simpler ops | No mTLS mesh ([ADR-0007](adr/0007-no-service-mesh.md)) |

While the reference was active, cost was roughly €150–250 per month.

## Out of scope

- Multi-region HA or separate production clusters
- GitHub Actions (GitHub is VCS only; CI is Azure DevOps)
- A live demo today (the reference was torn down)

More: [security](security.md) · [operations](operations.md) · [ADRs](adr/README.md). Rebuild: [setup 00–13](guides/setup/README.md).
