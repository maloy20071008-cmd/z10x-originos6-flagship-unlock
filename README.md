# iQOO Z10x / vivo T4x 5G OriginOS 6 Flagship Unlock

**One systemless KernelSU module that unlocks flagship-style Vivo/iQOO software features on the iQOO Z10x in both Global (I2404) and China (V2445A / PD2445) editions, plus its vivo twin, the T4x 5G (V2437) — model codes `PD2445F_EX` / `PD2445DF_EX` / `PD2445` — running OriginOS 6 / Android 16.**

Ported from **PhanTichROM's iQOO Z9 Turbo OriginOS 6 Flagship Unlock v1.0.6** and optimized for the Z10x/T4x stock `vivo_config.ini`, props, and configstore HAL. Everything is applied through KernelSU — `/system`, `/vendor` and other stock partitions are never modified.

![Device](https://img.shields.io/badge/device-iQOO%20Z10x%20(Global%2FCN)%20%2F%20vivo%20T4x%205G-1f6feb)
![OS](https://img.shields.io/badge/OS-OriginOS%206%20%2F%20Android%2016-1f6feb)
![Root](https://img.shields.io/badge/root-KernelSU-8957e5)
![Version](https://img.shields.io/badge/version-v2.1.0-2ea043)

## Download

Flashable zip: [latest release — v2.1.0](https://github.com/maloy20071008-cmd/z10x-originos6-flagship-unlock/releases/latest)

| Module version | File | Size |
|---|---|---|
| `v2.1.0` (`versionCode 210`) | `z10x_originos6_flagship_unlock_v2.1.0.zip` | 12,434 bytes |

**SHA-256**

```text
840a603d9aa0388727492c76544555ffff077fc6f7b61a2ce7735c2a4656ba91  z10x_originos6_flagship_unlock_v2.1.0.zip
```

This is a **single non-variant module** (module id `z10x_originos6_flagship_unlock`) supporting Global and CN Z10x plus T4x. The earlier Base (`v1.0.x`), Plus (`v1.1.x-plus`) and `v2.0.0` zips are superseded and kept only in their old releases; flashing `v2.0.0` or `v2.1.0` over any of them is an in-place upgrade.

## Requirements

- **Device:** iQOO Z10x Global (I2404), iQOO Z10x China (V2445A / PD2445), or vivo T4x 5G (V2437). The installer checks `ro.product.model.bbk`, `ro.vivo.product.model` and `ro.product.model` against the Global codes (`PD2445F_EX`, `PD2445DF_EX`, `PD2445BF_EX`, `PD2445_EX`, `I2404`, `V2437`) and the CN codes (`V2445A`, `PD2445`, `PD2445M`, `PD2445I`), detects the region, and aborts on anything else. T4x reports `PD2445DF_EX` while sharing the `PD2445F_EX` build train. Chinese `vivo Y300t` / `Y300+` (`PD2445D` / `V2445EA`) are **not** supported.
- **Firmware:** OriginOS 6 / Android 16. Built and validated against the Global Z10x/T4x build `PD2445F_EX_A_16.1.20.1.W30.V000L1`. The CN Z10x uses its own CN firmware train (`PD2445..._A_...`, e.g. `PD2445_A_16.x`), and other/newer builds are patched dynamically from the live INI — CN-only sections and custom attributes are preserved (see [Installer behavior](#installer-behavior)).
- **Root:** KernelSU. The module uses KernelSU's `system.prop` handling and `post-mount.sh` boot stage.
- **Mount meta-module:** a KernelSU mount engine is required for the INI overlay — tested layout uses **Hybrid Mount 6.3.0**. The installer also detects `meta-hybrid_mount`, `meta-magic_mount`, `magic_mount` and `mountify`. Without one, the installer warns: props still apply, but the INI will not be mounted.

## What it changes

### 1. System properties (`system.prop`)

Six KernelSU-managed props:

- `persist.vivo.feature.super_performance_support=1`
- `persist.vivo.audio.feature.uselowlatency.enable=true`
- `ro.vivo.user_refresh_rate_mode=true`
- `debug.graphics.game_default_frame_rate.disabled=1`
- `persist.vivo.multiwindow_rotatevalid=true`
- `ro.vivo.livetext.cutout.version=1`

### 2. Optimized `vivo_config.ini`

The installer pre-patches stock (or dynamically patches a different live INI) into this canonical feature set, preserving all unrelated hardware/display sections and attributes:

| Section | Setting | Purpose |
|---|---|---|
| `[vivo.software.spacesystem]` | `version=3`, `level=1`, `lite=0`, `no_launcher_blur=true` | Enables flagship SpaceSystem blur (system/recents/notification surfaces) while turning **off launcher dynamic blur**, cutting the main GPU blur cost in the launcher. |
| `[vivo.software.vehiclemovement]` | `support_auto=true` | Enables auto vehicle-movement behavior; `support_color` and other stock keys are preserved. |
| `[vivo.software.monstermode]` | section present | Performance mode feature. **iQOO brands it Monster Mode; vivo brands it Boost Mode** on the T4x 5G — same shared feature key. `power_save_type=5` is the system setting that activates it. |
| `[vivo.software.immersive.v2]` | `vivo-support=1` | Immersive gesture/navigation feature flag. |
| `[vivo.software.upslide.back.hiboard]` | `is_support_realblur=0` | Enables up-slide recents to HiBoard without dynamic real-blur overhead. |
| `[vivo.software.windowdeformblur]` | `support_blur = 0` | Stock value, explicitly enforced so window-deform blur stays off. |

**Stripped / dropped sections** (removed if present from older modules or foreign builds):

- `[vivo.software.smartkeybacktap]` — removed for parity with the Z9 mutation set.
- `[vivo.software.realtimeblur]`, `[vivo.software.vglasseffect]`, `[vivo.software.motionblur]` — GPU-heavy / experimental blur extras that were only in the old Plus build; dropped to reduce lag and heat.

### v2.1.0 changes

- **Added CN support:** iQOO Z10x China (`V2445A` / `PD2445`, plus `PD2445M` / `PD2445I` properties). Detected as region **CN** with **Monster Mode** branding; CN stock INIs are dynamically patched while preserving CN-specific sections, and `Y300t` / `Y300+` (`PD2445D` / `V2445EA`) remain rejected.
- Vendor's CN builds have their own INI hash, so the pre-patched INI fast path is only used for the known Global stock hash; CN devices take the dynamic-patch path.

### Changes vs the old Base / Plus builds

- **One zip instead of two.** All users get the optimized feature set; there is no separate Plus-only INI anymore.
- **Kept from Base:** SpaceSystem v3/level=1/lite=0, VehicleMovement `support_auto=true`, `smartkeybacktap` stripping, 6 props, `windowdeformblur support_blur=0`, post-mount configstore reload.
- **Kept from Plus, selectively:** `monstermode` (Monster Mode / Boost Mode), `immersive.v2`, `upslide.back.hiboard` (now with `is_support_realblur=0`), and the Action button status report.
- **Added for performance:** `no_launcher_blur=true` in SpaceSystem; HiBoard upslide dynamic blur turned off.
- **Removed from Plus:** `realtimeblur`, `vglasseffect`, `motionblur`, and `windowdeformblur support_blur=1`.

## Install

1. Make sure a KernelSU mount meta-module is installed (Hybrid Mount 6.3.0 tested).
2. Install `z10x_originos6_flagship_unlock_v2.1.0.zip` in the KernelSU module manager.
3. Reboot fully.
4. Optional: tap the module's **Action** button in KernelSU for a read-only status report (mounted INI checks, six props, `power_save_type`, configstore HAL and last boot log).

Upgrading from `v2.0.0`, Base `v1.0.x` or Plus `v1.1.x-plus`: flash the same zip and reboot — the same module id is reused and the old INI is replaced.

For the performance mode itself: on iQOO the toggle is **Monster Mode**; on vivo T4x the same toggle is labelled **Boost Mode**. When enabled the system sets `power_save_type=5`, which drives the SystemUI indicator and launcher behavior.

## Installer behavior

1. Aborts unless the device reports a supported Global or CN Z10x / T4x model (`PD2445F_EX`, `PD2445DF_EX`, `PD2445BF_EX`, `PD2445_EX`, `I2404`, `V2437`, `V2445A`, `PD2445`, `PD2445M`, `PD2445I`). Prints the detected region (Global / CN) and mode branding (Monster Mode on Global and CN iQOO, Boost Mode on vivo T4x).
2. Aborts if `/vendor/etc/vivo_config.ini` is missing.
3. Computes the live INI SHA-256. If it matches the known stock Z10x/T4x INI (`e2a00461572e5dbcbdead0be8ba743843881c865b402500c015975ea219d4309`), it uses the pre-patched INI shipped in the zip (SHA-256 `d35a81041af81245f888c3efdf73d7ab256947e6e9c0ee9d751ce2902bb17e0c`). Otherwise it patches the live INI dynamically with `awk`, preserving all hardware-specific and CN-specific sections/attributes and normalizing previous Base/Plus/CN INIs.
4. Verifies the patched INI contains every required value (`verify_ini`), then aborts if anything is missing.
5. Sets ownership and permissions: `root:root`, dirs `0755`, configs `0644`, scripts `0755`, and SELinux `u:object_r:vendor_configs_file:s0` on the INI and its `etc` directory via KernelSU `set_perm`.
6. Warns if no known KernelSU mount meta-module is installed.

After a firmware update that changes the stock INI, just re-flash the module so `customize.sh` can re-patch from the new live file.

`post-mount.sh` runs before zygote/SystemUI start and refreshes the configstore HAL if it is already running (e.g. soft reboot), so the new INI is loaded before apps cache feature flags. It writes its status to `/data/adb/modules/z10x_originos6_flagship_unlock/post-mount.log`. `action.sh` reports the same checks on demand.

## Repository layout (source)

```text
module/               Complete flashable module source (zip root layout)
  META-INF/           KernelSU/Magisk-compatible installer entry
  customize.sh        Model check, INI pre-patch/dynamic patch, verification, perms
  action.sh           Read-only KernelSU Action button status report
  module.prop         Module metadata (v2.1.0, versionCode 210)
  post-mount.sh       Configstore HAL refresh + boot verification log
  system.prop         6 system properties
  system/vendor/etc/vivo_config.ini   Pre-patched optimized INI for the known stock build
scripts/build.sh      Packages module/ into dist/z10x_originos6_flagship_unlock_<version>.zip
```

### Build from source

```sh
git clone https://github.com/maloy20071008-cmd/z10x-originos6-flagship-unlock.git
cd z10x-originos6-flagship-unlock
./scripts/build.sh
```

Output:

```text
dist/z10x_originos6_flagship_unlock_v2.1.0.zip
```

Only `bash`, `zip` and `sha256sum` are needed (Linux, macOS, WSL or Git Bash). The generated zip is functionally identical to the release asset; byte-level hash may differ because of zip timestamps.

### Installer source map

| File | Purpose |
|---|---|
| `module/customize.sh` | `patch_ini()` + `verify_ini()` awk logic, T4x/Z10x model guard, stock-hash fast path, SELinux/perm setup |
| `module/post-mount.sh` | Verifies mounted optimized INI, reloads configstore HAL if already running, writes `post-mount.log` |
| `module/action.sh` | Parses mounted INI with awk and prints live unlock/props/HAL status with Monster/Boost branding |
| `module/system.prop` | Six KernelSU-managed props |
| `module/system/vendor/etc/vivo_config.ini` | Pre-patched optimized INI for the known stock build (SHA-256 `d35a81041af81245f888c3efdf73d7ab256947e6e9c0ee9d751ce2902bb17e0c`) |

## Validation

- Shell syntax checked on all scripts (`sh -n`), including the installer entry.
- Dynamic `awk` patch output from the known stock Z10x/T4x INI verified byte-identical to the pre-patched INI in the zip; patch idempotence verified on the optimized output.
- Upgrades from the previous Base (`4878d132…`) and Plus (`9d937d77…`) INIs verified: legacy blur extras stripped, window-deform blur reset to 0, new optimized markers added, verification passes.
- Edge cases verified: existing partial `spacesystem`/`vehiclemovement`/`windowdeformblur` sections with extra attributes preserved, `smartkeybacktap` stripped, unknown hardware sections/values preserved, CRLF and no-trailing-newline inputs, wrong-model abort, missing-INI abort.
- Global T4x (`PD2445DF_EX`) and Z10x (`PD2445F_EX` / `PD2445BF_EX` / `PD2445_EX`) installer flows verified; Boost Mode vs Monster Mode banner strings verified.
- CN Z10x flows verified with `PD2445`, `PD2445M`, `PD2445I`, and `V2445A`-only properties: detected as `Region: CN`, `Monster Mode`, dynamic patch preserves CN-only sections/attributes (`spacesystem`/`monstermode` extra keys, custom sections) while stripping legacy extras; `PD2445D` / `V2445EA` (Y300t / Y300+) and other models rejected.
- `post-mount.sh` and `action.sh` run against stock and optimized INIs with stubbed device commands: stock correctly reports `SKIPPED` / `overlay active : no`; optimized INI reports `NOT_RUNNING_YET` (clean boot path) / `overlay active : yes`.
- `unzip -t` passed on the release zip.
- Flashing the zip onto the phone is left to the user; do a full reboot after installing so the overlay and configstore reload run in the intended boot order.

## Credits

- **Original Z9 Turbo module:** PhanTichROM — *iQOO Z9 Turbo OriginOS 6 Flagship Unlock v1.0.6* (base unlock sections, props, and overall approach).
- **Z10x / T4x port & optimization:** Void / [maloy20071008-cmd](https://github.com/maloy20071008-cmd) — adapted INI, installer, configstore `post-mount.sh` hook, `action.sh`, T4x (`PD2445DF_EX`) and CN Z10x (`V2445A` / `PD2445`) support, single optimized build with launcher blur reduction.

Not affiliated with vivo, iQOO, or the KernelSU project. Use at your own risk on a rooted device; keep a way to disable KernelSU modules if you experiment.
