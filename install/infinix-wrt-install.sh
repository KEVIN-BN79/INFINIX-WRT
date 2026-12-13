#!/usr/bin/env bash
# INFINIX WRT installer for a Debian/Ubuntu x86_64 server.
#
# DESTRUCTIVE: replaces the whole operating system on the server's disk with
# OpenWrt, then installs INFINIX WRT and sets up a domain with HTTPS.
# Take a provider snapshot first. Everything on the disk is lost.
#
#   sudo bash infinix-wrt-install.sh --domain panel.example.com \
#        --email you@example.com --confirm-wipe /dev/vda
#
# Options:
#   --domain D          domain for the panel (A record must point at this server)
#   --email E           e-mail for the Let's Encrypt account
#   --confirm-wipe DEV  the disk to erase; must equal the detected system disk
#   --pkg-dir DIR       use local INFINIX WRT .apk files instead of downloading
#   --image-only FILE   build the OpenWrt image into FILE and stop (no wipe)
#   --version V         OpenWrt version (default below)
set -euo pipefail

OWRT_VER=25.12.6
OWRT_BASE="https://downloads.openwrt.org/releases/${OWRT_VER}/targets/x86/64"
REL_BASE="https://raw.githubusercontent.com/KEVIN-BN79/INFINIX-WRT/main/release"
# Pinned hashes: the downloaded packages must match exactly.
APK_DAEMON="infinixwrt-0.0.4-r1.apk"
SHA_DAEMON="b71db6c1fe0b5470204ec18437f32367d77a11d248e1ea540ea5e1fbf0e0a9de"
APK_LUCI="luci-app-infinixwrt-0.0.4-r1.apk"
SHA_LUCI="4f160b8d26d4f76431a5c97067df0bbe25a22d0b0229bb558c2d84c38ad0612f"

DOMAIN="" EMAIL="" CONFIRM="" PKGDIR="" IMAGE_ONLY=""
while [ $# -gt 0 ]; do
	case "$1" in
	--domain) DOMAIN=${2:-}; shift 2 ;;
	--email) EMAIL=${2:-}; shift 2 ;;
	--confirm-wipe) CONFIRM=${2:-}; shift 2 ;;
	--pkg-dir) PKGDIR=${2:-}; shift 2 ;;
	--image-only) IMAGE_ONLY=${2:-}; shift 2 ;;
	--version) OWRT_VER=${2:-}; OWRT_BASE="https://downloads.openwrt.org/releases/${OWRT_VER}/targets/x86/64"; shift 2 ;;
	*) echo "unknown option: $1" >&2; exit 2 ;;
	esac
done

die() { echo "ERROR: $*" >&2; exit 1; }
cat <<'EOF'
  ___ _  _ ___ ___ _  _ ___ __  __  __      _____ _____
 |_ _| \| | __|_ _| \| |_ _\ \/ /  \ \    / / _ \_   _|
  | || .` | _| | || .` || | >  <    \ \/\/ /|   / | |
 |___|_|\_|_| |___|_|\_|___/_/\_\    \_/\_/ |_|_\ |_|
EOF

[ "$(id -u)" = 0 ] || die "run as root"
[ "$(uname -m)" = x86_64 ] || die "only x86_64 servers are supported"
[ "$OWRT_VER" = "${OWRT_VER//[^0-9.]/}" ] || die "bad --version"
if [ -z "$IMAGE_ONLY" ]; then
	[[ "$DOMAIN" =~ ^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?\.[A-Za-z]{2,}$ ]] || die "--domain is required and must be a valid hostname"
	[[ "$EMAIL" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$ ]] || die "--email is required and must be valid"
fi

need=""
for c in curl gzip losetup mount umount sgdisk parted e2fsck resize2fs openssl sha256sum awk findmnt lsblk; do
	command -v "$c" >/dev/null || need="$need $c"
done
if [ -n "$need" ]; then
	echo "installing missing tools:$need"
	command -v apt-get >/dev/null || die "missing tools:$need (no apt-get to install them)"
	DEBIAN_FRONTEND=noninteractive apt-get install -y -qq curl gzip mount fdisk gdisk parted e2fsprogs openssl util-linux gawk >/dev/null
fi

