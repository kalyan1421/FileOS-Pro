#!/usr/bin/env python3
"""Tiny SPA-aware static file server for previewing the Flutter web build.

Serves files under build/web, falling back to index.html for any path that
doesn't map to a file on disk (required for PathUrlStrategy routing)."""

import http.server
import os
import socketserver
import sys
from pathlib import Path


PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8765
ROOT = Path(__file__).resolve().parent.parent / "build" / "web"


class SpaHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(ROOT), **kwargs)

    def do_GET(self):
        # Strip query string for the on-disk lookup.
        path = self.path.split("?", 1)[0].split("#", 1)[0]
        candidate = ROOT / path.lstrip("/")
        if path != "/" and not candidate.exists():
            # Fall back to index.html so the Flutter app handles the route.
            self.path = "/index.html"
        return super().do_GET()

    def log_message(self, format, *args):
        sys.stderr.write("%s - %s\n" % (self.address_string(), format % args))


if __name__ == "__main__":
    socketserver.TCPServer.allow_reuse_address = True
    with socketserver.TCPServer(("127.0.0.1", PORT), SpaHandler) as httpd:
        print(f"Serving {ROOT} on http://127.0.0.1:{PORT}/")
        httpd.serve_forever()
