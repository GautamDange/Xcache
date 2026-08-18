#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=lib/cache-env.sh
source "$REPO_ROOT/scripts/lib/cache-env.sh"

INPUTS_FILE="${1:-$REPO_ROOT/scripts/benchmark-files.txt}"
OUT_FILE="${2:-$REPO_ROOT/data/benchmark-commands.txt}"
DEST_DIR="${BENCHMARK_DEST:-.}"

if [ ! -f "$INPUTS_FILE" ]; then
  echo "[make-benchmark-commands.sh] File not found: $INPUTS_FILE"
  exit 1
fi

export_xcache_addr
mkdir -p "$(dirname "$OUT_FILE")"
: > "$OUT_FILE"

echo "============================================================"
echo "[make-benchmark-commands.sh] Input  : $INPUTS_FILE"
echo "[make-benchmark-commands.sh] Output : $OUT_FILE"
echo "[make-benchmark-commands.sh] Cache  : $XCACHE_ADDR"
echo "============================================================"
echo

i=0
while IFS= read -r line; do
  url="$(extract_root_url "$line" || true)"
  [ -z "${url:-}" ] && continue
  cache_url="$(rewrite_origin_to_cache_url "$url")"
  i=$((i + 1))
  cmd="time xrdcp ${cache_url} ${DEST_DIR}"
  echo "[$i] $cmd"
  echo "$cmd" >> "$OUT_FILE"
done < "$INPUTS_FILE"

echo
echo "[make-benchmark-commands.sh] Wrote $i command(s) to $OUT_FILE"
