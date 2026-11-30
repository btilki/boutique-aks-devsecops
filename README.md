# boutique-aks-devsecops

[![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.6-purple.svg)](https://www.terraform.io/)
[![AKS](https://img.shields.io/badge/AKS-Azure-0078D4.svg)](https://learn.microsoft.com/azure/aks/)
[![Azure DevOps](https://img.shields.io/badge/CI-Azure%20DevOps-0078D4.svg)](https://azure.microsoft.com/products/devops)
[![Argo CD](https://img.shields.io/badge/GitOps-Argo%20CD-EF7B4D.svg)](https://argo-cd.readthedocs.io/)
[![Kyverno](https://img.shields.io/badge/policy-Kyverno-3c356c.svg)](https://kyverno.io/)
[![cosign](https://img.shields.io/badge/sign-cosign-1a1a1a.svg)](https://docs.sigstore.dev/cosign/system_config/installation/)
[![Trivy](https://img.shields.io/badge/scan-Trivy-1904da.svg)](https://trivy.dev/)
[![Maturity](https://img.shields.io/badge/maturity-reference%20(torn%20down)-blue.svg)](docs/architecture.md)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

## What this is

This repository is a **DevSecOps** reference for [Online Boutique](https://github.com/GoogleCloudPlatform/microservices-demo) on Azure AKS. It shows how signed image digests, admission policy, and GitOps promotion work together on a single cluster.

Unsigned images, `:latest` tags, and long-lived CI secrets make it hard to trust what is actually running. If CI also deploys with `kubectl`, you end up with two sources of truth: the pipeline and Git. This project keeps **one** source of truth: Git. Azure DevOps mirrors Boutique into ACR, scans and cosign-signs digests, then commits GitOps overlays. Kyverno allows only the ACR, denies `:latest`, and verifies signatures on Boutique workloads. **Argo CD** applies whatever is recorded in Git. Pipelines do not call `kubectl` or `argocd sync`. Platform engineering is how the system is delivered; **security controls on the path into the cluster** are what the reference is meant to demonstrate.

The stack includes Terraform, Argo CD, Kustomize overlays, Kyverno, Key Vault with the Secrets Store CSI driver, monitoring, and Azure DevOps pipelines. Images are pinned by **digest** (a fixed content hash) rather than floating tags such as `:latest`. Production promotion requires an Azure DevOps environment approval and a manual Argo sync.

Hard rule: **unsigned or floating tags should not reach the cluster.**

This is a **closed reference architecture**. Setup Topics **00–13** were completed end to end, after which the paid Azure resources were deleted. There is no live AKS, ACR, or Key Vault left from that run.

## Where to start

| I want to… | Read |
|------------|------|
| Understand the project in ~10 minutes | This README → [security](docs/security.md) → [Proof](#proof) → [ADR-0005](docs/adr/0005-cosign-key-based-signing.md) |
| Review design and controls | [architecture](docs/architecture.md) · [security](docs/security.md) · [deployment](docs/guides/deployment.md) · [ADRs](docs/adr/) |
| Rebuild or operate | [getting-started](docs/guides/getting-started.md) · [setup 00–13](docs/guides/setup/README.md) · [runbooks](docs/runbooks/) |

Skim covers what and why. Design review covers decisions and limits. Rebuild follows the ordered setup topics.

Pillars and guides: [architecture](docs/architecture.md) · [security](docs/security.md) · [operations](docs/operations.md) · [getting-started](docs/guides/getting-started.md) · [deployment](docs/guides/deployment.md) · [setup/](docs/guides/setup/README.md) · [runbooks/](docs/runbooks/README.md) · [adr/](docs/adr/README.md) · [implementation plan](docs/guides/implementation-plan.md).

## Repo map

![Boutique AKS DevSecOps — Repository Map and Navigation](assets/images/aks-devsecops-repository-map.jpg)

Folders by job: `terraform/` (Azure foundation), `gitops/` (desired state for Argo CD), `policies/` (Kyverno admission), `pipelines/` (Azure DevOps supply chain).

## Security controls at a glance

Lived Topics **00–13** path (verify in the linked files; details: [security](docs/security.md)):

| Control | What it does |
|---------|----------------|
| ADO **OIDC** | No long-lived Azure secrets in the pipeline ([Topic 04](docs/guides/setup/04-ado-oidc.md)) |
| Mirror → **Trivy** → **cosign** | Scan CRITICAL, sign by digest ([Topic 09](docs/guides/setup/09-ci-pipeline.md) · [ADR-0005](docs/adr/0005-cosign-key-based-signing.md)) |
| Kyverno **Enforce** (Boutique) | ACR allowlist, deny `:latest`, verify signatures, PSS (Pod Security Standards) baseline ([Topic 08](docs/guides/setup/08-admission-policies.md)) |
| Key Vault + CSI | Secrets stay out of Git ([Topic 07](docs/guides/setup/07-secrets-csi.md)) |
| Prod gate | ADO environment approval plus manual Argo sync ([ADR-0008](docs/adr/0008-ado-prod-approval-gate.md)) |

## Architecture at a glance

One AKS cluster in `germanywestcentral` hosts three namespaces: `boutique-dev`, `boutique-stage`, and `boutique-prod`. Public HTTPS uses NGINX Ingress with cert-manager (Let's Encrypt DNS-01). Secrets use Key Vault, the Secrets Store CSI driver, and Workload Identity.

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

More detail: [architecture](docs/architecture.md). Main supply-chain decision: [ADR-0005](docs/adr/0005-cosign-key-based-signing.md).

## Proof

These screenshots come from the reference run. The stack was deleted afterward, so they are historical evidence rather than a live demo. More images live under `assets/images/setup/`.

**Supply chain** — Azure DevOps pipeline green (mirror → Trivy → cosign):

![ADO supply-chain pipeline success](assets/images/setup/09-ado-pipeline-supply-chain-success.png)

**GitOps** — Argo CD apps Healthy:

![Argo CD applications healthy](assets/images/setup/05-argocd-applications-healthy.png)

**Storefront** — `https://dev-boutique.biroltilki.art` over HTTPS (when the reference was live):

![Boutique dev homepage](assets/images/setup/10-dev-boutique-homepage.png)

## Scope and limits

This is a single Azure subscription and single region reference. It is not multi-cluster high availability, and it is not a service that stays online. Production shares the same cluster as `dev` and `stage` (namespaces only).

While the reference was active, cost was roughly €150–250 per month. Teardown destroys ACR ([ADR-0010](docs/adr/0010-destroy-acr-on-teardown.md)), so a rebuild must re-mirror images.

To build again, follow [setup 00–13](docs/guides/setup/README.md).

## Tech stack

| Area | Tools used in this repo |
|------|-------------------------|
| Cloud | Azure `germanywestcentral` · Terraform ≥ 1.6 · AKS |
| Delivery / GitOps | Argo CD · Kustomize · Azure DevOps · ACR |
| DevSecOps / policy | Trivy · cosign · Kyverno · Secrets Store CSI · Key Vault |
| Edge | NGINX Ingress · cert-manager · Let's Encrypt DNS-01 |
| Monitoring | Prometheus · Loki · Grafana · Alertmanager |

Security notes: [security](docs/security.md). Day-2 operations and runbooks: [operations](docs/operations.md).

## Quick clone

```bash
git clone https://github.com/btilki/boutique-aks-devsecops.git
cd boutique-aks-devsecops
```

Do not provision Azure from this README. Rebuild through [`docs/guides/setup/`](docs/guides/setup/README.md) and tear down with [`docs/runbooks/teardown.md`](docs/runbooks/teardown.md).

## License · Related

- Security: [`docs/security.md`](docs/security.md)
- License: [`LICENSE`](LICENSE) (Apache 2.0)
- Upstream app: [Google Online Boutique](https://github.com/GoogleCloudPlatform/microservices-demo)

| Repository | Link |
|------------|------|
| boutique-eks-gitops | https://github.com/btilki/boutique-eks-gitops |
| boutique-gke-sre | https://github.com/btilki/boutique-gke-sre |
