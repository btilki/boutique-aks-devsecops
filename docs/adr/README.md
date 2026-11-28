# Architecture Decision Records

| ADR | Title | Status |
|-----|-------|--------|
| [0001](0001-azure-cloud-provider.md) | Azure as sole cloud provider | Accepted |
| [0002](0002-single-cluster-multi-namespace.md) | Single AKS cluster, three environments | Accepted |
| [0003](0003-kyverno-admission.md) | Kyverno for admission control | Accepted |
| [0004](0004-argocd-gitops.md) | Argo CD GitOps | Accepted |
| [0005](0005-cosign-key-based-signing.md) | Key-based cosign 2.2.x signing | Accepted |
| [0006](0006-kustomize-boutique.md) | Kustomize for Online Boutique | Accepted |
| [0007](0007-no-service-mesh.md) | No service mesh in v1 | Accepted |
| [0008](0008-ado-prod-approval-gate.md) | ADO environment approval for prod | Accepted |
| [0009](0009-mirror-upstream-images.md) | Mirror upstream v0.10.5 images | Accepted |
| [0010](0010-destroy-acr-on-teardown.md) | Destroy ACR on teardown | Accepted |
| [0011](0011-aks-node-vm-sku.md) | AKS node VM SKUs and region | Accepted |
| [0012](0012-loki-in-cluster-logging.md) | In-cluster Loki instead of Log Analytics | Accepted |
| [0013](0013-deferred-optional-controls.md) | Deferred optional controls (no setup topics beyond 13) | Accepted |
| [0014](0014-sbom-cosign-attestations.md) | SPDX SBOM + cosign attestations (key-based) | Accepted |
| [0015](0015-falco-runtime-detection.md) | Falco for runtime detection (Defender opt-in) | Accepted |
| [0016](0016-namespace-kv-hardening.md) | Namespace PSA + quotas; optional KV network ACL | Accepted |
| [0017](0017-optional-zap-dast.md) | Optional ZAP baseline DAST (advisory by default) | Accepted |

## Format

Each ADR: Context → Decision → Consequences.
