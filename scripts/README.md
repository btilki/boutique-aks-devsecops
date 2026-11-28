# Scripts

## Purpose

Guarded operational helpers. **Do not** replace documented setup steps in `docs/guides/setup/`.

## Contents

| Script | Phase |
|--------|-------|
| `bootstrap-tf-backend.sh` | 1 |
| `verify-oidc-trust.sh` | 4 |
| `register-ado-sc-federation.sh` | 4 |
| `operations/teardown.sh` | 13 |

## Usage

Each script documents required flags (e.g. teardown `--confirm`) in matching setup/runbook topics.

## Timing

SETUP_REQUIRED / FEATURE_REQUIRED per phase.

## Docs

Setup authority: [`docs/guides/setup/`](../docs/guides/setup/README.md) (topics 00–13). Phase map: [`implementation-plan`](../docs/guides/implementation-plan.md).
