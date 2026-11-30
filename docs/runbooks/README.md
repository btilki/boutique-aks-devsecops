# Runbooks — boutique-aks-devsecops

Short fix guides for a **live** reference cluster. Day-2 context: [operations.md](../operations.md).

> There is no live cluster today unless you have rebuilt after the closed reference. Rebuild first: [setup/README.md](../guides/setup/README.md).

| Runbook | When to use |
|---------|-------------|
| [argo-sync.md](argo-sync.md) | App OutOfSync, stuck sync, or stage/prod not updating |
| [ingress.md](ingress.md) | HTTPS, NGINX, or cert-manager DNS-01 problems |
| [kyverno.md](kyverno.md) | Pods blocked by admission policy |
| [ado-oidc.md](ado-oidc.md) | Azure DevOps pipeline cannot federate to Azure |
| [promotion-rollback.md](promotion-rollback.md) | Bad digest promote; restore previous digests from Git |
| [teardown.md](teardown.md) | Tear down the reference to stop cost |
