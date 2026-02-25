FROM python:3.12-slim-trixie

# Install email-oauth2-proxy (core dependencies only; no GUI required)
RUN pip install --no-cache-dir emailproxy==2025.10.4

# Create a non-root user and the config directory
RUN useradd -r -u 1000 -m emailproxy && \
    mkdir -p /config && \
    chown emailproxy:emailproxy /config

# Copy the default config template (stored outside /config so it is never affected by the volume)
COPY emailproxy.config /default/emailproxy.config

# Copy the entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Expose the config directory as a volume so the user can mount their config file
VOLUME ["/config"]

# Common IMAP, POP and SMTP proxy ports; 8080 is used for LOCAL_SERVER_AUTH OAuth redirects
EXPOSE 1993 1995 1587 2993 2995 2465 8080

USER emailproxy

ENTRYPOINT ["/entrypoint.sh"]
