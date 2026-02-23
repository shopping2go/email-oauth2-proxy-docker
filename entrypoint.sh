#!/bin/bash
set -e

CONFIG_FILE="/config/emailproxy.config"

if [ ! -f "$CONFIG_FILE" ]; then
    echo "ERROR: Configuration file not found at $CONFIG_FILE" >&2
    echo "Please mount a volume containing emailproxy.config at /config" >&2
    exit 1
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
