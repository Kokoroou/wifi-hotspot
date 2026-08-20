#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${PROJECT_ROOT}/.env"

if [[ "$EUID" -ne 0 ]]; then
    echo "Error: Please run with sudo."
    exit 1
fi

if [[ ! -f "$ENV_FILE" ]]; then
    echo "Error: .env file not found: $ENV_FILE"
    echo "Copy .env.example to .env and configure it."
    exit 1
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

: "${SERVICE_NAME:?SERVICE_NAME is not set in .env}"

SERVICE_EXAMPLE="${PROJECT_ROOT}/wifi-hotspot.service.example"
SERVICE_SRC="${PROJECT_ROOT}/${SERVICE_NAME}"
SERVICE_DST="/etc/systemd/system/${SERVICE_NAME}"

if [[ ! -f "$SERVICE_SRC" ]]; then
    if [[ ! -f "$SERVICE_EXAMPLE" ]]; then
        echo "Error: Neither ${SERVICE_NAME} nor wifi-hotspot.service.example found."
        exit 1
    fi

    echo "Warning: ${SERVICE_NAME} not found. Creating it from wifi-hotspot.service.example with default settings."
    echo "Warning: Edit ${SERVICE_SRC} to customize, then run this script again to apply changes."
    cp "$SERVICE_EXAMPLE" "$SERVICE_SRC"
fi

if [[ ! -x "${SCRIPT_DIR}/start_hotspot.sh" || ! -x "${SCRIPT_DIR}/stop_hotspot.sh" ]]; then
    echo "Error: start_hotspot.sh and stop_hotspot.sh must be executable."
    echo "Run: chmod +x scripts/start_hotspot.sh scripts/stop_hotspot.sh"
    exit 1
fi

for command in systemctl sed; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "Error: Required command not found: $command"
        exit 1
    fi
done

sed "s|@INSTALL_DIR@|${PROJECT_ROOT}|g" "$SERVICE_SRC" > "$SERVICE_DST"

systemctl daemon-reload
systemctl enable "$SERVICE_NAME"

echo "Installed ${SERVICE_NAME}."
echo "Source:      $SERVICE_SRC"
echo "Installed:   $SERVICE_DST"
echo "Working dir: $PROJECT_ROOT"
echo
echo "The hotspot will start automatically on next boot."
echo "To start it now, run: sudo systemctl start ${SERVICE_NAME}"
