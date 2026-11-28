# OpenTelemetry Collector

Helm chart **0.95.0** — deployment mode collector with OTLP gRPC/HTTP receivers and **10%** probabilistic trace sampling.

- Live config: `values.yaml` (`config` block)
- Reference copy: `collector-config.yaml`

Traces export to `debug` exporter in test (no Tempo/Jaeger backend in v1).

Instrument Boutique services by setting `OTEL_EXPORTER_OTLP_ENDPOINT=http://otel-collector.monitoring.svc:4318` (future enhancement).

## Docs

Setup authority: [`docs/guides/setup/`](../../../../docs/guides/setup/README.md) (topics 00–13). Phase map: [`implementation-plan`](../../../../docs/guides/implementation-plan.md).
