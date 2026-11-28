# REST API

Global-backed CRUD, bounded form-encoded request bodies and JSON responses. /api/items is protected by the default MIO_API_KEY; set a strong key before starting. The demo accepts name and value fields (not JSON request bodies). It stores up to 100 allocated records in ^MIOEX("REST").

## Run

From this example directory in an isolated YottaDB environment:

```bash
export ydb_routines="$PWD/routines $PWD/../common/routines $PWD/../../routines $ydb_routines"
yottadb -run serve^EXREST
```

Use http://127.0.0.1:9080/. The native listener binds by port, not interface; use a private network/firewall and never run on a public host. Run one example at a time in a dedicated global directory. Stop using `yottadb -run stop^MIO` in another terminal with the same environment. No core routine edits or frontend toolchain are needed.

```bash
curl -H "X-Api-Key: $MIO_API_KEY" http://127.0.0.1:9080/api/items
curl -H "X-Api-Key: $MIO_API_KEY" --data 'name=Notebook&value=Example' http://127.0.0.1:9080/api/items
curl -H "X-Api-Key: $MIO_API_KEY" http://127.0.0.1:9080/api/items/1
curl -X PUT -H "X-Api-Key: $MIO_API_KEY" --data 'name=Updated&value=Example' http://127.0.0.1:9080/api/items/1
curl -X DELETE -H "X-Api-Key: $MIO_API_KEY" http://127.0.0.1:9080/api/items/1
```
Use the actual returned ID if the database is not fresh.

## Test

At the M prompt in a disposable database, from this directory:

```mumps
D ^EXRESTT
```

Tests are silent on success. See [example catalog](../README.md) and [API reference](../../docs/API.md). The examples are educational, not production applications or a security certification.
