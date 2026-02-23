# email_oauth2_proxy_docker

A Docker container running [Email OAuth 2.0 Proxy](https://github.com/simonrob/email-oauth2-proxy) in headless (`--no-gui`) mode on a Debian-based environment, with the configuration file exposed via a Docker volume.

## Quick start

### 1. Prepare your configuration file

Copy `emailproxy.config` to a directory on your host (e.g., `/path/to/config/`), then edit it to add your email server and account details. See the [upstream sample config](https://github.com/simonrob/email-oauth2-proxy/blob/main/emailproxy.config) for full documentation and provider-specific examples.

The config file must be named `emailproxy.config` and placed inside the directory that you mount at `/config`.

### 2. Run with Docker Compose

Edit `docker-compose.yml` to set the correct host path for the config volume and the ports you need, then run:

```bash
docker compose up -d
```

### 3. Run with Docker

```bash
docker run -d \
    --name emailproxy \
    --restart unless-stopped \
    -e DEBUG=false \
    -e LOGFILE=true \
    -e CACHE_STORE=/config/credstore.config \
    -e LOCAL_SERVER_AUTH=false \
    -v /path/to/your/config:/config \
    -p 1993:1993 \
    -p 1587:1587 \
    email_oauth2_proxy_docker
```

### 4. Build the image locally

```bash
docker build -t email_oauth2_proxy_docker .
```

## Configuration volume

Mount a directory from your host to `/config` inside the container. The directory must contain a file named `emailproxy.config`.

| Host path | Container path | Description |
|-----------|---------------|-------------|
| `/path/to/config/` | `/config` | Directory containing `emailproxy.config` |

To reload the configuration file without restarting the container, send a SIGHUP signal to the container process directly via your container runtime.

## Environment variables

| Variable | Default | Description |
|----------|---------|-------------|
| `DEBUG` | `false` | Enable debug logging (`--debug`) |
| `LOGFILE` | `false` | Write logs to `/config/emailproxy.log` (`--log-file`) |
| `CACHE_STORE` | _(unset)_ | Path or AWS ARN for token cache storage (`--cache-store`). If set to a file path, use a path inside `/config` so it persists. |
| `LOCAL_SERVER_AUTH` | `false` | Start a local web server to handle OAuth redirects (`--local-server-auth`) |
| `EXTERNAL_AUTH` | `false` | Use external browser + copy/paste for OAuth (`--external-auth`). Ignored when `LOCAL_SERVER_AUTH=true`. |

## Exposed ports

| Port | Protocol | Provider example |
|------|----------|-----------------|
| `1993` | IMAP | Office 365 / Outlook |
| `1995` | POP | Office 365 / Outlook |
| `1587` | SMTP | Office 365 / Outlook (STARTTLS) |
| `2993` | IMAP | Gmail |
| `2995` | POP | Gmail |
| `2465` | SMTP | Gmail |

Only expose the ports you actually need; remove unused entries from `docker-compose.yml` or the `docker run` command.

## First-time account authorisation

When running in `--no-gui` mode, accounts must be authorised before the proxy can function. Use one of the following approaches:

- **`LOCAL_SERVER_AUTH=true`** - The proxy starts a temporary web server to receive the OAuth redirect. Visit the authorisation URL printed in the logs, authenticate, and the proxy captures the token automatically. For the default sample config (`redirect_uri = http://localhost`), map port `80:80` so the OAuth provider can reach the container. If you prefer a different host port (for example `8080:80`), update `redirect_uri` and/or `redirect_listen_address` in your config to match.
- **`EXTERNAL_AUTH=true`** - The proxy prints an authorisation URL to the logs. Open it in a browser, authenticate, then copy the final redirect URL from the browser address bar and paste it back into the container standard input via `docker attach emailproxy`.
- **Pre-authorised config** - If the `emailproxy.config` file already contains cached tokens (from a previous GUI-mode authorisation), no interaction is needed.

## Upstream project

This container wraps [simonrob/email-oauth2-proxy](https://github.com/simonrob/email-oauth2-proxy). Refer to the upstream README for full details on OAuth 2.0 client credentials, provider-specific setup and advanced options.