# --- detect this server's network and disk -----------------------------------
NIC=$(ip -4 route show default | awk '{for(i=1;i<NF;i++) if($i=="dev"){print $(i+1);exit}}')
GW=$(ip -4 route show default | awk '{print $3; exit}')
CIDR=$(ip -4 -o addr show dev "$NIC" scope global | awk '{print $4; exit}')
[ -n "$NIC" ] && [ -n "$GW" ] && [ -n "$CIDR" ] || die "cannot detect the IPv4 network"
IP=${CIDR%/*}
DHCP=0; ip -4 route show default | grep -q 'proto dhcp' && DHCP=1
DNS=$(awk '/^nameserver/ && $2 !~ /^127\./ && $2 !~ /:/ {print $2}' /etc/resolv.conf | head -2 | tr '\n' ' ')
[ -n "$DNS" ] || DNS="1.1.1.1 8.8.8.8"

ROOTSRC=$(findmnt -no SOURCE /)
PK=$(lsblk -no PKNAME "$ROOTSRC" 2>/dev/null | head -1)
DISK=${PK:+/dev/$PK}; DISK=${DISK:-$ROOTSRC} # root may sit on a whole unpartitioned disk
[ -b "$DISK" ] || die "cannot detect the system disk (root is $ROOTSRC)"
EFI=""; [ -d /sys/firmware/efi ] && EFI="-efi"
echo "network: $NIC $CIDR gw $GW dhcp=$DHCP | disk: $DISK | boot: ${EFI:-bios}"

if [ -z "$IMAGE_ONLY" ]; then
	[ "$CONFIRM" = "$DISK" ] || die "refusing to wipe: pass --confirm-wipe $DISK to confirm that disk is erased"
	got=$(getent ahostsv4 "$DOMAIN" | awk '{print $1; exit}' || true)
	if [ "$got" != "$IP" ]; then
		echo "WARNING: $DOMAIN resolves to '${got:-nothing}', this server is $IP." >&2
		echo "         Certificate issue will fail until the A record points here (HTTPS falls back to self-signed)." >&2
	fi
	# Open web ports on the current OS too (ufw / iptables), as asked.
	command -v ufw >/dev/null && ufw status 2>/dev/null | grep -q active && { ufw allow 80/tcp; ufw allow 443/tcp; } >/dev/null || true
	command -v iptables >/dev/null && for p in 80 443; do
		iptables -C INPUT -p tcp --dport "$p" -j ACCEPT 2>/dev/null || iptables -I INPUT -p tcp --dport "$p" -j ACCEPT || true
	done
	echo "NOTE: a firewall at your hosting provider (security group) must also allow TCP 22, 80, 443."
fi

# --- fetch and verify ---------------------------------------------------------
W=$(mktemp -d /dev/shm/infinix.XXXXXX 2>/dev/null || true)
if [ -z "$W" ]; then
	[ -n "$IMAGE_ONLY" ] || die "/dev/shm (RAM disk) is required: the image must live in RAM while the disk is overwritten"
	W=$(mktemp -d)
fi
avail=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo)
[ "$avail" -ge 700 ] || [ -n "$IMAGE_ONLY" ] || die "need at least 700 MiB of free RAM, have ${avail} MiB"
trap 'umount "$W/mnt" 2>/dev/null || true; [ -n "${LOOP:-}" ] && losetup -d "$LOOP" 2>/dev/null || true' EXIT
IMGGZ="openwrt-${OWRT_VER}-x86-64-generic-ext4-combined${EFI}.img.gz"
curl -fsSL -o "$W/sums" "$OWRT_BASE/sha256sums"
curl -fSL --progress-bar -o "$W/$IMGGZ" "$OWRT_BASE/$IMGGZ"
want=$(awk -v f="*$IMGGZ" '$2==f {print $1}' "$W/sums")
[ -n "$want" ] && [ "$(sha256sum "$W/$IMGGZ" | awk '{print $1}')" = "$want" ] || die "OpenWrt image checksum mismatch"

fetch_pkg() { # name sha
	if [ -n "$PKGDIR" ]; then cp "$PKGDIR/$1" "$W/$1"; else curl -fsSL -o "$W/$1" "$REL_BASE/$1"; fi
	[ "$(sha256sum "$W/$1" | awk '{print $1}')" = "$2" ] || die "checksum mismatch for $1"
}
fetch_pkg "$APK_DAEMON" "$SHA_DAEMON"
fetch_pkg "$APK_LUCI" "$SHA_LUCI"

# --- build the image ------------------------------------------------------------
IMG="$W/os.img"
gzip -dc "$W/$IMGGZ" > "$IMG" 2>/dev/null || true # gzip warns about trailing garbage in OpenWrt images
[ -s "$IMG" ] || die "image unpack failed"
truncate -s 2G "$IMG"
sgdisk -e "$IMG" >/dev/null 2>&1 || true
LOOP=$(losetup -fP --show "$IMG")
parted -s "$LOOP" resizepart 2 100% || die "cannot grow the root partition"
e2fsck -fy "${LOOP}p2" >/dev/null 2>&1 || true
resize2fs "${LOOP}p2" >/dev/null
mkdir -p "$W/mnt"; mount "${LOOP}p2" "$W/mnt"
R="$W/mnt"

PW=""
if [ -s /root/.ssh/authorized_keys ]; then
	install -d -m 700 "$R/etc/dropbear"
	install -m 600 /root/.ssh/authorized_keys "$R/etc/dropbear/authorized_keys"
	KEYS=1
else KEYS=0; fi
PW=$(head -c 24 /dev/urandom | base64 | tr -d '/+=' | head -c 16)
HASH=$(openssl passwd -6 "$PW")
sed -i "s|^root:[^:]*:|root:${HASH}:|" "$R/etc/shadow"

install -d -m 755 "$R/root/infinix"
install -m 644 "$W/$APK_DAEMON" "$W/$APK_LUCI" "$R/root/infinix/"

# First-boot configuration (runs once, before the network starts).
if [ "$DHCP" = 1 ]; then
	WANCFG="	option proto 'dhcp'"
else
	WANCFG="	option proto 'static'
	option ipaddr '$CIDR'
$(for d in $DNS; do echo "	list dns '$d'"; done)"
fi
cat > "$R/etc/uci-defaults/99-infinix" <<EOF
cat > /etc/config/network <<'N'
config interface 'loopback'
	option device 'lo'
	option proto 'static'
	option ipaddr '127.0.0.1'
	option netmask '255.0.0.0'

config interface 'wan'
	option device 'eth0'
$WANCFG

config route
	option interface 'wan'
	option target '0.0.0.0/0'
	option gateway '$GW'
	option onlink '1'
N
uci -q set system.@system[0].hostname='infinix-wrt'
uci add firewall rule >/dev/null; uci set firewall.@rule[-1].name='INFINIX-ssh-web'
uci set firewall.@rule[-1].src='wan'; uci set firewall.@rule[-1].proto='tcp'
uci set firewall.@rule[-1].dest_port='22 80 443'; uci set firewall.@rule[-1].target='ACCEPT'
$([ "$KEYS" = 1 ] && echo "uci set dropbear.@dropbear[0].PasswordAuth='off'; uci set dropbear.@dropbear[0].RootPasswordAuth='off'")
uci set uhttpd.main.listen_http='127.0.0.1:8080'
uci set uhttpd.main.listen_https='0.0.0.0:443'
uci set uhttpd.main.redirect_https='0'
uci commit
exit 0
EOF
echo "$DOMAIN" > "$R/etc/infinix-domain"; echo "$EMAIL" > "$R/etc/infinix-email"

cat > "$R/etc/init.d/infinix-firstboot" <<'EOF'
#!/bin/sh /etc/rc.common
START=99
LOG=/root/infinix-install.log
start() { ( run ) >>"$LOG" 2>&1 & }
run() {
	i=0; until apk update >/dev/null 2>&1; do
		i=$((i+1)); [ $i -gt 120 ] && { echo "no network; will retry next boot"; return; }; sleep 5
	done
	 apk add kmod-nft-tproxy ip-full curl ca-bundle luci-ssl acme acme-acmesh || return
	apk add --allow-untrusted /root/infinix/*.apk || return
	/etc/init.d/infinixwrt enable
	D=$(cat /etc/infinix-domain); E=$(cat /etc/infinix-email)
	if [ -n "$D" ]; then
		uci set acme.@acme[0].account_email="$E"
		uci set acme.infinix=cert; uci set acme.infinix.enabled=1; uci set acme.infinix.staging=0
		uci set acme.infinix.validation_method=standalone
		uci -q delete acme.infinix.domains; uci add_list acme.infinix.domains="$D"
		uci commit acme; /etc/init.d/acme restart; /etc/init.d/uhttpd restart
	fi
	rm -f /root/infinix/*.apk; /etc/init.d/infinix-firstboot disable
	echo "infinix install done"
}
EOF
chmod 755 "$R/etc/init.d/infinix-firstboot"
# Point uhttpd at the certificate only once it exists (a missing file would break HTTPS).
install -d -m 755 "$R/etc/hotplug.d/acme"
cat > "$R/etc/hotplug.d/acme/50-infinix-uhttpd" <<'EOF2'
[ "$ACTION" = issued ] || [ "$ACTION" = renewed ] || exit 0
D=$(cat /etc/infinix-domain)
[ -s "/etc/ssl/acme/$D.fullchain.crt" ] || exit 0
uci set uhttpd.main.cert="/etc/ssl/acme/$D.fullchain.crt"
uci set uhttpd.main.key="/etc/ssl/acme/$D.key"
uci commit uhttpd
/etc/init.d/uhttpd restart
EOF2
ln -sf ../init.d/infinix-firstboot "$R/etc/rc.d/S99infinix-firstboot"
sync; umount "$R"; losetup -d "$LOOP"; LOOP=""

if [ -n "$IMAGE_ONLY" ]; then
	cp "$IMG" "$IMAGE_ONLY"; echo "image written to $IMAGE_ONLY"; exit 0
fi

# --- point of no return -----------------------------------------------------------
echo
echo "=============================================================="
echo " root password (shown once, keys=$KEYS):  $PW"
echo " after reboot: https://$DOMAIN  (first boot installs packages, wait ~5 min)"
echo " ssh root@$IP   log: /root/infinix-install.log"
echo "=============================================================="
echo "Writing OpenWrt to $DISK in 10 seconds. Ctrl-C now to abort."
sleep 10
for s in $(systemctl list-units --type=service --state=running --no-legend 2>/dev/null | awk '{print $1}' | grep -vE 'ssh|systemd|dbus'); do systemctl stop "$s" 2>/dev/null || true; done
sync
echo 1 > /proc/sys/kernel/sysrq
# One in-memory command string: nothing is read from the disk after dd starts.
exec bash -c "dd if='$IMG' of='$DISK' bs=4M conv=fsync 2>/dev/null; echo b > /proc/sysrq-trigger"
