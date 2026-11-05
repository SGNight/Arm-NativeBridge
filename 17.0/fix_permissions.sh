#!/system/bin/sh
# fix_permissions.sh — Intel Houdini 17.0 (arm64 only)
# Restores owner:group:mode on the staged payload (./bin, ./etc, ./lib64).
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

echo "[houdini 17.0] fixing permissions ..."

reset_dirs bin etc etc/houdini etc/houdini/binfmt_misc etc/init \
           lib64 lib64/arm64

reset_files lib64                  0644 0:0
reset_files lib64/arm64            0644 0:0
reset_files etc/houdini/binfmt_misc 0644 0:0
reset_files etc/houdini             0644 0:0
reset_files etc/init               0644 0:0

reset_one bin/houdini64 0755 0:2000

echo "[houdini 17.0] done."
