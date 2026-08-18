#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PID_FILE="${XCACHE_PID_FILE:-$REPO_ROOT/data/run/xrootd.pid}"

if [ -f "$PID_FILE" ]; then
  pid="$(cat "$PID_FILE")"
  if kill -0 "$pid" 2>/dev/null; then
    echo "[stop-xcache.sh] Stopping xrootd (pid $pid)"
    kill "$pid"
    exit 0
  fi
  echo "[stop-xcache.sh] Stale pid file: $PID_FILE"
fi

if pkill -x xrootd 2>/dev/null; then
  echo "[stop-xcache.sh] Stopped xrootd process(es)."
else
  echo "[stop-xcache.sh] No running xrootd process found."
fi
