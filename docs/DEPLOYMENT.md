# Deployment and security

This extraction is not a production security audit. Old deployment manifests are deliberately omitted because they assume different paths, process supervision and configuration.

## Network boundary

MIOSOCK.LISTEN opens PORT:TCP without applying server.listen.host. Do not assume loopback-only binding. Restrict port 9080 with a firewall or private network and use a trusted TLS reverse proxy for external clients. Verify bindings using ss -ltnp and an external connectivity check. Configure WebSocket proxy upgrade and idle timeouts explicitly. Do not expose the native port directly on the public internet.

Use a dedicated unprivileged identity, dedicated YottaDB database and narrow writable directory. Run yottadb -run serve^MIO under a supervisor. The stop command signals the listener, which closes its own socket after the current wait cycle. Existing connection jobs are not guaranteed to drain or exit immediately. Use a dedicated global directory per instance and verify shutdown under the chosen supervisor.

## Configuration

Edit BOOTCONF^MIO for native M configuration and REG^MIO for route registration. No JSON file is loaded at startup. The optional MIO_API_KEY environment variable supplies a secret without hardcoding it. MIOCONFV validates a subset of settings. readHeaderMs and readBodyMs are consumed as seconds by inherited HTTP code despite their names.

Static files, debug/metrics endpoint exposure and template precompilation are disabled by default. Create a dedicated static root if enabled; never publish database files, configuration, secrets or source. Keep directory listing off.

Set actual secrets before enabling protected API handlers. No default API key is supplied; an empty configured key now denies protected API-key requests. Review route and prefix settings. MIOAUTH has inherited default exemptions for some operational endpoints including /metrics; protect opt-in endpoints at the proxy/network. See [authentication key model](MIOAUTH_key_model.md). Validate headers, limits, timeouts, rate limits and trusted proxy behavior in the intended deployment.

No native TLS, HTTP/2, HTTP/3, formal protocol compliance or HIPAA certification is claimed.

## WebSocket boundary

An upgrade now requires a registered WS route and passes through authentication before the handshake. Only enable routes intentionally. Browser origin restrictions, complete RFC validation, active connection draining and interface-specific binding still require further hardening. Do not expose the raw listener directly to the public internet.
