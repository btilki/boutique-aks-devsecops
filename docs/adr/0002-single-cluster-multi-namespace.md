# ADR-0002: Single AKS cluster, multi-namespace environments

## Status

Accepted

## Context

Budget and solo-builder constraints require minimal Azure spend while still demonstrating promotion across `dev`, `stage`, and `prod`.

## Decision

Run **one AKS cluster** in `germanywestcentral` with namespaces `boutique-dev`, `boutique-stage`, and `boutique-prod`.

## Consequences

- **Positive:** Lowest cost and simpler day-to-day operations.
- **Negative:** Shared blast radius; this is not production HA isolation.
