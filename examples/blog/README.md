# MIOTPL blog

Two static sample articles, a reusable partial, list iteration and individual article routes. No persisted data.

## Run

From this example directory in an isolated YottaDB environment:

```bash
export ydb_routines="$PWD/routines $PWD/../common/routines $PWD/../../routines $ydb_routines"
yottadb -run serve^EXBLOG
```

Use http://127.0.0.1:9080/. The native listener binds by port, not interface; use a private network/firewall and never run on a public host. Run one example at a time in a dedicated global directory. Stop using `yottadb -run stop^MIO` in another terminal with the same environment. No core routine edits or frontend toolchain are needed.

## Test

At the M prompt in a disposable database, from this directory:

```mumps
D ^EXBLOGT
```

Tests are silent on success. See [example catalog](../README.md) and [API reference](../../docs/API.md). The examples are educational, not production applications or a security certification.
