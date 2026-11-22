#!/system/bin/sh
# Keep /cache/magisk_addon and /system/addon.d/99-magisk.sh synced with /cache/magisk_addon fallback

CUSTOM_ADDOND=/data/adb/magisk_addon.d.sh
MAGISK_DIR=/data/adb/magisk
CACHE_DIR=/cache/magisk_addon
SYS_ADDOND=/system/addon.d/99-magisk.sh
BB=$MAGISK_DIR/busybox

[ -d "$MAGISK_DIR" ] || exit 0
[ -x "$BB" ] || BB=busybox

if [ -f "$CUSTOM_ADDOND" ] && ! grep -q 'MAGISKBIN/busybox' "$MAGISK_DIR/addon.d.sh" 2>/dev/null; then
  cp -af "$CUSTOM_ADDOND" "$MAGISK_DIR/addon.d.sh"
  chmod 755 "$MAGISK_DIR/addon.d.sh"
fi

mkdir -p "$CACHE_DIR"
rm -rf "$CACHE_DIR"/*
cp -af "$MAGISK_DIR"/. "$CACHE_DIR"/
if [ -f "$CACHE_DIR/util_functions.sh" ]; then
  $BB sed -i 's|^MAGISKBIN="/data/adb/magisk"|[ -f /data/adb/magisk/busybox ] \&\& MAGISKBIN="/data/adb/magisk" \|\| MAGISKBIN="/cache/magisk_addon"|' "$CACHE_DIR/util_functions.sh"
fi
chmod -R 755 "$CACHE_DIR"

if [ -f "$MAGISK_DIR/addon.d.sh" ] && ! $BB cmp -s "$MAGISK_DIR/addon.d.sh" "$SYS_ADDOND" 2>/dev/null; then
  for dev in "$(awk '$2=="/"{print $1; exit}' /proc/mounts 2>/dev/null)" /dev/block/dm-0 /dev/block/mapper/system; do
    [ -b "$dev" ] && blockdev --setrw "$dev" 2>/dev/null
  done
  if mount -o rw,remount / 2>/dev/null || mount -o rw,remount /system 2>/dev/null; then
    cp -af "$MAGISK_DIR/addon.d.sh" "$SYS_ADDOND"
    chown 0:0 "$SYS_ADDOND"
    chmod 755 "$SYS_ADDOND"
    chcon u:object_r:system_file:s0 "$SYS_ADDOND" 2>/dev/null
    sync
    mount -o ro,remount / 2>/dev/null || mount -o ro,remount /system 2>/dev/null
  fi
fi

sync
