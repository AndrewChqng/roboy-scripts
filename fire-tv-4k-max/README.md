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

### Installed Magisk Modules (`/data/adb/modules/`)
| Module ID | Name / Version | Purpose |
| --- | --- | --- |
| `De-bloater` | De-bloater (`v1.0`) | Systemless overlay debloat (keeps `MetricsApi`, `TvProvider`, `com.amazon.tv.routing`) |
| `Frosty` | Frosty - Battery Saver (`4.7`) | GMS freeze, RAM/kernel tweaks, blur disable, kill tracking |
| `adb_shell_daemon_fos` | ADB Shell (App) Daemon (`v2`) | Helper for ADB Shell App on rooted Fire OS |
| `adep_verifier_disabler` | ADEP PackageVerifier Conflict Resolver (`v1.1`) | Disables `com.amazon.adep` verifier receiver to coexist with Play Store |
| `aot_dexopt_defaults` | AOT Dexopt Defaults (`v1.0`) | Sets non-AOT `pm.dexopt.*` defaults to `speed-profile` |
| `dontaudit_jdwp` | DontAudit JDWP Socket (`1.0`) | Suppresses SELinux audit spam for `@jdwp-control` (`Enforcing` kept on) |
| `firetv_normal_bt` | Fire TV Normal Bluetooth (`1.6.0`) | Restores standard BT profiles, A2DP Source fix, LDAC toggle, `bt-tool` |
| `firetv_passthrough` | Fire TV AV (`0.2.11-experimental`) | Audio passthrough, TrueHD mic correction, DV FEL (experimental) |
| `firetv_perf_props` | Fire TV Perf Props (`v1.0`) | `persist.traced.enable=0` & ART minidebuginfo off (`logcat` kept on) |
| `kftv_lite_mm_sw` | KFTV Lite Magisk Module (`v1.0`) | Sleep trigger helper for launcher |
| `lm_msu_daemon_fos` | Launcher Manager (mSU) Daemon (`v1`) | Helper for Launcher Manager on rooted Fire OS |
| `local_adb_fix_fos8` | Local ADB Fix (FireOS 8) (`v2`) | Allows local ADB connections on Fire OS 8 |

- **Magisk settings:** `zygisk=0`, `su_restrict=0`, `bootloop=0` (Vector/Zygisk removed to save RAM).
- **Boot scripts:** `/data/adb/post-fs-data.d/99-zram-opt.sh` & `/data/adb/service.d/99-zram-opt.sh`.
- **Key live state:**
  - Default home: `com.spocky.projengmenu/.ui.home.MainActivity`
  - Accessibility: `com.spocky.projengmenu/com.spocky.projengmenu.services.ProjectivyAccessibilityService`
  - Animations (`window`/`transition`/`animator`): `0` / `0` / `0.5`
  - Overscan: `0.0 0.0 0.0 0.0`
  - `cached_apps_freezer=enabled`, `network_scoring_ui_enabled=0`, `persist.perfanimation.enabled=false`, `persist.traced.enable=0`

### Magisk `De-bloater` Overlay (`/data/adb/modules/De-bloater/system/system_ext/`)
- **Keep active:** `priv-app/MetricsApi` (`com.amazon.client.metrics.api`) — removing it causes `com.amazon.whisperlink.core.android` to crash-loop with `NoClassDefFoundError: com.amazon.client.metrics.AndroidMetricsFactoryImpl`.
- **Keep active:** `system/priv-app/TvProvider` (`com.android.providers.tv`) — hiding it breaks `android.permission.READ_TV_LISTINGS` (`Unknown permission`), causing Projectivy Launcher to show a missing TV listing permission toast on boot. After restoring, run `pm grant com.spocky.projengmenu android.permission.READ_TV_LISTINGS`.
- **Keep active:** `priv-app/com.amazon.tv.routing` — keeps Alexa/Karma routing intact and eliminates `RoutingAppException` errors from `com.amazon.vizzini`.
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

### Frosty v4.7 (Magisk Module)
- Configured via `/data/adb/modules/Frosty/config/user_prefs`:
  - **Enabled:** `ENABLE_RAM_OPTIMIZER=1` (`RAM_OPT_LEVEL=moderate`), `ENABLE_KERNEL_TWEAKS=1`, `ENABLE_BLUR_DISABLE=1`, `ENABLE_KILL_TRACKING=1`.
  - **GMS Freeze enabled:** `DISABLE_TELEMETRY=1`, `DISABLE_BACKGROUND=1`, `DISABLE_LOCATION=1`, `DISABLE_PAYMENTS=1`, `DISABLE_WEARABLES=1` (47 components disabled on Fire OS TV build; active GMS services reduced from **17 → 9**).
  - **Kept off:** `DISABLE_GAMES=0` (keeps Google Play Games sign-in/cloud saves), `DISABLE_CLOUD=0` (keeps Play Integrity / DroidGuard / Backup), `DISABLE_CONNECTIVITY=0` (keeps Cast), `ENABLE_SYSTEM_PROPS=0` & `ENABLE_LOG_KILLING=0` (keeps `logcat`), `ENABLE_DEEP_DOZE=0` / `ENABLE_SCREEN_OFF_OPT=0` / `ENABLE_GMS_ISOLATOR=0` (keeps Wi-Fi/ADB/VPN safe).
  - **Play Store & licensing:** `com.android.vending/com.google.android.finsky.billing.iab.InAppBillingService` stays intact (bound by Projectivy Launcher).
