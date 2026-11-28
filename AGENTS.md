# MIOWS agent and contributor instructions

Applies to the whole repository. Read [API.md](docs/API.md), [LLM-GUIDE.md](docs/LLM-GUIDE.md), [TEMPLATE-CONTEXT.md](docs/TEMPLATE-CONTEXT.md) and the nearest example before editing. Source at the checked-out revision is authoritative. Do not invent labels, signatures, configuration keys or test results.

## Boundaries

- MIOWS is a native M/YottaDB HTTP/1.1 and WebSocket server, not MIOOS. Keep production logic in M; no Node.js/Python backend, npm requirement or JSON configuration file. Python and shell are permitted for development and CI only.
- Keep example applications outside routines/. Prefer a trusted REG^APP registration hook over edits to core routines. Do not import desktop, terminal, registry or playground code.
- Preserve existing documented entry points, copyright notices and test assertions. Respect the root MIT LICENSE and NOTICE.md, preserve third-party notices, and do not change license terms or claim rights beyond the maintainer's authority.
- Prefer structured DO blocks, explicit QUIT, no new GOTO or ZSYSTEM in production. Use NEW for locals; preserve case-sensitive labels and by-reference arguments. Do not replace a user-defined extrinsic's double dollar sign with a single dollar sign. No spaces inside M argument lists outside string literals.
- Use explicit ERR("routine") and ERR("error") for new error contracts; preserve existing contracts (MIOTPL also uses code/msg). Never expose internal errors, credentials or full local variable dumps to clients.
- Keep MAXSTRING-safe bounded scalars and stream larger data. Use $ZLENGTH, $ZEXTRACT, $ZASCII and $ZCHAR for binary protocols; character operations are appropriate for validated text. Do not rely on $TEST across argumentless DO blocks or across calls unless the documented contract guarantees it.
- Route registration occurs before compilation. Every HTTP handler emits exactly one response. WebSocket handlers emit frames, not HTTP responses.
- Treat all request data as untrusted. Validate IDs, lengths, media types and authorization before persistence. Protect browser writes against CSRF; origin checks alone are not authentication. Never execute user-controlled indirection, routine references, template source or callable values.
- MIOTPL evaluates trimmed scalar values starting with two dollar signs as callable M expressions. Reject such user-controlled values before placing them in the template context (see template context guide). Use double-brace HTML escaping, not triple braces for untrusted values. Escaping is not URL, CSS, JavaScript or authorization validation.

## Required verification

Run focused native tests and the relevant isolated CI gates. Native tests are silent on success and explicit on failure. Never run tests against a live database: they change globals and files. Do not disable UTF-8, weaken assertions, or hide missing completion markers.

```bash
python3 scripts/ci/check-boundary.py
python3 scripts/ci/build-llms.py --check
bash scripts/ci/run-tests.sh all
```

The six runtime gates are compile, api, core, template, network and examples. When documentation changes, regenerate llms-full.txt using python3 scripts/ci/build-llms.py. Report the actual commands, outcomes and any unrun tests. Historical green CI does not certify a new change. See [testing](docs/TESTING.md) and [compatibility](docs/COMPATIBILITY.md).

## Preferred change sequence

Inspect existing code and tests; define routes, data shapes and trust boundaries; implement the smallest change; add focused tests and docs; compile; run regression tests; summarize scope, limitations and verification. Ask before introducing dependencies, breaking APIs, changing a license or exposing a public listener.
