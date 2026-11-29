# MIOWS

**Bring MUMPS to the Web.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Created and maintained by **Ahmed Khaled Abdelrazek (09/08/1987)**.

A MUMPS-native HTTP/1.1 and WebSocket application server for YottaDB. Build APIs, server-rendered websites and real-time applications directly in M, close to your data. No Node.js or Python application runtime is required.

[Getting started](docs/GETTING_STARTED.md) · [Public API](docs/API.md) · [Starter application](examples/starter/README.md) · [Architecture](docs/ARCHITECTURE.md) · [MIOTPL](docs/MIOTPL.md) · [Compatibility](docs/COMPATIBILITY.md) · [Testing](docs/TESTING.md) · [Deployment](docs/DEPLOYMENT.md)

## Develop with an LLM

Start with [llms.txt](llms.txt), or provide [llms-full.txt](llms-full.txt) as a single offline context file. [AGENTS.md](AGENTS.md) defines native coding and testing conventions; the [LLM guide](docs/LLM-GUIDE.md), [template context contracts](docs/TEMPLATE-CONTEXT.md) and [copyable prompts](docs/PROMPTS.md) help generate and review M routines and Mustache interfaces. The bundle is generated from repository sources and checked in CI. Use synthetic data only and review generated code before running it.

## Quick start

From the repository root, with YottaDB installed and a dedicated development database:

```bash
source /opt/yottadb/current/ydb_env_set
export ydb_routines="$PWD/routines $ydb_routines"
yottadb -direct
```

At the M prompt:

```mumps
D ^MIO
```

Open http://127.0.0.1:9080/ in your browser. The default handler returns Hello from MIOWS.

```mumps
D stop^MIO
D start^MIO(9858)
```

For foreground execution use `yottadb -run serve^MIO`. The inherited listener binds by port, not interface: isolate it using a firewall or private development environment before starting. No JSON configuration file is required.

## One routine to start your application

Open [MIO.m](routines/MIO.m). Three labels are all you need to understand initially:

| Label | Responsibility |
| --- | --- |
| BOOTCONF | Set server configuration using ordinary M local arrays |
| REG | Register URLs and the M entry points that handle them |
| start / serve | Initialize, compile routes and start listening |

For example, edit BOOTCONF to set a default port and REG to register your own handler:

```mumps
S CONF("server","listen","port")=9080
D GET^MIO("/customers/:id","SHOW^MYAPP")
```

The two lines belong in their respective labels. A handler receives DEV, CONF, REQ and CTX by reference. The effective configuration is published to ^MIO("CONF") for connection jobs. Edit the M source, not runtime globals, for persistent changes. Restart after changing routes.

## Your first application

In REG^MIO:

```mumps
D GET("/hello/:name","HELLO^MYAPP")
```

In MYAPP.m:

```mumps
HELLO(DEV,CONF,REQ,CTX)
    N DATA,ERR
    S DATA("name")=$$PARAM^MIO(.REQ,"name","World")
    D RENDER^MIO(.DEV,.CONF,.CTX,"hello",.DATA,.ERR)
    Q
```

Save templates/hello.html containing `<h1>Hello {{name}}</h1>`. The convenience API also provides POST, PUT, PATCH, DELETE, HEAD, WS, TEXT, HTML, JSON, REDIRECT, QUERY, HEADER and bounded BODY access. All delegate to existing modules. See [API reference](docs/API.md) and the [complete starter](examples/starter/README.md), which can run without modifying server routines.

## Learn by example

Six independently runnable applications demonstrate the public API without modifying core routines.

| Example | Learn |
| --- | --- |
| [Hello World](examples/hello/README.md) | Startup, routes and text responses |
| [REST API](examples/rest/README.md) | Global-backed CRUD, API keys, JSON responses |
| [MIOTPL blog](examples/blog/README.md) | Templates, lists and partials |
| [Contact manager](examples/contacts/README.md) | Forms, validation, searching and pagination |
| [Real-time dashboard](examples/realtime/README.md) | Persistent WebSockets and a shared counter |
| [Protected API](examples/secure/README.md) | API keys and role-based authorization |

See the [example catalog](examples/README.md) for setup, test commands and limitations. Use a disposable database and private network. Examples are educational, not production-ready applications.

## MIOTPL — server-side rendering in MUMPS

Server-side rendering (SSR) means the server generates the HTML sent to the browser. Instead of assembling HTML with repeated WRITE statements or building a separate JSON API and JavaScript application for every page, you can write normal HTML templates and supply their data using M arrays.

MIOTPL is a native Mustache template engine. It uses the familiar syntax of mustache.js and includes a small Handlebars-like extension subset. For example:

```html
<h1>Hello, {{name}}!</h1>
```

From a M prompt, without starting the web server:

