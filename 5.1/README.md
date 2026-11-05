# Intel Houdini 5.1 — ARM-on-x86 native bridge (Lollipop, 32-bit only)

Houdini ARM translation layer for Android **5.1 (Lollipop, SDK 22)**.
This package is **32-bit ARM only** — it has no arm64 guest ABI.

- **Houdini build:** <kbd>version: 5.0.7b_x.48396</kbd> — read from
  `system/lib/libhoudini.so` and its identical copy
  `system/lib/arm/libhoudini.so`.
- **ABI scope:** **32-bit ARM (`armeabi`/`armeabi-v7a`) only.**
- **Native bridge prop (in `build.prop`):** `ro.dalvik.vm.isa.arm=x86` +
  `ro.enable.native.bridge.exec=1` + `persist.sys.nativebridge=1`.

---

## 1. Contents

```
5.1/
├── README.md              this file
├── build.prop             reference build.prop
├── fix_permissions.sh     restores owner:group:mode
└── system/                mirrors /system (149 files)
    ├── bin/
    │   └── enable_nativebridge   registers arm32 binfmt entries (0755)
    ├── etc/
    │   └── binfmt_misc/
    │       ├── arm_exe   ET_EXEC arm32 -> /system/lib/arm/houdini
    │       └── arm_dyn   ET_DYN  arm32 -> /system/lib/arm/houdini
    └── lib/
        ├── libhoudini.so          translator (x86)
        └── arm/                   guest runtime (110 files + nb/ 35)
            ├── houdini            binfmt runner (x86, static)
            ├── linker             guest ARM dynamic linker
            ├── cpuinfo
            ├── libhoudini.so      identical translator copy
            ├── libnativebridge.so / libnativehelper.so
            ├── nb/                guest syslibs (35 files)
            └── *.so               guest framework/media libs
```

### ELF facts
| File | Type | Arch | Purpose |
|---|---|---|---|
| `system/lib/libhoudini.so` | shared object | x86 | translator |
| `system/lib/arm/libhoudini.so` | shared object | x86 | identical translator copy |
| `system/lib/arm/houdini` | static executable | x86 | binfmt runner for arm32 guests |
| `system/lib/arm/linker` | PIE executable | ARM 32-bit | guest ARM dynamic linker |
| `system/lib/arm/nb/*.so` | shared object | ARM 32-bit | guest syslibs |
| `system/lib/arm/*.so` | shared object | ARM 32-bit | guest framework/media libs |

## 2. Installing

As **root** on the device (writable `/system`):

```sh
cp -a system/lib/.    /system/lib/
cp -a system/bin/.    /system/bin/
cp -a system/etc/.    /system/etc/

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
- `*.so`, `cpuinfo`, `binfmt_misc/*`: **0644** `0:0`
- `houdini`, `linker`, `enable_nativebridge`: **0755** `0:0`
- `build.prop`: **0600** `0:0`

## 4. Notes

- **32-bit only.** Use 9.0 or 14.0 for arm64 apps.
- Enabled through the `ro.dalvik.vm.isa.arm=x86` mapping rather than
  `ro.dalvik.vm.native.bridge=`. `enable_nativebridge` writes the arm32
  `exe`/`dyn` entries into `/proc/sys/fs/binfmt_misc/register`; the files in
  `system/etc/binfmt_misc/` are the same registrations in static form.
- Do not mix files with other Houdini versions.
- Version check: `strings -a system/lib/libhoudini.so | grep 'version:'`
  → `version: 5.0.7b_x.48396`.
