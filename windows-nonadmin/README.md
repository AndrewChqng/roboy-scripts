# Windows Non-Admin PowerShell Setups (`nonadmin.ps1`, `scrcpy.ps1`)

PowerShell scripts designed for standard (non-administrator) Windows accounts—installing tools strictly into `%LOCALAPPDATA%`, `CurrentUser` PowerShell scope, and `HKCU` registry/environment paths without requiring UAC elevation.

## Scripts

### 1. [`nonadmin.ps1`](./nonadmin.ps1)
Configures a modern PowerShell environment in user scope:
- Sets `RemoteSigned` execution policy for `CurrentUser` (if `Restricted` or `Undefined`)
- Adds `%LOCALAPPDATA%\Programs\bin` to user `PATH`
- Installs `Terminal-Icons` (`PSGallery`, `CurrentUser`)
- Downloads standalone `oh-my-posh.exe` (`posh-windows-amd64.exe`) and `zoxide.exe` (latest `x86_64-pc-windows-msvc` release)
- Downloads and registers `CaskaydiaCove Nerd Font` (`v3.2.1`) into `%LOCALAPPDATA%\Microsoft\Windows\Fonts` and `HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts`
- Downloads the `cobalt2.omp.json` Oh My Posh theme and writes `$PROFILE` with `PSReadLine` predictions, `zoxide`, `oh-my-posh`, Unix-like helpers (`touch`, `mkcd`, `ff`, `k9`, `pkill`, `pgrep`, `la`, `ll`, `df`, `head`, `tail`, `grep`, `which`), and Git shortcuts (`gs`, `ga`, `gc`, `gp`, `gpull`, `lazyg`)

### 2. [`scrcpy.ps1`](./scrcpy.ps1)
Installs the latest 64-bit Windows build of [`scrcpy`](https://github.com/Genymobile/scrcpy) without elevation:
- Queries GitHub Releases API for the latest `scrcpy-win64-*.zip` asset
- Extracts to `%LOCALAPPDATA%\Programs\scrcpy`
- Adds `%LOCALAPPDATA%\Programs\scrcpy` to the persistent User `PATH` (`HKCU`) and current session `PATH`

## Usage (PowerShell on Windows)

```powershell
powershell -ExecutionPolicy Bypass -File .\nonadmin.ps1
powershell -ExecutionPolicy Bypass -File .\scrcpy.ps1
```
