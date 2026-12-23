#!/bin/bash

set -e

SERVICE_DEST="/etc/systemd/system/udm-boot.service"
SERVICE_URL="https://raw.githubusercontent.com/unifi-utilities/unifi-common/HEAD/udm-boot.service"

# To install offline, copy udm-boot.service into the same folder as this script.
# Without it there, the service unit is downloaded.
SERVICE_LOCAL="$(dirname "$0")/udm-boot.service"

if [ -f "$SERVICE_LOCAL" ]; then
  echo "Using $SERVICE_LOCAL..."
  cp "$SERVICE_LOCAL" "$SERVICE_DEST"
else
  echo "Downloading udm-boot.service..."
  curl -fsSLo "$SERVICE_DEST" "$SERVICE_URL"
fi

# Create the on_boot.d directory if it doesn't exist
mkdir -p /data/on_boot.d

# Enable and start the service
echo "Enabling and starting udm-boot..."
systemctl daemon-reload
systemctl enable --now udm-boot.service

echo "Done. Place your boot scripts in /data/on_boot.d/"
