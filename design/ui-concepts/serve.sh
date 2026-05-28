#!/usr/bin/env bash
cd "$(dirname "$0")"
PORT="${1:-8765}"
echo "Cube-X UI concepts → http://127.0.0.1:${PORT}/"
echo "  概念画廊: http://127.0.0.1:${PORT}/index.html"
echo "  软萌全套: http://127.0.0.1:${PORT}/soft-companion-system.html"
echo "  Apple全套: http://127.0.0.1:${PORT}/apple-light-system.html"
exec python3 -m http.server "$PORT" --bind 127.0.0.1
