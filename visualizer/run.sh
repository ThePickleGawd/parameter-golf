#!/usr/bin/env bash
set -euo pipefail

PORT="${1:-8765}"
HOST="127.0.0.1"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# free the port if already in use
if lsof -ti:"$PORT" >/dev/null 2>&1; then
  echo "port $PORT busy — killing existing listener"
  lsof -ti:"$PORT" | xargs kill -9 2>/dev/null || true
  sleep 0.3
fi

URL="http://${HOST}:${PORT}/"
echo "serving ${DIR} at ${URL}"

# open browser after a short delay, in the background
( sleep 0.6
  if command -v open >/dev/null 2>&1; then open "$URL"
  elif command -v xdg-open >/dev/null 2>&1; then xdg-open "$URL"
  fi ) &

cd "$DIR"
exec python3 -m http.server "$PORT" --bind "$HOST"
