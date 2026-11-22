#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ADB_ARGS=()
if [ "${1:-}" != "" ]; then
  ADB_ARGS=(-s "$1")
fi

echo "Checking ADB root access..."
adb "${ADB_ARGS[@]}" shell 'su -c id'

echo "Installing magisk_addon.d.sh to /data/adb/magisk_addon.d.sh and /data/adb/magisk/addon.d.sh..."
adb "${ADB_ARGS[@]}" shell 'su -c "cat > /data/adb/magisk_addon.d.sh && cp -af /data/adb/magisk_addon.d.sh /data/adb/magisk/addon.d.sh && chown 0:0 /data/adb/magisk_addon.d.sh /data/adb/magisk/addon.d.sh && chmod 755 /data/adb/magisk_addon.d.sh /data/adb/magisk/addon.d.sh"' < "$SCRIPT_DIR/magisk_addon.d.sh"

echo "Installing sync_magisk_addon.sh to /data/adb/service.d/sync_magisk_addon.sh..."
adb "${ADB_ARGS[@]}" shell 'su -c "mkdir -p /data/adb/service.d && cat > /data/adb/service.d/sync_magisk_addon.sh && chown 0:0 /data/adb/service.d/sync_magisk_addon.sh && chmod 755 /data/adb/service.d/sync_magisk_addon.sh"' < "$SCRIPT_DIR/sync_magisk_addon.sh"

echo "Running initial sync and verifying..."
adb "${ADB_ARGS[@]}" shell 'su -mm -c "
  /data/adb/service.d/sync_magisk_addon.sh &&
  ls -la /cache/magisk_addon/addon.d.sh /cache/magisk_addon/util_functions.sh /system/addon.d/99-magisk.sh &&
  grep -n \"MAGISKBIN/busybox\" /system/addon.d/99-magisk.sh &&
  tail -n 2 /cache/magisk_addon/util_functions.sh &&
  mount | grep \" on / \"
"'
