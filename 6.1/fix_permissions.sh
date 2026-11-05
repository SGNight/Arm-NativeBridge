#!/system/bin/sh
# fix_permissions.sh — Houdini 6.1.2d (standalone 32-bit build)
# Restores owner:group:mode on ./lib + ./binfmt_misc.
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

echo "[houdini 6.1] fixing permissions ..."

reset_dirs lib lib/arm lib/arm/nb binfmt_misc

reset_files lib                    0644 0:0
reset_files lib/arm                0644 0:0
reset_files lib/arm/nb             0644 0:0
reset_files binfmt_misc            0644 0:0

reset_one lib/arm/houdini          0755 0:0
reset_one lib/arm/linker           0755 0:0

echo "[houdini 6.1] done."
