# Magisk `addon.d` `/cache` Fallback (Encrypted `/data` + Stock/LineageOS Recovery)

Enables Magisk's `addon.d` survival script (`99-magisk.sh`) to automatically re-patch `boot.img` during ROM OTAs in recoveries that cannot decrypt `/data` (such as LineageOS Recovery), without disabling `/data` encryption (`DFE`) or switching to TWRP.

Tested on **Amazon Fire Max 11 (`sunstone`)** running **LineageOS 24.0** (A-only, FBE + `inlinecrypt`, LineageOS Recovery) with **Magisk 31.1**.

---

## Why Magisk Fails OTAs While MindTheGapps Works

1. **MindTheGapps (`30-gapps.sh`)** only backs up and restores files between `/system` (`/system_ext`, `/product`) and `/tmp` via `backuptool.functions`. It never reads `/data`.
2. **Stock Magisk (`99-magisk.sh`)** is a trampoline that calls `mount /data` and tries to execute `/data/adb/magisk/addon.d.sh` (which runs `magiskboot`, `busybox`, and `boot_patch.sh` to re-patch the newly flashed `boot.img`).
3. **LineageOS Recovery does not decrypt `/data`**, so `/data/adb/magisk` is unreachable during `backuptool.sh`, and `99-magisk.sh` aborts.
4. Meanwhile, **LineageOS Recovery mounts `/cache` automatically** at the start of every OTA (`ext4`, unencrypted) and keeps it mounted throughout `backuptool.sh` and `addon.d` execution.

---

## How This Solution Works

Instead of requiring decrypted `/data` in recovery, this setup mirrors Magisk's binaries (~4 MB) to `/cache/magisk_addon` and adds a `/cache/magisk_addon` fallback path to `99-magisk.sh`.

### Components

| File | Device Path | Purpose |
| --- | --- | --- |
| [magisk_addon.d.sh](magisk_addon.d.sh) | `/data/adb/magisk_addon.d.sh` (master copy), `/data/adb/magisk/addon.d.sh`, `/system/addon.d/99-magisk.sh` | Modified `addon.d` trampoline & survival script with `/cache/magisk_addon` fallback. |
| [sync_magisk_addon.sh](sync_magisk_addon.sh) | `/data/adb/service.d/sync_magisk_addon.sh` | Magisk boot service script that self-heals `addon.d.sh`, syncs `/data/adb/magisk` to `/cache/magisk_addon`, patches `/cache/magisk_addon/util_functions.sh`, and refreshes `/system/addon.d/99-magisk.sh`. |
| [install.sh](install.sh) | *(host script)* | Deploys both scripts via `adb` + `su` and runs the initial sync. |

### Key Pitfalls Solved

1. **`util_functions.sh` resetting `MAGISKBIN` before `ensure_bb`:**
   - The bottom of Magisk's `util_functions.sh` unconditionally sets `MAGISKBIN="/data/adb/magisk"`.
   - When `initialize()` sourced `util_functions.sh`, it overwrote `MAGISKBIN=/cache/magisk_addon` back to `/data/adb/magisk` right before `setup_flashable` → `ensure_bb`, causing `ensure_bb` to fail to locate BusyBox before `OUTFD` was even detected (`/cache/magisk_addon/addon.d.sh[183]: can't create /proc/self/fd/: Is a directory`).
   - Fixed in two places: `magisk_addon.d.sh` restores `MAGISKBIN=/cache/magisk_addon` immediately after sourcing `util_functions.sh` (and after `check_data`), and `sync_magisk_addon.sh` patches the preset line in `/cache/magisk_addon/util_functions.sh`.
2. **Surviving Magisk app updates:**
   - Magisk updates wipe `/data/adb/magisk/*` (`fix_env`), overwriting `/data/adb/magisk/addon.d.sh`.
   - Because the master template (`/data/adb/magisk_addon.d.sh`) and boot script (`/data/adb/service.d/sync_magisk_addon.sh`) live outside `/data/adb/magisk/`, the next reboot automatically restores the custom `addon.d.sh`, refreshes `/cache/magisk_addon/`, and updates `/system/addon.d/99-magisk.sh`.
