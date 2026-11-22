# Intel Houdini 17.0 — ARM-on-x86_64 (arm64 only)

Houdini ARM translation layer for Android **17** (arm64-v8a guests on an
x86_64 host). This package ships **arm64 only** — there is no 32-bit arm
guest runtime.

- **Houdini build:** <kbd>version: 17.0.0_z.39885.g</kbd> — read from
  `lib64/libhoudini.so` and `bin/houdini64`.
- **ABI scope:** **arm64-v8a only.**
- **Native bridge props** (from `build.prop.reference`):
  - `ro.dalvik.vm.native.bridge=libhoudini.so`
  - `ro.dalvik.vm.isa.arm64=x86_64`
  - `ro.dalvik.vm.isa.arm=x86`
  - `ro.enable.native.bridge.exec=1`

---

## 1. Contents

```
17.0/
├── README.md              this file
├── Android.bp             build definition
├── guest-libs.mk          guest library list
├── libhoudini.sha256      translator digest
├── build.prop.reference   reference bridge props
├── fix_permissions.sh     restores owner:group:mode
├── bin/
│   └── houdini64          binfmt runner for arm64 (x86-64, PIE)
├── etc/
│   ├── houdini/
│   │   ├── binfmt_misc/
│   │   │   ├── arm64_exe  ET_EXEC arm64 -> /system/bin/houdini64
│   │   │   └── arm64_dyn  ET_DYN  arm64 -> /system/bin/houdini64
│   │   └── cpuinfo.arm64.txt
│   └── init/
│       └── init.houdini.rc  enables the bridge on early-init
└── lib64/
    ├── libhoudini.so      64-bit translator
    ├── libtcb.so          translator companion (dlopen'ed at init)
    └── arm64/             64-bit guest runtime (412 files)
```

### ELF facts
| File | Type | Arch | Purpose |
|---|---|---|---|
| `lib64/libhoudini.so` | shared object | x86-64 | 64-bit translator |
| `lib64/libtcb.so` | shared object | x86-64 | companion lib, dlopen'ed by the translator at init |
| `bin/houdini64` | PIE executable | x86-64 | binfmt runner for arm64 guests |
| `lib64/arm64/*.so` | shared object | ARM aarch64 | 64-bit guest runtime |

## 2. Installing

As **root**:

```sh
cp -a bin/.    /system/bin/
cp -a etc/.    /system/etc/
cp -a lib64/.  /system/lib64/

sh fix_permissions.sh && reboot
```

`etc/init/init.houdini.rc` registers the `binfmt_misc` entries on boot
when `ro.dalvik.vm.native.bridge=libhoudini.so`.

## 3. Permissions

Run as **root** (or sudo) from this folder:

```sh
sudo sh fix_permissions.sh
```

The script restores:
- directories `0:0 root:root` **0755**
- `*.so`, `binfmt_misc/*`, `cpuinfo.*`, `init/*`, `*.mk`, `*.bp`,
  `*.sha256`, `*.reference`: **0644** `0:0`
- `houdini64`: **0755** `0:2000`

## 4. Notes

- This is an arm64-only build: there is no 32-bit arm guest runtime and no
  `houdini` (32-bit) binary.
- This build is the **GoogleBook** (Android on PC) Houdini, identified by the
  `.g` vendor tag in `17.0.0_z.39885.g`. It is not the Google Play Games for
  PC (GoogleGame) build used by 14.0.
- The payload comes from the GoogleBook `system_a` image and ships
  unmodified: `lib64/libhoudini.so` is byte-identical to the image copy
  (sha256 `a252c506…`, recorded in `libhoudini.sha256`), and so are
  `libtcb.so`, `houdini64`, the `binfmt_misc` entries and all 412 guest libs.
- One file is a deliberate local variant: `etc/houdini/cpuinfo.arm64.txt`
  describes a Qualcomm SM8550 guest CPU instead of the image's generic ARMv8
  placeholder (it keeps `atomics` and adds `evtstrm`). It changes what
  translated apps read from `/proc/cpuinfo`; drop in the image copy if you
  want a byte-exact mirror.
- Do not mix files with other Houdini versions.
- Confirm activation: `logcat | grep -i nativebridge`.
- Version check: `strings -a lib64/libhoudini.so | grep 'version:'`
  → `version: 17.0.0_z.39885.g`.

> **Note:** the stock `libhoudini.so` needs the pool-B workspace patch applied
> before it works — without it the image boots fine but every ARM game freezes
> during translation. This package ships the unmodified GoogleBook blob, so
> patch it before building the image.
