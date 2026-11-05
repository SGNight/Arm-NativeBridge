# Intel Houdini 14.0 — ARM-on-x86_64 native bridge (Android 14)

Houdini ARM translation layer for Android **14 (SDK 34)**, taken from the
`hpe-14` branch of `supremegamers/vendor_intel_proprietary_houdini`
(HPE / Google Play Games for PC image). This is a **64-bit + 32-bit**
Houdini that lives directly under `/system`.

- **Houdini builds:**
  - `system/lib/libhoudini.so` → <kbd>version: 14.0.0_y.GoogleGame_com1.3</kbd> (arm32)
  - `system/lib64/libhoudini.so` → <kbd>version: 14.0.0_z.GoogleGame_com1.3</kbd> (arm64)
- **ABI scope:** **both** `arm64-v8a` **and** `armeabi-v7a/armeabi`.
- **Native bridge props** (from `houdini.mk`):
  - `ro.dalvik.vm.isa.arm=x86`
  - `ro.enable.native.bridge.exec=1`
  - `ro.dalvik.vm.isa.arm64=x86_64`
  - `ro.enable.native.bridge.exec64=1`
  - `ro.dalvik.vm.native.bridge=libhoudini.so`

---

## 1. Contents

```
14.0/
├── README.md              this file
├── fix_permissions.sh     restores owner:group:mode
└── system/                mirrors /system (650 files)
    ├── bin/
    │   ├── houdini            binfmt runner for arm32 (x86, PIE)
    │   └── houdini64          binfmt runner for arm64 (x86-64, PIE)
    ├── etc/
    │   ├── binfmt_misc/
    │   │   ├── arm_exe     ET_EXEC arm32 -> /system/bin/houdini
    │   │   ├── arm_dyn     ET_DYN  arm32 -> /system/bin/houdini
    │   │   ├── arm64_exe   ET_EXEC arm64 -> /system/bin/houdini64
    │   │   └── arm64_dyn   ET_DYN  arm64 -> /system/bin/houdini64
    │   └── init/
    │       └── houdini.rc  enables the bridge on early-init
    ├── lib/
    │   ├── libhoudini.so   32-bit translator
    │   └── arm/            32-bit guest runtime (318 files)
    └── lib64/
        ├── libhoudini.so   64-bit translator
        └── arm64/          64-bit guest runtime (323 files)
```

### ELF facts
| File | Type | Arch | Purpose |
|---|---|---|---|
| `system/lib/libhoudini.so` | shared object | x86-64 | 32-bit translator |
| `system/lib64/libhoudini.so` | shared object | x86-64 | 64-bit translator |
| `system/bin/houdini` | PIE executable | x86 | binfmt runner for arm32 guests |
| `system/bin/houdini64` | PIE executable | x86-64 | binfmt runner for arm64 guests |
| `system/lib/arm/*.so` | shared object | ARM 32-bit | 32-bit guest runtime |
| `system/lib64/arm64/*.so` | shared object | ARM aarch64 | 64-bit guest runtime |

## 2. Installing

As **root**:

```sh
cp -a system/lib/.    /system/lib/
cp -a system/lib64/.  /system/lib64/
cp -a system/bin/.    /system/bin/
cp -a system/etc/.    /system/etc/

sh fix_permissions.sh && reboot
```

`system/etc/init/houdini.rc` registers the `binfmt_misc` entries from
`/vendor/etc/binfmt_misc/*` on boot; if your device does not auto-load init
scripts, run `enable_nativebridge` manually.

## 3. Permissions

Run as **root** (or sudo) from this folder:

```sh
sudo sh fix_permissions.sh
```

The script restores:
- directories `0:0 root:root` **0755**
- `*.so`, `binfmt_misc/*`, `houdini.rc`: **0644** `0:0`
- `houdini`, `houdini64`: **0755** `0:2000`

## 4. Notes

- This build is a **Google Play Games for PC** (HPE) Houdini, identified by
  the `GoogleGame_com1.3` vendor tag.
- `libhoudini.so` and `libhoudini64.so` are x86-64 translators; the guest
  runtimes live under `lib/arm` and `lib64/arm64`.
- Do not mix files with other Houdini versions.
- Confirm activation: `logcat | grep -i nativebridge`.
- Version check: `strings -a system/lib{,64}/libhoudini.so | grep 'version:'`
  → `14.0.0_y.GoogleGame_com1.3` / `14.0.0_z.GoogleGame_com1.3`.
