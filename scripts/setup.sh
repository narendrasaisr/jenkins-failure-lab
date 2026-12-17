#!/usr/bin/env bash
#
# setup.sh — one-time setup + "how to get the admin password" helper.
#
# Prints the secure first-run instructions. It does NOT print or store any
# password in a committed file; it reads the password live from the running
# container when asked.
#
set -euo pipefail

CONTAINER="jenkins-failure-lab"

cat <<'EOF'
=====================================================================
 Jenkins Failure Lab — Secure Initial Administrator Setup
=====================================================================

The lab keeps Jenkins' built-in security enabled and uses the normal
first-run Setup Wizard. The initial admin password is generated INSIDE
the container and is NEVER committed to this repo.

Steps:
  1. Start the lab:        ./scripts/start.sh
  2. Open:                 http://localhost:8080
  3. When asked for the "Administrator password", retrieve it securely
     with the command printed below (run it in your terminal).
  4. Choose "Install suggested plugins" (the lab's plugins are already
     baked into the image, so this is quick).
  5. Create your own admin user. Do NOT reuse a production password.

Retrieve the initial admin password (reads it live from the container):
EOF

echo
echo "  docker exec ${CONTAINER} cat /var/jenkins_home/secrets/initialAdminPassword"
echo

# If the container is already running, offer to show it now.
if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER}$"; then
    echo "Container is running. Current initial admin password:"
    echo "-----------------------------------------------------"
    docker exec "${CONTAINER}" cat /var/jenkins_home/secrets/initialAdminPassword 2>/dev/null \
        || echo "(password file not found — you may already have completed setup)"
    echo "-----------------------------------------------------"
else
    echo "Tip: start the lab first with ./scripts/start.sh, then re-run this script."
fi
