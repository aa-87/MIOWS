# Contact manager

Create, edit, delete, search and paginate fictional contacts in ^MIOEX("CONTACTS"). Open exactly http://127.0.0.1:9080/; writes require the corresponding Host and Origin. This is not user authentication. Do not expose the demo publicly.

## Run

From this example directory in an isolated YottaDB environment:

```bash
export ydb_routines="$PWD/routines $PWD/../common/routines $PWD/../../routines $ydb_routines"
yottadb -run serve^EXCONTACT
```

Use http://127.0.0.1:9080/. The native listener binds by port, not interface; use a private network/firewall and never run on a public host. Run one example at a time in a dedicated global directory. Stop using `yottadb -run stop^MIO` in another terminal with the same environment. No core routine edits or frontend toolchain are needed.

## Test

At the M prompt in a disposable database, from this directory:

```mumps
D ^EXCONTACTT
```

Tests are silent on success. See [example catalog](../README.md) and [API reference](../../docs/API.md). The examples are educational, not production applications or a security certification.
