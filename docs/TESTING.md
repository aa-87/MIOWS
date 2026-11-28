# Testing

```bash
python3 scripts/ci/check-boundary.py
bash scripts/ci/run-tests.sh all
```

The runner creates a temporary workspace, copies routines and fixtures without a JSON configuration file, creates scratch directories and refuses to use a global directory outside the workspace. Set YDB_ENV_SET if the default install path does not apply. Never point tests at a live database. Logs are written to test-results/ and uploaded by GitHub Actions.

The upstream MIOTESTS routine invokes 29 suites (including native startup regression MIOSTARTT). Not every standalone test routine is invoked; for example MIOWST, MIOAUTHRST and MIOSTATICIDXT require individual verification before claiming complete module coverage. The template gate executes MIOTPLT explicitly and checks fixture execution counts.

Success requires zero process exit, no recognized failure markers, a completion marker and (for templates) all eight exact fixture-count markers. These are regression tests, not external interoperability or penetration tests. Existing M tests may use shell commands for setup; production policy requires separate audit.

## Release checklist

- Confirm both CI jobs are green for the standalone commit.
- Run additional standalone tests in an isolated database.
- Test health/readiness, application routing, static serving, WebSocket upgrades and shutdown over actual sockets.
- Confirm old desktop routes are absent and diagnostics are not exposed by default.
- Record runtime version and CI URL; publish compatibility percentages only from recorded results.
- Review security, configuration and dependencies before making production claims.

## Network smoke gate

Run `bash scripts/ci/run-tests.sh network` from the repository root. The harness creates a disposable database and starts the test-only MIONETT listener on an ephemeral port. Python's standard library is used only as an external test client, not as a production dependency. It checks HTTP home, health/readiness, MIOTPL rendering, missing routes, disabled diagnostics, missing and placeholder API keys, WebSocket route and auth rejection, version rejection, handshake accept value, masked ping/pong, text echo, close, and listener shutdown. Logs are retained in test-results/. The gate is not a full RFC conformance or load test. Run only in a trusted isolated environment; the inherited socket binds by port rather than interface.

## Compilation and public API gates

`bash scripts/ci/run-tests.sh compile` compiles every server and starter routine using the installed M compiler; `bash scripts/ci/run-tests.sh api` runs MIOAPIT plus the starter registration test. The aggregate MIOTESTS also includes MIOAPIT. The runner copies the example templates to its disposable workspace. MIOAPIT creates its own fixture in tmp/ so the aggregate suite does not depend on the starter files. Create tmp/ before manual execution.

## Native test output

`D ^MIOTESTS`, `D ^MIOTPLT` and individual suites are silent on success. The dedicated `TPL^MIOCHECK` CI wrapper enables fixture-count reporting in its local scope only. CI still requires all eight counts and its completion marker, and rejects assertion failures. The core wrapper reports its completion marker without enabling fixture-count output. Each Mustache JSON fixture owns a freshly prepared temporary directory; cleanup removes only its compiled entries and files.

## Example applications

`bash scripts/ci/run-tests.sh examples` compiles on demand and runs six independent native suites from their own example directories with a disposable database. Each must return zero and produce no output. The compile gate also includes every example routine. Example tests are deliberately outside MIOTESTS so installing only the core routines remains sufficient. These tests cover registration, selected business rules, and blog rendering; they do not prove browser or live WebSocket operation. See [catalog](../examples/README.md).

## Byte-exact HTTP fixtures

MIOETAGT, MIOSTATICT and MIOHTTPRESPT capture HTTP responses through M-mode file devices even when YottaDB runs in UTF-8. READWIRE^MIOTASSERT uses single-byte reads rather than record-oriented READ, preserving CRLF and binary data. CLOSEWIRE resets the file cursor column before closing to avoid an extra sequential-file newline. Tests check the actual CRLF header boundary, exact header values and response bodies; do not normalize away broken framing. Static input fixture files retain their existing creation semantics. Successful native tests remain silent.

## WebSocket byte-mode regression checks

The SHA-1 accept digest and frame header/mask/payload arithmetic operate on bytes regardless of the YottaDB process character set. MIOSHA1T asserts the RFC handshake value, standard digest vectors and binary input, without suppressing runtime failures. The external network test also checks binary ping/pong, UTF-8 text echo, extended payload lengths and the exact normal close code. A missing upgrade response is reported as an explicit EOF error. Native assertions are silent on success.

### Exact WebSocket reads

After upgrade the socket is in raw byte mode. Small fields and payload chunks are checked by actual byte count, not by a caller's $TEST (argumentless DO restores it). Chunk reads accumulate partial TCP delivery within a deadline. The network gate also splits a masked ping across multiple writes. On failure the test listener enables isolated diagnostics containing only a fixed stage, frame error code or numeric runtime error and routine location; production startup does not enable this flag. No request payloads, headers or credentials are captured.

## Documentation consistency gate

Run `python3 scripts/ci/build-llms.py --check` without YottaDB to verify the LLM context bundle, indexed local paths and public API signatures. Run the same script without `--check` to regenerate llms-full.txt. The generated file is not hand-edited. The gate is separate from the six native/runtime gates; it does not compile M snippets or certify generated applications.
