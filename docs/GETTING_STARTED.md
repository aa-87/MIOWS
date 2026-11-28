# Getting started

Linux, YottaDB (upstream documentation targets r2.02), and a dedicated database/global directory are required. GT.M compatibility is a goal, not a tested matrix. Python 3 is used for static CI checks only.

Create a separate YottaDB environment rather than using an application database: route, configuration, control and cache globals use `^MIO`; tests clear data in this namespace and `^TMP`.

From the repository root:

```bash
source /opt/yottadb/current/ydb_env_set
export ydb_routines="$PWD/routines $ydb_routines"
export MWS_CONF="$PWD/config/mws.conf.json"
yottadb -run serve^MIO
```

The listener uses port-only binding: configure network isolation/firewall before starting. Do not run tests against the server database. By default health/readiness and explicitly enabled infrastructure routes are registered. There is no default login.

`serve^MIO` is the foreground entry point. `D start^MIO(9080)` starts a background listener. `D stop^MIO` requests shutdown.

## Minimal application

```bash
export ydb_routines="$PWD/examples/minimal $ydb_routines"
yottadb -direct
```

```mumps
D start^MIO(9080,"REG^MIOHELLO")
```

```bash
curl --fail http://127.0.0.1:9080/hello
```

The application registration entryref is supplied by the trusted operator, never HTTP input. It runs after router initialization and before compilation. See [MIOTPL](MIOTPL.md) for SSR. Create your own templates and static root.

The original INIT^MIO procedure is retained; `$$INITX^MIO(.CONF,APP,.ERR)` returns initialization status without starting a listener. Register routes via the hook rather than before startup.
