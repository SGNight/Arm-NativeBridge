# Houdini 6.1.2d_x.48748 — standalone 32-bit build

A standalone **32-bit ARM** Houdini payload. Unlike the version packages, it
has no `system/` tree and no `enable_nativebridge` script — it is meant to be
loaded explicitly as the fallback translator.

- **Houdini build:** <kbd>version: 6.1.2d_x.48748</kbd> — read from
  `lib/libhoudini.so`.
- **ABI scope:** **32-bit ARM (`armeabi`/`armeabi-v7a`) only.**

---

## 1. Contents

```
6.1/
├── README.md              this file
├── fix_permissions.sh     restores owner:group:mode
├── binfmt_misc/
│   ├── arm_exe   ET_EXEC arm32 -> /system/vendor/etc/Generic/lib/arm/houdini
│   └── arm_dyn   ET_DYN  arm32 -> /system/vendor/etc/Generic/lib/arm/houdini
└── lib/                   (151 files)
    ├── libhoudini.so      translator (x86)
    └── arm/               guest runtime (114 files + nb/ 36)
        ├── houdini        binfmt runner (x86, static)
        ├── linker         guest ARM dynamic linker
        ├── cpuinfo
        ├── libnativebridge.so / libnativehelper.so
        ├── nb/            guest syslibs (36 files)
        └── *.so           guest framework/media libs
```

### ELF facts
| File | Type | Arch | Purpose |
|---|---|---|---|
| `lib/libhoudini.so` | shared object | x86 | translator |
| `lib/arm/houdini` | static executable | x86 | binfmt runner for arm32 guests |
| `lib/arm/linker` | PIE executable | ARM 32-bit | guest ARM dynamic linker |
| `lib/arm/*.so` | shared object | ARM 32-bit | guest runtime libs |

## 2. Installing as the fallback build

```sh
cp -a lib/. /system/vendor/etc/Generic/lib/
cp -a binfmt_misc/. /system/etc/binfmt_misc/
sh fix_permissions.sh && reboot
```

The `binfmt_misc` entries point at the fallback path
`/system/vendor/etc/Generic/lib/arm/houdini`.

## 3. Permissions

Run as **root** (or sudo) from this folder:

```sh
sudo sh fix_permissions.sh
```

The script restores:
- directories `0:0 root:root` **0755**
- `*.so`, `cpuinfo`, `binfmt_misc/*`: **0644** `0:0`
- `houdini`, `linker`: **0755** `0:0`

## 4. Notes

- This is a different build from the 7.1 translator. Their `lib/arm` trees
  contain same-named files with different contents — never mix them.
- Version check: `strings -a lib/libhoudini.so | grep 'version:'`
  → `version: 6.1.2d_x.48748`.
