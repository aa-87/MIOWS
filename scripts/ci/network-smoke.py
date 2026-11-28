#!/usr/bin/env python3
"""Black-box smoke tests; standard library only; launched in disposable YDB."""
import base64
import hashlib
import http.client as httpclient
import json
import os
import signal
import socket
import subprocess
import sys
import time
from pathlib import Path

HOST = "127.0.0.1"
KEY = "dGhlIHNhbXBsZSBub25jZQ=="
GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"

def check(condition, message):
    if not condition:
        raise AssertionError(message)
    print("PASS:", message, flush=True)

def http(port, path, method="GET", headers=None):
    conn = httpclient.HTTPConnection(HOST, port, timeout=5)
    try:
        conn.request(method, path, headers={"Connection": "close", **(headers or {})})
        res = conn.getresponse()
        return res.status, res.read()
    finally:
        conn.close()

def upgrade(port, path, version="13"):
    sock = socket.create_connection((HOST, port), timeout=5)
    try:
        req = (
            f"GET {path} HTTP/1.1\r\nHost: {HOST}:{port}\r\n"
            "Connection: Upgrade\r\nUpgrade: websocket\r\n"
            f"Sec-WebSocket-Version: {version}\r\nSec-WebSocket-Key: {KEY}\r\n\r\n"
        )
        sock.sendall(req.encode("ascii"))
        reader = sock.makefile("rb")
        first = reader.readline(4096)
        if not first:
            raise EOFError(f"server closed {path} before HTTP upgrade response")
        parts = first.split()
        if not first.endswith(b"\r\n") or len(parts) < 2 or parts[0] != b"HTTP/1.1" or not parts[1].isdigit():
            raise ValueError(f"invalid upgrade status line for {path}: {first!r}")
        status = int(parts[1])
        headers = {}
        for _ in range(100):
            line = reader.readline(8192)
            if line == b"\r\n":
                return sock, reader, status, headers
            if not line or b":" not in line:
                raise ValueError("invalid response header")
            k, v = line.decode("ascii").split(":", 1)
            headers[k.lower()] = v.strip()
        raise ValueError("too many response headers")
    except BaseException:
        if "reader" in locals():
            reader.close()
        sock.close()
        raise

def frame(sock, opcode, payload, split=False):
    length = len(payload)
    mask = os.urandom(4)
    if length < 126:
        header = bytes([128 | opcode, 128 | length])
    elif length < 65536:
        header = bytes([128 | opcode, 254]) + length.to_bytes(2, "big")
    else:
        header = bytes([128 | opcode, 255]) + length.to_bytes(8, "big")
    wire = header + mask + bytes(b ^ mask[i % 4] for i, b in enumerate(payload))
    if split:
        # Deliberately separate header, mask and payload across TCP writes.
        for offset in range(len(wire)):
            sock.sendall(wire[offset:offset + 1])
            time.sleep(0.02)
    else:
        sock.sendall(wire)

def receive(reader):
    head = reader.read(2)
    if len(head) != 2:
        raise EOFError("missing WebSocket frame")
    first, second = head
    if second & 128 or not first & 128 or first & 112:
        raise ValueError("unexpected server frame format")
    length = second & 127
    if length in (126, 127):
        width = 2 if length == 126 else 8
        ext = reader.read(width)
        if len(ext) != width:
            raise EOFError("truncated frame length")
        length = int.from_bytes(ext, "big")
    if length > 1048576:
        raise ValueError("unexpected oversized response")
    payload = reader.read(length)
    if len(payload) != length:
        raise EOFError("truncated frame payload")
    return first & 15, payload

def main():
    # Ephemeral port selection; a bind collision is a real test failure.
    with socket.socket() as probe:
        probe.bind((HOST, 0))
        port = probe.getsockname()[1]
    env = dict(os.environ, MIO_TEST_PORT=str(port))
    env.pop("MIO_API_KEY", None)
    log = Path(sys.argv[1])
    with log.open("wb") as output:
        server = subprocess.Popen(["yottadb", "-run", "MIONETT"], env=env,
                                  stdout=output, stderr=subprocess.STDOUT,
                                  start_new_session=True)
        try:
            deadline = time.monotonic() + 20
            while time.monotonic() < deadline:
                if server.poll() is not None:
                    raise RuntimeError("listener exited before becoming ready")
                try:
                    status, body = http(port, "/healthz")
                    if status == 200:
                        break
                except (OSError, httpclient.HTTPException):
                    time.sleep(0.25)
            else:
                raise TimeoutError("health endpoint did not become ready")
            check(status == 200 and json.loads(body)["status"] == "ok", "health")
            check(http(port, "/") == (200, b"Hello from MIOWS"), "default M route")
            check(http(port, "/readyz")[0] == 200, "readiness")
            check(http(port, "/render") == (200, b"<h1>Hello MUMPS</h1>"), "MIOTPL HTTP rendering")
            check(http(port, "/missing")[0] == 404, "unknown HTTP route")
            check(http(port, "/bench")[0] == 404, "benchmark not exposed")
            check(http(port, "/metrics")[0] in (401, 404), "metrics not exposed")
            check(http(port, "/api/private")[0] == 401, "protected route without key")
            check(http(port, "/api/private", headers={"X-Api-Key": "change-me"})[0] == 401,
                  "default key rejected")
            for path, version, want in [("/ws", "13", 404), ("/api/test-ws", "13", 401),
                                        ("/test-ws", "12", 400)]:
                sock, reader, status, _ = upgrade(port, path, version)
                with sock, reader:
                    check(status == want, f"upgrade {path} v{version}: {want}")
            sock, reader, status, headers = upgrade(port, "/test-ws")
            with sock, reader:
                expected = base64.b64encode(hashlib.sha1((KEY + GUID).encode()).digest()).decode()
                check(status == 101 and headers.get("sec-websocket-accept") == expected,
                      "registered WebSocket handshake")
                frame(sock, 9, b"ping")
                check(receive(reader) == (10, b"ping"), "masked ping / pong")
                frame(sock, 9, b"split ping", split=True)
                check(receive(reader) == (10, b"split ping"), "split TCP frame ping / pong")
                frame(sock, 1, b"hello")
                check(receive(reader) == (1, b"hello"), "text echo")
                binary = bytes([0, 128, 255, 195, 169, 13, 10])
                frame(sock, 9, binary)
                check(receive(reader) == (10, binary), "binary ping / pong")
                utf8 = "MUMPS café 世界".encode("utf-8")
                frame(sock, 1, utf8)
                check(receive(reader) == (1, utf8), "UTF-8 text echo")
                extended = b"x" * 300
                frame(sock, 1, extended)
                check(receive(reader) == (1, extended), "extended frame length echo")
                frame(sock, 8, b"\x03\xe8")
                check(receive(reader) == (8, b"\x03\xe8"), "close handshake")
            subprocess.run(["yottadb", "-run", "stop^MIO"], env=env, check=True, timeout=10)
            check(server.wait(timeout=10) == 0, "listener exits on stop")
            with socket.socket() as probe:
                probe.settimeout(1)
                check(probe.connect_ex((HOST, port)) != 0, "listener socket closed")
        except BaseException:
            print("Sanitized network diagnostics:", flush=True)
            subprocess.run(["yottadb", "-run", "DIAG^MIONETT"], env=env,
                           check=False, timeout=10)
            raise
        finally:
            if server.poll() is None:
                os.killpg(server.pid, signal.SIGTERM)
                try:
                    server.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    os.killpg(server.pid, signal.SIGKILL)
                    server.wait(timeout=5)

if __name__ == "__main__":
    main()
