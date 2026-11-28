# Protected API

Two protected routes demonstrate API-key authentication and role-based authorization. Configure distinct random keys of at least 32 characters in MIO_VIEWER_KEY and MIO_ADMIN_KEY before starting. No browser login or session management is implied.

## Run

From this example directory in an isolated YottaDB environment:

```bash
export ydb_routines="$PWD/routines $PWD/../common/routines $PWD/../../routines $ydb_routines"
yottadb -run serve^EXSECURE
```

Use http://127.0.0.1:9080/. The native listener binds by port, not interface; use a private network/firewall and never run on a public host. Run one example at a time in a dedicated global directory. Stop using `yottadb -run stop^MIO` in another terminal with the same environment. No core routine edits or frontend toolchain are needed.

```bash
curl -i http://127.0.0.1:9080/private/profile
curl -i -H "X-Api-Key: $MIO_VIEWER_KEY" http://127.0.0.1:9080/private/profile
curl -i -H "X-Api-Key: $MIO_VIEWER_KEY" http://127.0.0.1:9080/private/admin
curl -i -H "X-Api-Key: $MIO_ADMIN_KEY" http://127.0.0.1:9080/private/admin
```
Expected statuses: 401, 200, 403, 200. Use a disposable database; configured keys are held in server globals. Never commit keys or use production credentials.

## Test

At the M prompt in a disposable database, from this directory:

```mumps
D ^EXSECURET
```

Tests are silent on success. See [example catalog](../README.md) and [API reference](../../docs/API.md). The examples are educational, not production applications or a security certification.
