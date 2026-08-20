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

SERVICE_DST="/etc/systemd/system/${SERVICE_NAME}"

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
