#!/bin/bash
set -e

CONFIG_FILE="/config/emailproxy.config"

if [ ! -f "$CONFIG_FILE" ]; then
    echo "ERROR: Configuration file not found at $CONFIG_FILE"
    echo "Please mount a volume containing emailproxy.config at /config"
    exit 1
fi

ARGS="--no-gui --config-file $CONFIG_FILE"

if [ "${DEBUG}" = "true" ]; then
    ARGS="$ARGS --debug"
fi

if [ "${LOGFILE}" = "true" ]; then
    ARGS="$ARGS --log-file /config/emailproxy.log"
fi

if [ -n "${CACHE_STORE}" ]; then
    ARGS="$ARGS --cache-store ${CACHE_STORE}"
fi

if [ "${LOCAL_SERVER_AUTH}" = "true" ]; then
    ARGS="$ARGS --local-server-auth"
elif [ "${EXTERNAL_AUTH}" = "true" ]; then
    ARGS="$ARGS --external-auth"
fi

exec python -m emailproxy $ARGS
