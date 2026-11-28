# Security

**DevSecOps controls for this closed AKS reference** — what you can verify in Git versus what is design intent only.

How to read this page:

- **In the repo** — you can open a file and verify it.
- **Design intent** — aimed for this; may need a rebuild setting or an optional enable flag.

Related: [architecture](architecture.md). Decisions: [ADR-0005](adr/0005-cosign-key-based-signing.md) (cosign), [0003](adr/0003-kyverno-admission.md), [0008](adr/0008-ado-prod-approval-gate.md), [0009](adr/0009-mirror-upstream-images.md).

## Threat posture

**Design intent:** A low-cost **closed DevSecOps reference** using production-oriented GitOps and security patterns in one Azure subscription. Not a multi-tenant SaaS. Not a regulated production estate. The cluster was deleted after Topics 00–13. Today the repo is proof and reusable config—not a live target.

**In the repo:** Pipelines under `pipelines/` stay runnable only after you rebuild ACR and ADO OIDC (Topics 03–04). There is no live federation after teardown.

**Design intent:** People with Azure admin rights are still trusted. The focus is **who may deploy** and **how images get into Git**—not a full zero-trust insider model.

## What the closed reference proved (Topics 00–13)

- Terraform foundation, ADO OIDC, Argo CD, NGINX, cert-manager, Key Vault CSI
- Kyverno **Enforce** on Boutique: ACR allowlist, deny `:latest`, cosign verify, Pod Security baseline
- Mirror → Trivy CRITICAL → cosign → digest promotion across `boutique-dev` / `stage` / `prod`
- Grafana; in-cluster Loki; ADO environment approval before prod
- Ordered teardown ([setup/13](guides/setup/13-teardown.md))

**Present in Git ≠ lived proof.** Some YAML for NetworkPolicies, Falco, SBOM attest, and DAST may still sit under `gitops/`, `policies/`, or `pipelines/`. Those paths were **not** required for the closed Topics 00–13 claim set. Do not treat them as demonstrated unless you rebuild and apply them on purpose.

## Identity and access

### In the repo

| Control | Where |
|---------|--------|
| ADO → Azure via **OIDC** (no long-lived pipeline secrets) | `terraform/modules/ado-federation/` · Topic [04](guides/setup/04-ado-oidc.md) |
| Pipeline UAMI scoped for ACR push + Key Vault secret read | Terraform identities module |
| GitHub holds desired state; Argo CD pulls Git | `gitops/` |
| Prod promote needs **ADO environment approval** | [ADR-0008](adr/0008-ado-prod-approval-gate.md) · `pipelines/azure-pipelines-promote.yml` |
| Stage / prod Argo apps: **manual sync** | Boutique Application CRs under `gitops/` |

### Design intent

- Operators still run Terraform and hold AKS admin for bootstrap. That is on purpose and outside the CI role.
- CI can mirror, scan, sign, and commit digests; it does not administer the cluster via `kubectl`.

## Supply chain

### In the repo

| Stage | What it does |
|-------|----------------|
| Mirror | Pull Boutique **v0.10.5** from Google Artifact Registry into ACR ([ADR-0009](adr/0009-mirror-upstream-images.md)) |
| Scan | **Trivy** fails on **CRITICAL** (`--ignore-status fixed` is a reference compromise) |
| Sign | **cosign** key-based sign by digest; `--tlog-upload=false` ([ADR-0005](adr/0005-cosign-key-based-signing.md)) |
| Promote | Digest-only overlay commits; same digest across envs |

Pipeline files: `pipelines/azure-pipelines.yml`, `pipelines/templates/build-scan-sign.yml`, `pipelines/templates/promote-digest.yml`.

Kyverno policies under `policies/kyverno/cluster/` (synced via GitOps) enforce ACR allowlist, deny `:latest`, and verify signatures on Boutique workloads. Signature verification **skips** platform namespaces (`kube-system`, `kyverno`, `argocd`, `ingress-nginx`, `cert-manager`, `monitoring`).

### Design intent / limits

| Limit | Where |
|-------|--------|
| Trivy CRITICAL only; mirrored images, not rebuilt | `pipelines/templates/build-scan-sign.yml` |
| Cosign key passphrase empty; Key Vault RBAC protects the key | same pipeline · `COSIGN_PASSWORD` |
| Transparency log off; Kyverno ignores tlog/SCT to match | [ADR-0005](adr/0005-cosign-key-based-signing.md) |
| SBOM + cosign attest toggle default **off** | `enableSbomAttest` · [ADR-0014](adr/0014-sbom-cosign-attestations.md) |

## Admission and runtime

### In the repo

- Kyverno ClusterPolicies for digest/registry/signature/PSS — `policies/` · Topic [08](guides/setup/08-admission-policies.md)
- Lived path used **Enforce** for Boutique signature verify (not Audit-only for that gate)
- Offline policy tests — `tests/` (Kyverno CLI via local / PR helpers)

### Design intent

- Falco values / apps may exist but Falco is **not** on the default sync path for the closed reference ([ADR-0015](adr/0015-falco-runtime-detection.md)).
- NetworkPolicy manifests may exist under Boutique base; enforcement needs `aks_network_policy` set in Terraform—not claimed for Topics 00–13.
- Runtime signals aim at stdout / Loki—not a full SOC product.

## Secrets

### In the repo

- Secrets Store CSI + Key Vault + Workload Identity — `gitops/platform/secrets-store-csi/` · Topic [07](guides/setup/07-secrets-csi.md)
- Cosign keys in Key Vault; public key also referenced by Kyverno policy
- Rule: **no raw secrets** in `gitops/`—references only
- Terraform uses gitignored `terraform.tfvars` / backend config

### Design intent

- Optional KV network ACL / namespace hardening packages may exist in Git ([ADR-0016](adr/0016-namespace-kv-hardening.md)); not part of the closed 00–13 claim set.

## Network and edge

### In the repo

| Layer | Evidence |
|-------|----------|
| **TLS** | cert-manager DNS-01 + Let's Encrypt · Topic [06](guides/setup/06-ingress-tls.md) |
| **Ingress** | NGINX Ingress · shared LB for boutique + platform hosts |
| **DNS** | Azure DNS zone `biroltilki.art` · `terraform/modules/dns/` |
| **CNI** | Azure CNI on AKS |

### Design intent

- Public API server, system pool size 1, no availability zones — cost trade-off in `terraform/modules/aks`
- No WAF / DDoS product in the closed reference path

## What is intentionally not claimed

This repo does **not** claim:

- Production-ready multi-cluster isolation (`prod` is a namespace on the same cluster)
- That Falco, NetworkPolicy enforcement, SBOM attestations, or DAST blocked deploys in the lived run
- That Boutique was rebuilt from source (default path **mirrors** Google images)
- SOC 2, ISO, formal pen-test results, or a public vulnerability disclosure process beyond what Git shows
- A live, watched production edge (the reference was **torn down**)

Scope: [README](../README.md) · rebuild: [setup 00–13](guides/setup/README.md).
