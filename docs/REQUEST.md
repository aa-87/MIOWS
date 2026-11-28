# Requests

Handlers receive REQ and CTX by reference. Use the request helpers rather than guessing internal storage keys.

```mumps
N ID,Q,CT,RAW,ERR
S ID=$$PARAM^MIO(.REQ,"id")
S Q=$$QUERY^MIO(.REQ,"q","")
S CT=$$HEADER^MIO(.REQ,"Content-Type")
I '$$BODY^MIO(.REQ,.RAW,.ERR,65536) D  Q
. D RESPERR^MIOHTTP(.DEV,.CONF,413,"body_too_large","",$G(CTX("request_id")),.CTX)
```

REQ("method") and REQ("path") describe the request; REQ("params",name), REQ("query",name) and REQ("hdr",lowercase-name) are parsed values. Duplicate query keys follow the existing parser's last-value behavior. Treat all incoming values as untrusted. Validate identifiers and lengths before using them as global subscripts or in business logic.

For large bodies, iterate without concatenation:

```mumps
N CUR,CH
D BODYOPEN^MIOHTTP(.REQ,.CUR)
F  Q:'$$BODYNEXT^MIOHTTP(.REQ,.CUR,.CH)  D
. ; Process one bounded chunk here.
```

The server frees request body storage after dispatch. Do not free it yourself or retain references beyond the request. Form decoding is available via DECODEFORM^MIOFNC for bounded form strings. No automatic JSON or form decoding is implied by BODY^MIO.
