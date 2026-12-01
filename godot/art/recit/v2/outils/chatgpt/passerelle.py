# Passerelle locale : sert SERVE (jpg/png/html) et reçoit des POST dans IN. Port 8767.
import http.server, os, re, sys
IN, SERVE = sys.argv[1], sys.argv[2]
TYPES={'jpg':'image/jpeg','png':'image/png','html':'text/html; charset=utf-8','webp':'image/webp'}
class H(http.server.BaseHTTPRequestHandler):
    def _cors(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "*")
        self.send_header("Access-Control-Allow-Private-Network", "true")
    def do_OPTIONS(self):
        self.send_response(204); self._cors(); self.end_headers()
    def do_POST(self):
        name = re.sub(r"[^A-Za-z0-9_.-]", "_", self.path.strip("/"))[:120] or "img"
        n = int(self.headers.get("Content-Length", 0))
        open(os.path.join(IN, name), "wb").write(self.rfile.read(n))
        self.send_response(200); self._cors(); self.end_headers(); self.wfile.write(b"ok")
    def do_GET(self):
        name = re.sub(r"[^A-Za-z0-9_.-]", "_", self.path.split('?')[0].strip("/")) or "pont.html"
        ext = name.rsplit('.',1)[-1]; f = os.path.join(SERVE, name)
        if ext not in TYPES or not os.path.isfile(f):
            self.send_response(404); self._cors(); self.end_headers(); return
        self.send_response(200); self._cors(); self.send_header("Content-Type", TYPES[ext]); self.end_headers(); self.wfile.write(open(f,"rb").read())
    def log_message(self, *a): pass
http.server.HTTPServer(("127.0.0.1", 8767), H).serve_forever()
