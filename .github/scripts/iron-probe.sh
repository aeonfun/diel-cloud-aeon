#!/usr/bin/env bash
# One real request through iron-proxy: an open port does not prove it can reach
# anything. On some runners api.github.com resolves to a loopback address, which
# the proxy refuses (upstream_deny_cidrs), so every GitHub call got a 502.
#
# Usage: iron-probe.sh <ca.crt> [audit.jsonl]
# Exit 0 = GitHub answered through the proxy. Exit 1 = it did not, with the
# reason on stdout. Env: IRON_PROBE_PROXY, IRON_PROBE_URL, IRON_PROBE_TRIES,
# IRON_PROBE_DELAY (tests).
set -uo pipefail

ca="${1:?CA certificate path required}"
log="${2:-}"
proxy="${IRON_PROBE_PROXY:-http://127.0.0.1:8080}"
# iron-report.mjs skips api.github.com/zen rows as this probe: keep in sync.
url="${IRON_PROBE_URL:-https://api.github.com/zen}"
tries="${IRON_PROBE_TRIES:-3}"

code=000
for ((i = 1; i <= tries; i++)); do
  code=$(curl -s -o /dev/null -w '%{http_code}' --connect-timeout 5 --max-time 10 \
    --noproxy '' --proxy "$proxy" --cacert "$ca" "$url") || code=000
  # Any 2xx-4xx is an answer from GitHub (a shared runner IP can be rate limited).
  # 000 and 5xx are what a proxy that cannot reach it returns.
  case "$code" in
    [234]??) echo "proxy probe ok (http ${code}, try ${i})"; exit 0 ;;
  esac
  [ "$i" -lt "$tries" ] && sleep "${IRON_PROBE_DELAY:-2}"
done

host="${url#*://}"; host="${host%%[/:]*}"
why=""
[ -f "$log" ] && why=$(jq -Rr 'fromjson? | objects | .error // empty' "$log" 2>/dev/null | tail -1)
echo "http ${code} after ${tries} tries${why:+: ${why:0:200}}"
# Where the name came from, so the next occurrence explains itself.
addrs=$(getent ahosts "$host" 2>/dev/null | awk '{print $1}' | sort -u | tr '\n' ' ') || true
echo "resolver: ${host} -> ${addrs:-unknown}"
echo "hosts file: $(grep -F -- "$host" /etc/hosts 2>/dev/null || echo "no ${host} entry")"
exit 1
