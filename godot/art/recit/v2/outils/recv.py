# Petit récepteur local : la page Midjourney POST les octets d'une image, on les écrit dans OUT.
import http.server, os, re, sys
OUT = sys.argv[1]
class H(http.server.BaseHTTPRequestHandler):
    def _cors(self):
        self.send_header("Access-Control-Allow-Origin", "https://www.midjourney.com")
        self.send_header("Access-Control-Allow-Methods", "POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "*")
        self.send_header("Access-Control-Allow-Private-Network", "true")
    def do_OPTIONS(self):
        self.send_response(204); self._cors(); self.end_headers()
    def do_POST(self):
        name = re.sub(r"[^A-Za-z0-9_.-]", "_", self.path.strip("/"))[:120] or "img"
        n = int(self.headers.get("Content-Length", 0))
        if n > 40_000_000: self.send_response(413); self._cors(); self.end_headers(); return
        data = self.rfile.read(n)
        with open(os.path.join(OUT, name), "wb") as f: f.write(data)
        self.send_response(200); self._cors(); self.end_headers(); self.wfile.write(b"ok")
    def do_GET(self):
        name = re.sub(r"[^A-Za-z0-9_.-]", "_", self.path.strip("/"))
        f = os.path.join(os.path.dirname(os.path.abspath(__file__)), name)
        if not name.endswith(".json") or not os.path.isfile(f):
            self.send_response(404); self._cors(); self.end_headers(); return
        data = open(f, "rb").read()
        self.send_response(200); self._cors(); self.send_header("Content-Type", "application/json"); self.end_headers(); self.wfile.write(data)
    def log_message(self, *a): pass
http.server.HTTPServer(("127.0.0.1", 8765), H).serve_forever()
