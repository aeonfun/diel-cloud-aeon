#!/usr/bin/env bash
# Egress proxy health: the real-request probe (iron-probe.sh), the audit-log report
# (iron-report.mjs) and the action's audit = fail-open / enforce = fail-closed split.
# shellcheck disable=SC2015
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TMP="$(mktemp -d)"
SRV=""
trap '[ -n "$SRV" ] && kill "$SRV" 2>/dev/null; rm -rf "$TMP"' EXIT
fail=0
pass() { echo "ok   - $1"; }
bad() { echo "FAIL - $1"; fail=1; }

# Fake proxy: answers request n with the n-th code of $TMP/codes (last one repeats).
cat > "$TMP/proxy.mjs" <<'JS'
import http from "node:http";
import { readFileSync, writeFileSync } from "node:fs";
const dir = process.argv[2];
http.createServer((req, res) => {
  const codes = readFileSync(`${dir}/codes`, "utf8").trim().split(" ");
  const n = Number(readFileSync(`${dir}/n`, "utf8"));
  writeFileSync(`${dir}/n`, String(n + 1));
  res.writeHead(Number(codes[Math.min(n, codes.length - 1)]));
  res.end();
}).listen(0, "127.0.0.1", function () { writeFileSync(`${dir}/port`, String(this.address().port)); });
JS
echo 0 > "$TMP/n"; echo 200 > "$TMP/codes"
node "$TMP/proxy.mjs" "$TMP" & SRV=$!
for _ in $(seq 1 50); do [ -s "$TMP/port" ] && break; sleep 0.1; done
: > "$TMP/ca.crt"

DENY='{"level":"ERROR","msg":"request","audit":{"host":"api.github.com","path":"/graphql","action":"error","status_code":502},"error":"dial tcp 127.0.0.2:443: denied by upstream_deny_cidrs: 127.0.0.2 in 127.0.0.0/8"}'
{ echo 'plain startup noise'; echo "$DENY"; } > "$TMP/deny.jsonl"

# <name> <codes> <want rc> <want requests>
probe_case() {
  echo 0 > "$TMP/n"; echo "$2" > "$TMP/codes"
  OUT=$(IRON_PROBE_PROXY="http://127.0.0.1:$(cat "$TMP/port")" IRON_PROBE_URL=http://api.github.com/zen \
    IRON_PROBE_DELAY=0 bash "$ROOT/.github/scripts/iron-probe.sh" "$TMP/ca.crt" "$TMP/deny.jsonl"); local rc=$?
  [ "$rc" = "$3" ] && [ "$(cat "$TMP/n")" = "$4" ] && pass "probe: $1" || bad "probe: $1 (rc $rc, $(cat "$TMP/n") requests): $OUT"
}
probe_case "200 passes at once" "200" 0 1
probe_case "rate limit is an answer" "403" 0 1
probe_case "one 502 then 200 recovers" "502 200" 0 2
probe_case "steady 502 fails after 3 tries" "502" 1 3
grep -q 'denied by upstream_deny_cidrs' <<<"$OUT" && grep -q '^resolver: api.github.com' <<<"$OUT" \
  && pass "probe: failure names the proxy error and the resolver answer" || bad "probe: reason missing: $OUT"
IRON_PROBE_PROXY=http://127.0.0.1:1 IRON_PROBE_URL=http://api.github.com/zen IRON_PROBE_DELAY=0 \
  bash "$ROOT/.github/scripts/iron-probe.sh" "$TMP/ca.crt" >/dev/null && bad "probe: dead port passed" || pass "probe: dead port fails"

report() { node "$ROOT/.github/scripts/iron-report.mjs" "$1"; }
# <name> <jq expression over the report> <file>
report_case() { report "$3" | jq -e "$2" >/dev/null && pass "report: $1" || bad "report: $1: $(report "$3")"; }
report_case "refused dial flags egress_error" '.flag == "egress_error" and .errors[0].host == "api.github.com" and .errors[0].refused == 1' "$TMP/deny.jsonl"
jq -c '.audit.path = "/zen"' <<<"$DENY" > "$TMP/zen.jsonl"
report_case "the probe's own row is ignored" '.flag == null and .errors == []' "$TMP/zen.jsonl"
jq -c '.error = "read: connection reset by peer"' <<<"$DENY" > "$TMP/reset.jsonl"
report_case "a reset is listed, not flagged" '.flag == null and .errors[0].count == 1' "$TMP/reset.jsonl"
{ echo "$DENY"; echo '{"msg":"request","audit":{"host":"evil.example:443","action":"reject"}}'; } > "$TMP/both.jsonl"
report_case "a reject still wins the flag" '.flag == "egress_blocked" and .hosts[0].host == "evil.example" and (.errors | length) == 1' "$TMP/both.jsonl"
report_case "no log is clean" '.flag == null and .hosts == [] and .errors == []' "$TMP/none.jsonl"

# --- The action's "Export proxy env" step, verbatim ---------------------------
awk '
  /^    - name: / { on = ($0 ~ /Export proxy env$/) }
  on && /^      run: \|$/ { body = 1; next }
  on && body { sub(/^        /, ""); print }
' "$ROOT/.github/actions/egress-audit/action.yml" \
  | awk -v f="$TMP/skill-error.txt" '{ gsub(/\/tmp\/skill-error\.txt/, f); print }' > "$TMP/export.sh"
grep -q 'refusing to run without it' "$TMP/export.sh" || { echo "FAIL: action extraction anchor drifted"; exit 1; }
# The step uses bash 4 syntax (runners have bash 5); macOS /bin/bash is 3.2.
if [ "${BASH_VERSINFO[0]}" -ge 4 ]; then
  # <mode> <up> <want rc> <want proxy exported 0|1>
  export_case() {
    : > "$TMP/env"
    EGRESS_MODE="$1" IRON_AUDIT_UP="$2" RUNNER_TEMP="$TMP" GITHUB_ENV="$TMP/env" "$BASH" -e "$TMP/export.sh" >/dev/null 2>&1; local rc=$?
    [ "$rc" = "$3" ] && [ "$(grep -c '^HTTPS_PROXY=' "$TMP/env")" = "$4" ] \
      && pass "action: mode=$1 up=$2 -> rc $3, proxy $4" || bad "action: mode=$1 up=$2 -> rc $rc: $(cat "$TMP/env")"
  }
  export_case audit 0 0 0
  export_case audit 1 0 1
  export_case enforce 0 1 0
  export_case Enforce 0 1 0
  export_case enforce 1 0 1
else
  echo "skip - action step needs bash 4+"
fi

echo "---"
[ "$fail" -eq 0 ] && echo "ALL PASS" || echo "SOME FAILED"
exit "$fail"
