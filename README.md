# Android x86 ARM NativeBridge (libhoudini)

Prebuilt Intel Houdini packages for Android x86/x86_64. Each folder is
self-contained and mirrors the on-disk layout it installs into.

Houdini is not one binary — the layout, guest ABI, and enable property differ
per version. Don't mix files across folders.

## Repository layout

```
.
├── 5.1/   Lollipop, arm32 only
├── 6.1/   standalone 32-bit fallback build
├── 7.1/   Nougat, arm32 only
├── 9.0/   Pie, arm64 + arm32
├── 14.0/  Android 14, arm64 + arm32
├── 17.0/  Android 17, arm64 only
└── README.md
```

Each package contains its own README, fix_permissions.sh, and binfmt_misc
registrations.

## Packages

| Folder | Android | Houdini version | ABI | Files |
|---|---|---|---|---|
| [5.1](5.1/README.md) | 5.1 Lollipop | 5.0.7b_x.48396 | arm32 only | 149 |
| [6.1](6.1/README.md) | standalone 32-bit build | 6.1.2d_x.48748 | arm32 only | 153 |
| [7.1](7.1/README.md) | 7.1 Nougat | 7.1.1b_x.49852 | arm32 only | 179 |
| [9.0](9.0/README.md) | 9 Pie | 9.0.7a_y.38597 / 9.0.7a_z.38597 | arm64 + arm32 | 507 |
| [14.0](14.0/README.md) | 14 | 14.0.0_y.GoogleGame_com1.3 / 14.0.0_z.GoogleGame_com1.3 | arm64 + arm32 | 650 |
| [17.0](17.0/README.md) | 17 (GoogleBook) | 17.0.0_z.39885.g | arm64 only | 423 |

Version strings are read straight from each `libhoudini.so`
(`strings ... | grep "version:"`).

The trailing letter in a version says what it translates: `_x` = x86→arm32,
`_y` = x86_64→arm32, `_z` = x86_64→arm64.

## Enable property

- 5.1 / 7.1: `ro.dalvik.vm.isa.arm=x86` + `ro.enable.native.bridge.exec=1` +
  `persist.sys.nativebridge=1`
- 9.0: ships disabled (`ro.dalvik.vm.native.bridge=0`), set it to
  `libhoudini.so`
- 14.0: `ro.dalvik.vm.native.bridge=libhoudini.so` already set (props from
  `houdini.mk`)
- 17.0: props from `build.prop.reference`, already enabled

## Quick start

From the chosen folder, as root:

```
sudo sh fix_permissions.sh
# push the payload per that folder's README
sh fix_permissions.sh && reboot
```

Install paths differ per version — read each folder's README.

## For source builds

See
[supremegamers/vendor_intel_proprietary_houdini](https://github.com/supremegamers/vendor_intel_proprietary_houdini)
(branch `hpe-14`) for `houdini.mk`, `native_bridge_arm_on_x86.mk`,
`board/native_bridge_arm_on_x86.mk`, and `prebuilts/`.

Houdini is closed source and belongs to Intel / Google. This repo only archives
prebuilt binaries for research and preservation.
