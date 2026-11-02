#!/bin/sh
set -eu

mkdir -p /app/data /app/runtime

# Older fnOS Compose deployments could replace ENTRYPOINT and discard the image CMD.
# Keep the service bootable even when this script receives no arguments.
if [ "$#" -eq 0 ]; then
    set -- python server.py --host 0.0.0.0 --port 8567
fi

uid="${TRIM_UID:-0}"
gid="${TRIM_GID:-$uid}"

if [ "$(id -u)" = "0" ]; then
    # Repair ownership left by older root-run containers before dropping privileges.
    chown -R "$uid:$gid" /app/data /app/runtime 2>/dev/null || true
    if [ "$uid" != "0" ]; then
        exec setpriv --reuid="$uid" --regid="$gid" --clear-groups -- "$@"
    fi
fi

exec "$@"
