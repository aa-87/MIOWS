# API stability

MIOWS is pre-1.0. The signatures in API.md define the intended supported convenience interface, not a guarantee of production readiness. Prefer additive changes, documented deprecations and regression tests before changing these contracts. Existing advanced entry points remain available; undocumented internal storage and helpers may change.

Registration, request helpers and response procedures do not introduce implicit per-request globals beyond existing server internals. Keep explicit DEV, CONF, REQ and CTX arguments. No external backend runtime is required.

A release is not certified by source review alone. Compile all routines and run core, template, API, starter and live network tests. Record actual runtime/version and failures. Do not claim compatibility or security coverage beyond successful evidence.

The project is distributed under the [MIT License](../LICENSE), copyright (c) 2026 Ahmed Abdelrazek. Preserve the license and applicable [third-party notices](../NOTICE.md) when redistributing.
