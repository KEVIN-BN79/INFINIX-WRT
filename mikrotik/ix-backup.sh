#!/usr/bin/env bash
# Backs up a MikroTik router to THIS computer before you reinstall RouterOS.
# Run it on your PC (Linux, macOS, or Git Bash on Windows). Needs ssh and scp.
#
#   bash ix-backup.sh admin@192.168.88.1 [output-dir]
#
# Saves: binary backup (encrypted with a password you type), a text export of the
# configuration, the INFINIX files (config.json holds your node secrets), the
# RouterOS and package versions, and a SHA-256 list.
set -euo pipefail

TARGET=${1:-}; OUT=${2:-"./mikrotik-backup-$(date +%Y%m%d-%H%M%S)"}
[[ "$TARGET" =~ ^[A-Za-z0-9._-]+@[A-Za-z0-9.:-]+$ ]] || { echo "usage: bash ix-backup.sh user@router-ip [output-dir]" >&2; exit 2; }
command -v ssh >/dev/null && command -v scp >/dev/null || { echo "ssh/scp not found" >&2; exit 1; }

read -r -s -p "Password to encrypt the backup file (remember it!): " PW; echo
[ "${#PW}" -ge 8 ] || { echo "use at least 8 characters" >&2; exit 1; }
[[ "$PW" =~ ^[A-Za-z0-9._@%+=-]+$ ]] || { echo "use letters, digits and . _ @ % + = - only" >&2; exit 1; }

umask 077
mkdir -p "$OUT"
PORT=${IX_PORT:-22}   # set IX_PORT if SSH is not on port 22
[[ "$PORT" =~ ^[0-9]{1,5}$ ]] || { echo "bad IX_PORT" >&2; exit 2; }
S=(ssh -p "$PORT" -o ConnectTimeout=10 "$TARGET")

echo "creating backup on the router..."
"${S[@]}" "/system/backup/save name=ix-backup password=$PW dont-encrypt=no"
"${S[@]}" "/export file=ix-export"
"${S[@]}" "/system/resource/print" > "$OUT/resource.txt"
"${S[@]}" "/system/package/print" > "$OUT/packages.txt"
"${S[@]}" "/system/device-mode/print" > "$OUT/device-mode.txt"

echo "copying to $OUT ..."
for f in ix-backup.backup ix-export.rsc; do scp -O -q -P "$PORT" "$TARGET:$f" "$OUT/$f"; done
# INFINIX files are optional: the router may never have had them.
for f in infinix/config.json infinix-install.rsc infinix-remove.rsc; do
	scp -O -q -P "$PORT" "$TARGET:$f" "$OUT/$(basename "$f")" 2>/dev/null || echo "  (no $f on the router, skipped)"
done
"${S[@]}" "/file/remove [find name=ix-backup.backup]; /file/remove [find name=ix-export.rsc]" >/dev/null 2>&1 || true

( cd "$OUT" && sha256sum * > SHA256SUMS )
cat > "$OUT/README.txt" <<EOF
RouterOS backup made $(date -u +%Y-%m-%dT%H:%M:%SZ) from $TARGET

ix-backup.backup  full binary backup, encrypted with the password you typed.
                  Restore on the SAME model and RouterOS version: /system/backup/load name=ix-backup.backup password=...
ix-export.rsc     text export of the configuration (no secrets). Restore on any router with /import.
config.json       INFINIX node settings. It contains your node secrets: keep it private.
packages.txt      packages that were installed: install the same ones (for INFINIX: "container").
device-mode.txt   container mode must be switched on again after a reinstall.

Keep this folder off shared drives.
EOF
echo "done: $OUT"
echo "Keep the folder private: it holds your configuration and node secrets."
