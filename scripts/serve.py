#!/usr/bin/env python3
# Dev server: serves article.pdf with no-cache headers and an
# auto-reloading wrapper page that polls for file changes. Any other
# path is served as a regular file lookup against the repo root, so
# you can hit e.g. /font-demo.pdf or /drawings/pot.png directly.
import mimetypes
import os
import sys
import urllib.parse
from http.server import HTTPServer, BaseHTTPRequestHandler
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
PDF_PATH = "article.pdf"

INDEX_HTML = """<!doctype html>
<html><head><title>article preview</title>
<style>
  html, body { margin: 0; height: 100%; background: #222; }
  iframe { width: 100%; height: 100%; border: 0; }
</style>
</head><body>
<iframe id="pdf" src="/article.pdf"></iframe>
<script>
let last = null;
async function poll() {
  try {
    const r = await fetch("/mtime", { cache: "no-store" });
    const m = await r.text();
    if (last === null) { last = m; }
    else if (m !== last) {
      last = m;
      document.getElementById("pdf").src = "/article.pdf?v=" + m;
    }
  } catch (e) {}
}
setInterval(poll, 750);
poll();
</script>
</body></html>
"""


class Handler(BaseHTTPRequestHandler):
    def _send(self, status, body, content_type):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store, must-revalidate")
        self.send_header("Pragma", "no-cache")
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path in ("/", "/index.html"):
            return self._send(200, INDEX_HTML.encode(), "text/html; charset=utf-8")
        if self.path == "/mtime":
            try:
                m = str(os.path.getmtime(PDF_PATH))
            except FileNotFoundError:
                m = "0"
            return self._send(200, m.encode(), "text/plain")
        if self.path == "/article.pdf":
            try:
                m = str(os.path.getmtime(PDF_PATH))
            except FileNotFoundError:
                self.send_error(404)
                return
            self.send_response(302)
            self.send_header("Location", "/article.pdf?v=" + m)
            self.send_header("Cache-Control", "no-store, must-revalidate")
            self.end_headers()
            return
        if self.path.startswith("/article.pdf"):
            try:
                with open(PDF_PATH, "rb") as f:
                    data = f.read()
            except FileNotFoundError:
                self.send_error(404)
                return
            return self._send(200, data, "application/pdf")

        # Generic file fallback: serve any file under the repo root by
        # relative path. Strip query string, URL-decode, then resolve
        # and confirm the target stays inside REPO_ROOT.
        rel = urllib.parse.unquote(self.path.lstrip("/").split("?", 1)[0])
        target = (REPO_ROOT / rel).resolve()
        try:
            target.relative_to(REPO_ROOT)
        except ValueError:
            self.send_error(403)
            return
        if target.is_dir():
            if not self.path.split("?", 1)[0].endswith("/"):
                self.send_response(301)
                self.send_header("Location", self.path + "/")
                self.end_headers()
                return
            return self._send(200, self._index(target).encode(), "text/html; charset=utf-8")
        if not target.is_file():
            self.send_error(404)
            return
        ctype, _ = mimetypes.guess_type(str(target))
        if ctype is None:
            ctype = "application/octet-stream"
        with open(target, "rb") as f:
            data = f.read()
        return self._send(200, data, ctype)

    def _index(self, target: Path) -> str:
        rel = target.relative_to(REPO_ROOT)
        prefix = "/" if str(rel) == "." else "/" + str(rel) + "/"
        entries = sorted(target.iterdir(), key=lambda p: (p.is_file(), p.name))
        rows = []
        if target != REPO_ROOT:
            rows.append('<li><a href="../">../</a></li>')
        for p in entries:
            name = p.name + ("/" if p.is_dir() else "")
            rows.append(f'<li><a href="{urllib.parse.quote(p.name)}{"/" if p.is_dir() else ""}">{name}</a></li>')
        return (
            f"<!doctype html><html><head><title>{prefix}</title>"
            "<style>body{font-family:system-ui,sans-serif;margin:2em}"
            "li{margin:.2em 0}a{text-decoration:none}</style></head>"
            f"<body><h2>{prefix}</h2><ul>{''.join(rows)}</ul></body></html>"
        )

    def log_message(self, fmt, *args):
        pass  # quiet


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8765
    print(f"serving on http://0.0.0.0:{port}/", flush=True)
    HTTPServer(("0.0.0.0", port), Handler).serve_forever()
