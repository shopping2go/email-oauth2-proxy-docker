#!/bin/bash
set -e

CONFIG_FILE="/config/emailproxy.config"
DEFAULT_CONFIG="/default/emailproxy.config"

if [ ! -f "$CONFIG_FILE" ]; then
    echo "No config found at $CONFIG_FILE — seeding default template from image."
    cp "$DEFAULT_CONFIG" "$CONFIG_FILE"
    echo "Default config copied to $CONFIG_FILE."
    echo "Edit it to add your email server and account details."
    echo "Mount /config as a Docker volume to persist your configuration across container restarts."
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
