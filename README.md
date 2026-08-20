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
```

### 2. Make scripts executable

```bash
chmod +x start_hotspot.sh stop_hotspot.sh
```

### 3. Start hotspot

```bash
sudo ./start_hotspot.sh
```

The Mini PC will be available at:

```text
192.168.50.1
```

Connected devices can access services on the Mini PC using this address.

### 4. Stop hotspot

```bash
sudo ./stop_hotspot.sh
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
sudo ./install.sh
```

To start it immediately without rebooting:

```bash
sudo systemctl start wifi-hotspot.service
```

To remove the service:

```bash
sudo ./uninstall.sh
```

## Project Structure

```text
.
├── .env
├── .env.example
├── .gitignore
├── install.sh
├── README.md
├── start_hotspot.sh
├── stop_hotspot.sh
├── tech-stack.md
├── uninstall.sh
├── wifi-hotspot.service
└── wifi-hotspot.service.example
```

> `.env` and `wifi-hotspot.service` contain machine-specific config
> and should never be committed.

See [tech-stack.md](tech-stack.md) for implementation details and
troubleshooting.
