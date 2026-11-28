# Implementation plan (slim)

Optional background: **how the build was sequenced**. This is not a rebuild guide.

| Need | Go here |
|------|---------|
| Why a choice was made | [ADRs](../adr/README.md) |
| What the system is | [architecture](../architecture.md) · [security](../security.md) |
| How to rebuild | [setup 00–13](setup/README.md) |
| How to promote | [deployment](deployment.md) |

## Goal

Ship a **closed DevSecOps reference** for Online Boutique on one AKS cluster where:

- **Git** holds desired state; Argo CD reconciles ([ADR-0004](../adr/0004-argocd-gitops.md)).
- ADO mirrors, scans, and signs images, then commits **digests**—it does not talk to the cluster API for deploy.
- Kyverno **Enforce** blocks unsigned / non-ACR / `:latest` Boutique images at admission ([ADR-0003](../adr/0003-kyverno-admission.md)).
- People promote digests `dev → stage → prod`; prod needs **ADO environment approval** plus manual Argo sync ([ADR-0008](../adr/0008-ado-prod-approval-gate.md)).
- After proof, **teardown** stops Azure cost ([setup 13](setup/13-teardown.md)).

## Done means

For the closed reference run, “done” meant:

1. Foundation up (remote state, VNet, AKS, ACR, Key Vault, DNS, OIDC).
2. Argo CD syncs platform tools, then Boutique apps by digest.
3. Digest → promote → prod approval + manual sync works.
4. Ordered teardown leaves no orphan billable stack (ACR destroyed).

Proof screenshots: [README — Proof](../../README.md#proof).

## Phase map → setup topics

Build order used for the reference. Use setup topics for CLI steps—not this page.

| Phase | What it delivered | Setup topics | Key ADRs |
|------:|-------------------|--------------|----------|
| 0 | Tools, subscription, DNS plan | [00](setup/00-prerequisites.md) | [0001](../adr/0001-azure-cloud-provider.md) |
| 1 | Remote Terraform state | [01](setup/01-terraform-bootstrap.md) | — |
| 2 | VNet, DNS foundation | [02](setup/02-azure-foundation.md) | — |
| 3 | AKS, ACR, Key Vault | [03](setup/03-cluster-resources.md) | [0011](../adr/0011-aks-node-vm-sku.md) · [0010](../adr/0010-destroy-acr-on-teardown.md) |
| 4 | ADO OIDC federation | [04](setup/04-ado-oidc.md) | — |
| 5 | Argo CD app-of-apps | [05](setup/05-gitops-bootstrap.md) | [0004](../adr/0004-argocd-gitops.md) |
| 6 | Ingress + TLS | [06](setup/06-ingress-tls.md) | — |
| 7 | Secrets Store CSI | [07](setup/07-secrets-csi.md) | — |
| 8 | Kyverno admission | [08](setup/08-admission-policies.md) | [0003](../adr/0003-kyverno-admission.md) |
| 9 | Mirror / scan / sign CI | [09](setup/09-ci-pipeline.md) | [0005](../adr/0005-cosign-key-based-signing.md) · [0009](../adr/0009-mirror-upstream-images.md) |
| 10 | Boutique on dev | [10](setup/10-boutique-dev.md) | [0006](../adr/0006-kustomize-boutique.md) |
| 11 | Observability | [11](setup/11-observability.md) | [0012](../adr/0012-loki-in-cluster-logging.md) |
| 12 | Promote stage/prod | [12](setup/12-promotion-stage-prod.md) | [0008](../adr/0008-ado-prod-approval-gate.md) |
| 13 | Teardown | [13](setup/13-teardown.md) | [0010](../adr/0010-destroy-acr-on-teardown.md) |

Phases **0–13** were executed for the closed reference. Optional hardening (PR CI, NetworkPolicy enforcement, SBOM attest, Falco, KV ACL, DAST) may still appear as YAML or ADRs in Git ([ADR-0013](../adr/0013-deferred-optional-controls.md) and later). There are **no** setup Topics beyond **13**; do not claim those optional files as lived Topics 00–13 proof.

## Milestones (historical)

| Milestone | After phase | Signal |
|-----------|-------------|--------|
| Cluster reachable | 3 | Nodes Ready |
| Platform complete | 8 | Argo + CSI + Kyverno in place |
| Production path proven | 12 | Digest promote + ADO prod approval |
| Clean teardown | 13 | Destroy ordered; billables gone |

## Scope reminder

**In:** one subscription, one region, one cluster, three namespaces, digest GitOps, short paid window then teardown.

**Out:** multi-cluster HA, 24×7 ops, live demo today, claiming optional YAML as closed-reference proof.

More: [architecture — out of scope](../architecture.md#out-of-scope) · [security — not claimed](../security.md#what-is-intentionally-not-claimed).

## How to read this repo

1. Skim [README](../../README.md) → [architecture](../architecture.md) → [security](../security.md).
2. Open ADRs for decisions you care about.
3. Rebuild with [setup](setup/README.md); promote with [deployment](deployment.md).
4. Use this page only if you want the **phase story** behind that order.
