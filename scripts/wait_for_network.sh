#!/bin/bash

set -euo pipefail

MAX_ATTEMPTS="${MAX_ATTEMPTS:-60}"
SLEEP_INTERVAL="${SLEEP_INTERVAL:-5}"

if ! command -v nmcli >/dev/null 2>&1; then
    echo "Error: Required command not found: nmcli"
    exit 1
fi

echo "Waiting for network to be ready (up to $((MAX_ATTEMPTS * SLEEP_INTERVAL))s)..."

for ((attempt = 1; attempt <= MAX_ATTEMPTS; attempt++)); do
    if systemctl is-active --quiet NetworkManager; then
        WIFI_STATE="$(
            nmcli -t -f DEVICE,TYPE,STATE device status |
                awk -F: '$2 == "wifi" && $1 != "--" {print $3; exit}'
        )"

        if [[ "$WIFI_STATE" == "disconnected" || "$WIFI_STATE" == "connected" ]]; then
            echo "Network is ready after ${attempt} attempt(s)."
            exit 0
        fi
    fi

    sleep "$SLEEP_INTERVAL"
done

echo "Error: Network not ready after $((MAX_ATTEMPTS * SLEEP_INTERVAL))s."
exit 1
