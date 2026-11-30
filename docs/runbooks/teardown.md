# Teardown runbook

Audience: Operator
Setup: Topic 13
Authority: [`../guides/setup/13-teardown.md`](../guides/setup/13-teardown.md) is the source of truth for live steps
Cost: [architecture](../architecture.md) · [ADR-0010](../adr/0010-destroy-acr-on-teardown.md)
Setup index: [`../guides/setup/README.md`](../guides/setup/README.md)

> When to use: you have a live reference cluster and need to stop ongoing cost (after tests or an early abort). The closed reference already completed Topic 13 — there is nothing to tear down today unless you have rebuilt. Authoritative numbered steps: [Topic 13](../guides/setup/13-teardown.md).

## Purpose

Destroy billable Azure platform resources when the reference run is complete or paused long-term. **Never destroy the Terraform state bootstrap while platform resources still exist.**

---

## What gets destroyed

| Resource | Method | Notes |
|----------|--------|-------|
| AKS cluster | `terraform destroy` (dev) | Largest cost item |
| ACR (+ all mirrored images) | Same | **Destroyed** per ADR-0010 |
| Key Vault | Same | Soft-delete 7 days; purge for name reuse |
| Azure DNS zone `biroltilki.art` | Same | Update registrar NS if the zone is removed |
| VNet, NSG | Same | Platform resource group removed |
| Load balancers | Removed with AKS/ingress | Public IPs released |

## Retained by default

| Resource | Why |
|----------|-----|
| Bootstrap storage (TF state) | Faster rebuild (~€1–2/mo) |
| Git repository / Azure DevOps project | Source of truth |
| Domain at registrar | You own `biroltilki.art` |

---

## Pre-teardown checklist

- [ ] Export the cosign **public** key from the repo/Key Vault if it is not already in Git (`policies/kyverno/...`)
- [ ] Optional: `kubectl config` backup
- [ ] Disable or pause Azure DevOps pipelines (avoid failed runs against a dead cluster)
- [ ] Confirm there is no production dependency on this test cluster
- [ ] Run dry-run: `./scripts/operations/teardown.sh --confirm destroy-boutique-platform --dry-run`

---

## Teardown procedure

### 1. Optional — scale down GitOps (cluster still up)

```bash
argocd app delete boutique-prod boutique-stage boutique-dev --cascade 2>/dev/null || true
argocd app delete platform-root apps-root --cascade 2>/dev/null || true
```

Skip if the cluster is already unreachable — Terraform destroy removes the cluster.

### 2. Destroy platform (Terraform)

```bash
cd /path/to/boutique-aks-devsecops
./scripts/operations/teardown.sh --confirm destroy-boutique-platform
```

Manual equivalent:

```bash
cd terraform/environments/dev
terraform init
terraform destroy
```

### 3. Verify Azure cleanup

```bash
az group list --query "[?contains(name, 'boutique')]" -o table
az aks list -o table
az acr list -o table
az network dns zone list -o table
```

Expect **no** platform resource group, AKS, or ACR from this project.

### 4. Key Vault soft-delete purge (if reusing the name)

```bash
az keyvault list-deleted -o table
az keyvault purge --name kv-boutique-dev-gwc   # your KV name
```

### 5. DNS registrar

If the Azure DNS zone was destroyed, remove NS delegation to Azure nameservers at your registrar (or point elsewhere).

### 6. Optional — destroy bootstrap state

Only when fully decommissioning the project:

```bash
./scripts/operations/teardown.sh --confirm destroy-boutique-platform --destroy-bootstrap
```

---

## Post-teardown

| Task | Action |
|------|--------|
| Rebuild platform | Topics 01–12 from the setup guide |
| Restore images | Re-run Topic 09 mirror pipeline (ACR was destroyed) |
| Cost check | `az consumption usage list` after 24–48h |

---

## Partial teardown / stuck destroy

| Symptom | Fix |
|---------|-----|
| RG delete blocked | Empty nested resources; `az resource list -g <rg>` |
| AKS delete timeout | Wait 15–30 min; retry `terraform destroy` |
| KV name reserved | `az keyvault purge` |
| Terraform state lock | Break the lease on the state blob in bootstrap storage |
| Bootstrap destroy fails | Dev state still in the container — destroy dev first |

---

## Emergency stop (cost without full teardown)

Scale the user node pool to 0 (temporary):

```bash
az aks nodepool scale --cluster-name <aks> --resource-group <rg> \
  --name user --node-count 0
```

This is not a substitute for Topic 13 teardown — control plane charges continue.

---

## References

- [operations.md](../operations.md) — incident / day-2 context if teardown follows a failure
- [01-terraform-bootstrap.md](../guides/setup/01-terraform-bootstrap.md) — bootstrap recreation
