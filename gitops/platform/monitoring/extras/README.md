# Monitoring extras (canonical alerts & dashboards)

Argo CD Application: **`monitoring-extras`** → this directory.

| Path | Contents |
|------|----------|
| `alerts/` | PrometheusRules (`boutique-availability`, `platform-health`; `runtime-security` only when Falco is enabled — [ADR-0015](../../../../docs/adr/0015-falco-runtime-detection.md)) |
| `servicemonitors/` | Boutique frontend + ingress-nginx scrapes |
| `dashboards/` | Grafana JSON → ConfigMaps labeled `grafana_dashboard=1` |

**Do not** duplicate these under `kube-prometheus-stack/` — that chart only holds Helm values + Application.

Edit alerts here, push to `main`, then sync `monitoring-extras`.

## Docs

Setup authority: [`docs/guides/setup/`](../../../../docs/guides/setup/README.md) (topics 00–13). Phase map: [`implementation-plan`](../../../../docs/guides/implementation-plan.md).
