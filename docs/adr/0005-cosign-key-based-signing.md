# ADR-0005: Key-based cosign 2.2.x signing

## Status

Accepted

## Context

Kyverno 1.12.x `verifyImages` works reliably with key-based cosign. Keyless signing and cosign v3 add complexity that does not pay off for a solo reference run.

## Decision

Sign with cosign 2.2.4 using a key pair stored in Key Vault. The pipeline uses `--tlog-upload=false`. Kyverno sets `ignoreTlog: true` and `ignoreSCT: true`.

## Consequences

- **Positive:** A predictable verify path with Kyverno 1.12.
- **Negative:** Key rotation and secure storage remain operator responsibilities.
