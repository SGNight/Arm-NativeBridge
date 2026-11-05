#!/system/bin/sh
# fix_permissions.sh — Intel Houdini 9.0 (Pie, arm64 + arm32)
# Restores owner:group:mode on the staged payload (./system).
# Run as root from this folder:  sudo sh fix_permissions.sh

set -eu
cd "$(dirname "$0")"

if [ "$(id -u)" -ne 0 ]; then
    echo "warning: not root — modes will be set, ownership will not" >&2
fi

reset_dirs() {
    [ -d "$1" ] || return 0
    find "$1" -type d -exec chmod 0755 {} + 2>/dev/null || true
    [ "$(id -u)" -eq 0 ] && find "$1" -type d -exec chown 0:0 {} + 2>/dev/null || true
    true
}

reset_files() {  # $1 dir, $2 mode, $3 owner:group
    [ -d "$1" ] || return 0
    find "$1" -type f -exec chmod "$2" {} + 2>/dev/null || true
    [ "$(id -u)" -eq 0 ] && find "$1" -type f -exec chown "$3" {} + 2>/dev/null || true
    true
}

reset_one() {  # $1 path, $2 mode, $3 owner:group
    [ -e "$1" ] || return 0
    chmod "$2" "$1"
    [ "$(id -u)" -eq 0 ] && chown "$3" "$1" 2>/dev/null || true
    true
}

echo "[houdini 9.0] fixing permissions ..."

reset_dirs system system/bin system/etc system/etc/binfmt_misc \
           system/fake-libs system/fake-libs64 \
           system/lib system/lib/arm system/lib/arm/nb \
           system/lib64 system/lib64/arm64 system/lib64/arm64/nb

reset_files system/lib                  0644 0:0
reset_files system/lib/arm              0644 0:0
reset_files system/lib/arm/nb           0644 0:0
reset_files system/lib64                0644 0:0
reset_files system/lib64/arm64          0644 0:0
reset_files system/lib64/arm64/nb       0644 0:0
reset_files system/etc/binfmt_misc      0644 0:0
reset_files system/fake-libs            0644 0:0
reset_files system/fake-libs64          0644 0:0

reset_one system/bin/houdini             0755 0:2000
reset_one system/bin/houdini64           0755 0:2000
reset_one system/bin/enable_nativebridge 0755 0:0
reset_one build.prop                     0600 0:0

echo "[houdini 9.0] done."
