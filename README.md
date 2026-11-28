# boutique-aks-devsecops

[![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.6-purple.svg)](https://www.terraform.io/)
[![AKS](https://img.shields.io/badge/AKS-Azure-0078D4.svg)](https://learn.microsoft.com/azure/aks/)
[![Azure DevOps](https://img.shields.io/badge/CI-Azure%20DevOps-0078D4.svg)](https://azure.microsoft.com/products/devops)
[![Argo CD](https://img.shields.io/badge/GitOps-Argo%20CD-EF7B4D.svg)](https://argo-cd.readthedocs.io/)
[![Maturity](https://img.shields.io/badge/maturity-reference%20(torn%20down)-blue.svg)](docs/architecture.md)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

## What this is

This repo is a platform engineering reference implementation for [Online Boutique](https://github.com/GoogleCloudPlatform/microservices-demo) on Azure AKS. It includes Terraform, Argo CD, Kustomize overlays, Kyverno policy, monitoring, and Azure DevOps pipelines.

Images are pinned by **digest** (a fixed content hash), not by floating tags like `:latest`. ADO mirrors Boutique into ACR, scans, cosign-signs digests, and updates GitOps overlays. **Argo CD** applies what is in Git. Pipelines do not call `kubectl` or `argocd sync`.

Hard rule: **unsigned or floating tags should not reach the cluster.**

This is a **closed reference architecture**: Setup Topics **00–13** ran end to end, then paid Azure resources were deleted. There is no live AKS, ACR, or Key Vault from that run.

## Problem it solves

If CI deploys with moving tags, or runs `kubectl` itself, you get two sources of truth: the pipeline and Git. It is hard to answer “what is running?” and hard to review a release.

This project keeps **one** source of truth: Git. CI mirrors, scans, and signs images, then commits digests. Kyverno enforces ACR allowlist, denies `:latest`, and verifies signatures on Boutique workloads. Argo CD syncs the cluster from Git. Prod promotion needs an ADO environment approval plus a manual Argo sync.

## Architecture at a glance

One AKS cluster in `germanywestcentral`. Three namespaces: `boutique-dev`, `boutique-stage`, and `boutique-prod`. Public HTTPS uses NGINX Ingress and cert-manager (Let's Encrypt DNS-01). Secrets use Key Vault + CSI + Workload Identity.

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

Promotion: same signed digest `dev → stage → prod`. Stage and prod need a manual Argo sync; prod also needs an ADO environment approval.

More detail: [architecture](docs/architecture.md). Main supply-chain decision: [ADR-0005](docs/adr/0005-cosign-key-based-signing.md).

## Proof

Screenshots from the reference run. The stack was deleted after that—these are history, not a live demo. More images: `assets/images/setup/`.

**Argo CD** — apps Healthy (Falco stays opt-in):

![Argo CD applications healthy](assets/images/setup/05-argocd-applications-healthy.png)

**Azure DevOps** — supply-chain pipeline green (mirror → Trivy → cosign):

![ADO supply-chain pipeline success](assets/images/setup/09-ado-pipeline-supply-chain-success.png)

**Storefront** — `https://dev-boutique.biroltilki.art` over HTTPS (when live):

![Boutique dev homepage](assets/images/setup/10-dev-boutique-homepage.png)

## Tech stack

| Area | Tools used in this repo |
|------|-------------------------|
| Cloud | Azure `germanywestcentral` · Terraform ≥ 1.6 · AKS |
| Delivery | Argo CD · Kustomize · Azure DevOps · ACR · Trivy · cosign |
| Policy / secrets | Kyverno · Secrets Store CSI · Key Vault |
| Edge | NGINX Ingress · cert-manager · Let's Encrypt DNS-01 |
| Monitoring | Prometheus · Loki · Grafana · Alertmanager |

Security notes: [security](docs/security.md). Day-2 ops and runbooks: [operations](docs/operations.md).

## Repo map

![Boutique AKS DevSecOps — Repository Map and Navigation](assets/images/aks-devsecops-repository-map.jpg)

Folders by job: `terraform/` (Azure foundation), `gitops/` (desired state for Argo CD), `policies/` (Kyverno), `pipelines/` (ADO YAML).

## Quick start

Short overview: [Getting started](docs/guides/getting-started.md).
Step-by-step rebuild: [Setup topics 00–13](docs/guides/setup/README.md).
Build sequence (optional): [Implementation plan](docs/guides/implementation-plan.md).
Promote and tear down: [Deployment](docs/guides/deployment.md).

## Documentation map

| Topic | Entry |
|-------|--------|
| Architecture | [`docs/architecture.md`](docs/architecture.md) |
| Security | [`docs/security.md`](docs/security.md) |
| Operations | [`docs/operations.md`](docs/operations.md) |
| Decisions | [`docs/adr/`](docs/adr/README.md) |
| Guides | [`getting-started`](docs/guides/getting-started.md) · [`deployment`](docs/guides/deployment.md) |
| Implementation plan | [`docs/guides/implementation-plan.md`](docs/guides/implementation-plan.md) |
| Setup (00–13) | [`docs/guides/setup/`](docs/guides/setup/README.md) |
| Runbooks | [`docs/runbooks/`](docs/runbooks/README.md) |

## Scope and limits

This is a single Azure subscription and single region reference—not multi-cluster high availability, and not a service that stays online. Prod shares the same cluster as `dev` and `stage` (namespaces only).

While active, cost was roughly €150–250/month. Teardown destroys ACR ([ADR-0010](docs/adr/0010-destroy-acr-on-teardown.md)), so a rebuild must re-mirror.

Optional YAML (NetworkPolicy, Falco, SBOM attest, DAST, and similar) may still exist under `gitops/`, `policies/`, or `pipelines/`. It is **not** claimed as lived Topics 00–13 proof—see [security](docs/security.md#what-is-intentionally-not-claimed).

To build again, follow [setup 00–13](docs/guides/setup/README.md).

## License

Apache 2.0 — see [`LICENSE`](LICENSE). Upstream app: [Google Online Boutique](https://github.com/GoogleCloudPlatform/microservices-demo).
