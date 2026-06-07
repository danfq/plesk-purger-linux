#!/bin/bash

# Ensure the script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "Error: Please run as root (use sudo)."
  exit 1
fi

# Detect OS
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS_ID=$ID
    OS_LIKE=$ID_LIKE
else
    echo "Error: Cannot detect OS distribution (/etc/os-release missing)."
    exit 1
fi

echo "--- Plesk Complete Purge Script ---"
echo "Detected OS: $NAME ($VERSION)"

# Set package manager commands based on family
if [[ "$OS_ID" == "debian" || "$OS_ID" == "ubuntu" || "$OS_LIKE" == *"debian"* ]]; then
    PKG_MGR="apt-get"
    REMOVE_CMD="apt-get purge -y"
    CLEAN_CMD="apt-get clean"
elif [[ "$OS_ID" == "almalinux" || "$OS_ID" == "rhel" || "$OS_ID" == "centos" || "$OS_LIKE" == *"rhel"* || "$OS_LIKE" == *"fedora"* ]]; then
    PKG_MGR="dnf"
    REMOVE_CMD="dnf remove -y"
    CLEAN_CMD="dnf clean all"
else
    echo "Error: Unsupported distribution ($OS_ID). This script supports RHEL-based and Debian-based systems."
    exit 1
fi

echo "Package Manager: $PKG_MGR"
echo "-----------------------------------"

# 1. Stop Plesk services
echo "Stopping Plesk services..."
systemctl stop sw-cp-server 2>/dev/null
systemctl stop sw-engine 2>/dev/null
service psa stop 2>/dev/null

# 2. Use official Plesk installer to remove components if available
if command -v plesk &> /dev/null; then
    echo "Running official Plesk installer removal..."
    plesk installer --select-product-id plesk --select-release-current --remove-everything
fi

# 3. Remove Plesk packages
echo "Removing remaining Plesk packages..."
$REMOVE_CMD 'psa*' 'sw-*' 'plesk-*'

# 4. Deep cleanup of directories
echo "Purging Plesk directories and metadata..."
DIRS=(
    "/usr/local/psa"
    "/var/lib/psa"
    "/etc/psa"
    "/var/qmail"
    "/var/lib/mysql/psa"
    "/root/.plesk"
    "/opt/psa"
)

for dir in "${DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo "Removing $dir..."
        rm -rf "$dir"
    fi
done

# 5. Cleanup configuration fragments
echo "Cleaning up system config fragments..."
rm -f /etc/cron.d/plesk*
rm -f /etc/logrotate.d/psa*

# 6. Safe Cleanup (No autoremove)
echo "Executing final package manager cleanup..."
$CLEAN_CMD

echo "-----------------------------------"
echo "Plesk has been purged from $NAME."
echo "SAFETY NOTICE: Global autoremove was skipped to protect system dependencies (e.g., Docker/Coolify)."
echo "A system reboot is highly recommended."
