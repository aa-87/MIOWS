# Learn MIOWS by example

Start with [starter](starter/README.md) or [Hello World](hello/README.md), then explore [REST](rest/README.md), [blog](blog/README.md), [contacts](contacts/README.md), [real-time](realtime/README.md) and [protected API](secure/README.md). Each has its own native startup routine and tests. The common directory contains educational helpers, not a server dependency.

All examples run on port 9080 by default. Run one at a time with a dedicated database and private network/firewall: the listener binds by port, not interface. Use fictional data only. Contact and real-time browser demos expect exactly http://127.0.0.1:9080/. Origin checks are not user authentication; direct clients can forge headers. No example is intended for public deployment. The secure demo is an API-key/RBAC example, not a complete login system.

REST and contact records are limited to 100 allocated IDs per demo database. The global namespaces are ^MIOEX("REST"), ^MIOEX("CONTACTS") and ^MIOEX("LIVE"). Dispose of the demo database when finished. Do not run tests against a live database; initialization changes ^MIO route and configuration globals.

From the repository root:

```bash
bash scripts/ci/run-tests.sh examples
```

Individual native tests are silent on success. The CI shell wrapper alone prints results. Existing core tests stay independent of the example routines. See [public API](../docs/API.md) and [deployment constraints](../docs/DEPLOYMENT.md).

Current verification scope: source and fixture tests, not an end-to-end browser certification. The WebSocket example depends on the existing network gate; if it fails, do not treat the example as runtime verified.
