#!/bin/bash

set -euo pipefail

SERVICE_NAME="wifi-hotspot.service"
SERVICE_DST="/etc/systemd/system/${SERVICE_NAME}"

if [[ "$EUID" -ne 0 ]]; then
    echo "Error: Please run with sudo."
    exit 1
fi

if ! command -v systemctl >/dev/null 2>&1; then
    echo "Error: Required command not found: systemctl"
    exit 1
fi

if systemctl is-enabled "$SERVICE_NAME" >/dev/null 2>&1 ||
    systemctl is-active "$SERVICE_NAME" >/dev/null 2>&1; then
    systemctl disable --now "$SERVICE_NAME" >/dev/null 2>&1 || true
fi

if [[ -f "$SERVICE_DST" ]]; then
    rm -f "$SERVICE_DST"
    systemctl daemon-reload
    echo "Uninstalled ${SERVICE_NAME}."
else
    echo "${SERVICE_NAME} is not installed."
fi
