# Security

This page describes the **DevSecOps controls** for the closed AKS reference: what you can verify directly in Git, and what remains design intent until you rebuild.

How to read this page:

- **In the repo** — you can open a file and verify the claim.
- **Design intent** — the reference aimed for this outcome; a rebuild setting may still be required.

Related reading: [architecture](architecture.md). Key decisions: [ADR-0005](adr/0005-cosign-key-based-signing.md) (cosign), [0003](adr/0003-kyverno-admission.md), [0008](adr/0008-ado-prod-approval-gate.md), [0009](adr/0009-mirror-upstream-images.md).

## Threat posture

**Design intent:** A low-cost **closed DevSecOps reference** that uses production-oriented GitOps and security patterns in one Azure subscription. It is not a multi-tenant SaaS product and not a regulated production estate. The cluster was deleted after Topics 00–13. Today the repository holds proof and reusable configuration, not a live attack surface.

**In the repo:** Pipelines under `pipelines/` become runnable again only after you rebuild ACR and Azure DevOps OIDC (Topics 03–04). There is no live federation after teardown.

**Design intent:** People with Azure admin rights remain trusted operators. The focus is **who may deploy** and **how images enter Git**, not a full zero-trust model against every insider.

## What the closed reference proved (Topics 00–13)

- Terraform foundation, Azure DevOps OIDC, Argo CD, NGINX, cert-manager, and Key Vault CSI
- Kyverno **Enforce** on Boutique: ACR allowlist, deny `:latest`, cosign verify, Pod Security baseline
- Mirror → Trivy CRITICAL → cosign → digest promotion across `boutique-dev` / `stage` / `prod`
- Grafana, in-cluster Loki, and Azure DevOps environment approval before production
- Ordered teardown ([setup/13](guides/setup/13-teardown.md))

## Identity and access

### In the repo

| Control | Where |
|---------|--------|
| Azure DevOps → Azure via **OIDC** (no long-lived pipeline secrets) | `terraform/modules/ado-federation/` · Topic [04](guides/setup/04-ado-oidc.md) |
| ADO pipeline identity can push images to ACR and read Key Vault secrets | `terraform/modules/ado-federation/` · Topic [04](guides/setup/04-ado-oidc.md) |
| GitHub holds desired state; Argo CD pulls from Git | `gitops/` |
| Production promote needs **ADO environment approval** | [ADR-0008](adr/0008-ado-prod-approval-gate.md) · `pipelines/azure-pipelines-promote.yml` |
| Stage / prod Argo apps use **manual sync** | Boutique Application Custom Resources under `gitops/` |

### Design intent

- Operators still run Terraform and hold AKS admin rights for bootstrap. That split is intentional and sits outside the CI role.
- CI can mirror, scan, sign, and commit digests; it does not administer the cluster with `kubectl`.

## Supply chain

### In the repo

| Stage | What it does |
|-------|----------------|
| Mirror | Pull Boutique **v0.10.5** from Google Artifact Registry into ACR ([ADR-0009](adr/0009-mirror-upstream-images.md)) |
| Scan | **Trivy** fails on **CRITICAL** (`--ignore-status fixed` is an accepted reference compromise) |
| Sign | **cosign** key-based sign by digest; `--tlog-upload=false` ([ADR-0005](adr/0005-cosign-key-based-signing.md)) |
| Promote | Digest-only overlay commits; the same digest across environments |

Pipeline files: `pipelines/azure-pipelines.yml`, `pipelines/templates/build-scan-sign.yml`, `pipelines/templates/promote-digest.yml`.

Kyverno policies under `policies/kyverno/cluster/` (synced through GitOps) enforce the ACR allowlist, deny `:latest`, and verify signatures on Boutique workloads. Signature verification **skips** platform namespaces (`kube-system`, `kyverno`, `argocd`, `ingress-nginx`, `cert-manager`, `monitoring`).

### Design intent / limits

| Limit | Where |
|-------|--------|
| Trivy CRITICAL only; images are mirrored, not rebuilt | `pipelines/templates/build-scan-sign.yml` |
| Cosign key passphrase is empty; Key Vault RBAC protects the key | same pipeline · `COSIGN_PASSWORD` |
| Transparency log is off; Kyverno ignores tlog/SCT to match | [ADR-0005](adr/0005-cosign-key-based-signing.md) |

## Admission and runtime

### In the repo

- Kyverno ClusterPolicies for digest, registry, signature, and PSS — `policies/` · Topic [08](guides/setup/08-admission-policies.md)
- The lived path used **Enforce** for Boutique signature verification (not Audit-only for that gate)
- Offline policy tests live under `policies/tests/` (Kyverno CLI)

### Design intent

- Runtime logs go to stdout and Loki. This is not a full SOC product.

## Secrets

### In the repo

- Secrets Store CSI, Key Vault, and Workload Identity — `gitops/platform/secrets-store-csi/` · Topic [07](guides/setup/07-secrets-csi.md)
- Cosign keys live in Key Vault; the public key is also referenced by the Kyverno policy
- Rule: **no raw secrets** in `gitops/` — references only
- Terraform uses gitignored `terraform.tfvars` and backend config

## Network and edge

### In the repo

| Layer | Evidence |
|-------|----------|
| **TLS** | cert-manager DNS-01 + Let's Encrypt · Topic [06](guides/setup/06-ingress-tls.md) |
| **Ingress** | NGINX Ingress · shared load balancer for Boutique and platform hosts |
| **DNS** | Azure DNS zone `biroltilki.art` · `terraform/modules/dns/` |
| **CNI** | Azure CNI on AKS |

### Design intent

- Public API server, system pool size 1, and no availability zones are cost trade-offs in `terraform/modules/aks`
- No WAF or DDoS product on the closed reference path

## What is intentionally not claimed

This repository does **not** claim:

- Production-ready multi-cluster isolation (`prod` is a namespace on the same cluster)
- That Boutique was rebuilt from source (the default path **mirrors** Google images)
- SOC 2, ISO, formal pen-test results, or a public vulnerability disclosure process beyond what Git shows
- A live, watched production edge (the reference was **torn down**)

Scope: [README](../README.md) · rebuild: [setup 00–13](guides/setup/README.md).
