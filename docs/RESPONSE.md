# Responses

Use one response helper per HTTP handler, then QUIT.

```mumps
D TEXT^MIO(.DEV,.CONF,.CTX,"Hello")
D HTML^MIO(.DEV,.CONF,.CTX,"<h1>Hello</h1>")
```

These are alternatives, not consecutive operations. To return JSON:

```mumps
N OBJ
S OBJ("status")="ok"
D JSON^MIO(.DEV,.CONF,.CTX,.OBJ,200)
```

To render a file, use a separate template context:

```mumps
N DATA,ERR
S DATA("title")="Welcome"
D RENDER^MIO(.DEV,.CONF,.CTX,"home",.DATA,.ERR)
Q
```

RENDER sends a generic 500 on failure; do not send a second response. Inspect ERR internally without exposing secrets. Use escaped Mustache interpolation for untrusted text, not raw HTML or callable context values. Template names must be application-owned.

Use REDIRECT^MIO for trusted root-relative locations. The default 303 is useful after successful form submissions. For streaming, file delivery, custom headers or precise protocol control, use MIOHTTP directly. Scalar helpers are bounded by M's string limits; JSON serialization is not an unlimited streaming interface. See [API](API.md) for signatures.
