# KernelSU-Next (+ optional SUSFS) kernels for GrapheneOS

> **Personal DIY Fork / Transparency Notice**
>
> This is a **personal fork** of [`ArisoN-ext/ksu-grapheneos`](https://github.com/ArisoN-ext/ksu-grapheneos) with GrapheneOS `17-qpr2` updates, optional [`pershoot/KernelSU-Next`](https://github.com/pershoot/KernelSU-Next) (`dev-susfs`, UAPI v7) + [`simonpunk/susfs4ksu`](https://gitlab.com/simonpunk/susfs4ksu) v2.4.0 support, Windows flash scripts, and experimental [`avbroot`](https://github.com/chenxiaolong/avbroot) locked-bootloader OTA helpers.
>
> - **Not a maintained distribution:** I am not maintaining this as a long-term project or providing support. Fork it, inspect the workflows, and run your own builds.
> - **Hardware-tested ONLY on:** **Pixel 7 (`panther` / `pantah`)** with an **unlocked bootloader** (GrapheneOS Android 17 QPR2, `2026121600`).
> - **Untested:** All other Pixel targets and all locked-bootloader (`avbroot`) scripts/workflows. Always keep stock images ready and keep **OEM Unlocking** enabled.
> - **Pinned dependencies:** Known-good commits for `pershoot/KernelSU-Next`, `simonpunk/susfs4ksu`, and `avbroot` (`v3.41.1`) are pinned by default so upstream churn does not silently break builds.

## Warnings

- These are **unofficial** builds, not affiliated with or endorsed by GrapheneOS, KernelSU-Next, SUSFS, or avbroot.
- Flashing a custom kernel can **brick your device**, cause data loss, or make it unbootable. You do it **at your own risk**.
- Rooting weakens the GrapheneOS security model.
- Back up your data and make sure you can restore stock images before flashing.

## Workflows

| Workflow | Purpose | Testing status |
| --- | --- | --- |
| `susfs-bundle.yml` | All-in-one `kernel_pixel_6.1` + SUSFS bundle (kernel images, `flash-windows.ps1`, `install.sh`, `patch-ota-avbroot.*`, `AnyKernel3`, optional companion modules) | Hardware-tested on `pantah` (Pixel 7, unlocked); other 6.1 Pixels untested |
| `susfs-avbroot-ota.yml` | Builds `kernel_pixel_6.1` + SUSFS and patches/signs the official GrapheneOS OTA with `avbroot v3.41.1` using your fork's own signing secrets | CLI-verified (`avbroot ota verify`), **untested on locked-bootloader hardware** |
| `pantah.yml` / `<device>.yml` | Per-device KernelSU-Next kernel builds (upstream base) | `pantah` tested |

Full setup, unlocked OTA, locked `avbroot` OTA, and recovery instructions: **[docs/OTA-UPDATE-GUIDE.md](docs/OTA-UPDATE-GUIDE.md)**.

## Supported Devices

| Device | Kernel target | Kernel repo | SUSFS bundle workflow |
| --- | --- | --- | --- |
| Pixel 6 / 6 Pro | `raviole` | `kernel_pixel_6.1` (`17-qpr2`) | Supported (untested) |
| Pixel 6a | `bluejay` | `kernel_pixel_6.1` (`17-qpr2`) | Supported (untested) |
| Pixel 7 / 7 Pro | `pantah` | `kernel_pixel_6.1` (`17-qpr2`) | Supported (**Pixel 7 tested**) |
| Pixel 7a | `lynx` | `kernel_pixel_6.1` (`17-qpr2`) | Supported (untested) |
| Pixel 8 / 8 Pro | `shusky` | `kernel_pixel_6.1` (`17-qpr2`) | Supported (untested) |
| Pixel 8a | `akita` | `kernel_pixel_6.1` (`17-qpr2`) | Supported (untested) |
| Pixel 9 / 9 Pro / 9 Pro XL | `caimito` | `kernel_pixel_6.1` (`17-qpr2`) | Supported (untested) |
| Pixel 9 Pro Fold | `comet` | `kernel_pixel_6.1` (`17-qpr2`) | Supported (untested) |
| Pixel 9a | `tegu` | `kernel_pixel_6.1` (`17-qpr2`) | Supported (untested) |
| Pixel 10a | `stallion` | `kernel_pixel_6.1` (`17-qpr2-stallion`) | Supported (untested) |
| Pixel 10 / 10 Pro / 10 Pro XL | `muzel` | `kernel_pixel_6.6` (`17`) | Stock KSU only (no 6.6 SUSFS yet) |
| Pixel 10 Pro Fold | `rango` | `kernel_pixel_6.6` (`17`) | Stock KSU only (no 6.6 SUSFS yet) |

## Credits

All real engineering belongs to upstream:
- [`ArisoN-ext/ksu-grapheneos`](https://github.com/ArisoN-ext/ksu-grapheneos) (base GrapheneOS Kleaf + module signing build pipeline)
- [`pershoot/KernelSU-Next`](https://github.com/pershoot/KernelSU-Next) & [`KernelSU-Next/KernelSU-Next`](https://github.com/KernelSU-Next/KernelSU-Next)
- [`simonpunk/susfs4ksu`](https://gitlab.com/simonpunk/susfs4ksu)
- [`KernelSU-Modules-Repo/meta-mm`](https://github.com/KernelSU-Modules-Repo/meta-mm)
- [`JingMatrix/NeoZygisk`](https://github.com/JingMatrix/NeoZygisk) & [`JingMatrix/Vector`](https://github.com/JingMatrix/Vector)
- [`frknkrc44/HMA-OSS`](https://github.com/frknkrc44/HMA-OSS)
- [`chenxiaolong/avbroot`](https://github.com/chenxiaolong/avbroot) & [`schnatterer/rooted-graphene`](https://github.com/schnatterer/rooted-graphene)
