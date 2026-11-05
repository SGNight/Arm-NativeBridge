# Intel Houdini 9.0 — ARM-on-x86_64 native bridge (Pie, /system layout)

Houdini ARM translation layer for Android **9 (Pie, SDK 28)**. This is a
**64-bit + 32-bit** Houdini that lives directly under `/system`.

- **Houdini builds:**
  - `system/lib/libhoudini.so` → <kbd>version: 9.0.7a_y.38597</kbd> (arm32)
  - `system/lib64/libhoudini.so` → <kbd>version: 9.0.7a_z.38597</kbd> (arm64)
- **ABI scope:** **both** `arm64-v8a` **and** `armeabi-v7a/armeabi`.
- **Native bridge prop (in `build.prop`):** `ro.dalvik.vm.native.bridge=0` →
  must be set to `libhoudini.so` to enable the bridge.

---

## 1. Contents

```
9.0/
├── README.md              this file
├── build.prop             reference build.prop
├── fix_permissions.sh     restores owner:group:mode
└── system/                mirrors /system (507 files)
    ├── bin/
    │   ├── houdini            binfmt runner for arm32 (x86, static)
    │   ├── houdini64          binfmt runner for arm64 (x86-64, static)
    │   └── enable_nativebridge  registers arm+arm64 binfmt entries
    ├── etc/
    │   └── binfmt_misc/
    │       ├── arm_exe     ET_EXEC arm32 -> /system/bin/houdini
    │       ├── arm_dyn     ET_DYN  arm32 -> /system/bin/houdini
    │       ├── arm64_exe   ET_EXEC arm64 -> /system/bin/houdini64
    │       └── arm64_dyn   ET_DYN  arm64 -> /system/bin/houdini64
    ├── fake-libs/
    │   └── libart.so     32-bit guest-shadow stub
    ├── fake-libs64/
    │   └── libart.so     64-bit guest-shadow stub
    ├── lib/
    │   ├── libhoudini.so  32-bit translator
    │   └── arm/           32-bit guest runtime (207 files + nb/ 42)
    └── lib64/
        ├── libhoudini.so  64-bit translator
        └── arm64/         64-bit guest runtime (207 files + nb/ 40)
```

### ELF facts
| File | Type | Arch | Purpose |
|---|---|---|---|
| `system/lib/libhoudini.so` | shared object | x86-64 | 32-bit translator |
| `system/lib64/libhoudini.so` | shared object | x86-64 | 64-bit translator |
| `system/bin/houdini` | static executable | x86 | binfmt runner for arm32 guests |
| `system/bin/houdini64` | static executable | x86-64 | binfmt runner for arm64 guests |
| `system/lib/arm/*.so` | shared object | ARM 32-bit | 32-bit guest runtime |
| `system/lib64/arm64/*.so` | shared object | ARM aarch64 | 64-bit guest runtime |
| `system/fake-libs*/libart.so` | shared object | x86 / x86-64 | guest-shadow ART stubs |

## 2. Installing

As **root**:

```sh
cp -a system/lib/.        /system/lib/
cp -a system/lib64/.      /system/lib64/
cp -a system/bin/.        /system/bin/
cp -a system/etc/.        /system/etc/
cp -a system/fake-libs    /system/
cp -a system/fake-libs64  /system/

# Edit build.prop:
#   ro.dalvik.vm.native.bridge=libhoudini.so   (was 0)
# Keep the existing isa.arm / isa.arm64 / enable.native.bridge.* lines.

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
- `*.so`, `binfmt_misc/*`, `fake-libs/*`: **0644** `0:0`
- `houdini`, `houdini64`: **0755** `0:2000`
- `enable_nativebridge`: **0755** `0:0`
- `build.prop`: **0600** `0:0`

## 4. Notes

- `ro.zygote=zygote64_32` — both `lib64/arm64` and `lib/arm` are required.
- `fake-libs*/libart.so` are guest-shadow stubs (x86 host-side).
- `enable_nativebridge` registers `arm/arm64 exe+dyn` ->
  `/system/bin/houdini[64]`; `system/etc/binfmt_misc/` holds the same
  registrations in static form.
- Do not mix files with other Houdini versions.
- Confirm activation: `logcat | grep -i nativebridge`.
- Version check: `strings -a system/lib{,64}/libhoudini.so | grep 'version:'`
  → `9.0.7a_y.38597` / `9.0.7a_z.38597`.
