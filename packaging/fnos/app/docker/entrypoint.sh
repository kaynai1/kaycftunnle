#!/bin/sh
set -eu

mkdir -p /app/data /app/runtime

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
