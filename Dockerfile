FROM python:3.12.16-slim-trixie

# Apply current Debian security updates from the Trixie repositories
RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install email-oauth2-proxy (core dependencies only; no GUI required)
RUN python -m pip install --no-cache-dir --upgrade \
    "pip>=26.2.0" \
    "PyJWT>=2.15.0" \
    "cryptography>=50.0.0" \
    emailproxy==2025.10.4 \
    && python -m pip check

# Create a non-root user and the config directory
RUN useradd -r -u 1000 -m emailproxy && \
    mkdir -p /config && \
    chown emailproxy:emailproxy /config

# Copy the default config template (stored outside /config to keep it separate from the mounted volume)
COPY emailproxy.config /default/emailproxy.config

# Copy the entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Common IMAP, POP and SMTP proxy ports; 8080 is used for LOCAL_SERVER_AUTH OAuth redirects
EXPOSE 1993 1995 1587 2993 2995 2465 8080

USER emailproxy

ENTRYPOINT ["/entrypoint.sh"]
