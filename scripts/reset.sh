#!/usr/bin/env bash
#
# reset.sh — DESTRUCTIVE: wipe the lab's persistent Jenkins data for a clean
# start. Requires explicit typed confirmation. Only ever touches resources
# that belong to THIS lab (by their fixed names). Never prunes global volumes.
#
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

VOLUME_NAME="jenkins-failure-lab_home"   # from docker-compose.yml
DEPLOY_DIR="evidence/deploy"

cat <<EOF
=====================================================================
 ⚠️  LAB RESET — this will PERMANENTLY DELETE the following:
     - Docker volume:  ${VOLUME_NAME}  (all Jenkins jobs/config/history)
     - Local dir:      ${DEPLOY_DIR}/   (local deploy artifacts)

 It will NOT touch any other Docker volumes, containers, images, or
 files outside this lab.
=====================================================================
EOF

read -r -p "Type exactly 'RESET' to confirm: " answer
if [ "${answer}" != "RESET" ]; then
    echo "Aborted. Nothing was deleted."
    exit 0
fi

echo "==> Stopping and removing lab container + network (volume kept for now)..."
docker compose down || true

echo "==> Removing the lab's Jenkins home volume (${VOLUME_NAME})..."
if docker volume inspect "${VOLUME_NAME}" >/dev/null 2>&1; then
    docker volume rm "${VOLUME_NAME}"
    echo "    Removed volume ${VOLUME_NAME}."
else
    echo "    Volume ${VOLUME_NAME} not found (already clean)."
fi

echo "==> Clearing local deploy artifacts (${DEPLOY_DIR})..."
if [ -d "${DEPLOY_DIR}" ]; then
    rm -rf "${DEPLOY_DIR:?}/"*
    echo "    Cleared ${DEPLOY_DIR}."
fi

echo "✅ Reset complete. Run ./scripts/start.sh for a fresh Jenkins."
