#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${PROJECT_ROOT}/.env"

if [[ ! -f "$ENV_FILE" ]]; then
    echo "Error: .env file not found: $ENV_FILE"
    exit 1
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

: "${CONNECTION_NAME:?CONNECTION_NAME is not set in .env}"

if [[ "$EUID" -ne 0 ]]; then
    echo "Error: Please run with sudo."
    exit 1
fi

if nmcli connection show "$CONNECTION_NAME" >/dev/null 2>&1; then
    nmcli connection down "$CONNECTION_NAME" >/dev/null 2>&1 || true
    nmcli connection delete "$CONNECTION_NAME" >/dev/null
fi

echo "Hotspot stopped."
