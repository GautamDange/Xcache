#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=lib/cache-env.sh
source "$REPO_ROOT/scripts/lib/cache-env.sh"

INPUTS_FILE="${1:-$REPO_ROOT/scripts/benchmark-files.txt}"

if [ ! -f "$INPUTS_FILE" ]; then
  echo "[print-cache-urls.sh] File not found: $INPUTS_FILE"
  exit 1
fi

export_xcache_addr

echo "============================================================"
echo "[print-cache-urls.sh] Input file  : $INPUTS_FILE"
echo "[print-cache-urls.sh] XCACHE_ADDR : $XCACHE_ADDR"
echo "============================================================"
echo

i=0
while IFS= read -r line; do
  url="$(extract_root_url "$line" || true)"
  [ -z "${url:-}" ] && continue
  i=$((i + 1))
  echo "[$i] $(rewrite_origin_to_cache_url "$url")"
done < "$INPUTS_FILE"
