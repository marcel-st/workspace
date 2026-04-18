#!/bin/bash
set -euo pipefail

DESKTOP_USER="${DESKTOP_USER:-desktop}"
PUID="${PUID:-1000}"
PGID="${PGID:-1000}"
GEOMETRY="${VNC_GEOMETRY:-1920x1080}"
DEPTH="${VNC_DEPTH:-24}"
DISPLAY_NUM="${VNC_DISPLAY:-1}"
NOVNC_PORT="${NOVNC_PORT:-6080}"

if [[ -n "${VNC_PASSWORD_FILE:-}" && -f "$VNC_PASSWORD_FILE" ]]; then
  VNC_PASSWORD="$(tr -d '\r\n' <"$VNC_PASSWORD_FILE")"
fi

if [[ -z "${VNC_PASSWORD:-}" ]]; then
  echo "error: set VNC_PASSWORD or VNC_PASSWORD_FILE (e.g. Docker secret) before starting." >&2
  exit 1
fi

if getent group "$DESKTOP_USER" >/dev/null 2>&1; then
  CURGID="$(getent group "$DESKTOP_USER" | cut -d: -f3)"
  if [[ "$CURGID" != "$PGID" ]]; then
    groupmod -g "$PGID" "$DESKTOP_USER" 2>/dev/null || true
  fi
elif getent group "$PGID" >/dev/null 2>&1; then
  ONAME="$(getent group "$PGID" | cut -d: -f1)"
  groupmod -n "$DESKTOP_USER" "$ONAME"
else
  groupadd -g "$PGID" "$DESKTOP_USER"
fi

if id -u "$DESKTOP_USER" >/dev/null 2>&1; then
  usermod -u "$PUID" -g "$PGID" "$DESKTOP_USER" 2>/dev/null || usermod -u "$PUID" "$DESKTOP_USER"
else
  useradd --create-home --shell /bin/bash -u "$PUID" -g "$PGID" "$DESKTOP_USER"
fi

HOME_DIR="$(getent passwd "$DESKTOP_USER" | cut -d: -f6)"
install -d -m 700 -o "$DESKTOP_USER" -g "$DESKTOP_USER" "$HOME_DIR/.vnc"

if [[ ! -f "$HOME_DIR/.vnc/xstartup" ]]; then
  install -m 755 -o "$DESKTOP_USER" -g "$DESKTOP_USER" /etc/skel/.vnc/xstartup "$HOME_DIR/.vnc/xstartup"
fi

env "VNC_PASSWORD=$VNC_PASSWORD" runuser -u "$DESKTOP_USER" -- sh -c \
  'printf "%s\n" "$VNC_PASSWORD" | /usr/bin/vncpasswd -f > "$HOME/.vnc/passwd" && chmod 600 "$HOME/.vnc/passwd"'

runuser -u "$DESKTOP_USER" -- vncserver -kill ":$DISPLAY_NUM" >/dev/null 2>&1 || true

runuser -u "$DESKTOP_USER" -- vncserver ":$DISPLAY_NUM" \
  -geometry "$GEOMETRY" \
  -depth "$DEPTH" \
  -localhost yes \
  -SecurityTypes VncAuth

VNC_PORT=$((5900 + DISPLAY_NUM))

exec runuser -u "$DESKTOP_USER" -- websockify \
  --web /usr/share/novnc \
  "0.0.0.0:$NOVNC_PORT" \
  "127.0.0.1:$VNC_PORT"
