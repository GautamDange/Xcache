#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=lib/cache-env.sh
source "$REPO_ROOT/scripts/lib/cache-env.sh"

INPUTS_FILE="${1:-$REPO_ROOT/scripts/benchmark-files.txt}"
RUN_TAG="${2:-run1}"
LOG_DIR="${XCACHE_LOGS:-$REPO_ROOT/data/logs}"
OUT_DIR="${BENCHMARK_DEST:-$REPO_ROOT/data/benchmark-downloads}"
LOG_FILE="$LOG_DIR/benchmark-${RUN_TAG}.log"

mkdir -p "$LOG_DIR" "$OUT_DIR"
export_xcache_addr

if [ ! -f "$INPUTS_FILE" ]; then
  echo "[run-benchmark.sh] File not found: $INPUTS_FILE"
  exit 1
fi

{
  echo "============================================================"
  echo "[run-benchmark.sh] Run tag     : $RUN_TAG"
  echo "[run-benchmark.sh] Input file  : $INPUTS_FILE"
  echo "[run-benchmark.sh] XCACHE_ADDR : $XCACHE_ADDR"
  echo "[run-benchmark.sh] Output dir  : $OUT_DIR"
  echo "[run-benchmark.sh] Date        : $(date)"
  echo "============================================================"
  echo
} | tee "$LOG_FILE"

i=0
while IFS= read -r line; do
  url="$(extract_root_url "$line" || true)"
  [ -z "${url:-}" ] && continue

  cache_url="$(rewrite_origin_to_cache_url "$url")"
  basename="$(basename "$url")"
  i=$((i + 1))

  {
    echo "------------------------------------------------------------"
    echo "[$i] File: $basename"
    echo "     Origin URL : $url"
    echo "     Cache URL  : $cache_url"
    echo "------------------------------------------------------------"
    echo "[cache miss] first transfer"
  } | tee -a "$LOG_FILE"

  ( cd "$OUT_DIR" && time xrdcp "$cache_url" "./${basename}" ) 2>&1 | tee -a "$LOG_FILE"

  {
    echo
    echo "[cache hit] repeated transfer"
  } | tee -a "$LOG_FILE"

  ( cd "$OUT_DIR" && time xrdcp "$cache_url" "./${basename}.warm" ) 2>&1 | tee -a "$LOG_FILE"
  echo | tee -a "$LOG_FILE"
done < "$INPUTS_FILE"

echo "[run-benchmark.sh] Finished $i file(s). Log: $LOG_FILE" | tee -a "$LOG_FILE"
