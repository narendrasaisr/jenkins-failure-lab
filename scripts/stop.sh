#!/usr/bin/env bash
#
# stop.sh — stop the lab without deleting any data.
#
# This stops and removes the container + network created by compose, but
# PRESERVES the persistent jenkins_home volume (your jobs/config survive).
#
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

echo "==> Stopping the Jenkins lab (data volume is preserved)..."
docker compose down

echo "✅ Stopped. Your Jenkins home volume (jenkins-failure-lab_home) is intact."
echo "   Restart anytime with ./scripts/start.sh"
