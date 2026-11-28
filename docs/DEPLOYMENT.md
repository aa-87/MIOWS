# Deployment and security

This extraction is not a production security audit. Old deployment manifests are deliberately omitted because they assume different paths, process supervision and configuration.

## Network boundary

MIOSOCK.LISTEN opens PORT:TCP without applying server.listen.host. Do not assume loopback-only binding. Restrict port 9080 with a firewall or private network and use a trusted TLS reverse proxy for external clients. Verify bindings using ss -ltnp and an external connectivity check. Configure WebSocket proxy upgrade and idle timeouts explicitly. Do not expose the native port directly on the public internet.

Use a dedicated unprivileged identity, dedicated YottaDB database and narrow writable directory. Run yottadb -run serve^MIO under a supervisor. Verify stop/restart behavior: the inherited daemon uses control globals and background connection jobs, and foreground supervision does not guarantee job cleanup.

## Configuration

Edit BOOTCONF^MIO for native M configuration and REG^MIO for route registration. No JSON file is loaded at startup. The optional MIO_API_KEY environment variable supplies a secret without hardcoding it. MIOCONFV validates a subset of settings. readHeaderMs and readBodyMs are consumed as seconds by inherited HTTP code despite their names.

Static files, debug/metrics endpoint exposure and template precompilation are disabled by default. Create a dedicated static root if enabled; never publish database files, configuration, secrets or source. Keep directory listing off.

Set actual secrets before enabling protected API handlers. No default API key is supplied; an empty configured key now denies protected API-key requests. Review route and prefix settings. MIOAUTH has inherited default exemptions for some operational endpoints including /metrics; protect opt-in endpoints at the proxy/network. See [authentication key model](MIOAUTH_key_model.md). Validate headers, limits, timeouts, rate limits and trusted proxy behavior in the intended deployment.

No native TLS, HTTP/2, HTTP/3, formal protocol compliance or HIPAA certification is claimed.
