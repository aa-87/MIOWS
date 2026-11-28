# Getting started

Use Linux and YottaDB with a dedicated development database. From the repository root:

```bash
source /opt/yottadb/current/ydb_env_set
export ydb_routines="$PWD/routines $ydb_routines"
yottadb -direct
```

```mumps
D ^MIO
```

Visit http://127.0.0.1:9080/. To stop use D stop^MIO. To select another port use D start^MIO(9858). Foreground execution: yottadb -run serve^MIO. The port-only socket binding requires firewall or network isolation.

## Configure and register in M

Edit BOOTCONF^MIO to set limits, port, static and template options. Edit REG^MIO to add routes. No JSON file or MWS_CONF is required. The effective M array is copied to ^MIO("CONF") for connection jobs. The optional MIO_API_KEY environment variable supplies an API key; without one, protected API-key routes deny access.

For example, in REG^MIO add:

```mumps
D GET^MIO("/hello","HELLO^MIOHELLO")
```

The example routine is available under examples/minimal; add this folder to ydb_routines before starting. Alternatively, write your own handler with the same signature. The old trusted application registration hook remains supported for callers that already use it, but is not necessary.

Static serving and diagnostics are off by default. To enable static serving, create your own public directory and set CONF("server","static","enabled")=1 in BOOTCONF. Set template paths there too. See [MIOTPL](MIOTPL.md) for SSR and [deployment](DEPLOYMENT.md) for constraints.

Do not run the test suite in a live database.

For a complete application, see the [starter](../examples/starter/README.md). The [public API](API.md) documents route and response wrappers.

After the starter, explore the [six example applications](../examples/README.md) in increasing complexity. Each includes its own registration hook, test and guide.
