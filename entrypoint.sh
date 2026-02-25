#!/bin/bash
set -e

CONFIG_FILE="/config/emailproxy.config"
DEFAULT_CONFIG="/default/emailproxy.config"

if [ ! -f "$CONFIG_FILE" ]; then
    echo "No config found at $CONFIG_FILE — seeding default template from image."
    if [ ! -r "$DEFAULT_CONFIG" ]; then
        echo "ERROR: Default config template not found or not readable at $DEFAULT_CONFIG." >&2
        echo "Ensure the image provides a readable default config at this path, or mount one into the container." >&2
        exit 1
    fi
    if cp "$DEFAULT_CONFIG" "$CONFIG_FILE"; then
        echo "Default config copied to $CONFIG_FILE."
        echo "Edit it to add your email server and account details."
        echo "Mount /config as a Docker volume or bind mount, ensuring it is writable by the 'emailproxy' user (UID 1000), to persist your configuration across container restarts."
    else
        echo "ERROR: Failed to copy default config to $CONFIG_FILE." >&2
        echo "Make sure /config is mounted with permissions that allow the 'emailproxy' user (UID 1000) to write to it (for example, via a bind mount with correct ownership or a pre-chowned named volume)." >&2
        exit 1
    fi
else
    echo "Existing config found at $CONFIG_FILE — preserving as-is."
fi

args=(--no-gui --config-file "$CONFIG_FILE")

if [ "${DEBUG}" = "true" ]; then
    args+=(--debug)
fi

if [ "${LOGFILE}" = "true" ]; then
    args+=(--log-file "/config/emailproxy.log")
fi

if [ -n "${CACHE_STORE}" ]; then
    args+=(--cache-store "${CACHE_STORE}")
fi

if [ "${LOCAL_SERVER_AUTH}" = "true" ]; then
    args+=(--local-server-auth)
elif [ "${EXTERNAL_AUTH}" = "true" ]; then
    args+=(--external-auth)
fi

exec python -m emailproxy "${args[@]}"
