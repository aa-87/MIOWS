# MIOWS public API

The convenience API lives in MIO.m. It is additive: MIOROUTE, MIOHTTP, MIOTPL, MIOWS and other advanced entry points remain available. All examples assume a dedicated YottaDB environment.

## Startup and registration

| Entry point | Arguments and behavior |
| --- | --- |
| D ^MIO | Start with BOOTCONF and REG defaults. |
| D start^MIO(PORT,APP) | Start background listener; both arguments optional. APP is a trusted registration entryref. |
| D serve^MIO(PORT,APP) | Start foreground listener; same arguments. |
| D stop^MIO | Signal listener shutdown; not a guarantee that existing connections drain. |
| D BOOTCONF^MIO(.CONF) | Populate native M configuration. |
| S OK=$$INITX^MIO(.CONF,APP,.ERR,PORT) | Initialize, compile and publish without listening; returns 1/0. |

Register routes in REG^MIO or in a trusted application registration hook. Do not register routes after the server is live. Each registration command returns no value and delegates validation to route compilation.

| Entry point | Purpose |
| --- | --- |
| D GET^MIO(PATH,HANDLER,.META) | GET route |
| D POST^MIO(PATH,HANDLER,.META) | POST route |
| D PUT^MIO(PATH,HANDLER,.META) | PUT route |
| D PATCH^MIO(PATH,HANDLER,.META) | PATCH route |
| D DELETE^MIO(PATH,HANDLER,.META) | DELETE route |
| D HEAD^MIO(PATH,HANDLER,.META) | HEAD route |
| D WS^MIO(PATH,HANDLER,.META) | WebSocket message handler |
| D ROUTE^MIO(METHOD,PATH,HANDLER,.META) | Explicit method |

META is optional and is passed by reference when supplied. See [routing](ROUTING.md) for security and precedence.

## Handler contract

```mumps
HANDLER(DEV,CONF,REQ,CTX)
    ; Application logic
    Q
```

All four arguments are supplied by reference by the router. DEV is the connection, CONF is effective configuration, REQ is the parsed request, CTX is request execution state. Do not retain request-owned global references after the handler returns. Write exactly one HTTP response. WebSocket handlers instead use MIOWS frame helpers.

## Request helpers

| Extrinsic | Result |
| --- | --- |
| $$PARAM^MIO(.REQ,KEY,DEFAULT) | Route parameter or optional default (empty string if omitted) |
| $$QUERY^MIO(.REQ,KEY,DEFAULT) | Parsed query value or default |
| $$HEADER^MIO(.REQ,KEY,DEFAULT) | Case-insensitive header lookup or default |
| $$BODY^MIO(.REQ,.OUT,.ERR,MAX) | 1 on success, 0 on error; bounded scalar body, default 262144 bytes; MAX 1..900000 |

An existing empty value is not replaced by DEFAULT. BODY clears OUT and ERR first, never returns a partial scalar on failure, and reports ERR("routine") and ERR("error") (body_too_large or invalid_body_limit). It does not consume or free the request. For larger inputs use BODYOPEN/BODYNEXT in MIOHTTP. See [requests](REQUEST.md).

## Response helpers

| Procedure | Arguments |
| --- | --- |
| D TEXT^MIO(.DEV,.CONF,.CTX,OUT,STATUS) | Plain text scalar |
| D HTML^MIO(.DEV,.CONF,.CTX,OUT,STATUS) | HTML scalar |
| D JSON^MIO(.DEV,.CONF,.CTX,.OBJ,STATUS) | M array encoded as JSON |
| D REDIRECT^MIO(.DEV,.CONF,.CTX,LOCATION,STATUS) | Root-relative redirect |
| D RENDER^MIO(.DEV,.CONF,.CTX,NAME,.DATA,.ERR,STATUS) | Named MIOTPL template |

STATUS defaults to 200 except REDIRECT (303). Procedures emit responses directly and update CTX("status"); they are not extrinsics. JSON uses the existing encoder and is intended for bounded objects, not arbitrarily large arrays. HTML/TEXT accept bounded scalars. REDIRECT accepts 301, 302, 303, 307, 308; invalid locations/status produce 400. It rejects external URLs, backslashes and control characters. Supply trusted local paths only.

RENDER accepts a trusted template name and separate template data array; MIOTPL compiles uncached named templates on demand, and it renders to temporary reference storage first, joins only within a byte limit (default 900000), cleans that storage, and sends HTML or a generic HTTP 500 on failure. ERR is optional, but pass it by reference to inspect errors. ERR("routine") and ERR("error") are normalized; engine-specific details may remain in ERR. Do not send those details to the client. The helper is for bounded pages, not unlimited streaming; use the advanced engine and HTTP streaming APIs for larger outputs.

See [responses](RESPONSE.md), [recipes](RECIPES.md) and [API stability](API-STABILITY.md).
