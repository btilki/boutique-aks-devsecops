# Terraform bootstrap

## Purpose

Provision Azure Storage for Terraform remote state (container + optional locking).

## Prerequisites

- Azure subscription owner/contributor
- [docs/guides/setup/01-terraform-bootstrap.md](../../docs/guides/setup/01-terraform-bootstrap.md)

## Usage

```bash
cd terraform/bootstrap
cp terraform.tfvars.example terraform.tfvars   # set unique storage_account_name
terraform init -input=false
terraform plan -input=false -out=tfplan
terraform apply -input=false tfplan
terraform output
```

Then initialize the dev backend: `cd ../environments/dev && terraform init -input=false`

Full steps: [docs/guides/setup/01-terraform-bootstrap.md](../../docs/guides/setup/01-terraform-bootstrap.md)

## Timing

SETUP_REQUIRED — Phase 1.

## Docs

Setup authority: [`docs/guides/setup/`](../../docs/guides/setup/README.md) (topics 00–13). Phase map: [`implementation-plan`](../../docs/guides/implementation-plan.md).
