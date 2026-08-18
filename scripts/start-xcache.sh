#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${XCACHE_IMAGE:-$REPO_ROOT/xrootd-xcache.sif}"
CFG="${XCACHE_CFG:-$REPO_ROOT/config/xcache.cfg}"
DATA="${XCACHE_DATA:-$REPO_ROOT/data/cache}"
LOGS="${XCACHE_LOGS:-$REPO_ROOT/data/logs}"
RUN="${XCACHE_RUN:-$REPO_ROOT/data/run}"

mkdir -p "$DATA" "$LOGS" "$RUN"

if [ ! -f "$IMAGE" ]; then
  echo "[start-xcache.sh] Missing image: $IMAGE"
  echo "Build it with: apptainer build xrootd-xcache.sif xcache.def"
  exit 1
fi

if [ ! -f "$CFG" ]; then
  echo "[start-xcache.sh] Missing config: $CFG"
  exit 1
fi

echo "[start-xcache.sh] Image : $IMAGE"
echo "[start-xcache.sh] Config: $CFG"
echo "[start-xcache.sh] Cache : $DATA"
echo "[start-xcache.sh] Logs  : $LOGS"
echo "[start-xcache.sh] Starting XRootD XCache (foreground). Ctrl+C to stop."

exec apptainer exec \
  --bind "$DATA:/var/cache/xrootd" \
  --bind "$LOGS:/var/log/xrootd" \
  --bind "$RUN:/var/run/xrootd" \
  --bind "$CFG:/etc/xrootd/xcache.cfg" \
  "$IMAGE" \
  xrootd -c /etc/xrootd/xcache.cfg \
         -l /var/log/xrootd/xcache.log \
         -s /var/run/xrootd/xrootd.pid \
         -f
