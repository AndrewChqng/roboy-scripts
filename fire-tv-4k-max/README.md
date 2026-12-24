# Amazon Fire TV Stick 4K Max Notes (`fire 4k max`)

Reference list of disabled Fire OS packages and display overscan settings for the Amazon Fire TV Stick 4K Max over ADB.

## Contents ([`fire 4k max`](./fire%204k%20max))
1. **Disabled packages (`pm list packages -d`):**
   - `com.amazon.bueller.photos`
   - `com.amazon.sneakpeek`
   - `com.fireos.arcus.proxy`
   - `com.amazon.firehomestarter`
   - `com.amazon.device.sale.service`
   - `com.amazon.client.metrics`
   - `com.amazon.imdb.tv.android.app`
   - `com.amazon.device.software.ota`
   - `com.amazon.device.software.ota.override`
   - `com.amazon.adep`
   - `com.amazon.tv.livetv`
   - `com.amazon.bueller.music`
   - `com.amazon.dummy.music`
2. **Global overscan adjustment:**
   ```sh
   settings put global overscan_values "0.024 0.023 0.019 0.030"
   ```

## Usage Notes
- To disable a listed package via ADB shell:
  ```sh
  adb shell pm disable-user --user 0 <package_name>
  ```
- Overscan values (`left top right bottom`) depend on your TV/display panel; tune or reset (`settings delete global overscan_values`) as needed.

## Fire OS 8.1.8.5 (`AFTKRT` / `karat`) Debloat & Logcat Findings (2026-12-24)

### Magisk `De-bloater` Overlay (`/data/adb/modules/De-bloater/system/system_ext/`)
- **Keep active:** `priv-app/MetricsApi` (`com.amazon.client.metrics.api`) — removing it causes `com.amazon.whisperlink.core.android` to crash-loop with `NoClassDefFoundError: com.amazon.client.metrics.AndroidMetricsFactoryImpl`.
- **Safe to hide** (empty 0-byte placeholder APK, `chmod 644`):
  - `priv-app/com.amazon.dpcclient/com.amazon.dpcclient.apk` — restoring it without Amazon's identity/MAP package causes `com.amazon.dpcclient` to crash with `NoClassDefFoundError: com.amazon.identity.auth.device.api.MultipleAccountManager`.
  - `app/AmazonDeviceMetrics/AmazonDeviceMetrics.apk`
  - `app/AmazonWirelessMetricsService/AmazonWirelessMetricsService.apk`

### Disabled Packages (`pm disable-user --user 0`)
- `com.amazon.tv.oobe` — stops boot-time crash when setup is already complete.
- `com.amazon.neodelegate` — saves ~62 MB RAM. Causes harmless `DelegateMissExceeded` retries from `neo-service-coordinator` (spawned by `neo-init`, `00:00:00` CPU) looking for `com.amazon.neo.minerva`.

### Background & GMS Optimization
```sh
# Keep GMS & Play Store installed/usable on demand, restrict background activity
appops set com.google.android.gms RUN_IN_BACKGROUND ignore
appops set com.google.android.gms RUN_ANY_IN_BACKGROUND ignore
appops set com.android.vending RUN_IN_BACKGROUND ignore
appops set com.android.vending RUN_ANY_IN_BACKGROUND ignore

# Enable Android 11 cached apps freezer to reduce swap churn
settings put global cached_apps_freezer enabled
```
> Note: `appops` restricts background execution once idle, but `gms` and `vending` still launch during boot. To keep them completely out of RAM at boot (~340 MB), disable them with `pm disable-user --user 0` and re-enable on demand.

### SELinux Audit Spam Fix (`dontaudit`)
- While ADB is active, every app's `ADB-JDWP` thread probes `@jdwp-control` (`tcontext=u:r:su:s0`), flooding `dmesg`/logcat (`audit_lost=2093` in ~5 min).
- Keep SELinux **`Enforcing`** (Permissive still evaluates every policy check and logs more audit noise).
- Suppress only the log spam via a Magisk module (`/data/adb/modules/dontaudit_jdwp/sepolicy.rule`):
  ```
  dontaudit domain su unix_stream_socket connectto
  ```
- Apply live without rebooting:
  ```sh
  magiskpolicy --live "dontaudit domain su unix_stream_socket connectto"
  ```

### Expected / Harmless Logcat Noise
- `failed to connect to jdwp control socket: Permission denied` across apps while ADB is enabled (SELinux).
- `com.amazon.tv.settings.v2` `BootCompleteReceiver`: `NameNotFoundException: com.amazon.dpcclient` (only when `dpcclient` is hidden).
- `air.ITVMobilePlayer`: `NoClassDefFoundError: com.amazon.device.messaging.ADM` (Amazon Device Messaging missing).
- `com.spotify.tv.android`: occasional `startForegroundService()` timeout under heavy boot load.

---
*AI-Assisted Notes:* Findings collected and documented with **Antigravity (Google DeepMind)** over ADB logcat analysis, Magisk `De-bloater` overlay testing, and reboot verification. *Disclaimer:* AI-generated/experimental notes — package names and behavior may vary across Fire OS versions; verify before applying to another device.