- RAM Optimizer tuned `psi_lmkd` (`moderate`), `use_compaction=true`, `use_freezer=true`, `usap_pool_enabled=true`, `vfs_cache_pressure=80`, `watermark_scale_factor=100`, `extra_free_kbytes=8192`. Post-reboot swap dropped to **185 / 799 MB**.

### AppManager Accessibility Cleanup
- Removed `io.github.muntashirakon.AppManager/.accessibility.NoRootAccessibilityService` from `enabled_accessibility_services` (unnecessary on a rooted device; frees ~53 MB RAM while keeping `ProjectivyAccessibilityService` intact).

### Background App Restrictions (Zero-RAM Greenify Alternative)
- Applied `appops` limits (`RUN_IN_BACKGROUND ignore` and `RUN_ANY_IN_BACKGROUND ignore`) to `com.spotify.tv.android`, `com.alexvas.dvr.pro`, and `io.github.muntashirakon.AppManager`.
- Note: on AC-powered Fire TV Stick (Fire OS 8), `am set-standby-bucket` stays at `10` (`ACTIVE`) even when `app_standby_enabled=1`, so `appops` is what actually enforces background restriction.

### ZRAM Boot Optimization (`/data/adb/post-fs-data.d/` & `/data/adb/service.d/`)
- Fire OS 8.1.8.5 defaults to `800 MB` zram0 with `zstd:-1` (measured `3.41×` compression ratio: `561 MB` stored in `172 MB` RAM, 4 streams).
- `post-fs-data.d/99-zram-opt.sh`: resizes `zram0` from `800 MB → 1200 MB` (`1258291200` bytes) early in boot before apps fill swap, keeping `zstd:-1` and `max_comp_streams=4` (uses `swapon /dev/block/zram0` since BusyBox `swapon` lacks `-p`).
- `service.d/99-zram-opt.sh`: waits for `Boot complete` in Frosty's `boot.log` before setting `vm.page-cluster=0` (overrides Frosty's `page-cluster=1`) and `vm.swappiness=100`.
- Logs to `/data/local/tmp/zram_opt.log`.

### Perf Props & Misc Tweaks (`firetv_perf_props` Magisk Module)
- `/data/adb/modules/firetv_perf_props/system.prop` (keeps `logcat` & `ro.logd.kernel` fully enabled; Frosty `ENABLE_SYSTEM_PROPS=0`):
  - `persist.traced.enable=0` — stops Perfetto `traced` and `traced_probes` daemons immediately.
  - `dalvik.vm.dex2oat-minidebuginfo=false` & `dalvik.vm.minidebuginfo=false` — skips ART mini debug symbols (faster dex2oat, smaller oat files; takes effect on reboot).
- `settings put global network_scoring_ui_enabled 0` — disables unused network scoring UI setting.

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

### Instant Home Button Fix (Remove 5s Black 3-Dot Loading Screen)
- **Root cause:** Not `stopAppSwitches()` — it's Amazon's `KeyFeedbackUI` (`KeyFeedbackOverlay`, 1920x1080 `STATUS_BAR_SUB_PANEL`, `alpha=1.0`) inside `/system/system_ext/priv-app/FireTVSystemUI/FireTVSystemUI.apk` (`com.android.systemui`).
- `KeyFeedbackUI.handleKey()` explicitly skips `"com.amazon.tv.launcher"`, so third-party launchers (e.g. Projectivy Launcher) get covered by a ~5-second full-screen black 3-dot (`ProgressDotsView`) overlay on `KEYCODE_HOME`.
- `KeyFeedbackUI.isEnabled()` checks a single persistent system property (`persist.perfanimation.enabled`).
- **Fix (no Xposed/APK patch required; persists across reboots):**
  ```sh
  su -c 'setprop persist.perfanimation.enabled false'
  ```
- **Verified:** `KeyFeedbackOverlay` no longer appears on Home press; screenshot at 1s jumped from `11 KB` (black 3-dot screen) to `2.1 MB` (full Projectivy home screen). Vector/Zygisk were removed afterward to save RAM.

### Expected / Harmless Logcat Noise
- `failed to connect to jdwp control socket: Permission denied` across apps while ADB is enabled (SELinux).
- `com.amazon.tv.settings.v2` `BootCompleteReceiver`: `NameNotFoundException: com.amazon.dpcclient` (only when `dpcclient` is hidden).
- `air.ITVMobilePlayer`: `NoClassDefFoundError: com.amazon.device.messaging.ADM` (Amazon Device Messaging missing).
- `com.spotify.tv.android`: occasional `startForegroundService()` timeout under heavy boot load.

---
*AI-Assisted Notes:* Findings collected and documented with **Antigravity (Google DeepMind)** over ADB logcat analysis, Magisk `De-bloater` overlay testing, and reboot verification. *Disclaimer:* AI-generated/experimental notes — package names and behavior may vary across Fire OS versions; verify before applying to another device.
