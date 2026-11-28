# Module: acr

## Purpose

Azure Container Registry for signed Boutique images.

## Inputs

Documented in `variables.tf` (Phase 2–4). See `terraform.tfvars.example` in environment root.

## Outputs

Documented in `outputs.tf`. Consumed by environment root, GitOps docs, or ADO setup.

## Dependencies

See [docs/guides/implementation-plan.md](../../../docs/guides/implementation-plan.md) for phase ordering.

## Usage

```hcl
module "acr" {
  source = "../../modules/acr"
  # ...
}
```

See matching [docs/guides/setup/](../../../docs/guides/setup/) topic.

## Timing

SETUP_REQUIRED — populated in Phases 2–4.

## Docs

Setup authority: [`docs/guides/setup/`](../../../docs/guides/setup/README.md) (topics 00–13). Phase map: [`implementation-plan`](../../../docs/guides/implementation-plan.md).
