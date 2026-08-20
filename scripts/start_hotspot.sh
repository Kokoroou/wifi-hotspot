#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${PROJECT_ROOT}/.env"

if [[ ! -f "$ENV_FILE" ]]; then
    echo "Error: .env file not found: $ENV_FILE"
    echo "Copy .env.example to .env and configure it."
    exit 1
fi

# shellcheck disable=SC1090
source "$ENV_FILE"

: "${SSID:?SSID is not set in .env}"
: "${PASSWORD:?PASSWORD is not set in .env}"
: "${CONNECTION_NAME:?CONNECTION_NAME is not set in .env}"
: "${HOTSPOT_IP:?HOTSPOT_IP is not set in .env}"

if [[ "$EUID" -ne 0 ]]; then
    echo "Error: Please run with sudo."
    exit 1
fi

if [[ "${#PASSWORD}" -lt 8 ]]; then
    echo "Error: Wi-Fi password must be at least 8 characters."
    exit 1
fi

for command in nmcli rfkill iw ip; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "Error: Required command not found: $command"
        exit 1
    fi
done

# Enable Wi-Fi.
rfkill unblock wifi
nmcli radio wifi on

# Find the Wi-Fi interface.
WIFI_IFACE="$(
    nmcli -t -f DEVICE,TYPE device status |
        awk -F: '$2 == "wifi" && $1 != "--" {print $1; exit}'
)"

if [[ -z "$WIFI_IFACE" ]]; then
    echo "Error: No Wi-Fi interface found."
    exit 1
fi

echo "Using Wi-Fi interface: $WIFI_IFACE"

# Wait for NetworkManager to make the device available.
for _ in {1..10}; do
    WIFI_STATE="$(
        nmcli -t -f DEVICE,STATE device status |
            awk -F: -v iface="$WIFI_IFACE" '$1 == iface {print $2}'
    )"

    if [[ "$WIFI_STATE" == "disconnected" ||
        "$WIFI_STATE" == "connected" ]]; then
        break
    fi

    sleep 1
done

if [[ "$WIFI_STATE" == "unavailable" ]]; then
    echo "Error: Wi-Fi interface '$WIFI_IFACE' is unavailable."
    exit 1
fi

# Check AP support using nmcli (more reliable than parsing iw list)
WIFI_AP_SUPPORT=$(nmcli -f WIFI-PROPERTIES.AP device show "$WIFI_IFACE" 2>/dev/null | awk '/WIFI-PROPERTIES.AP:/ {print $2}')

if [[ "$WIFI_AP_SUPPORT" != "yes" ]]; then
    echo "Error: Wi-Fi adapter '$WIFI_IFACE' does not support AP mode."
    exit 1
fi

# Remove the existing hotspot profile.
if nmcli connection show "$CONNECTION_NAME" >/dev/null 2>&1; then
    nmcli connection down "$CONNECTION_NAME" >/dev/null 2>&1 || true
    nmcli connection delete "$CONNECTION_NAME" >/dev/null
fi

# Create the hotspot profile.
nmcli connection add \
    type wifi \
    ifname "$WIFI_IFACE" \
    con-name "$CONNECTION_NAME" \
    autoconnect no \
    ssid "$SSID" \
    >/dev/null

# Configure the hotspot.
#
# These security settings intentionally match the Ubuntu GUI-created
# hotspot profile that works reliably with the phone.
nmcli connection modify "$CONNECTION_NAME" \
    connection.interface-name "$WIFI_IFACE" \
    connection.autoconnect no \
    802-11-wireless.mode ap \
    ipv4.method shared \
    ipv4.addresses "$HOTSPOT_IP" \
    ipv6.method disabled \
    wifi-sec.key-mgmt wpa-psk \
    wifi-sec.proto rsn \
    wifi-sec.pairwise ccmp \
    wifi-sec.group ccmp \
    wifi-sec.psk "$PASSWORD"

# Start the hotspot.
nmcli connection up "$CONNECTION_NAME" ifname "$WIFI_IFACE" >/dev/null

# Verify the configured IP.
if ! ip -4 addr show "$WIFI_IFACE" |
    grep -q "inet ${HOTSPOT_IP%/*}"; then
    echo "Error: Hotspot started, but IP verification failed."
    exit 1
fi

echo "Hotspot started."
echo "SSID:      $SSID"
echo "Interface: $WIFI_IFACE"
echo "IP:        ${HOTSPOT_IP%/*}"
