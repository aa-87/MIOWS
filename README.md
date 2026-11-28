# MIOWS

**Bring MUMPS to the Web.**

A MUMPS-native HTTP/1.1 and WebSocket application server for YottaDB. Build APIs, server-rendered websites and real-time applications directly in M, close to your application data. No Node.js or Python application runtime is required.

[Getting started](docs/GETTING_STARTED.md) · [Architecture](docs/ARCHITECTURE.md) · [Mustache compatibility](docs/COMPATIBILITY.md) · [Testing](docs/TESTING.md) · [Deployment](docs/DEPLOYMENT.md) · [CI results](https://github.com/aa-87/MIOWS/actions)

## Mustache rendering, native to MUMPS

MIOTPL is a native Mustache engine with a small Handlebars-like extension subset. It is designed for Mustache specification compatibility and familiar mustache.js-style templates, with compiled-template caching and scalar and global-reference rendering paths. The included suite contains **184 JSON specification fixtures across eight categories**, plus native M regression cases.

**Compatibility target: 100% of the included Mustache fixtures.** See the [compatibility scope and verification procedure](docs/COMPATIBILITY.md). This is not a claim of full JavaScript API or Handlebars compatibility; consult CI for actual standalone results.

## Features

| Area | Capabilities in the source |
| --- | --- |
| HTTP | HTTP/1.1 parsing, keep-alive, streamed bodies and responses, multipart parsing |
| Routing | Literal, parameter and wildcard routes, route metadata, method handling |
| WebSockets | Upgrade and framing, message limits, fragmentation and control frames |
| SSR | MIOTPL Mustache templates, partials, indentation, inheritance, caching |
| Static files | Conditional GET, ETags, byte ranges, precompressed assets, optional directory indexes |
| Security | API keys, JWT HS256 and RS256, authorization, CORS, security headers, request limits |
| Operations | Health/readiness, logs, metrics, error diagnostics, rate limits, shutdown controls |
| Development | Native tests, template watchers, performance harness, reusable M utilities |

These are implementation capabilities, not independent security, performance or protocol certifications. Consult the deployment notes before exposing a listener.

## Quick start

With YottaDB installed, from the repository root in a dedicated development environment:

```bash
source /opt/yottadb/current/ydb_env_set
export ydb_routines="$PWD/routines $ydb_routines"
export MWS_CONF="$PWD/config/mws.conf.json"
yottadb -run serve^MIO
```

In another terminal:

```bash
curl --fail http://127.0.0.1:9080/healthz
```

The current socket implementation binds by port, not a configurable interface. Restrict incoming access using an isolated development environment or firewall. See [Getting started](docs/GETTING_STARTED.md) for an application handler and [Deployment](docs/DEPLOYMENT.md) for constraints.

## Testing and evidence

```bash
python3 scripts/ci/check-boundary.py
bash scripts/ci/run-tests.sh all
```

The upstream aggregate runner invokes 27 named suites. The separate MIOTPL gate repeats the template suite. CI records actual execution logs and fails on assertion errors, runtime errors or missing completion markers. The [source manifest](docs/source-manifest.json) records the source revision, fixture counts and removed routines.

## Design principles

- Native M application runtime, with deterministic routing and middleware.
- Streaming and MAXSTRING-aware interfaces where supported.
- Explicit error arrays and global-backed configuration.
- Small standalone server distribution; applications supply their own assets.

## Related projects

[MIOOS](https://github.com/aa-87/MIOOS) is the original desktop application and upstream source of this extraction. Its repository and history are unchanged by this migration. MIOWS does not register or distribute MIOOS, browser terminals, the template playground or unrelated application assets.

## License and contribution

Original copyright notices are retained. The source repository had no explicit root license at the audited revision; a license must be selected by the copyright holder before this distribution is advertised as open source. See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).
