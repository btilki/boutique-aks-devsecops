# Pipelines

**Supply-chain CI** for the DevSecOps path: mirror → Trivy → cosign → digest pins in Git (Argo CD syncs the cluster).

## CI story

| | |
|--|--|
| CI platform | Azure DevOps |
| Git remote | GitHub (this repo — not Azure Repos) |
| GitHub Actions | **Not used** (no `.github/workflows`) |

ADO checkouts this GitHub repository, mirrors/scans/signs images into ACR (OIDC), and can commit digest pins back to Git for Argo CD.

## Purpose

Mirror Online Boutique, Trivy CRITICAL gate, cosign sign (`--tlog-upload=false`), digest promotion. Pin: [`versions.yaml`](../versions.yaml).

Trivy, cosign, and Kustomize in the supply-chain and promote jobs are pinned release assets. Each download is checked with `sha256sum` against the checksum file published with that release.

## Contents

| File | Role |
|------|------|
| `azure-pipelines.yml` | Main supply-chain pipeline (`main` push; `pr: none`) |
| `azure-pipelines-promote.yml` | Digest promotion pipeline (stage/prod; Topic 12) |
| `templates/variables.yml` | Versions, ACR/KV names, service list |
| `templates/build-scan-sign.yml` | Mirror / scan / sign |
| `templates/promote-digest.yml` | GitOps overlay digest updates |

## Prerequisites

| Pipeline | Needs |
|----------|--------|
| Supply-chain / promote | ADO OIDC (Topic 04), ACR + KV (Topic 03), GitHub↔ADO (Topic 09) |

## Usage

[docs/guides/setup/09-ci-pipeline.md](../docs/guides/setup/09-ci-pipeline.md) · [docs/guides/implementation-plan.md](../docs/guides/implementation-plan.md) · [docs/guides/setup/12-promotion-stage-prod.md](../docs/guides/setup/12-promotion-stage-prod.md)

## Timing

Topic 09: main pipeline (mirror → Trivy → cosign). Topic 12: promote.
