# Module: identities

## Purpose

Managed identities and Workload Identity wiring.

## Inputs

Documented in `variables.tf` (Topics 02–04). See `terraform.tfvars.example` in environment root.

## Outputs

Documented in `outputs.tf`. Consumed by environment root, GitOps docs, or ADO setup.

## Dependencies

See [docs/guides/implementation-plan.md](../../../docs/guides/implementation-plan.md) for phase ordering.

## Usage

```hcl
module "identities" {
  source = "../../modules/identities"
  # ...
}
```

See matching [docs/guides/setup/](../../../docs/guides/setup/) topic.

## Timing

Required — populated in Topics 02–04.

## Docs

Setup authority: [`docs/guides/setup/`](../../../docs/guides/setup/README.md) (topics 00–13). Phase map: [`implementation-plan`](../../../docs/guides/implementation-plan.md).
