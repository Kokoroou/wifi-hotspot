# Tech Stack

## Overview

This project uses **Ubuntu + NetworkManager** to turn the Mini PC's Wi-Fi adapter into an access point and share the Ethernet Internet connection with connected devices.

```text
Internet
   │
Ethernet
   │
Mini PC
   │
   ├── Ethernet → Internet
   │
   └── Wi-Fi AP → Phone / Laptop
```

## Components

| Component              | Technology                          |
| ---------------------- | ----------------------------------- |
| OS                     | Ubuntu Linux                        |
| Network management     | NetworkManager                      |
| CLI                    | `nmcli`                             |
| Wi-Fi/AP inspection    | `iw`                                |
| Wi-Fi blocking control | `rfkill`                            |
| Scripting              | Bash                                |
| Internet sharing       | NetworkManager `ipv4.method shared` |
| Authentication         | WPA2-Personal                       |
| Wi-Fi security         | RSN + CCMP                          |
| Configuration          | `.env`                              |

## Network Configuration

### Wi-Fi

The Wi-Fi adapter is automatically detected by the script.

Current adapter:

```text
wlP9s9
```

The adapter must support **AP mode**.

Check:

```bash
iw list
```

Look for:

```text
* AP
```

### Hotspot Network

The current hotspot uses:

```text
Mini PC: 192.168.50.1/24
```

Connected clients receive addresses from the same subnet.

Example:

```text
Mini PC    192.168.50.1
Phone      192.168.50.x
```

The Mini PC can therefore be accessed from connected devices through:

```text
192.168.50.1
```

## Wi-Fi Security

The NetworkManager profile explicitly uses:

```text
Key management: WPA-PSK
Protocol:       RSN
Pairwise:       CCMP
Group:          CCMP
```

Corresponding configuration:

```bash
wifi-sec.key-mgmt wpa-psk
wifi-sec.proto rsn
wifi-sec.pairwise ccmp
wifi-sec.group ccmp
```

These settings match the working hotspot configuration created through Ubuntu's GUI.

The script intentionally does **not** force a Wi-Fi band or channel.

## Internet Sharing

NetworkManager's shared IPv4 mode is used:

```text
ipv4.method = shared
```

This provides the necessary:

* DHCP
* DNS
* IPv4 forwarding
* NAT

The Ethernet interface acts as the upstream connection.

No manual `hostapd`, `dnsmasq`, `iptables`, or `nftables` configuration is required.

## NetworkManager

The hotspot is represented as a NetworkManager connection profile:

```text
Dell-GB10-Hotspot
```

Useful commands:

```bash
nmcli device status
```

```bash
nmcli connection show
```

```bash
nmcli connection show "Dell-GB10-Hotspot"
```

Start manually:

```bash
sudo nmcli connection up "Dell-GB10-Hotspot"
```

Stop manually:

```bash
sudo nmcli connection down "Dell-GB10-Hotspot"
```

## Troubleshooting

Check Wi-Fi state:

```bash
nmcli radio wifi
rfkill list
```

Check AP state:

```bash
sudo iw dev wlP9s9 info
```

Expected:

```text
type AP
```

Check hotspot IP:

```bash
ip -4 addr show wlP9s9
```

Check IPv4 forwarding:

```bash
sysctl net.ipv4.ip_forward
```

Expected:

```text
net.ipv4.ip_forward = 1
```

Check NetworkManager logs:

```bash
sudo journalctl -fu NetworkManager
```

## Important Notes

### Do not force the Wi-Fi channel

Although NetworkManager may display:

```text
802-11-wireless.channel: 0
```

`0` should not be passed as an explicit channel through `nmcli`.

The script leaves the channel unspecified and lets NetworkManager/driver select it.

### Do not remove the explicit WPA2 settings

The following settings were required for reliable phone connectivity:

```bash
wifi-sec.proto rsn
wifi-sec.pairwise ccmp
wifi-sec.group ccmp
```

### Wi-Fi interface is not hard-coded

The script detects the Wi-Fi interface automatically, so the configuration can work with different Wi-Fi adapter names.

## Configuration

Runtime configuration is stored in `.env`:

```dotenv
SSID="My-Hotspot"
PASSWORD="ChangeMe123!"
CONNECTION_NAME="My-Hotspot"
HOTSPOT_IP="192.168.50.1/24"
```

`.env` is intentionally excluded from Git because it contains the Wi-Fi password.
