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
| `azure-pipelines-pr.yml` | Optional PR validation pipeline |
| `azure-pipelines-dast.yml` | Optional ZAP baseline DAST (manual) — [ADR-0017](../docs/adr/0017-optional-zap-dast.md) |
| `templates/variables.yml` | Versions, ACR/KV names, service list |
| `templates/dast-variables.yml` | ZAP image + target defaults |
| `templates/dast-zap.yml` | ZAP baseline job |
| `templates/pr-variables.yml` | PR pipeline tool pins (Terraform / Checkov / Kyverno CLI / Python) |
| `templates/pr-validate.yml` | PR validation jobs |
| `templates/build-scan-sign.yml` | Mirror / scan / sign; SPDX attest when `enableSbomAttest=true` ([ADR-0014](../docs/adr/0014-sbom-cosign-attestations.md); default off) |
| `templates/promote-digest.yml` | GitOps overlay digest updates |

## Prerequisites

| Pipeline | Needs |
|----------|--------|
| Supply-chain / promote | ADO OIDC (Topic 04), ACR + KV (Topic 03), GitHub↔ADO (Topic 09) |
| PR validate | GitHub↔ADO only — **no** OIDC/ACR (optional) |
| DAST (ZAP) | Live HTTPS Boutique URL; Docker on agent ([ADR-0017](../docs/adr/0017-optional-zap-dast.md)) — **no** OIDC |

## Usage

[docs/guides/setup/09-ci-pipeline.md](../docs/guides/setup/09-ci-pipeline.md) · [docs/guides/implementation-plan.md](../docs/guides/implementation-plan.md) · [docs/guides/setup/12-promotion-stage-prod.md](../docs/guides/setup/12-promotion-stage-prod.md) · [docs/adr/0017-optional-zap-dast.md](../docs/adr/0017-optional-zap-dast.md)

Local equivalent of PR gates: `make pr-validate` or `./tests/ci/pr-validate.sh`. Checkov only: `make checkov`. Local DAST (live URL): `./tests/ci/dast-zap.sh`.

## Timing

Topic 09: main pipeline (mirror → Trivy → cosign; `enableSbomAttest` default off). Topic 12: promote. Optional after rebuild: PR + Checkov YAML, SBOM attest (`enableSbomAttest=true`, ADR-0014), ZAP DAST (ADR-0017).
