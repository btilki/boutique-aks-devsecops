# GitOps

## Purpose

Declarative Kubernetes state managed by Argo CD: platform services and Online Boutique overlays. All manifests sync from **GitHub** (`https://github.com/btilki/boutique-aks-devsecops`).

## Contents

| Path | Purpose |
|------|---------|
| `bootstrap/` | Argo CD install, root app-of-apps |
| `projects/` | Argo CD AppProjects |
| `platform/` | Ingress, cert-manager, Kyverno, CSI, monitoring |
| `apps/boutique/` | Kustomize base + dev/stage/prod overlays |

## Prerequisites

- AKS cluster reachable
- Argo CD installed (Topic 05)
- GitHub repository pushed (Topic 00 Step 4); `repoURL` placeholders patched (Topic 05 Step 5.6)

## Usage

[docs/guides/setup/05-gitops-bootstrap.md](../docs/guides/setup/05-gitops-bootstrap.md)

## Related documentation

- [docs/architecture.md](../docs/architecture.md)

## Timing

Required for Topic 05 (`bootstrap/`, `projects/`); platform and app workloads follow in later topics.

## Docs

Setup authority: [`docs/guides/setup/`](../docs/guides/setup/README.md) (topics 00–13). Phase map: [`implementation-plan`](../docs/guides/implementation-plan.md).