```mumps
N CONF,CTX,OUT,ERR
D BOOTCONF^MIO(.CONF)
S CTX("name")="World"
D RENDERANY^MIOTPL("<h1>Hello, {{name}}!</h1>",.CONF,.CTX,.OUT,.ERR)
I '$D(ERR) W OUT,!
```

Output:

```html
<h1>Hello, World!</h1>
```

For reusable pages, save the HTML in templates/hello.html and use `D RENDER^MIOTPL("hello",.CONF,.CTX,.OUT,.ERR)`. The engine supports sections, lists, partials, HTML escaping, inheritance, dynamic names, compiled-template caching and scalar and global-reference rendering paths. Your M code remains responsible for data, authorization and business rules; your templates describe presentation.

### Why this matters in the age of LLMs

HTML, CSS and Mustache are widely familiar to language models. You can ask an LLM to draft a responsive page using a small, explicitly documented context contract, then review the output as ordinary HTML and wire it to your existing M routines. You do not have to ask the model to invent your database access layer, a JavaScript build pipeline or an API for every page.

This separation makes generated interfaces easier to inspect, replace and test. It also lets M developers keep their existing skills and business logic while using modern frontend tooling when needed. SSR does not prevent adding JavaScript or WebSockets for richer interaction. Do not give LLMs patient data, credentials or production records; treat generated templates and callable values as untrusted until reviewed. HTML escaping is not a substitute for URL, script or authorization checks.

### Specification compatibility

The included suite contains **184 JSON Mustache specification fixtures across eight categories**, plus native M regression cases. Both scalar and global-reference rendering paths are exercised. Our target is **100% of the bundled fixtures passing**, not every JavaScript API or the complete Handlebars language. See [compatibility evidence](docs/COMPATIBILITY.md) and [CI results](https://github.com/aa-87/MIOWS/actions).

## Features

| Area | Capabilities in the source |
| --- | --- |
| HTTP | HTTP/1.1 parsing, keep-alive, streamed bodies and responses, multipart parsing |
| Routing | Literal, parameter and wildcard routes, route metadata |
| WebSockets | Upgrade and framing, message limits, fragmentation and control frames |
| SSR | MIOTPL templates, partials, inheritance, caching |
| Static files | Conditional GET, ETags, byte ranges, precompressed assets |
| Security | API keys, JWT HS256 and RS256, authorization, CORS, security headers |
| Operations | Health/readiness, logs, metrics, rate limits, shutdown utilities |
| Development | Native regression tests, template watchers, performance harness |

These are implementation capabilities, not independent security or protocol certifications. Static serving, WebSocket echo and diagnostic endpoints are opt-in.

## Testing the server — MIOTESTS

[MIOTESTS.m](routines/MIOTESTS.m) is the native aggregate test runner. It calls the individual test routines directly; there is no external unit-test framework required to understand it. Run tests from the repository root in a **disposable YottaDB database**. Tests clear globals and write temporary files; never run against a live application database.

Create scratch directories from the shell:

```bash
mkdir -p tmp templates public
```

Then at the M prompt:

```mumps
D ^MIOTESTS
```

The aggregate invokes 29 named suites, covering configuration and startup, HTTP parsing and responses, multipart uploads, routing, middleware, static serving, security, cryptography, authorization, health, rate limiting, logging, metrics, draining, performance and MIOTPL. Individual routines are useful when making a focused change:

```mumps
D ^MIOROUTET
D ^MIOHTTPT
D ^MIOTPLT
D ^MIOSTARTT
D ^MIOAPIT
```

MIOTASSERT prints assertion failures as FAIL: messages. Native test routines are silent on success; fixture counts and completion markers are emitted only by the dedicated CI wrapper. A quiet run alone is not proof of execution coverage. For isolated execution, completion checks and saved logs:

```bash
python3 scripts/ci/check-boundary.py
bash scripts/ci/run-tests.sh all
```

The separate template gate checks all eight fixture counts. The network gate starts a real listener in a disposable database and checks HTTP, SSR, authentication, WebSocket handshakes and shutdown. Additional standalone routines such as MIOWST are not yet part of the aggregate. See [Testing](docs/TESTING.md) and [GitHub Actions](https://github.com/aa-87/MIOWS/actions) for reproducible results.

## Related projects

[MIOOS](https://github.com/aa-87/MIOOS) is the desktop application and upstream source of this extraction. MIOWS is independent of its application assets and routes.

## License and contribution

MIOWS is available under the permissive [MIT License](LICENSE). Copyright (c) 2026 Ahmed Abdelrazek. Use, modify, integrate and redistribute the software, including in commercial and proprietary applications, subject to the license's notice-preservation requirement. See [NOTICE.md](NOTICE.md) for inherited and third-party attribution, [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md) and the [source manifest](docs/source-manifest.json).
