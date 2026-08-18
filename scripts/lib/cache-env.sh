#!/usr/bin/env bash
# Shared helpers for XCache scripts.

detect_xcache_host() {
  local host
  host="$(ip -4 route get 1.1.1.1 2>/dev/null | awk '/src/ {print $7; exit}')"
  if [ -z "${host}" ]; then
    host="$(hostname -I | tr ' ' '\n' | awk '/^10\./ {print; exit}')"
  fi
  if [ -z "${host}" ]; then
    host="$(hostname -I | awk '{print $1}')"
  fi
  if [ -z "${host}" ]; then
    host="localhost"
  fi
  echo "$host"
}

export_xcache_addr() {
  export XCACHE_PORT="${XCACHE_PORT:-1094}"
  export XCACHE_HOST="${XCACHE_HOST:-$(detect_xcache_host)}"
  export XCACHE_ADDR="${XCACHE_HOST}:${XCACHE_PORT}"
}

rewrite_origin_to_cache_url() {
  local url="$1"
  export_xcache_addr
  echo "${url/root:\/\/eospublic.cern.ch/root:\/\/${XCACHE_ADDR}}"
}

extract_root_url() {
  local line="$1"
  local tok
  line="${line%%#*}"
  line="$(echo "$line" | awk '{$1=$1; print}')"
  [ -z "$line" ] && return 1
  for tok in $line; do
    tok="${tok%\"}"; tok="${tok#\"}"
    tok="${tok%\'}"; tok="${tok#\'}"
    if [[ "$tok" == root://* ]]; then
      echo "$tok"
      return 0
    fi
  done
  return 1
}
