# Multi-Distro Plesk Purger

A clean and robust shell script to completely uninstall and purge the **Plesk Control Panel** from various Linux distributions while ensuring system stability.

## Supported Distributions
- **RHEL-based:** AlmaLinux, RHEL, CentOS (8/9)
- **Debian-based:** Debian, Ubuntu

## Safety First
- **Dependency Protection:** This script **does not** use `dnf autoremove` or `apt-get autoremove`. This prevents the accidental deletion of shared libraries required by container engines like **Docker-ce** or platforms like **Coolify**.
- **OS Detection:** Automatically detects your distribution to use the native package manager (`apt` vs `dnf`).
- **Deep Clean:** Beyond package removal, it purges core metadata, Plesk-specific databases, and configuration fragments.

## Usage

> [!CAUTION]
> This script is destructive. It will erase all Plesk data and configurations. **Perform a full backup before running.**

1. **Clone the repository:**
   ```bash
   git clone https://github.com/danfq/plesk-purger-linux.git
   cd plesk-purger-linux
   ```

2. **Run as root:**
   ```bash
   sudo bash uninstall.sh
   ```

## What it Purges
- Plesk services (`sw-engine`, `sw-cp-server`, `psa`).
- All packages with `psa`, `sw-`, or `plesk-` prefixes.
- Data directories: `/usr/local/psa`, `/var/lib/psa`, `/etc/psa`, `/var/qmail`.
- System crons and logrotate configs created by Plesk.

## Requirements
- Root/Sudo privileges.
- Linux distribution with `/etc/os-release`.
