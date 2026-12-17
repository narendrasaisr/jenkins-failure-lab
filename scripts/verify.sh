#!/usr/bin/env bash
#
# verify.sh — check that Jenkins is reachable on http://localhost:8080.
#
# Polls the login page until it responds (HTTP 200/403 both mean "up"),
# or times out. Exit 0 = ready, exit 1 = not ready.
#
set -euo pipefail

URL="http://localhost:8080/login"
MAX_TRIES=60       # 60 * 3s = up to 3 minutes
SLEEP_SECONDS=3

echo "==> Verifying Jenkins availability at ${URL}"

for i in $(seq 1 "${MAX_TRIES}"); do
    # Jenkins returns 200 or 403 on /login once the web server is up.
    code="$(curl -s -o /dev/null -w '%{http_code}' "${URL}" || echo 000)"
    if [ "${code}" = "200" ] || [ "${code}" = "403" ]; then
        echo "✅ Jenkins is UP (HTTP ${code}) after $((i * SLEEP_SECONDS))s."
        exit 0
    fi
    printf '   ... not ready yet (try %d/%d, HTTP %s)\r' "${i}" "${MAX_TRIES}" "${code}"
    sleep "${SLEEP_SECONDS}"
done

echo
echo "❌ Jenkins did not become ready within the timeout."
exit 1
