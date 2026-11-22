# roboy-scripts

Personal utility scripts, device notes, and system configuration guides.

---

## Directory Index

| Folder | Scripts / Files | Description |
| --- | --- | --- |
| [`magisk-addond-cache-fallback/`](./magisk-addond-cache-fallback/) | [`magisk_addon.d.sh`](./magisk-addond-cache-fallback/magisk_addon.d.sh), [`sync_magisk_addon.sh`](./magisk-addond-cache-fallback/sync_magisk_addon.sh), [`install.sh`](./magisk-addond-cache-fallback/install.sh) | Keeps Magisk `addon.d` working across ROM OTAs on encrypted `/data` with LineageOS Recovery by staging binaries in `/cache/magisk_addon`. |
| [`fire-tv-4k-max/`](./fire-tv-4k-max/) | [`fire 4k max`](./fire-tv-4k-max/fire%204k%20max) | Disabled Amazon Fire OS bloatware/OTA package list (`pm list packages -d`) and ADB global overscan values. |
| [`kscreen-custom-modes/`](./kscreen-custom-modes/) | [`README.md`](./kscreen-custom-modes/README.md) | Guide for adding, listing, switching, and removing custom KDE Plasma / Wayland display modes via `kscreen-doctor`. |
| [`windows-nonadmin/`](./windows-nonadmin/) | [`nonadmin.ps1`](./windows-nonadmin/nonadmin.ps1), [`scrcpy.ps1`](./windows-nonadmin/scrcpy.ps1) | Rootless Windows PowerShell installers (`CurrentUser` / `HKCU` scope) for Oh My Posh, Zoxide, Terminal-Icons, Nerd Font, and `scrcpy`. |
| [`exif-timestamp/`](./exif-timestamp/) | [`exif-timestamp.sh`](./exif-timestamp/exif-timestamp.sh) | Recursively syncs image/video file timestamps (`touch -t`) to embedded EXIF/metadata creation dates via `exiftool`. |
| [`bilingual-month-folders/`](./bilingual-month-folders/) | [`chinesefolder.sh`](./bilingual-month-folders/chinesefolder.sh) | Creates 12 bilingual English + Chinese monthly folders (`January 一月 <year>` .. `December 十二月 <year>`). |
| [`book-isbn-lookup/`](./book-isbn-lookup/) | [`googlebooks.py`](./book-isbn-lookup/googlebooks.py), [`openbooksapi.py`](./book-isbn-lookup/openbooksapi.py) | Enriches a `books.csv` (`Title,Author`) with ISBNs via Google Books API (multithreaded) or Open Library API. |

---

## Android & Embedded Devices
- **[Magisk `addon.d` `/cache` Fallback](./magisk-addond-cache-fallback/)** — Automated boot sync and fallback trampoline allowing Magisk `99-magisk.sh` to re-patch `boot.img` during LineageOS OTAs when recovery cannot decrypt `/data`.
- **[Amazon Fire TV Stick 4K Max Notes](./fire-tv-4k-max/)** — List of disabled Fire OS packages and overscan calibration setting (`overscan_values`).

## Linux / KDE Plasma (Wayland)
- **[KDE Plasma / Wayland Custom Display Modes (`kscreen-doctor`)](./kscreen-custom-modes/)** — Instructions for adding, inspecting, switching, and removing custom resolution/refresh-rate modes.
- **[AndrewChqng/kde-wayland-gestures](https://github.com/AndrewChqng/kde-wayland-gestures)** — Separated repository for custom 4-finger Wayland touchpad gestures (volume, internal brightness, media control).

## Windows (Non-Admin)
- **[Windows Non-Admin PowerShell Setups](./windows-nonadmin/)** — [`nonadmin.ps1`](./windows-nonadmin/nonadmin.ps1) (Oh My Posh, Zoxide, Terminal-Icons, CaskaydiaCove Nerd Font, `$PROFILE`) and [`scrcpy.ps1`](./windows-nonadmin/scrcpy.ps1) (latest 64-bit `scrcpy` installed to `%LOCALAPPDATA%` + User `PATH`).

## File & Data Utilities
- **[EXIF Timestamp Sync](./exif-timestamp/)** — [`exif-timestamp.sh`](./exif-timestamp/exif-timestamp.sh) recursively restores photo (`DateTimeOriginal`) and video (`CreateDate`) file modification times.
- **[Bilingual Month Folders](./bilingual-month-folders/)** — [`chinesefolder.sh`](./bilingual-month-folders/chinesefolder.sh) generates 12 English/Chinese month directories for a given year.
- **[Book ISBN CSV Lookup](./book-isbn-lookup/)** — [`googlebooks.py`](./book-isbn-lookup/googlebooks.py) and [`openbooksapi.py`](./book-isbn-lookup/openbooksapi.py) append ISBN-13/ISBN-10 lookups to a CSV of book titles and authors.

---

### Credits & Disclaimers

- **AI Assistance**: Documentation, reorganization, and recent scripts (`magisk-addond-cache-fallback`, `kscreen-custom-modes`) were authored and verified with assistance from **Antigravity (Google DeepMind)**.
- **Disclaimer**: Scripts in this repository modify system files, display timings, Windows user profiles/registry entries, or Android boot/recovery hooks. Experimental use only; review each script and folder README before running, and use at your own discretion.
