# Architecture

```text
HTTP / WebSocket client
        |
MIOSOCK -> MIOD -> MIOHTTP / MIOHTTPMPU
                         |
                      MIOROUTE
                         |
                   MIOMW / MIOAUTH
                         |
          application / MIOSTATIC / MIOTPL / MIOWS
                         |
                   MIOLOG / MIOMET
```

| Module | Responsibility |
| --- | --- |
| MIO | Native M configuration (BOOTCONF), application route registration (REG) and startup |
| MIOD / MIOSOCK | Listening, connection jobs and socket I/O |
| MIOHTTP / MIOHTTPMPU | HTTP handling, streaming and multipart parsing |
| MIOROUTE / MIOMW | Route compilation and middleware |
| MIOWS | WebSocket transport |
| MIOTPL / MIOTPLB / MIOTPLW | Templating and supporting utilities |
| MIOSTATIC | Static files |
| MIOAUTH* / MIOJWT / MIOSJWT | Authentication and authorization |
| MIOSHA1 / MIOSHA256 | Cryptographic helpers |
| MIOCONF / MIOCONFV | Configuration |
| MIOHEALTH / MIOMET / MIOLOG / MIOERRC | Health, metrics, logging and diagnostics |
| MIORATE / MIODOS / MIODRAIN | Rate, connection protection and shutdown utilities |
| MIOPACK / MIOPERF | Preset and performance tooling |

Startup uses an empty router; MIO explicitly registers its routes. No desktop routes, terminal transport, playground or registry web application is registered. The inherited daemon is job-per-connection; worker settings are not proof of a fixed worker pool. Audit integration of controls before relying on them.

## Convenience interface

MIO.m exposes thin route, request and response wrappers. Advanced modules remain the implementation and streaming interfaces. See [public API](API.md).
