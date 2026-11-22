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
