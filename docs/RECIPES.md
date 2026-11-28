# Recipes

## Plain text route

```mumps
D GET^MIO("/hello","HELLO^MYAPP")
```

```mumps
HELLO(DEV,CONF,REQ,CTX)
    D TEXT^MIO(.DEV,.CONF,.CTX,"Hello")
    Q
```

## Read a route parameter

```mumps
D GET^MIO("/hello/:name","NAME^MYAPP")
```

```mumps
NAME(DEV,CONF,REQ,CTX)
    N DATA,ERR
    S DATA("name")=$$PARAM^MIO(.REQ,"name","World")
    D RENDER^MIO(.DEV,.CONF,.CTX,"hello",.DATA,.ERR)
    Q
```

Save templates/hello.html containing:

```html
<h1>Hello {{name}}</h1>
```

## JSON endpoint

```mumps
STATUS(DEV,CONF,REQ,CTX)
    N OBJ
    S OBJ("status")="ok"
    D JSON^MIO(.DEV,.CONF,.CTX,.OBJ)
    Q
```

## Validate a bounded POST body

```mumps
SAVE(DEV,CONF,REQ,CTX)
    N RAW,ERR
    I '$$BODY^MIO(.REQ,.RAW,.ERR,65536) D  Q
    . D RESPERR^MIOHTTP(.DEV,.CONF,413,"body_too_large","",$G(CTX("request_id")),.CTX)
    ; Validate and persist only after authorization and application checks.
    D REDIRECT^MIO(.DEV,.CONF,.CTX,"/done")
    Q
```

This is a response pattern, not a complete persistence handler. Do not deploy it as a save endpoint until validation, authorization and storage are implemented.

See the [starter](../examples/starter/README.md) for complete files and [API](API.md) for signatures.
