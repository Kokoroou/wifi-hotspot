# Ubuntu Wi-Fi Hotspot

A small Bash project for turning an Ubuntu Mini PC into a Wi-Fi hotspot
with Internet sharing through Ethernet.

## Quick Start

### 1. Configure

Copy the example environment file:

```bash
cp .env.example .env
````

Edit the configuration:

```bash
nano .env
```

Example:

```dotenv
SSID="My-Hotspot"
PASSWORD="ChangeMe123!"
CONNECTION_NAME="My-Hotspot"
HOTSPOT_IP="192.168.50.1/24"
SERVICE_NAME="wifi-hotspot.service"
```

### 2. Make scripts executable

```bash
chmod +x scripts/start_hotspot.sh scripts/stop_hotspot.sh
```

### 3. Start hotspot

```bash
sudo ./scripts/start_hotspot.sh
```

The Mini PC will be available at:

```text
192.168.50.1
```

Connected devices can access services on the Mini PC using this address.

### 4. Stop hotspot

```bash
sudo ./scripts/stop_hotspot.sh
```

### 5. (Optional) Run automatically at boot

Copy the example systemd service file:

```bash
cp wifi-hotspot.service.example wifi-hotspot.service
```

Install it as a systemd service. This replaces the `@INSTALL_DIR@`
placeholder with the current project directory, then enables the
service to run at boot:

```bash
sudo ./scripts/install.sh
```

If the file named by `SERVICE_NAME` in `.env` doesn't exist yet,
`install.sh` creates it from `wifi-hotspot.service.example` with a
warning, so it can also be run directly without step 5's copy command.

To start it immediately without rebooting:

```bash
sudo systemctl start wifi-hotspot.service
```

To remove the service:

```bash
sudo ./scripts/uninstall.sh
```

`install.sh` and `uninstall.sh` read `SERVICE_NAME` from `.env`, so
both act on whichever unit name you've configured.

At boot, `ExecStartPre` runs `scripts/wait_for_network.sh` before
starting the hotspot. It polls (default: every 5s, up to 60 times)
until NetworkManager is active and a Wi-Fi device is available,
instead of blindly sleeping for a fixed 5 minutes. Override
`MAX_ATTEMPTS` / `SLEEP_INTERVAL` as environment variables in the
service file if your hardware needs more time.

## Project Structure

```text
.
├── .env
├── .env.example
├── .gitignore
├── README.md
├── scripts
│   ├── install.sh
│   ├── start_hotspot.sh
│   ├── stop_hotspot.sh
│   ├── uninstall.sh
│   └── wait_for_network.sh
├── tech-stack.md
├── wifi-hotspot.service
└── wifi-hotspot.service.example
```

> `.env` and `wifi-hotspot.service` contain machine-specific config
> and should never be committed.

See [tech-stack.md](tech-stack.md) for implementation details and
troubleshooting.
