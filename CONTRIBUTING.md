# Contributing

Keep the server independent of application templates and browser bundles. Prefer focused changes, explicit error handling, deterministic behavior and MAXSTRING-aware streaming. Avoid external command execution and unnecessary control-flow jumps in production routines. Preserve copyright notices.

Run the boundary check and all six YottaDB gates in a disposable database. Include targeted regression tests, documented API/configuration changes and test output. Follow docs/COMPATIBILITY.md when reporting MIOTPL behavior. Do not submit third-party code without appropriate permission and licensing.

Read [AGENTS.md](AGENTS.md) for project rules. Regenerate the context bundle after editing included docs or examples: `python3 scripts/ci/build-llms.py`. Check it using `python3 scripts/ci/build-llms.py --check`.
