#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CMD_FILE="${1:-$REPO_ROOT/data/benchmark-commands.txt}"
LOG_FILE="${2:-$REPO_ROOT/data/logs/xrdcp-run.log}"

mkdir -p "$(dirname "$LOG_FILE")"

if [ ! -f "$CMD_FILE" ]; then
  echo "[run-xrdcp-commands.sh] Missing command file: $CMD_FILE"
  echo "Generate it with: scripts/make-benchmark-commands.sh"
  exit 1
fi

{
  echo "============================================================"
  echo "[run-xrdcp-commands.sh] Command file : $CMD_FILE"
  echo "[run-xrdcp-commands.sh] Date         : $(date)"
  echo "============================================================"
  echo
} | tee "$LOG_FILE"

i=0
while IFS= read -r line; do
  line="${line%%#*}"
  line="$(echo "$line" | awk '{$1=$1; print}')"
  [ -z "$line" ] && continue
  if [[ "$line" != *xrdcp* ]] || [[ "$line" != *root://* ]]; then
    continue
  fi

  i=$((i + 1))
  {
    echo "------------------------------------------------------------"
    echo "[$i] $line"
    echo "------------------------------------------------------------"
  } | tee -a "$LOG_FILE"

  bash -lc "$line" 2>&1 | tee -a "$LOG_FILE"
done < "$CMD_FILE"

echo | tee -a "$LOG_FILE"
echo "[run-xrdcp-commands.sh] Done. Ran $i command(s). Log: $LOG_FILE" | tee -a "$LOG_FILE"
