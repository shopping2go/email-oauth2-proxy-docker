# 📧 email_oauth2_proxy_docker

[![Build and Push Docker Image](https://github.com/shopping2go/email_oauth2_proxy_docker/actions/workflows/docker-build.yml/badge.svg)](https://github.com/shopping2go/email_oauth2_proxy_docker/actions/workflows/docker-build.yml)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![Docker](https://img.shields.io/badge/Docker-Container-2496ED?logo=docker&logoColor=white)](https://github.com/shopping2go/email_oauth2_proxy_docker/pkgs/container/email-oauth2-proxy-docker)
[![Python 3.12](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)](https://www.python.org/)

A Docker container running [Email OAuth 2.0 Proxy](https://github.com/simonrob/email-oauth2-proxy) in headless (`--no-gui`) mode on a Debian-based environment, with the configuration file exposed via a Docker volume.

---

## 🚀 Quick start

### 1. Prepare your configuration file

The image ships with a default `emailproxy.config` template. On the **first start** the container automatically copies this template to your mounted `/config` directory if no config file is found there yet. Edit the created file to add your email server and account details. See the [upstream sample config](https://github.com/simonrob/email-oauth2-proxy/blob/main/emailproxy.config) for full documentation and provider-specific examples.

> **Important:** Always mount a host directory (or a named Docker volume) at `/config`. Without a volume mount the config file is stored only inside the ephemeral container layer and all changes — including OAuth tokens written by the proxy — will be lost when the container is removed or recreated (for example during an upgrade or redeploy).
>
> When using a **named Docker volume**, ensure it is owned by the `emailproxy` user (UID/GID 1000) so the container can write into it on first start. Example:
> ```bash
> docker volume create emailproxy-config
> docker run --rm -v emailproxy-config:/config alpine chown -R 1000:1000 /config
> ```

The config file must be named `emailproxy.config` and the file lives inside the directory mounted at `/config`.

### 2. Build the image locally

```bash
docker build -t email_oauth2_proxy_docker .
```

### 3. Run with Docker Compose

Edit `docker-compose.yml` to configure the ports you need, then run:

```bash
docker compose up -d
```

The default Compose file uses a **named volume** (`emailproxy-config`) so your configuration survives `docker compose down / up` cycles; ensure this volume has the correct ownership as described in [step 1](#1-prepare-your-configuration-file) before the first run. If you prefer a bind-mount, comment the named-volume line and uncomment the bind-mount line in `docker-compose.yml`.

### 4. Run with Docker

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

---

## 📂 Configuration volume

Mount a directory from your host to `/config` inside the container. This is **required** to persist your configuration (including OAuth tokens) across container restarts and upgrades.

| Host path | Container path | Description |
|-----------|---------------|-------------|
| `/path/to/config/` | `/config` | Directory where `emailproxy.config` and optional credential/log files are stored |

On the **first start** the container seeds `/config/emailproxy.config` from the built-in default template if the file does not already exist. On every **subsequent start** the existing file is left untouched, so any changes you make — and any tokens the proxy writes — are preserved.

To reload the configuration file without restarting the container, send a SIGHUP signal to the container process directly via your container runtime.

## ⚙️ Environment variables

| Variable | Default | Description |
|----------|---------|-------------|
| `DEBUG` | `false` | Enable debug logging (`--debug`) |
| `LOGFILE` | `false` | Write logs to `/config/emailproxy.log` (`--log-file`) |
| `CACHE_STORE` | _(unset)_ | Path or AWS ARN for token cache storage (`--cache-store`). If set to a file path, use a path inside `/config` so it persists. |
| `LOCAL_SERVER_AUTH` | `false` | Start a local web server to handle OAuth redirects (`--local-server-auth`) |
| `EXTERNAL_AUTH` | `false` | Use external browser + copy/paste for OAuth (`--external-auth`). Ignored when `LOCAL_SERVER_AUTH=true`. |

## 🔌 Exposed ports

| Port | Protocol | Provider example |
|------|----------|-----------------|
| `1993` | IMAP | Office 365 / Outlook |
| `1995` | POP | Office 365 / Outlook |
| `1587` | SMTP | Office 365 / Outlook (STARTTLS) |
| `2993` | IMAP | Gmail |
| `2995` | POP | Gmail |
| `2465` | SMTP | Gmail |
| `8080` | HTTP | OAuth redirect for `LOCAL_SERVER_AUTH` |

Only expose the ports you actually need; remove unused entries from `docker-compose.yml` or the `docker run` command.

## 🔑 First-time account authorisation

When running in `--no-gui` mode, accounts must be authorised before the proxy can function. Use one of the following approaches:

- **`LOCAL_SERVER_AUTH=true`** — The proxy starts a temporary web server to receive the OAuth redirect. Visit the authorisation URL printed in the logs, authenticate, and the proxy captures the token automatically. Map port `8080:8080` and ensure `redirect_uri = http://localhost:8080` is set in your config (this is the default in the sample `emailproxy.config`).
- **`EXTERNAL_AUTH=true`** — The proxy prints an authorisation URL to the logs. Open it in a browser, authenticate, then copy the final redirect URL from the browser address bar and paste it back into the container standard input via `docker attach emailproxy`.
- **Pre-authorised config** — If the `emailproxy.config` file already contains cached tokens (from a previous GUI-mode authorisation), no interaction is needed.

## 🔗 Upstream project

This container wraps [simonrob/email-oauth2-proxy](https://github.com/simonrob/email-oauth2-proxy). Refer to the upstream README for full details on OAuth 2.0 client credentials, provider-specific setup and advanced options.

---

## 📄 License

This project is licensed under the [Apache License 2.0](LICENSE), matching the upstream [email-oauth2-proxy](https://github.com/simonrob/email-oauth2-proxy) license.

## ⚠️ Disclaimer

> **This project is provided "as is", without warranty of any kind.** The authors and contributors are **not responsible** for any damage, data loss, or other issues arising from the use of this software. Use at your own risk. See the [LICENSE](LICENSE) for full terms.