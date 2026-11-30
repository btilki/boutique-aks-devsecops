# Terraform

## Purpose

Azure infrastructure as code: remote state bootstrap, environment root for the single AKS platform, and reusable modules.

## Contents

- `bootstrap/` — one-time remote state storage (Topic 01)
- `environments/dev/` — platform root module: VNet, AKS, ACR, Key Vault, DNS (Topics 02–04)
- `modules/` — composable Terraform modules

## Prerequisites

- Azure CLI logged in with subscription access
- Terraform >= 1.6
- Topic 00 complete (repo + tools)

## Usage

See [docs/guides/setup/01-terraform-bootstrap.md](../docs/guides/setup/01-terraform-bootstrap.md) and following topics.

## Locked values

| Variable | Value |
|----------|-------|
| `location` | `germanywestcentral` |
| `system_node_vm_size` | `Standard_D2s_v6` |
| `user_node_vm_size` | `Standard_D4s_v6` |
| `azurerm` | `~> 3.100` (lock **3.117.1** in `bootstrap/` and `environments/dev/` only) |

Leaf modules pin `azurerm ~> 3.100` in `versions.tf`. Do not commit `.terraform.lock.hcl` under `terraform/modules/` — those locks belong on the root stacks.

## Related documentation

- [architecture](../docs/architecture.md)

## Timing

Required across Topics 01–04 (bootstrap, then modules and environment root).

## Docs

Setup authority: [`docs/guides/setup/`](../docs/guides/setup/README.md) (topics 00–13). Phase map: [`implementation-plan`](../docs/guides/implementation-plan.md).
