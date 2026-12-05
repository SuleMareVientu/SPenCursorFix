# S Pen Cursor & Palm Rejection Fix

Fixes the stylus hover pointer and S Pen + palm multi-touch handling on LineageOS / AOSP Galaxy Tab S8 tablets (Android 16 / LineageOS 23.x). Replaces the desktop mouse arrow with a density-scaled circular dot while keeping mouse, trackpad, and touch input working cleanly alongside palm rejection.

## Architecture

1. **Companion Module (`spen_idc_overlay-v1.5.2.zip`, in `idc_module/`)**
   - KernelSU / Magisk module that provides `sec_e-pen.idc` (`touch.deviceType = touchScreen`, `touch.orientationAware = 1`) across `/system`, `/vendor`, and `/product` IDC directories (including early bind-mounts in `customize.sh` and `post-fs-data.sh`).
   - Prevents the stylus from being classified as a relative mouse, eliminating cursor flashes on hover entry and touch contact.
   - Sets `persist.device_config.input_native_boot.palm_rejection_enabled = 0` so AOSP `UnwantedInteractionBlocker` does not conflict with kernel-level palm handling.
   - On boot (`service.sh`), forces Novatek TSP to stay out of `PALM_SUPPORT_STYLUS` single-touch lockout (`set_note_mode,0`), enables `/sys/module/i2c_core/parameters/sec_ts_block_spen_mode`, and configures the kernel `/sys/module/input_core/parameters/sec_touch_*` palm/halo classifier thresholds.

2. **LSPosed Module (`SPenCursorFix-v1.0.1-release.apk`, in `app/`)**
   - Hooks `InputManagerService.setPointerIcon` in `system_server`.
   - Replaces standard cursor requests for the stylus with a customizable dot icon while passing through hidden canvas requests (`TYPE_NULL`), custom app brush reticles (`TYPE_CUSTOM`), stylus handwriting scribble badges (`TYPE_HANDWRITING`), and split-screen/window resize handles.
   - Built with Jetpack Compose with live in-app hover preview.

3. **Companion Kernel (Galaxy Tab S8 `gts8x`)**
   - Required for the `sec_touch_*` and `sec_ts_block_spen_mode` kernel parameters and `sec_e-pen` axis resolution (`101`) configured by `spen_idc_overlay-v1.5.2.zip`.

## Installation

1. Flash the companion kernel zip (`gts8x_A16_SUKISU_SuSFS-KPM_palmfix_*.zip`) in recovery or KernelSU/AnyKernel3.
2. Flash `spen_idc_overlay-v1.5.2.zip` in KernelSU or Magisk Manager.
3. Install `SPenCursorFix-v1.0.1-release.apk`, enable it in LSPosed with scope **System Framework** (`android`), and reboot.

## Configuration

Stylus hover dot settings can be changed from the app:

| Setting | Default | Description |
|---|---|---|
| Enable S Pen Cursor Fix | `true` | Master toggle for the Xposed hook |
| Hover Dot Color | `#B6E5EA` | Integrated color picker + presets |
| Hover Dot Size | `4.0 dp` | Slider (2.0 to 10.0 dp) |
| Target Device Name | `sec_e-pen` | Input device name match filter |
| Verbose Logging | `false` | Logcat debug diagnostics |

## Building

Prerequisites: JDK 17+, Android SDK (API 36).

```powershell
# Windows
pwsh -File ./scripts/build.ps1
```

```bash
# Linux / macOS
./scripts/build.sh
```

Build outputs are placed in `out/` (gitignored; attach release artifacts to GitHub Releases):
- `SPenCursorFix-v1.0.1-release.apk`
- `spen_idc_overlay-v1.5.2.zip`
