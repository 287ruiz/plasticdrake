#!/bin/sh
# Servidor local, solo accesible desde esta computadora.
# Uso: sh scripts/serve.sh [carpeta] [puerto]
set -eu
DIR=${1:-.}; PORT=${2:-8080}
cd "$DIR"
echo "http://localhost:$PORT  (Ctrl+C para terminar)"
if command -v python3 >/dev/null 2>&1; then exec python3 -m http.server "$PORT" --bind 127.0.0.1
elif command -v ruby >/dev/null 2>&1; then exec ruby -run -e httpd . -p "$PORT" -b 127.0.0.1
elif command -v php >/dev/null 2>&1; then exec php -S "127.0.0.1:$PORT"
else echo "Hace falta python3, ruby o php" >&2; exit 1; fi
