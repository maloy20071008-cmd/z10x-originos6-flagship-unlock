# iQOO Z10x / vivo T4x 5G OriginOS 6 Flagship Unlock

**Systemless KernelSU module that unlocks flagship-style Vivo/iQOO software features on the iQOO Z10x Global (I2404) and its vivo twin, the T4x 5G (V2437) — model codes `PD2445F_EX` / `PD2445DF_EX` — running OriginOS 6 / Android 16.**

Ported from **PhanTichROM's iQOO Z9 Turbo OriginOS 6 Flagship Unlock v1.0.6** and adapted to the Z10x/T4x stock `vivo_config.ini`, props, and configstore HAL. Everything is applied through KernelSU — `/system`, `/vendor` and other stock partitions are never modified.

![Device](https://img.shields.io/badge/device-iQOO%20Z10x%20(I2404)%20%2F%20vivo%20T4x%205G%20(V2437)-1f6feb)
![OS](https://img.shields.io/badge/OS-OriginOS%206%20%2F%20Android%2016-1f6feb)
![Root](https://img.shields.io/badge/root-KernelSU-8957e5)
![Version](https://img.shields.io/badge/version-v1.1.1--plus%20%7C%20v1.0.1-2ea043)

## Download

Flashable zips are attached to the [latest release](https://github.com/maloy20071008-cmd/z10x-originos6-flagship-unlock/releases/latest):

| Build | Module version | File | Contents |
|---|---|---|---|
| **Plus** | `v1.1.1-plus` (`versionCode 111`) | `z10x_originos6_flagship_unlock_v1.1.1_plus.zip` | Base unlock **+** extra blur/UI sections **+** `action.sh` status button |
| **Base** | `v1.0.1` (`versionCode 101`) | `z10x_originos6_flagship_unlock_v1.0.1.zip` | Parity build: base unlock only, matching the Z9 module's mutations |

Both builds share the module id `z10x_originos6_flagship_unlock`. Flashing **Plus** over **Base** is a clean upgrade; flashing **Base** again reverts the Plus-only sections. This release adds **vivo T4x 5G (`PD2445DF_EX`)** to the installer model guard and bumps both version codes so KernelSU shows an update over `v1.1.0-plus` / `v1.0.0`.

**SHA-256**

```text
8c8f3f03d1702d6e2b885ace5684d9aae9e57acb008ab48a3775b2340112a3f2  z10x_originos6_flagship_unlock_v1.1.1_plus.zip
825c0bea05bec43b4309c9d46244afaf1b31ec8867c724bd1a835b3e4ae4e5c0  z10x_originos6_flagship_unlock_v1.0.1.zip
```

## Requirements

- **Device:** iQOO Z10x Global (I2404) or vivo T4x 5G (V2437). The installer checks `ro.product.model.bbk` / `ro.vivo.product.model` (`PD2445F_EX`, `PD2445DF_EX`, `PD2445BF_EX`, `PD2445_EX`) and aborts on any other model. T4x reports `PD2445DF_EX` while sharing the `PD2445F_EX` build train; the Chinese iQOO Z10x (`V2445A` / `PD2445`) is **not** supported.
- **Firmware:** OriginOS 6 / Android 16. Built and validated on the Z10x against `PD2445F_EX_A_16.1.20.1.W30.V000L1`; the T4x reports the same firmware string (`PD2445F_EX_A_16.1.20.1.W30.V000L1`). Other builds are patched dynamically from the live INI (see [Installer behavior](#installer-behavior)).
- **Root:** KernelSU. The module uses KernelSU's `system.prop` handling and `post-mount.sh` boot stage.
- **Mount meta-module:** a KernelSU mount engine is required for the INI overlay — tested layout uses **Hybrid Mount 6.3.0**. The installer also detects `meta-hybrid_mount`, `meta-magic_mount`, `magic_mount` and `mountify`. Without one, the installer warns: props still apply, but the INI will not be mounted.

## What it changes

### Base unlock (Base and Plus)

**1. Six system properties** (`system.prop`, applied through KernelSU `resetprop`)

| Property | Value | Group |
|---|---|---|
| `persist.vivo.feature.super_performance_support` | `1` | Performance |
| `persist.vivo.audio.feature.uselowlatency.enable` | `true` | Audio low latency |
| `ro.vivo.user_refresh_rate_mode` | `true` | Refresh rate |
| `debug.graphics.game_default_frame_rate.disabled` | `1` | Game frame rate |
| `persist.vivo.multiwindow_rotatevalid` | `true` | Multi-window |
| `ro.vivo.livetext.cutout.version` | `1` | AI LiveText cutout SDK |

**2. `vivo_config.ini` overlay** (module file mounted over `/vendor/etc/vivo_config.ini`)

- `[vivo.software.spacesystem]` → `version=3`, `level=1`, `lite=0` (section inserted if absent)
- `[vivo.software.vehiclemovement]` → `support_auto=true` while preserving `support_color=false` and every other key
- `[vivo.software.smartkeybacktap]` → removed if present
- No other hardware, display, camera, charging, or connectivity sections are touched.

**3. Safe configstore HAL reload** (`post-mount.sh`)

After KernelSU/Hybrid Mount has mounted the INI and before zygote starts:

1. Verifies the mounted INI actually contains the base unlock (otherwise skips and logs).
2. If the configstore HAL is not running yet (clean cold boot), exits cleanly — the HAL will start with the mounted INI.
3. If the HAL is already running (soft reboot, or cached old INI), sends `SIGTERM`, waits up to 5 seconds for init to respawn it, and checks `vendor.vivoconfigstore.ready=true`.
4. Logs everything to `/data/adb/modules/z10x_originos6_flagship_unlock/post-mount.log`.

This prevents the HAL from serving a cached copy of the stock INI during the boot where the overlay first becomes active.

### Plus extras (`v1.1.1-plus`)

Plus adds the Z9-stock INI sections that the Z10x/T4x framework reads:

| INI section | Change | Notes |
|---|---|---|
| `[vivo.software.windowdeformblur]` | `support_blur = 1` | Z10x stock is `0` |
| `[vivo.software.realtimeblur]` | section added | |
| `[vivo.software.vglasseffect]` | section added | Liquid glass effect |
| `[vivo.software.motionblur]` | section added | Motion blur also needs `motion_blur_state=1` |
| `[vivo.software.immersive.v2]` | section added + `vivo-support=1` | |
| `[vivo.software.upslide.back.hiboard]` | section added | |
| `[vivo.software.monstermode]` | section added | Experimental; may be inert on Z10x/T4x |

- Plus also installs `action.sh`: the KernelSU **Action** button prints a read-only status report (mounted INI flags, props, `motion_blur_state`, configstore PID/ready, last lines of `post-mount.log`).
- The extra blur/effect sections are **experimental**: they ask more of the GPU and can cause extra battery drain or UI glitches. The Base build deliberately stays at parity with the original Z9 module's actual mutations.
- Motion blur needs the system setting `motion_blur_state=1`; the section is read at boot, so reboot after enabling both.

## Installation

1. Download the zip you want from [Releases](https://github.com/maloy20071008-cmd/z10x-originos6-flagship-unlock/releases/latest) and copy it to the phone.
2. Open **KernelSU Manager → Modules → Install from file** and pick the zip.
3. Reboot.
4. Check status:
   - **Plus:** tap **Action** on the module card, or run:
     ```sh
     su -c 'sh /data/adb/modules/z10x_originos6_flagship_unlock/action.sh'
     ```
   - **Either build:** inspect the boot log and props:
     ```sh
     su -c 'cat /data/adb/modules/z10x_originos6_flagship_unlock/post-mount.log'
     su -c 'getprop persist.vivo.feature.super_performance_support'   # 1
     ```
5. **Plus motion blur (optional):**
   ```sh
   su -c 'settings put system motion_blur_state 1'
   ```
   then reboot.

Feature flags are cached by zygote, SystemUI and the launcher, so changes only fully apply after a reboot (or a soft reboot that re-runs `post-mount.sh`).

## Uninstall / revert

- **Plus → Base:** flash the Base zip in KernelSU Manager (same module id) and reboot.
- **Remove completely:** delete the module in KernelSU Manager and reboot. Stock partitions were never modified, so the stock `vivo_config.ini` and props return immediately.

## Installer behavior

`customize.sh` in each build:

1. Aborts unless the device reports a supported Z10x / T4x model (`PD2445F_EX`, `PD2445DF_EX`, `PD2445BF_EX`, `PD2445_EX`).
2. Aborts if `/vendor/etc/vivo_config.ini` is missing.
3. Computes the live INI SHA-256. If it matches the known stock Z10x/T4x build (`e2a00461572e5dbcbdead0be8ba743843881c865b402500c015975ea219d4309`), it uses the pre-patched INI shipped in the zip. Otherwise it patches the live INI dynamically with `awk` — preserving all hardware-specific sections — and checks the result.
4. Verifies the patched INI contains every required value (`verify_ini`), then aborts if anything is missing.
5. Sets ownership and permissions: `root:root`, dirs `0755`, configs `0644`, scripts `0755`, and SELinux `u:object_r:vendor_configs_file:s0` on the INI and its `etc` directory via KernelSU `set_perm`.
6. Warns if no known KernelSU mount meta-module is installed.

After a firmware update that changes the stock INI, just re-flash the module so `customize.sh` can re-patch from the new live file.

## Repository layout (source)

```text
base/                 Flashable Base module source (zip root layout)
  META-INF/           KernelSU/Magisk-compatible installer entry
  customize.sh        Model check, INI pre-patch/dynamic patch, verification, perms
  module.prop         Module metadata (v1.0.1, versionCode 101)
  post-mount.sh       Configstore HAL refresh + boot verification log
  system.prop         6 system properties
  system/vendor/etc/vivo_config.ini   Pre-patched Base INI for the known stock build
plus/                 Flashable Plus module source (adds action.sh + Plus INI)
  action.sh           Read-only KernelSU Action button status report
  ...
scripts/build.sh      Packages base/ and plus/ into dist/*.zip
```

The `base/` and `plus/` trees are complete, ready-to-package module roots (`META-INF`, scripts, `module.prop`, `system.prop`, `system/vendor/etc/vivo_config.ini`).

### Build from source

```sh
git clone https://github.com/maloy20071008-cmd/z10x-originos6-flagship-unlock.git
cd z10x-originos6-flagship-unlock
./scripts/build.sh
```

Outputs:

```text
dist/z10x_originos6_flagship_unlock_v1.0.1.zip
dist/z10x_originos6_flagship_unlock_v1.1.1_plus.zip
```

Only `bash`, `zip` and `sha256sum` are needed (Linux, macOS, WSL or Git Bash). The generated zips are functionally identical to the release assets; byte-level hashes may differ because of zip timestamps.

### Installer source map

| File | Purpose |
|---|---|
| `base/customize.sh` / `plus/customize.sh` | `patch_ini()` + `verify_ini()` awk logic, model guard, stock-hash check, SELinux/perm setup |
| `base/post-mount.sh` | Runs post-mount; verifies live INI unlock; reloads configstore HAL if already running; writes `post-mount.log` |
| `plus/action.sh` | Parses mounted INI with awk and prints live unlock/props/HAL status |
| `base/system.prop` / `plus/system.prop` | Six KernelSU-managed props |
| `base/system/vendor/etc/vivo_config.ini` | Pre-patched Base INI (known stock build) |
| `plus/system/vendor/etc/vivo_config.ini` | Pre-patched Plus INI (known stock build, SHA-256 `9d937d770cedfa7235abf0fde5d98057f024c6f382517892006bacc269111ca6`) |

## Validation

- Shell syntax checked on all scripts (`sh -n`).
- Dynamic `awk` patch output from the known stock Z10x INI verified byte-identical to the pre-patched Plus INI (same stock hash is expected on the T4x since both report build `PD2445F_EX_A_16.1.20.1.W30.V000L1`; any differing T4x build is patched dynamically); patch idempotence, missing/partial sections, empty/no-trailing-newline files, and `smartkeybacktap` stripping covered.
- Installer aborts verified for wrong model, bad/missing INI and failed verification; unknown-build/stock flows exercised with stubbed KernelSU helpers. T4x (`PD2445DF_EX`) stock-hash, dynamic-patch, and Z10x flows re-verified for both Base and Plus; wrong-model abort still fires.
- `post-mount.sh` logic and `action.sh` output verified with stubbed device commands.
- Root shell scripts (module file install, INI rewrite, status collection) dry-run on an actual iQOO Z10x (OriginOS 6 / Android 16) under `/data/local/tmp` through KernelSU `su`, confirming root write behavior, heredoc handling, permissions and SELinux labels on device; temporary files were removed afterwards.
- Flashing the zip onto the phone is left to the user; do a full reboot after installing so the overlay and configstore reload run in the intended boot order.

## Credits

- **Original Z9 Turbo module:** PhanTichROM — *iQOO Z9 Turbo OriginOS 6 Flagship Unlock v1.0.6* (base unlock sections, props, and overall approach).
- **Z10x / T4x port:** Void / [maloy20071008-cmd](https://github.com/maloy20071008-cmd) — adapted INI, installer, configstore `post-mount.sh` hook, Plus variant, `action.sh`, and T4x (`PD2445DF_EX`) model-guard support.

Not affiliated with vivo, iQOO, or the KernelSU project. Use at your own risk on a rooted device; keep a way to disable KernelSU modules if you experiment with the Plus build.
