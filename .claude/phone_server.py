"""Serves the web build to a phone on the same Wi-Fi, for development only.

One address answers both http:// and https://, since a browser may insist on
either, and passes /api/ on to the API on this Mac, so there is one origin and
one certificate to accept. Usage: phone_server.py PORT BUILD_DIR API_PORT
"""
import functools
import gzip
import http.client
import http.server
import io
import pathlib
import socket
import ssl
import subprocess
import sys
from functools import partial

PORT, ROOT, API_PORT = int(sys.argv[1]), sys.argv[2], int(sys.argv[3])
HOST = subprocess.check_output(["scutil", "--get", "LocalHostName"], text=True).strip().lower() + ".local"
APP_ORIGIN = f"http://{HOST}:{PORT}"  # what the API is started with
CERT = pathlib.Path("apps/mobile/build/phone-cert")
HOP = {"connection", "keep-alive", "transfer-encoding", "content-length", "host"}


def lan_ip():
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        s.connect(("192.0.2.1", 9))  # sends nothing, only picks the interface
        return s.getsockname()[0]


IP = lan_ip()


def tls():
    """A fresh certificate per start: the address of this Mac can change."""
    CERT.mkdir(parents=True, exist_ok=True)
    key, crt = CERT / "key.pem", CERT / "cert.pem"
    subprocess.run(
        ["openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "90", "-subj", f"/CN={HOST}",
         "-addext", f"subjectAltName=DNS:{HOST},DNS:localhost,IP:{IP},IP:127.0.0.1",
         "-addext", "extendedKeyUsage=serverAuth", "-keyout", str(key), "-out", str(crt)],
        check=True, capture_output=True)
    key.chmod(0o600)
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    ctx.load_cert_chain(crt, key)
    return ctx


@functools.lru_cache(maxsize=16)
def zipped(path, mtime):
    return gzip.compress(pathlib.Path(path).read_bytes(), 6)


class Handler(http.server.SimpleHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    timeout = 30

    def api(self):
        size = int(self.headers.get("Content-Length") or 0)
        headers = {k: v for k, v in self.headers.items() if k.lower() not in HOP}
        # The page's own origin only: another site keeps its own and is refused.
        if self.headers.get("Origin") in {f"{s}://{h}:{PORT}" for s in ("http", "https") for h in (HOST, IP, "localhost")}:
            headers["Origin"] = APP_ORIGIN
        up = http.client.HTTPConnection("127.0.0.1", API_PORT, timeout=30)
        try:
            up.request(self.command, self.path, self.rfile.read(size) if size else None, headers)
            r = up.getresponse()
            body = r.read()
        except OSError:
            self.send_error(502, "API is not running")
            return
        finally:
            up.close()
        self.send_response(r.status)
        for k, v in r.getheaders():
            if k.lower() not in HOP:
                self.send_header(k, v)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        self.api() if self.path.startswith("/api/") else super().do_GET()

    def send_head(self):
        """Compressed like the real host: the app is 12 MB plain, a third of it zipped."""
        path = self.translate_path(self.path)
        if not path.endswith((".js", ".wasm", ".ttf", ".otf")) or not pathlib.Path(path).is_file() \
                or "gzip" not in self.headers.get("Accept-Encoding", ""):
            return super().send_head()
        mtime = pathlib.Path(path).stat().st_mtime
        tag = f'"{mtime}"'
        fresh = self.headers.get("If-None-Match") == tag
        body = b"" if fresh else zipped(path, mtime)
        self.send_response(304 if fresh else 200)
        self.send_header("ETag", tag)
        if not fresh:
            self.send_header("Content-Type", self.guess_type(path))
            self.send_header("Content-Encoding", "gzip")
            self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        return io.BytesIO(body)

    def end_headers(self):
        if not self.path.startswith("/api/"):
            self.send_header("Cache-Control", "no-cache")
        super().end_headers()

    do_POST = do_PATCH = do_PUT = do_DELETE = api


class Server(http.server.ThreadingHTTPServer):
    daemon_threads = True

    def finish_request(self, request, address):
        request.settimeout(10)
        if request.recv(1, socket.MSG_PEEK) == b"\x16":  # a TLS hello
            request = CTX.wrap_socket(request, server_side=True)
        super().finish_request(request, address)

    def handle_error(self, request, address):
        if not isinstance(sys.exc_info()[1], (OSError, ssl.SSLError)):
            super().handle_error(request, address)


CTX = tls()
print(f"phone: {APP_ORIGIN} or https://{IP}:{PORT}", flush=True)
Server(("0.0.0.0", PORT), partial(Handler, directory=ROOT)).serve_forever()
