# Routing

Register routes inside REG^MIO before compilation:

```mumps
D GET("/","HOME^MYAPP")
D GET("/users/:id","USER^MYAPP")
D POST("/users","SAVE^MYAPP")
```

From another routine qualify with ^MIO. Literal paths, named parameters and wildcard paths delegate to MIOROUTE; literal routes take precedence over parameter and wildcard matches subject to existing router rules. Duplicate method/path registrations are last-wins. The handler receives decoded request data according to the existing parser; do not assume arbitrary route parameters have been validated.

Metadata is optional:

```mumps
N META
S META("authRequired")=1
D GET^MIO("/api/private","PRIVATE^MYAPP",.META)
```

The authRequired flag is used by route-based authentication when CONF("auth","protectMode")="route". Default prefix protection is separate and covers /api/, /admin/, /debug/ and /metrics subject to exemptions. Registration alone is not an authorization policy. Configure credentials and access rules explicitly; verify them with tests.

WS^MIO registers a message handler, not an HTTP handler. For persistent connections set META("wsPersistent")=1 or CTX("ws","keep_open")=1 within a trusted message handler. Authentication is checked at upgrade; application-level authorization and origin checks remain necessary. Use SENDTEXT^MIOWS for messages, not HTTP response helpers.

Restart after changing routes. No hot-reload guarantee is made.
