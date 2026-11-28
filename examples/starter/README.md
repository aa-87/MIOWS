# MIOWS starter

A small mobile-friendly SSR application, using M routines, Mustache templates and CSS. No npm, JSON configuration or additional application runtime.

From a dedicated YottaDB development environment, cd into this directory. Add both routine directories to your routine path:

```bash
export ydb_routines="$PWD/routines $PWD/../../routines $ydb_routines"
yottadb -run serve^MYAPP
```

Open http://127.0.0.1:9080/ (use an isolated network/firewall because native binding is port-only). Try /hello/World, /status and /public/style.css. Stop from another terminal using yottadb -run stop^MIO with the same database and routine path.

MYAPP uses the optional trusted REG hook so the starter does not require editing core server code. To build your own application, copy this folder and change MYAPP and the templates. Normal projects may instead edit REG^MIO directly.

Run the registration test in a disposable database:

```mumps
D ^MYAPPT
```

Do not run against an active server database. The repository CI exercises the starter separately. See [public API](../../docs/API.md).
