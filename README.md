![License](https://img.shields.io/github/license/Nthedev/tor-leak-check)
![Shell](https://img.shields.io/badge/language-Shell-green)

# Overview

A lightweight Bash script designed to help you check for and prevent leaking your IP address while using Tor with SOCKS. It also automatically configures Tor for safer SOCKS proxy usage.

## What it does

- **Automatic Tor Hardening**: Configures your Tor daemon with `SafeSocks 1` to prevent unsafe SOCKS connections that might leak DNS or IP data.
- **IP Leak Detection**: Compares your system's actual public IPv4 and IPv6 addresses against the addresses routed through the Tor proxy to detect IP leaks.

## Dependencies

This script is intended for **Linux** systems and requires the following packages to be installed:

- `tor` (The Tor daemon)
- `curl` (For fetching IP data from APIs)
- `torsocks` / `torify` (To route terminal traffic through Tor)
- `systemd` (For managing the Tor service)
- `xdg-utils` (For `xdg-open` to launch the default web browser)

### Debian / Ubuntu
```bash
sudo apt update
sudo apt install tor torsocks curl xdg-utils
```

### Arch Linux
```bash
sudo pacman -S tor torsocks curl xdg-utils
```

## Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/Nthedev/tor-leak-check.git
   ```
2. Navigate into the directory:
   ```bash
   cd tor-leak-check
   ```
3. Make the script executable:
   ```bash
   chmod +x tor-leak-check.sh
   ```

## Usage

The script must be run as root, as the script needs elevated privileges to modify Tor's configuration files (`/etc/tor/torrc`) and manage the `systemd` service.

```bash
sudo ./tor-leak-check.sh
```

### What to expect:
1. The script will write `SafeSocks 1` to `/etc/tor/torrc.d/no-leaks.conf` and include it in your main `torrc`.
2. It will fetch your real IPv4 and IPv6 addresses and print them to the console.
3. It will fetch your anonymized (Tor-routed) IPv4 and IPv6 addresses and compare them.
4. If your real IPs match your Tor IPs, it will alert you of a **Leak detected!**


## Uninstall / Revert Changes

If you wish to undo the configuration changes made by this script and return Tor to its default state, run the following commands:

```bash
sudo rm /etc/tor/torrc.d/no-leaks.conf
sudo sed -i '\|%include /etc/tor/torrc.d/no-leaks.conf|d' /etc/tor/torrc
sudo systemctl restart tor
```

## Disclaimer

> This script does not guarantee 100% anonymity or that no leaks exist. It is designed to configure Tor in a more private way and assist in basic network leak checks. Always perform comprehensive manual testing for full operational security.
> This script is aimed at SOCKS proxy usage of Tor, not browser usage.

## License

This project is licensed under the **GPL-3.0 License**. See the [LICENSE](LICENSE) file for details.

## Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the [issues page](https://github.com/Nthedev/tor-leak-check/issues).

---
*Created by [Nthedev](https://github.com/Nthedev)*
