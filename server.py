import http.server


class DevGameHandler(http.server.SimpleHTTPRequestHandler):
    extensions_map = {
        **http.server.SimpleHTTPRequestHandler.extensions_map,
        ".wasm": "application/wasm",
        ".pck": "application/octet-stream",
    }

    def end_headers(self):
        path_no_q = self.path.split("?", 1)[0].lower()
        if path_no_q.endswith((".png", ".jpg", ".jpeg", ".webp", ".wasm", ".pck")):
            self.send_header("Cache-Control", "public, max-age=3600")
        else:
            self.send_header("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0")
            self.send_header("Pragma", "no-cache")
        self.send_header("Connection", "close")
        super().end_headers()


if __name__ == "__main__":
    server = http.server.ThreadingHTTPServer(("0.0.0.0", 8091), DevGameHandler)
    print("Servidor multihilo iniciado en http://localhost:8091")
    server.serve_forever()
