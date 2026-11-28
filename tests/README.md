# Tests — boutique-aks-devsecops

**Authority:** [implementation-plan](../docs/guides/implementation-plan.md), [architecture](../docs/architecture.md)

This directory holds **runnable** validation for the lived Topics 00–13 path.

---

## Quick start

From repo root (macOS/Linux, tools from Topic 00):

```bash
make pre-commit
./tests/terraform/validate.sh
kyverno test policies/tests   # needs kyverno CLI ≈ versions.yaml ci.kyverno_cli

# After live cluster exists — smokes (need kubectl + DNS/TLS)
./tests/integration/promotion-smoke.sh all
# Optional: ./tests/integration/dev-smoke.sh
# Optional: ./tests/integration/rollback-smoke.sh stage
```

Post-apply foundation (Topic 03+) — needs `az` login + Terraform outputs:

```bash
./tests/terraform/foundation-post-apply.sh
```

---

## Layout

| Path | Purpose | Status |
|------|---------|--------|
| `terraform/validate.sh` | `fmt -check` + `validate` | **Runnable** |
| `terraform/foundation-post-apply.sh` | AKS/ACR/KV post-apply smoke | **Runnable** (needs Azure) |
| `integration/dev-smoke.sh` | Dev HTTPS + pods | **Runnable** (needs cluster) |
| `integration/promotion-smoke.sh` | Stage/prod HTTPS | **Runnable** (needs cluster) |
| `integration/rollback-smoke.sh` | Post-revert HTTPS | **Runnable** (needs cluster) |
| `kubernetes/` | kubeconform / schema | **Placeholder** — [kubernetes/README.md](kubernetes/README.md) only |
| `policies/` | wrapper → Kyverno | **Empty** — use `policies/tests/` |
| [policies/tests/](../policies/tests/) | Kyverno CLI unit tests | **Runnable** |

---

## CI/CD (Azure DevOps)

There is **no GitHub Actions** CI for this repo. Gates:

| Trigger | Pipeline | Tests |
|---------|----------|-------|
| Push `main` (paths: pipelines, versions, boutique gitops) | `pipelines/azure-pipelines.yml` | Validate vars + Trivy CRITICAL + cosign |
| Manual / promote | `pipelines/azure-pipelines-promote.yml` | Digest promote (stage/prod) |
| Local hook | `.pre-commit-config.yaml` | trailing whitespace / YAML / secrets |

**Note:** Supply-chain pipeline keeps `pr: none` by design.

**Terraform pin:** Docs require Terraform `>= 1.6`; keep local CLI compatible with `validate.sh`.

---

## Related docs

- Setup validation: [docs/guides/setup/](../docs/guides/setup/README.md)
- Troubleshooting: [docs/runbooks/](../docs/runbooks/README.md)
- Screenshots of green paths: [assets/images/setup/](../assets/images/setup/)
