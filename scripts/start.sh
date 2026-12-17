#!/usr/bin/env bash
#
# start.sh — build (if needed) and start the Jenkins lab.
#
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

echo "==> Building the Jenkins image (first run can take a few minutes)..."
docker compose build

echo "==> Starting Jenkins..."
docker compose up -d

echo "==> Waiting for Jenkins to accept connections on http://localhost:8080 ..."
./scripts/verify.sh || {
    echo "Jenkins did not become ready in time. Check logs with:"
    echo "  docker compose logs -f jenkins"
    exit 1
}

echo
echo "✅ Jenkins is up:  http://localhost:8080"
echo "   Get the initial admin password with:"
echo "     ./scripts/setup.sh"
