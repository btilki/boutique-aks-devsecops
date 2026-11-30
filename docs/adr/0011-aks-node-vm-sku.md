# ADR-0011: AKS node VM SKUs and region

## Status

Accepted (amended 2026-07-15 — Dsv6 test fallback)

## Context

The platform runs in EU Central. VM SKUs must be available in the target region for this subscription. Availability was verified with `az vm list-skus` (2026-07-14).

During the Topic 03 apply, subscription Standard DSv5 Family vCPU quota in `germanywestcentral` was 0 (`ErrCode_InsufficientVCPUQuota`), while Standard Dsv6 Family quota was 10. SKUs remain available in-region for both families.

## Decision

| Setting | Value |
|---------|-------|
| Region | `germanywestcentral` |
| System pool | `Standard_D2s_v6` (1 node, fixed) — test default when DSv5 quota is 0 |
| User pool | `Standard_D4s_v6` (1–3 nodes, autoscaler) — test default when DSv5 quota is 0 |
| Preferred (when quota allows) | `Standard_D2s_v5` / `Standard_D4s_v5` per original reference design |

## Consequences

- **Positive:** Dsv6 was available with quota in this subscription and offers an equivalent core/memory class to Dsv5 for reference workloads.
- **Negative:** Cost estimates diverge from the original Dsv5 numbers until DSv5 quota is increased.
- **Operational:** Request a DSv5 quota increase via Azure Portal if you later revert to the original SKUs.

## Validation

```bash
az vm list-usage --location germanywestcentral \
  --query "[?contains(name.value,'Dsv6') || contains(name.value,'DSv5')].{family:name.localizedValue, used:currentValue, limit:limit}" \
  -o table

az vm list-skus --location germanywestcentral --size Standard_D4s_v6 --all -o table
```
