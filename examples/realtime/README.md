# Real-time dashboard

A global-backed counter shared by browsers via WebSocket polling every two seconds. Open exactly http://127.0.0.1:9080/. The handler checks origin on messages, not at the handshake. No broadcast or reconnection guarantee. Stores ^MIOEX("LIVE","count").

## Run

From this example directory in an isolated YottaDB environment:

```bash
export ydb_routines="$PWD/routines $PWD/../common/routines $PWD/../../routines $ydb_routines"
yottadb -run serve^EXLIVE
```

Use http://127.0.0.1:9080/. The native listener binds by port, not interface; use a private network/firewall and never run on a public host. Run one example at a time in a dedicated global directory. Stop using `yottadb -run stop^MIO` in another terminal with the same environment. No core routine edits or frontend toolchain are needed.

## Test

At the M prompt in a disposable database, from this directory:

```mumps
D ^EXLIVET
```

Tests are silent on success. See [example catalog](../README.md) and [API reference](../../docs/API.md). The examples are educational, not production applications or a security certification.
