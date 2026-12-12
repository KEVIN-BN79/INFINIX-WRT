#!/usr/bin/env bash
# Replaces a Debian/Ubuntu x86_64 server (VPS) with MikroTik RouterOS CHR.
#
# DESTRUCTIVE: the whole disk is erased. Take a provider snapshot first and, if the
# server already runs RouterOS, run ix-backup.sh on your PC before you start.
#
#   sudo bash ix-reinstall-chr.sh --confirm-wipe /dev/vda [--restore my-export.rsc]
#
# Options:
#   --confirm-wipe DEV  the disk to erase; must equal the detected system disk
#   --restore FILE      a RouterOS script (for example ix-export.rsc from ix-backup.sh)
#                       to run on first boot, after the admin password is set
#   --image-only FILE   build the image into FILE and stop (no wipe)
#
# The admin password is random and printed once. SSH and Winbox stay on; telnet, ftp,
# plain web and the API are switched off; neighbour discovery is off.
set -euo pipefail

CHR_VER=7.25.3
CHR_URL="https://download.mikrotik.com/routeros/${CHR_VER}/chr-${CHR_VER}.img.zip"
CHR_SHA="ef2a64816834a4b178a7e21e2976377b3dd5c79dff4cba9d2e3deb3b0518b1d5"
SIZE_MB=1024

CONFIRM="" RESTORE="" IMAGE_ONLY=""
while [ $# -gt 0 ]; do
	case "$1" in
	--confirm-wipe) CONFIRM=${2:-}; shift 2 ;;
	--restore) RESTORE=${2:-}; shift 2 ;;
	--image-only) IMAGE_ONLY=${2:-}; shift 2 ;;
	*) echo "unknown option: $1" >&2; exit 2 ;;
	esac
done
die() { echo "ERROR: $*" >&2; exit 1; }

[ "$(id -u)" = 0 ] || die "run as root"
[ "$(uname -m)" = x86_64 ] || die "only x86_64 servers are supported"
[ -z "$RESTORE" ] || [ -s "$RESTORE" ] || die "--restore file not found"
need=""; for c in curl unzip losetup mount umount findmnt lsblk sha256sum awk; do command -v "$c" >/dev/null || need="$need $c"; done
if [ -n "$need" ]; then
	command -v apt-get >/dev/null || die "missing tools:$need"
	DEBIAN_FRONTEND=noninteractive apt-get install -y -qq curl unzip mount util-linux gawk >/dev/null
fi

NIC=$(ip -4 route show default | awk '{for(i=1;i<NF;i++) if($i=="dev"){print $(i+1);exit}}')
GW=$(ip -4 route show default | awk '{print $3; exit}')
CIDR=$(ip -4 -o addr show dev "$NIC" scope global | awk '{print $4; exit}')
DHCP=0; ip -4 route show default | grep -q 'proto dhcp' && DHCP=1
DNS=$(awk '/^nameserver/ && $2 !~ /^127\./ && $2 !~ /:/ {print $2}' /etc/resolv.conf | head -2 | paste -sd, -)
[ -n "$DNS" ] || DNS="1.1.1.1,8.8.8.8"
ROOTSRC=$(findmnt -no SOURCE /)
PK=$(lsblk -no PKNAME "$ROOTSRC" 2>/dev/null | head -1); DISK=${PK:+/dev/$PK}; DISK=${DISK:-$ROOTSRC}
[ -b "$DISK" ] || die "cannot detect the system disk"
echo "network: ${NIC:-?} ${CIDR:-?} gw ${GW:-?} dhcp=$DHCP | disk: $DISK"
if [ -z "$IMAGE_ONLY" ]; then
	[ -n "$CIDR" ] && [ -n "$GW" ] || die "cannot detect the IPv4 network"
	[ "$CONFIRM" = "$DISK" ] || die "refusing to wipe: pass --confirm-wipe $DISK to confirm that disk is erased"
fi

W=$(mktemp -d /dev/shm/ixchr.XXXXXX 2>/dev/null || true)
if [ -z "$W" ]; then [ -n "$IMAGE_ONLY" ] || die "/dev/shm (RAM disk) is required"; W=$(mktemp -d); fi
avail=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo)
[ "$avail" -ge $((SIZE_MB + 300)) ] || [ -n "$IMAGE_ONLY" ] || die "need $((SIZE_MB + 300)) MiB of free RAM, have ${avail} MiB"
trap 'umount "$W/mnt" 2>/dev/null || true; [ -n "${LOOP:-}" ] && losetup -d "$LOOP" 2>/dev/null || true' EXIT

curl -fSL --progress-bar -o "$W/chr.zip" "$CHR_URL"
[ "$(sha256sum "$W/chr.zip" | awk '{print $1}')" = "$CHR_SHA" ] || die "CHR image checksum mismatch"
unzip -q -o "$W/chr.zip" -d "$W"
IMG="$W/chr-${CHR_VER}.img"; [ -s "$IMG" ] || die "image unpack failed"
# RouterOS grows its root partition into extra disk space on first boot.
truncate -s "${SIZE_MB}M" "$IMG"

LOOP=$(losetup -fP --show "$IMG")
mkdir -p "$W/mnt"; mount "${LOOP}p2" "$W/mnt"
PW=$(head -c 24 /dev/urandom | base64 | tr -d '/+=' | head -c 16)
mkdir -p "$W/mnt/rw"
{
	echo "/user/set admin password=\"$PW\""
	echo "/system/identity/set name=ix-chr"
	echo "/ip/service/disable telnet,ftp,www,api,api-ssl"
	echo "/ip/neighbor/discovery-settings/set discover-interface-list=none"
	echo "/tool/mac-server/set allowed-interface-list=none"
	echo "/tool/mac-server/mac-winbox/set allowed-interface-list=none"
	if [ "$DHCP" = 0 ] && [ -n "$CIDR" ]; then
		echo "/ip/dhcp-client/remove [find]"
		echo "/ip/address/add address=$CIDR interface=ether1"
		echo "/ip/route/add dst-address=0.0.0.0/0 gateway=$GW"
		echo "/ip/dns/set servers=$DNS"
	fi
	[ -z "$RESTORE" ] || { echo "# ---- restored configuration ----"; cat "$RESTORE"; }
} > "$W/mnt/rw/autorun.scr"
chmod 600 "$W/mnt/rw/autorun.scr"
sync; umount "$W/mnt"; losetup -d "$LOOP"; LOOP=""

if [ -n "$IMAGE_ONLY" ]; then cp "$IMG" "$IMAGE_ONLY"; echo "image written to $IMAGE_ONLY"; echo "admin password: $PW"; exit 0; fi

echo
echo "=============================================================="
echo " RouterOS admin password (shown once):  $PW"
echo " after the reboot: ssh admin@${CIDR%/*}   or Winbox on port 8291"
echo " Note: a free CHR is speed limited to 1 Mbps until you add a licence."
echo "=============================================================="
echo "Writing RouterOS to $DISK in 10 seconds. Ctrl-C now to abort."
sleep 10
for s in $(systemctl list-units --type=service --state=running --no-legend 2>/dev/null | awk '{print $1}' | grep -vE 'ssh|systemd|dbus'); do systemctl stop "$s" 2>/dev/null || true; done
sync
echo 1 > /proc/sys/kernel/sysrq
exec bash -c "dd if='$IMG' of='$DISK' bs=4M conv=fsync 2>/dev/null; echo b > /proc/sysrq-trigger"
