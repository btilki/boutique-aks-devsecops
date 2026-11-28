# ADR-0013: Deferred optional controls (no setup topics beyond 13)

## Status

Accepted

## Context

Setup Topics 00–13 were lived and the Azure test torn down. The repo remains a closed reference platform. Fuller DevSecOps controls (PR CI, NetworkPolicies, IaC scan, SBOM/attestations, runtime security, namespace/KV hardening, optional DAST) were deferred.

Rebuilding Azure solely to author those features is costly and unnecessary for documentation and file layout. Numbered setup guides for those controls were removed; rebuild authority stays Topics **00–13**.

## Decision

1. Keep optional pipelines, policies, and GitOps/TF stubs **in Git** without requiring `terraform apply` or a live cluster.
2. Do **not** restore setup Topics 14–20 under `docs/guides/setup/`. Enable optional controls after a rebuild using ADRs 0014–0017 and in-tree YAML READMEs.
3. **Honesty** — “files present” is not the same as “lived on AKS” in Topics 00–13.

## Consequences

- **Positive:** Continuous repo improvement without burn rate; clear closed-reference setup path (00–13).
- **Negative:** Readers must not treat optional YAML as demonstrated proof.
- **Follow-up:** Optional enablement stays labeled in ADRs and component READMEs—not as numbered setup topics.
