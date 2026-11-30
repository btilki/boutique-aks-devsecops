# ADR-0009: Mirror upstream v0.10.5 images

## Status

Accepted

## Context

The supply-chain path requires scan, sign, and push in Azure DevOps. Boutique images are published by Google to Artifact Registry; this repository does not build them from source.

## Decision

Mirror each v0.10.5 service image from `us-central1-docker.pkg.dev/google-samples/microservices-demo` into ACR, then run Trivy scan and cosign sign by digest.

## Consequences

- **Positive:** A reproducible upstream version that satisfies the Kyverno ACR allowlist.
- **Negative:** The mirror pipeline must handle 11+ images, and a rebuild after ACR teardown must re-run that path.
