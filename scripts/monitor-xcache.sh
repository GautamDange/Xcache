#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=lib/cache-env.sh
source "$REPO_ROOT/scripts/lib/cache-env.sh"

LOGS="${XCACHE_LOGS:-$REPO_ROOT/data/logs}"
LOG_FILE="${XCACHE_LOG_FILE:-$LOGS/xcache.log}"

export_xcache_addr

echo "============================================================"
echo "[monitor-xcache.sh] XCACHE_ADDR : ${XCACHE_ADDR}"
echo "[monitor-xcache.sh] Log file    : ${LOG_FILE}"
echo "============================================================"
echo

echo "--- xrootd process ---"
ps aux | grep '[x]rootd' || echo "(no xrootd process found)"
echo

if [ -f "$LOG_FILE" ]; then
  echo "--- last 20 log lines ---"
  tail -n 20 "$LOG_FILE"
  echo
else
  echo "[monitor-xcache.sh] Log file not found: $LOG_FILE"
fi

if command -v xrdfs >/dev/null 2>&1; then
  echo "--- xrdfs query stats ---"
  xrdfs "${XCACHE_ADDR}" query stats || true
else
  echo "[monitor-xcache.sh] xrdfs not found on PATH (available inside the container image)."
fi
