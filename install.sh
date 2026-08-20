#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICE_NAME="wifi-hotspot.service"
SERVICE_SRC="${SCRIPT_DIR}/${SERVICE_NAME}"
SERVICE_DST="/etc/systemd/system/${SERVICE_NAME}"

if [[ "$EUID" -ne 0 ]]; then
    echo "Error: Please run with sudo."
    exit 1
fi

if [[ ! -f "$SERVICE_SRC" ]]; then
    echo "Error: ${SERVICE_NAME} not found: $SERVICE_SRC"
    echo "Copy ${SERVICE_NAME}.example to ${SERVICE_NAME} and configure it."
    exit 1
fi

if [[ ! -x "${SCRIPT_DIR}/start_hotspot.sh" || ! -x "${SCRIPT_DIR}/stop_hotspot.sh" ]]; then
    echo "Error: start_hotspot.sh and stop_hotspot.sh must be executable."
    echo "Run: chmod +x start_hotspot.sh stop_hotspot.sh"
    exit 1
fi

for command in systemctl sed; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "Error: Required command not found: $command"
        exit 1
    fi
done

sed "s|@INSTALL_DIR@|${SCRIPT_DIR}|g" "$SERVICE_SRC" > "$SERVICE_DST"

systemctl daemon-reload
systemctl enable "$SERVICE_NAME"

echo "Installed ${SERVICE_NAME}."
echo "Source:      $SERVICE_SRC"
echo "Installed:   $SERVICE_DST"
echo "Working dir: $SCRIPT_DIR"
echo
echo "The hotspot will start automatically on next boot."
echo "To start it now, run: sudo systemctl start ${SERVICE_NAME}"
