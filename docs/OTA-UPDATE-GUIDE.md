# GrapheneOS Android 17 QPR2 + KernelSU-Next + SUSFS Full Setup & Monthly OTA Guide (Pixel 6-9a / 10a)

> **Transparency & Maintenance Disclaimer:**
> This repository is a **personal DIY fork / template**, not an officially maintained distribution. It is built on top of [`ArisoN-ext/ksu-grapheneos`](https://github.com/ArisoN-ext/ksu-grapheneos), [`pershoot/KernelSU-Next`](https://github.com/pershoot/KernelSU-Next), [`simonpunk/susfs4ksu`](https://gitlab.com/simonpunk/susfs4ksu), [`sidex15/susfs4ksu-module`](https://github.com/sidex15/susfs4ksu-module), and [`chenxiaolong/avbroot`](https://github.com/chenxiaolong/avbroot).
>
> - **Hardware-tested:** ONLY **Pixel 7 (`panther` / `pantah`)** with an **unlocked bootloader** (GrapheneOS Android 17 QPR2, build `2026121600`).
> - **Untested:** All other `kernel_pixel_6.1` Pixels (6, 6 Pro, 6a, 7 Pro, 7a, 8, 8 Pro, 8a, 9, 9 Pro, 9 Pro XL, 9 Pro Fold, 9a, 10a) and all **locked-bootloader (`avbroot`)** workflows/scripts (the `avbroot` commands are CLI-verified against `v3.41.1`, not yet hardware-tested on a locked device).
> - **Not supported by these 6.1 SUSFS workflows:** Pixel 10 / 10 Pro / 10 Pro XL / 10 Pro Fold (`muzel` / `rango`, which use `kernel_pixel_6.6`).
> - **No maintenance guarantee:** Fork this repo and run your own builds. Keep stock GrapheneOS images ready to roll back, and always keep **OEM Unlocking** enabled.

Your `/data/adb/` directory (`modules`, `ksu` database & feature flags like `selinux_hide=1` / `avc_spoof=0`, `susfs4ksu/config.sh`, `post-fs-data.d/` scripts) **survives OTA updates automatically**.

---

## Supported `kernel_pixel_6.1` Targets

| Kernel target | Models (codenames) | Kernel partitions |
| --- | --- | --- |
| `raviole` | Pixel 6 (`oriole`), Pixel 6 Pro (`raven`) | `boot`, `dtbo`, `vendor_dlkm` |
| `bluejay` | Pixel 6a (`bluejay`) | `boot`, `dtbo`, `vendor_dlkm` |
| `pantah` | Pixel 7 (`panther`, tested), Pixel 7 Pro (`cheetah`) | `boot`, `dtbo`, `vendor_kernel_boot`, `system_dlkm`, `vendor_dlkm` |
| `lynx` | Pixel 7a (`lynx`) | `boot`, `dtbo`, `vendor_kernel_boot`, `system_dlkm`, `vendor_dlkm` |
| `shusky` | Pixel 8 (`shiba`), Pixel 8 Pro (`husky`) | `boot`, `dtbo`, `vendor_kernel_boot`, `system_dlkm`, `vendor_dlkm` |
| `akita` | Pixel 8a (`akita`) | `boot`, `dtbo`, `vendor_kernel_boot`, `system_dlkm`, `vendor_dlkm` |
| `caimito` | Pixel 9 (`tokay`), 9 Pro (`caiman`), 9 Pro XL (`komodo`) | `boot`, `dtbo`, `vendor_kernel_boot`, `system_dlkm`, `vendor_dlkm` |
| `comet` | Pixel 9 Pro Fold (`comet`) | `boot`, `dtbo`, `vendor_kernel_boot`, `system_dlkm`, `vendor_dlkm` |
| `tegu` | Pixel 9a (`tegu`) | `boot`, `dtbo`, `vendor_kernel_boot`, `system_dlkm`, `vendor_dlkm` |
| `stallion` | Pixel 10a (`stallion`) | `boot`, `dtbo`, `vendor_kernel_boot`, `system_dlkm`, `vendor_dlkm` |

---

## Part 1: Build & Flash the Kernel (Unlocked Bootloader, Tested on Pixel 7)

### 1. Build (or Download) the Kernel Bundle
1. **Fork this repository** on GitHub (or if you have a Pixel 7 and trust a prebuilt release, download `<device>-ksu-susfs-images.zip` and `companion-modules-bundle.zip` from Releases).
2. On **your fork**, open **Actions > `Build & Release GrapheneOS SUSFS All-in-One Bundle (Pixel 6-9a / 10a)` > Run workflow**:
   - `device`: pick your Pixel kernel target (e.g. `pantah`)
   - `kernel_branch`: leave empty (defaults to `17-qpr2`, or `17-qpr2-stallion` for `stallion`)
   - `ksu_ref` & `susfs_ref`: leave at their **pinned verified commit SHAs** for reproducible builds (only change to `dev-susfs` / `gki-android14-6.1` if you explicitly want bleeding-edge upstream)
   - `lto`: `thin`
   - `include_companion_modules`: `true` on first setup (`false` for routine monthly OTAs)
   - `publish_release`: `true`
3. Wait ~30-35 minutes, download **`<device>-ksu-susfs-images.zip`** (and `companion-modules-bundle.zip` on first setup) from your fork's Release, and extract into a fresh folder.

### 2. Apply the Official GrapheneOS OTA
1. Download `<codename>-ota_update-<BUILD>.zip` from `https://grapheneos.org/releases` and verify its SHA-256.
2. Boot into Recovery (`adb reboot recovery`), select **Apply update from ADB**, and run:
   ```sh
   adb sideload <codename>-ota_update-<BUILD>.zip
   ```
3. Select **Reboot to bootloader** (do not reboot to system yet, though booting stock once is harmless).

### 3. Flash the Custom Kernel Partitions
With the phone in **Fastboot (bootloader)** mode, run the included script from the extracted folder:
- **Windows (PowerShell):** `.\flash-windows.ps1`
- **Linux / macOS:** `./install.sh && fastboot reboot`

*(First-time migration from Magisk only: KernelSU-Next keeps `init_boot` 100% stock. Extract stock `init_boot.img` from the official OTA zip via `avbroot ota extract`, rename it to `stock_init_boot.img` in the same folder, and `flash-windows.ps1` will flash it automatically to remove Magisk.)*

---

## Part 1 (Alt): Locked Bootloader with `avbroot` (Experimental / Untested on Locked Hardware)

> **Critical Rules for Locked Bootloaders:**
> - **NEVER** run `fastboot oem disable-verification`, direct `fastboot flash`, or `AnyKernel3` on a locked bootloader. Verified Boot will reject the modified partitions and bootloop.
> - **Always keep `OEM Unlocking` enabled** in Developer Options before locking your bootloader.
> - Only use **your own private AVB and OTA signing keys**.
> - If you want the simplest locked-bootloader + Custota flow without custom kernels, use [`schnatterer/rooted-graphene`](https://github.com/schnatterer/rooted-graphene) (`pixincreate` Magisk flavor) + the [Magisk GrapheneOS 17 QPR2 guide](https://gist.github.com/Klavaro66/aa19c0665bd33d329453ffa94ac4ae73) instead.

### Option A: Local 1-Command Script (Keys Stay on Your PC)
1. Download the official GrapheneOS OTA zip (`<codename>-ota_update-<BUILD>.zip`) and extract `<device>-ksu-susfs-images.zip`.
2. Put [`avbroot` v3.41.1](https://github.com/chenxiaolong/avbroot/releases/tag/v3.41.1) in your PATH (or in the same folder).
3. Run the included helper script:
   - **Windows:** `.\patch-ota-avbroot.ps1 -OtaZip .\<codename>-ota_update-<BUILD>.zip`
   - **Linux / macOS:** `./patch-ota-avbroot.sh ./<codename>-ota_update-<BUILD>.zip`
4. On first run it generates your own RSA-4096 keys (`avb.key`, `ota.key`, `ota.crt`, `avb_pkmd.bin`), replaces the kernel partitions with `--rootless --replace`, re-signs `vbmeta` and the OTA, and runs `avbroot ota verify`.
5. Sideload the generated `*-ksu-susfs-signed.zip` in Recovery. On first locked setup only, flash `avb_pkmd.bin` (`fastboot flash avb_custom_key avb_pkmd.bin`) before locking.

### Option B: Automated GitHub Actions Workflow on Your Own Fork
1. Fork this repo and generate your own keys locally with `avbroot` (`avb.key`, `ota.key`, `ota.crt`).
2. Add 5 repository secrets in your fork (**Settings > Secrets and variables > Actions**):
   - `KEY_AVB` (contents of `avb.key`, raw PEM or base64)
   - `KEY_OTA` (contents of `ota.key`, raw PEM or base64)
   - `CERT_OTA` (contents of `ota.crt`, raw PEM or base64)
   - `PASSPHRASE_AVB`
   - `PASSPHRASE_OTA`
3. Open **Actions > `Build Locked-Bootloader avbroot Signed OTA (Fork + Own Keys)` > Run workflow**, pick your exact Pixel `codename` (e.g. `panther`), and wait for the signed & `avbroot ota verify`-checked OTA zip to appear in your fork's Releases.

---

## Part 2: First-Time KernelSU-Next + SUSFS Stack Setup

*(Skip this entire section on routine monthly OTAs; everything under `/data/adb/` persists automatically.)*

### Key Differences vs. Magisk (Read First!)
Do **not** follow Magisk habits blindly on KernelSU-Next + SUSFS:
- **No DenyList:** KernelSU-Next is **default-deny**. Non-root apps are denied `su` and have module mounts hidden by SUSFS automatically. You only grant root to explicit root apps in **Superuser** (no "Configure DenyList" step).
- **Built-in WebUI launcher:** KernelSU-Next Manager opens module WebUIs directly from the **Modules** tab. You do **not** need `MMRL` or `KsuWebUIStandalone`.
- **Metamodule is mandatory:** Unlike Magisk, KernelSU-Next does **not** mount module `system/` files (`BCR`, `ViPER4Android-RE`, `hosts`) unless a metamodule is installed. Use **`meta-mm` (Magic Mount)**, NEVER `meta-overlayfs`.
- **Native `sepolicy.rule` loading:** Unlike Magisk (with built-in Zygisk off), KernelSU-Next loads every enabled module's `sepolicy.rule` natively. You do **not** need a Magisk `sepolicy.rule` loop; you only need the 4 extra Android 17 `artd`/`dex2oat` rules if you use Vector.
- **Tighter GrapheneOS *Secure app spawning*:** Because mount hiding (SUSFS) and root (`su_compat`) both run **in the kernel**, you do **not** need to disable *Secure app spawning* for mount hiding or normal `su` apps. You only disable it per-app for apps that actually need **Zygisk / Xposed / HMA-OSS injection**.

---

### Step 1: Install the Matching UAPI v7 Manager APK
Because `pershoot/KernelSU-Next` `dev-susfs` uses **UAPI v7**, stable KernelSU-Next Manager `v3.4.2` (UAPI v5) will fail with a UAPI mismatch (`kernel=7, ksud=5`).
1. Download a matching **UAPI v7 `dev` Manager APK** from [KernelSU-Next Actions (`Build Manager CI`, branch `dev`)](https://github.com/KernelSU-Next/KernelSU-Next/actions?query=branch%3Adev+is%3Asuccess) and install it.
2. Open **KernelSU-Next Manager** and verify it shows **Working**.
   - *UI tip:* if only `Home` and `Settings` tabs appear on a fresh `dev` Manager install, check **Settings** to enable the **Superuser / Modules** tabs.
3. Grant `su` in **Superuser** only to apps that explicitly need root (e.g. Termux, AdAway, Tasker, ViPER4Android).
   - *SUSFS `no_su` cache tip:* if an app was already running when you granted it root, **force-stop and reopen it** (or reboot) so SUSFS refreshes its root permission.

### Step 2: Flash Core Modules + Add Vector SELinux Fix, Then Reboot (Boot 1)
Flash the modules from `companion-modules-bundle.zip` (or upstream) in **KernelSU-Next Manager > Modules**:
1. **[meta-mm (Magic Mount)](https://github.com/KernelSU-Modules-Repo/meta-mm)**: required metamodule for `system/` mounts (`BCR`, `ViPER4Android-RE`, systemless `hosts`). **Do NOT use `meta-overlayfs`** (it does not remap Magisk-style `system/vendor/` folders and bootloops on Pixel 7).
2. **`ksu_module_susfs-webui-v2.4.0-*.zip`**: bundled [`sidex15/susfs4ksu-module`](https://github.com/sidex15/susfs4ksu-module) WebUI (`44ed418`) paired with the exact matching `simonpunk/susfs4ksu` v2.4.0 `ksu_susfs_arm64` binary and `/proc/bootconfig` cleanup. *(Note: official `simonpunk/susfs4ksu/ksu_module_susfs` alone is only a commented CLI demo template without `config.sh` or WebUI.)*
3. **[NeoZygisk](https://github.com/JingMatrix/NeoZygisk)** v2.4 with GrapheneOS 17 QPR2 support ([PR #191](https://github.com/JingMatrix/NeoZygisk/pull/191), included in the bundle from [Klavaro66/NeoZygisk](https://github.com/Klavaro66/NeoZygisk/releases/tag/v2.4-303-grapheneos-17-qpr2)).
4. **[Vector](https://github.com/JingMatrix/Vector)** (optional, only if you use Xposed modules).
5. **[HMA-OSS](https://github.com/frknkrc44/HMA-OSS)** (**Zygisk** module ZIP + Manager APK, not the Xposed build).

**Before rebooting (only if using Vector):** Vector v2.2 is missing 4 Android 17 QPR2 `artd`/`dex2oat` SELinux rules, causing `"art_exec has crashed"` whenever you install or update an APK. Create a pure KernelSU-Next `post-fs-data.d` script from `adb shell` -> `su`:

```sh
cat << 'EOF' > /data/adb/post-fs-data.d/vector-sepolicy.sh
#!/system/bin/sh
# Android 17 QPR2 artd/dex2oat SELinux rules missing from Vector v2.2 sepolicy.rule.
# KernelSU-Next already loads each module's own sepolicy.rule natively.

if [ -x /data/adb/ksu/bin/ksud ] \
   && [ -d /data/adb/modules/zygisk_vector ] \
   && [ ! -f /data/adb/modules/zygisk_vector/disable ] \
   && [ ! -f /data/adb/modules/zygisk_vector/remove ]; then
    /data/adb/ksu/bin/ksud sepolicy patch \
        "allow artd xposed_file { file dir } *" \
        "allow dex2oat xposed_file file entrypoint" \
        "type_transition artd xposed_file process dex2oat" \
        "allow dex2oat installd unix_stream_socket *"
fi
EOF
sed -i 's/\r$//' /data/adb/post-fs-data.d/vector-sepolicy.sh
chmod 755 /data/adb/post-fs-data.d/vector-sepolicy.sh
```

**Now reboot (Reboot 1)** so all modules activate and `/data/adb/susfs4ksu/` is initialized.

### Step 3: Configure KernelSU-Next Features & SUSFS, Then Reboot (Boot 2)
Open a root shell (`adb shell su`) after Reboot 1:

1. **Set KernelSU-Next kernel features:**
   ```sh
   /data/adb/ksu/bin/ksud feature set kernel_umount 0
   /data/adb/ksu/bin/ksud feature set selinux_hide 1
   /data/adb/ksu/bin/ksud feature set avc_spoof 0
   /data/adb/ksu/bin/ksud feature save
   ```
   - `kernel_umount=0`: lets SUSFS handle mount hiding cleanly without conflicting with KSU's built-in umount.
   - `selinux_hide=1`: snapshots the stock SELinux policy at boot and hides `u:r:ksu:s0`, `u:object_r:ksu_file:s0`, `xposed_*`, and `zygisk_file` from `/sys/fs/selinux` and Netlink app probes. *(Note: `ksud feature set selinux_hide 1` returns `Try again (os error 11)` on first enable because the stock policy snapshot is taken at boot; `ksud feature save` + reboot activates it.)*
   - `avc_spoof=0`: prevents detectors from flagging `SELinux: Audit: Tampered (priv_app alias)`.

2. **Configure `/data/adb/susfs4ksu/config.sh` (or via SUSFS WebUI in KernelSU-Next Manager > Modules):**
   - `spoof_cmdline=1`
   - `hide_loops=1`
   - `hide_sus_mnts_for_all_or_non_su_procs=1`
   - `umount_for_zygote_iso_service=1`
   - `force_hide_lsposed=0`
   - `avc_log_spoofing=0` *(keep `0` to avoid `Audit: Tampered`)*
   - `susfs_log=0`
   - `disable_webui_bin_update=1` *(prevents the WebUI from overwriting the matching v2.4.0 `ksu_susfs` binary)*

3. **Hide NeoZygisk's working directory:**
   ```sh
   grep -qxF '/data/system/neozygisk' /data/adb/susfs4ksu/sus_path.txt 2>/dev/null || echo '/data/system/neozygisk' >> /data/adb/susfs4ksu/sus_path.txt
   ```

4. **Unlocked bootloader `/proc/bootconfig` check:** `fastboot oem disable-verification` adds `androidboot.verifiedbooterror = "ERROR_VERIFICATION"` and `androidboot.verifyerrorpart = "boot"` to `/proc/bootconfig`. The bundled `ksu_module_susfs-webui-v2.4.0-*.zip` already strips both lines automatically. If you installed an unpatched `sidex15` zip, add these two `sed` expressions to the `bootconfig` `sed -i` block in `/data/adb/modules/susfs4ksu/boot-completed.sh`:
   ```sh
   -e '/androidboot\.verifiedbooterror/d' \
   -e '/androidboot\.verifyerrorpart/d' \
   ```

5. **Reboot once more (Reboot 2)** so `selinux_hide=1` captures the clean stock SELinux policy snapshot at boot and SUSFS applies your config.

### Step 4: Install Standalone Vector Manager (If Using Vector)
On GrapheneOS, tapping Vector's status notification to open the parasitic manager crashes `zygote64` (`plat_seapp_contexts` restricts `user=shell` strictly to `com.android.shell`). Install the standalone APK bundled inside the module instead:

```sh
adb shell su -c "pm install -r /data/adb/modules/zygisk_vector/manager.apk"
```

### Step 5: Disable GrapheneOS *Secure App Spawning* Per-App (Zygisk/HMA-OSS Apps Only)
GrapheneOS enables **Secure app spawning** globally by default. While active on an app, **Zygisk modules** (Vector, HMA-OSS) cannot inject into that app.

**Keep the global toggle ON.** Unlike Magisk (where you also had to turn it off for mount hiding and root tools), on KernelSU-Next + SUSFS you only turn it **OFF per-app** where Zygisk/Xposed injection is actually needed:

> **Settings > Apps > [App] > Exploit protection > Disable "Secure app spawning"**

Turn it **OFF** for:
- **Vector Manager** (`org.matrix.vector.manager`) and any app using Xposed modules
- **Banking apps, detectors, and any app you configure in HMA-OSS** (so HMA-OSS Zygisk can hide installed packages and `dev_options` from them)
- **Sandboxed Google Play** (`Google Play services` and `Google Play Store`) only if you run Zygisk modules targeting GMS/Play Store

Leave it **ON** for everything else (browsers, messengers, untrusted apps, and normal `su` apps like Termux/Tasker/AdAway). Force-stop any toggled app that was already running.

### Step 6: Configure HMA-OSS (Zygisk)
1. Open **HMA-OSS**.
2. Go to **Template Manage > Create a Blacklist template** and check your root/mod apps (`com.rifsxd.ksunext`, `org.matrix.vector.manager`, HMA-OSS itself, and any other root tools you installed).
3. Go to **App Manage**, tap each app that checks installed packages (banking apps, detectors, etc.), enable hiding, and **assign your Blacklist template**. *(Creating a template alone does not apply it until assigned per-app.)*
4. If you leave Developer Options / USB Debugging enabled, enable HMA-OSS's **`dev_options`** settings hiding preset for those apps.
5. Make sure every app configured in HMA-OSS has per-app **Secure app spawning** turned **OFF** (Step 5), then force-stop and reopen those apps.

### Step 7: Migrating From Magisk Cleanup (Only If You Came From Magisk)
Once you verify KernelSU-Next + SUSFS works cleanly (and after backing up `/data/adb/magisk` + `/data/adb/magisk.db` to your PC), remove old Magisk leftovers so modules do not misdetect Magisk:
```sh
adb shell su -c "rm -rf /data/adb/magisk /data/adb/magisk.db && pm uninstall com.topjohnwu.magisk"
```

---

## Part 3: Verification & Emergency Recovery

### Post-Install / Post-OTA Checks (via ADB)
1. **KernelSU-Next UAPI & feature flags:**
   ```sh
   adb shell su -c "uname -r && /data/adb/ksu/bin/ksud --version && /data/adb/ksu/bin/ksud feature list"
   ```
   Confirm `uapi: 7`, `selinux_hide` = `ENABLED (1)`, `kernel_umount` = `DISABLED`, and `avc_spoof` = `DISABLED`.
2. **Clean `/proc/bootconfig`:**
   ```sh
   adb shell su -c "cat /proc/bootconfig | grep -E 'verifiedboot|verifyerror'"
   ```
   Expected: only `androidboot.verifiedbootstate = "green"`.
3. **Zero leaked mounts inside a target app** (open the app first):
   ```sh
   adb shell su -c 'PID=$(pidof <package.name>); grep -E "adb/modules|debug_ramdisk|ksu" /proc/$PID/mountinfo | wc -l'
   ```
   Expected: `0`.
4. **Clean `dexopt` (no `art_exec` crash if using Vector):**
   ```sh
   adb shell cmd package compile -m verify -f org.matrix.vector.manager
   ```
   Expected: `Success`.

### Dependency Resilience & Emergency Recovery
- **Pinned defaults:** `ksu_ref`, `susfs_ref`, `sidex15/susfs4ksu-module` (`44ed418`), and `avbroot` (`v3.41.1`) are pinned to verified commits/releases so upstream breaking changes do not silently break your builds. If a future GrapheneOS QPR renames `17-qpr2` or breaks a patch hunk, CI fails safely before producing any image.
- **Module bootloop rescue:** Press **Volume Down 3 times** during early boot to enter KernelSU-Next Safe Mode (disables all modules cleanly so Android boots).
- **Kernel rollback:** Extract stock kernel images from the official GrapheneOS OTA zip (`avbroot ota extract`) and flash them back via `fastboot` / `fastbootd` (unlocked), or sideload a stock/rootless OTA.

---

<details>
<summary><b>Upstream Bug Reports & Technical References</b></summary>

- **GrapheneOS `kernel_pixel_6.1` branch rename ([ArisoN-ext/ksu-grapheneos#5](https://github.com/ArisoN-ext/ksu-grapheneos/pull/5)):** Updates `kernel_pixel_6.1` from `17` to `17-qpr2` (`17-qpr2-stallion` for `stallion`).
- **NeoZygisk on GrapheneOS 17 QPR2 ([JingMatrix/NeoZygisk#191](https://github.com/JingMatrix/NeoZygisk/pull/191)):** GrapheneOS 17 QPR2 added a `cgroup_uid` parameter to `nativeForkAndSpecialize` / `nativeSpecializeAppProcess` in `libandroid_runtime.so`.
- **Windows NeoZygisk build fix ([JingMatrix/NeoZygisk#194](https://github.com/JingMatrix/NeoZygisk/pull/194)):** Fixes CMake `WORK_DIRECTORY` quoting on Windows.
- **Vector `art_exec` crash ([JingMatrix/Vector#1154](https://github.com/JingMatrix/Vector/issues/1154)):** Missing 4 Android 17 QPR2 `artd`/`dex2oat` SELinux rules fixed in Part 2, Step 2.
- **Vector parasitic manager crash ([JingMatrix/Vector#1155](https://github.com/JingMatrix/Vector/issues/1155)):** GrapheneOS `plat_seapp_contexts` restricts `user=shell` strictly to `com.android.shell`, requiring the standalone `manager.apk` in Part 2, Step 4.

</details>
