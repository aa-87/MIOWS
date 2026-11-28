# Building MIOWS applications with an LLM

MIOWS lets a M developer keep database logic in M and describe a UI using familiar HTML, CSS and Mustache. The LLM is a development assistant, not an application runtime. It can generate code locally without access to a production database.

## Choose the context

Use the root llms.txt as a short index. For an offline model or a single upload, llms-full.txt contains the curated documentation and example guides. For edits, give the model the exact checked-out routine(s), failing test output and expected behavior; the bundle is not a substitute for source inspection. Read AGENTS.md for project rules. Do not upload real customer/patient data, secrets, logs with identifiers or private globals.

## Start with the correct contract

The supported application interface is in [API.md](API.md). Use a new routine such as APP.m, a trusted registration hook, a separate template data array and the documented HTTP response helpers. A small complete example:

```mumps
APP ; Native SSR application
    D start^MIO(9080,"REG^APP")
    Q
REG(CONF)
    D GET^MIO("/","HOME^APP")
    D GET^MIO("/status","STATUS^APP")
    Q
HOME(DEV,CONF,REQ,CTX)
    N DATA,ERR
    S DATA("title")="Hello MUMPS"
    D RENDER^MIO(.DEV,.CONF,.CTX,"home",.DATA,.ERR)
    Q
STATUS(DEV,CONF,REQ,CTX)
    N OBJ
    S OBJ("status")="ok"
    D JSON^MIO(.DEV,.CONF,.CTX,.OBJ)
    Q
```

Save templates/home.html:

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{{title}}</title>
</head>
<body><main><h1>{{title}}</h1></main></body>
</html>
```

This is a documented composition of the existing starter/API patterns, not a new runtime-verified application. Use the [starter](../examples/starter/README.md) for an existing complete project. Run from the application root; add both application and server routine directories to ydb_routines. Isolate the listener with a private network/firewall; native binding is by port, not interface.

## Work in small steps

1. Describe routes (method/path/handler), response status codes, input validation, authentication and global ownership before generating code.
2. Define the template context contract independently of its HTML; use synthetic examples and name every list, scalar and optional field.
3. Ask for a complete routine, template(s), static assets and regression tests, with no new dependencies unless explicitly approved.
4. Inspect generated M for entryref/argument syntax, NEW scope, procedure vs extrinsic calls, bounded buffers, and one response per request. Check all route handlers actually exist.
5. Review security before running it; do not allow arbitrary M expressions, user-chosen template files or credentials in source.
6. Compile and execute in a disposable database. Feed exact compiler output and smallest reproduction back to the model, not production records.
7. Review the diff, update contracts, regenerate documentation bundle, and record actual test results.

## Select an existing example first

| Task | Start from |
| --- | --- |
| First route or plain text | [Hello](../examples/hello/README.md) |
| SSR and static CSS | [Starter](../examples/starter/README.md) |
| JSON responses and persistence | [REST](../examples/rest/README.md) |
| Lists and partials | [Blog](../examples/blog/README.md) |
| Forms, search and pagination | [Contacts](../examples/contacts/README.md) |
| Persistent WS | [Realtime](../examples/realtime/README.md) |
| API keys and RBAC | [Protected API](../examples/secure/README.md) |

These are educational examples, not production security patterns in full. In particular the REST demo consumes form-encoded input, the contact manager is local-only, and the secure example is not a login/session system.

## Common model mistakes

| Mistake | Correct pattern |
| --- | --- |
| Express-style request/response objects | HANDLER(DEV,CONF,REQ,CTX), by reference |
| Registering routes after start | Register in REG before route compilation |
| Single dollar sign for user extrinsics | $$PARAM^MIO, $$BODY^MIO; DO for response procedures |
| Invented request body or JSON parser | Use BODY^MIO and inspect MIOFNC or MIOJSON source for actual decoder contracts |
| Spaces between M arguments | D GET^MIO("/","HOME^APP") |
| Rendering error then sending another response | RENDER^MIO already sends a generic 500 |
| Assuming full Handlebars helpers | Use bundled Mustache features documented in MIOTPL.md |
| Concatenating arbitrary files or payloads | Use reference/stream APIs; bound scalar buffers |
| Using $CHAR for arbitrary protocol octets | Use $ZCHAR and other byte-oriented functions |
| Marking tests as passed without execution | State unverified and give reproducible commands |

See [PROMPTS.md](PROMPTS.md) for copyable prompts and [TEMPLATE-CONTEXT.md](TEMPLATE-CONTEXT.md) for the M-to-HTML boundary.
