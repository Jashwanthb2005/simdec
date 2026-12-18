#!/usr/bin/env bash
set -Eeuo pipefail

export PORT="${PORT:-10000}"
export MODEL_SERVICE_URL=http://127.0.0.1:8000
export NODE_ENV=production
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 NUMEXPR_NUM_THREADS=1
export NODE_OPTIONS="--max-old-space-size=128"

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
python_bin="${PYTHON_BIN:-/opt/venv/bin/python}"
model_pid=""
app_pid=""
cleanup() {
  for pid in "$app_pid" "$model_pid"; do
    if [[ -n "$pid" ]]; then kill "$pid" 2>/dev/null || true; fi
  done
  wait 2>/dev/null || true
}
trap cleanup EXIT
trap 'exit 143' TERM
trap 'exit 130' INT

(cd "$root/model_service"; exec "$python_bin" -m uvicorn main:app --host 127.0.0.1 --port 8000 --workers 1 --limit-concurrency 4) &
model_pid=$!

for ((i=0; i<120; i++)); do
  if curl -fsS --max-time 2 http://127.0.0.1:8000/health >/dev/null 2>&1; then
    break
  fi
  if ! kill -0 "$model_pid" 2>/dev/null; then
    echo "Model process exited before it became ready." >&2
    exit 1
  fi
  sleep 1
done
curl -fsS --max-time 2 http://127.0.0.1:8000/health >/dev/null

(cd "$root/server"; exec node index.js) &
app_pid=$!

# If either application process exits, terminate both and let the host restart.
wait -n "$model_pid" "$app_pid"
exit 1