3. **Preserving `PREINITDEVICE`:**
   - `pre-backup` extracts `.backup/.magisk` to `/tmp/config.orig` (a writable path in recovery), and `main()` falls back to auto-detecting the `/cache` block device if `PREINITDEVICE` wasn't stored in the previous boot image (e.g., after a recovery sideload).
4. **Avoiding `/cache/data_adb`:**
   - Mirrors to `/cache/magisk_addon` so it stays isolated from Magisk's own internal `/cache/data_adb` path.

---

## Ways to Reuse This

### 1. Deploy directly on another rooted ADB device
With the device booted into Android, USB debugging enabled, and Magisk root active:
```bash
./install.sh            # uses the single connected ADB device
./install.sh <SERIAL>   # or target a specific ADB device serial
```
Or update and test it against the currently connected `sunstone` device to sync the generic `PREINITDEVICE` auto-detection improvement.

### 2. Prerequisites & Compatibility Checklist
Before deploying to another device, verify:
- **Dedicated unencrypted `/cache` partition** mounted in recovery (`df -h /cache` shows a dedicated block device such as `/dev/block/mmcblk0p24` with at least ~5–10 MB free).
- **Writable `ext4` `/system` partition** (no `shared_blocks` read-only deduplication feature, and not `EROFS`/read-only overlay), so `sync_magisk_addon.sh` can update `/system/addon.d/99-magisk.sh` via `su -mm` + `blockdev --setrw` + `mount -o rw,remount /`.
  - *If `/system` is `EROFS` or `shared_blocks`*: you cannot edit `/system/addon.d/99-magisk.sh` from booted Android without resizing/unsharing blocks or editing the ROM image; alternatively, use an A/B workflow (Magisk **Install to Inactive Slot (After OTA)** before rebooting).
- **ROM supports `addon.d` (`backuptool.sh`)** (LineageOS and LineageOS-based ROMs).

### 3. Adapting to Devices Without `/cache` (e.g., Dynamic/A-B Devices with `/metadata`)
If your device has no `/cache` partition, adapt the scripts by:
1. Checking which small unencrypted `ext4`/`f2fs` partition is mounted in your recovery (often `/metadata`, e.g., ~16–32 MB; check free space with `df -h /metadata` since `/data/adb/magisk` is ~4 MB).
2. Replacing `/cache/magisk_addon` and `mount /cache` in `magisk_addon.d.sh` and `sync_magisk_addon.sh` with `/metadata/magisk_addon` and `mount /metadata`.
3. For A/B devices (`ro.build.ab_update=true`), `addon.d` v2 runs in `postinstall` context, though on booted A/B OTAs (via the OS Updater app) `/data` is already unlocked and Magisk's **Install to Inactive Slot (After OTA)** is usually simpler.

### 4. Operational Notes & Testing Caution
- **After updating Magisk:** Reboot Android once before installing a ROM OTA so `sync_magisk_addon.sh` mirrors the new Magisk binaries into `/cache/magisk_addon`.
- **Do not wipe `/cache`** in recovery immediately prior to an OTA update (standard LineageOS OTAs do not wipe `/cache`).
- **Testing warning:** Do **not** run `mount -t tmpfs tmpfs /data` under Android's `toybox unshare -m` to simulate unmounted `/data`—unlike `util-linux`, `toybox unshare -m` keeps `shared:1` mount propagation on `/`, which propagates mounts into the live Android root namespace until reboot.

---

### Credits & Disclaimers

- **AI Assistance**: Investigated, implemented, and documented with assistance from **Antigravity (Google DeepMind)** by inspecting device recovery logs (`/cache/recovery/last_log*`), LineageOS `updater-script` / `backuptool.sh`, and Magisk's `addon.d.sh` / `util_functions.sh` / `app_functions.sh` scripts over ADB.
- **Disclaimer**: Modifying `/system/addon.d/` scripts, `boot.img` patching hooks, and partition mount state (`rw` remounts) involves system-level root modifications. Behavior can vary across devices, partition layouts, recoveries, and future Magisk releases. Experimental use only; keep a local copy of your Magisk APK or stock `boot.img` as a recovery fallback, and use at your own discretion.
