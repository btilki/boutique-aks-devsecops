# Runbook — Ingress / TLS

Audience: Operator
Setup: Topic [06](../guides/setup/06-ingress-tls.md)

## Purpose

Restore HTTPS for Boutique and platform hostnames (NGINX + cert-manager DNS-01).

## Quick triage

```bash
kubectl get ingress -A
kubectl get svc -n ingress-nginx
kubectl get certificate -A
kubectl get clusterissuer letsencrypt-prod
kubectl describe challenge -A
kubectl logs -n cert-manager deploy/cert-manager --tail=50
```

## Checks

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| Challenge `pending` | DNS NS not Azure | `dig NS biroltilki.art` must show Azure NS |
| `azureDNS` auth error | Workload Identity / federated cred | Topic 06 WI steps for the cert-manager service account |
| Wrong zone / RG | Placeholder left in issuer | Patch ClusterIssuer hosted zone + resource group |
| HTTP 404 / wrong host | Ingress host or TLS secret | Compare Ingress `spec.rules` and Certificate secretName |
| Let's Encrypt `429` | Rate limit | Wait or use the staging issuer for tests |

## Workload Identity check

```bash
az identity federated-credential list \
  --identity-name uami-boutique-platform \
  --resource-group rg-boutique-dev-gwc -o table
```

Subject should include `system:serviceaccount:cert-manager:cert-manager`.

## Related

- [argo-sync](argo-sync.md) if apps are OutOfSync · [setup 06](../guides/setup/06-ingress-tls.md)
