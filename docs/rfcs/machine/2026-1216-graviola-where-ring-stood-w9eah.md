---
name: 'graviola where ring stood'
title: "The update path's second HTTPS provider is graviola, ring removed, so every machine's updater speaks post-quantum key exchange"
status: decided
supersedes: []
references: []
---

## Question

RFC cbtjl gave the update path rustls on aws-lc-rs by default and ring behind a feature, ring for
pine alone, whose board's CPU made aws-lc's jitter entropy source call `abort()` on the first
handshake. rustls 0.23.48 deprecated `rustls::crypto::ring::default_provider()` for having no
post-quantum key exchange, which the update of 2026-12-16 met, and rustls's main line dropped the
ring provider on 2026-12-07, its PR #3499. ring itself is kept by the rustls team for security fixes alone, its last
release 0.17.14 of March 2025, and a request to add Kyber to it was closed as not planned. Which
provider stands where ring did?

## Options

1. **Keep ring under `#[allow(deprecated)]`.** It holds until rustls's next major and leaves pine
   without post-quantum key exchange.
2. **aws-lc-rs on pine too.** It waits on a newer aws-lc's entropy source being tried on pine's
   board, and the abort it answers is a process dying with no line of its own.
3. **ring with a hybrid group built from RustCrypto's `ml-kem`.** A provider of our own over a
   crate whose README says it has never been independently audited.
4. **rustls-graviola.** Kept by one of rustls's authors, listed among rustls's third-party
   providers, X25519MLKEM768 first among its key exchange groups, its randomness the operating
   system's through `getrandom`. It runs on x86_64 with ADX and AVX2 and on aarch64 with the aes,
   sha2, pmull and neon features, and panics on a CPU without them.

## Evidence

- pine's board has four Cortex-A72 and four Cortex-A53 cores. Read over ssh on 2026-12-16, all
  eight report `fp asimd evtstrm aes pmull sha1 sha2 crc32 cpuid`, so graviola's aarch64 floor
  holds on every core either cluster schedules the updater on.
- rustls-graviola 0.4.6 of 2026-12-04 takes rustls `^0.23.18`, its license Apache-2.0 OR ISC OR
  MIT-0, and `machine-update` checked with `--no-default-features --features graviola`.
- The fleet ran no workload on 2026-12-16, so the provider moved without a rollout to protect.

## Decision

Option 4, by the author on 2026-12-16: ring is removed and graviola stands where it did. The
default stays aws-lc-rs, and `machine.update.tls = "graviola"` picks the other build, pine alone.

## State

Built in monoflake/platform's machine on 2026-12-16. pine still locks the archived
monoflake/machine, so it takes graviola once the fleet moves onto this repository's machine, and has
yet to run a fetch on it.
