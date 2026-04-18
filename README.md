# Desktop in Docker

A Debian-based XFCE desktop in a container, reachable through the browser with **noVNC**. The stack includes **Chromium**, **Thunar**, **Galculator**, and **SoftMaker Office NX** (installed from SoftMaker’s official Linux installer).

## Features

- **Web desktop**: TigerVNC on `127.0.0.1` inside the container, exposed via **websockify** + **noVNC** on port `6080`.
- **Configurable Linux user**: `DESKTOP_USER`, `PUID`, and `PGID` via Docker Compose (see [Configuration](#configuration)).
- **Mandatory VNC password**: supplied at runtime via a **Docker secret** file (never empty).
- **Hardening defaults**: Compose uses `init: true`, `security_opt: no-new-privileges:true`, and publishes the service on **loopback only** so a reverse proxy on the host can front it safely.

## Requirements

- Docker Engine and Docker Compose v2
- Network access for the **image build** (Debian packages + SoftMaker installer)
- A valid **SoftMaker Office NX** license or trial, per SoftMaker’s terms, for ongoing office use

## Quick start

From the repository root:

```bash
cd desktop-in-docker
cp sample.env .env
mkdir -p secrets
cp secrets/vnc_password.txt.example secrets/vnc_password.txt
# Edit secrets/vnc_password.txt: one strong line, no trailing newline issues (single line).
docker compose --env-file .env up -d --build
```

Open **noVNC**:

- Local: `http://127.0.0.1:6080/vnc.html`
- Behind TLS: use your reverse proxy (see [Reverse proxy](#reverse-proxy)).

Sign in with the password stored in `secrets/vnc_password.txt`.

## Configuration

Copy `desktop-in-docker/sample.env` to `desktop-in-docker/.env` and adjust:

| Variable | Description |
|----------|-------------|
| `DESKTOP_USER` | Linux account name inside the container (home: `/home/<name>`). |
| `PUID` / `PGID` | Numeric user and group IDs for that account. |
| `TZ` | Timezone (default `UTC`). |
| `VNC_GEOMETRY` | Desktop size (default `1920x1080`). |
| `VNC_DISPLAY` | Display number (default `1` → VNC port `5901`). |
| `DESKTOP_PUBLISH_PORT` | Host port mapped to noVNC (default `6080`), still bound to `127.0.0.1`. |

The named volume is `desktop_home_${DESKTOP_USER}`; use alphanumeric usernames to avoid Docker naming issues.

## Reverse proxy

Terminate **HTTPS** on your proxy and forward to the published port on the host. WebSockets must be enabled (`Upgrade` / `Connection`). An **nginx** example with TLS, HSTS, long timeouts, and optional HTTP basic auth is in:

`desktop-in-docker/reverse-proxy/nginx.example.conf`

Point `upstream` at `127.0.0.1:<DESKTOP_PUBLISH_PORT>` when nginx runs on the same host as Docker.

## Security

- Treat this as a **full remote desktop**: anyone who can open the URL and guess or obtain the VNC password can use the session.
- Prefer **TLS**, **access control** (VPN, SSO, IP allowlists, or proxy basic auth), and a **strong VNC password**. Rotate the secret if it is exposed.
- Keep `secrets/vnc_password.txt` and `.env` out of version control (see `.gitignore`).
- Rebuild images periodically for upstream security fixes (Debian, Chromium, SoftMaker).

More operational notes live in `desktop-in-docker/NOTES.txt`.

## Project layout

```
desktop-in-docker/
  Dockerfile              # Image definition
  docker-compose.yml      # Runtime: user, secret, volume, port publish
  entrypoint.sh           # User bootstrap, VNC, websockify
  xstartup                # XFCE session for VNC
  sample.env              # Example environment file
  secrets/                # vnc_password.txt (create locally, not committed)
  reverse-proxy/          # Example nginx configuration
  NOTES.txt               # Supplementary notes
```

## License

This repository’s **project files** (Dockerfile, scripts, Compose, examples) are released under the MIT License; see [LICENSE](LICENSE). **Third-party software** inside the image (Debian, Chromium, XFCE, SoftMaker Office NX, etc.) remains under their respective licenses; **Office NX** requires a separate agreement with SoftMaker.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## Code of conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

## Security disclosures

See [SECURITY.md](SECURITY.md).
