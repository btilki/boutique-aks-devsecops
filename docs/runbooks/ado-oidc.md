# Runbook — ADO OIDC federation

Audience: Operator
Setup: Topic [04](../guides/setup/04-ado-oidc.md)

## Purpose

Fix Azure DevOps pipelines that cannot federate to Azure when mirror, sign, or promote fails at login.

## Quick outputs

```bash
cd terraform/environments/dev
terraform output -raw ado_oidc_subject
# Expected: sc://{org}/{project}/{service-connection-name}
terraform output -raw ado_oidc_issuer
# Expected: https://login.microsoftonline.com/{tenant-id}/v2.0
```

## Common failures

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `AADSTS700213` subject mismatch | Service connection name ≠ Terraform subject | Rename the service connection or update tfvars and re-apply |
| `AADSTS700211` issuer mismatch | Legacy `vstoken.dev.azure.com` vs Entra issuer | Align the federated credential issuer with the Azure DevOps UI |
| Wrong org/project in subject | Typo in tfvars | Match `dev.azure.com/{org}` and the project name exactly |
| Pipeline cannot push ACR | Pipeline identity missing AcrPush | Check identity role assignments (Topics 03/04) |

If the Azure DevOps service connection UI disagrees with Terraform outputs, copy **Issuer** and **Subject identifier** from that UI into the managed identity federated credential.

## Verify script

```bash
./scripts/verify-oidc-trust.sh
```

(Use after Topics 03–04; needs live Azure.)

## Related

- [setup 04](../guides/setup/04-ado-oidc.md) · [setup 09](../guides/setup/09-ci-pipeline.md) · [security](../security.md)
