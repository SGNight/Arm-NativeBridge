# Intel Houdini 7.1 — ARM-on-x86 native bridge (Nougat, 32-bit only)

Houdini ARM translation layer for Android **7.1 (Nougat, SDK 25)**.
This package is **32-bit ARM only** — it has no arm64 guest ABI.

- **Houdini build:** <kbd>version: 7.1.1b_x.49852</kbd> — read from
  `system/lib/libhoudini.so`.
- **ABI scope:** **32-bit ARM (`armeabi`/`armeabi-v7a`) only.**
- **Native bridge prop:** no `ro.dalvik.vm.native.bridge=` is shipped. Drive it
  with `ro.dalvik.vm.isa.arm=x86` + `ro.enable.native.bridge.exec=1` +
  `persist.sys.nativebridge=1` on the target device.

---

## 1. Contents

```
7.1/
├── README.md              this file
├── fix_permissions.sh     restores owner:group:mode
└── system/                mirrors /system (179 files)
    ├── bin/
    │   └── enable_nativebridge   registers arm32 binfmt entries (0755)
    ├── etc/
    │   └── binfmt_misc/
    │       ├── arm_exe   ET_EXEC arm32 -> /system/lib/arm/houdini
    │       └── arm_dyn   ET_DYN  arm32 -> /system/lib/arm/houdini
    ├── fake-libs/
    │   └── libart.so     guest-shadow stub (5,308 B)
    └── lib/
        ├── libhoudini.so          translator (x86)
        └── arm/                   guest runtime (134 files + nb/ 40)
            ├── houdini            binfmt runner (x86, static)
            ├── linker             guest ARM dynamic linker
            ├── cpuinfo
            ├── libaeabi_map.so    AEABI mapping helper
            ├── libnativebridge.so / libnativehelper.so
            ├── nb/                guest syslibs (40 files)
            └── *.so               guest framework/media libs
```

### ELF facts
| File | Type | Arch | Purpose |
|---|---|---|---|
| `system/lib/libhoudini.so` | shared object | x86 | translator |
| `system/lib/arm/houdini` | static executable | x86 | binfmt runner for arm32 guests |
| `system/lib/arm/linker` | PIE executable | ARM 32-bit | guest ARM dynamic linker |
| `system/lib/arm/*.so` | shared object | ARM 32-bit | guest runtime libs |
| `system/fake-libs/libart.so` | shared object | x86 | guest-shadow ART stub |

## 2. Installing

As **root**:

```sh
cp -a system/lib/.        /system/lib/
cp -a system/bin/.        /system/bin/
cp -a system/etc/.        /system/etc/
cp -a system/fake-libs    /system/

# Add the bridge props to the target device (see the bullet above).

# (optional, immediate) register binfmt without reboot
sh /system/bin/enable_nativebridge

sh fix_permissions.sh && reboot
```

## 3. Permissions

Run as **root** (or sudo) from this folder:

```sh
sudo sh fix_permissions.sh
```

The script restores:
- directories `0:0 root:root` **0755**
- `*.so`, `cpuinfo`, `binfmt_misc/*`, `fake-libs/*`: **0644** `0:0`
- `houdini`, `linker`, `enable_nativebridge`: **0755** `0:2000` (enable script)

## 4. Notes

- **32-bit only.** Use 9.0 or 14.0 for arm64 apps.
- The 7.1 translator needs **its own** `lib/arm` guest runtime. Installing the
  6.1.2d `lib/arm` over it breaks translation (the trees share file names but
  differ in content, and 7.1.1b adds `libaeabi_map.so`).
- `enable_nativebridge` writes the arm32 `exe`/`dyn` entries into
  `/proc/sys/fs/binfmt_misc/register`; `system/etc/binfmt_misc/` holds the
  same registrations in static form.
- Do not mix files with other Houdini versions.
- Confirm activation: `logcat | grep -iE 'houdini|nativebridge'`.
- Version check: `strings -a system/lib/libhoudini.so | grep 'version:'`
  → `version: 7.1.1b_x.49852`.
