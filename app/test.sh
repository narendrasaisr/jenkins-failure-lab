#!/usr/bin/env bash
#
# Sample-app validation test.
# This is the "unit test" the Test stage runs. It is deterministic:
# it passes when app/index.html exists and contains the required markers.
#
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INDEX="${APP_DIR}/index.html"

echo "[test] Validating sample application..."

fail() { echo "[test] FAIL: $1" >&2; exit 1; }

# 1. The HTML file must exist.
[ -f "${INDEX}" ] || fail "index.html not found at ${INDEX}"

# 2. It must be a valid-ish HTML document.
grep -qi "<!DOCTYPE html>" "${INDEX}" || fail "missing <!DOCTYPE html>"
grep -qi "<title>"          "${INDEX}" || fail "missing <title> tag"

# 3. It must contain the version placeholder or an injected version.
grep -qE "Build version:" "${INDEX}" || fail "missing 'Build version:' line"

echo "[test] All checks passed ✅"
exit 0
