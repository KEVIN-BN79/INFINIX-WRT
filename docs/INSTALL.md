# 📦 Install on OpenWrt

Tested on OpenWrt 25.12 (x86_64, `apk` package manager). You need SSH access to the router and internet on the router.

**Hardware:** 128 MB of RAM works (tested: daemon 5 MB, xray 29 MB, about 22 MB free); 64 MB ran out of memory at boot. About 11 MB of flash for the packages, plus 30 to 80 MB per core (use a USB disk if flash is small). Only x86_64 packages are published.

## 1. Copy the packages

The two files are in [`release/`](../release). Check them against `SHA256SUMS`, then copy them to the router:

```sh
sha256sum -c SHA256SUMS
scp infinixwrt-0.0.1-r1.apk luci-app-infinixwrt-0.0.1-r1.apk root@192.168.1.1:/tmp/
```

## 📦 2. Install

On the router:

```sh
apk add --allow-untrusted /tmp/infinixwrt-0.0.1-r1.apk /tmp/luci-app-infinixwrt-0.0.1-r1.apk
/etc/init.d/infinixwrt enable
/etc/init.d/infinixwrt start
/etc/init.d/rpcd restart
```

`--allow-untrusted` is needed because these packages are not signed by the OpenWrt project. `apk` also installs the dependencies `kmod-nft-tproxy`, `ip-full` and `curl` from the OpenWrt repositories.

Log in to LuCI again. **Services → INFINIX WRT** appears with six tabs.

## 🎯 3. First use

1. **Core Update** tab: press *Check*, then install **Xray** (or sing-box). Cores are downloaded from their official GitHub releases and verified with SHA-256.
2. **Node List** or **Node Subscribe**: add a link or a subscription URL.
3. **Auto Switch** tab (administrator controls): turn on *Manual mode* to test and switch nodes; turn on *Automatic mode* if you want automatic switching. Both are off by default.
4. **Basic Settings**: press **Start**.

The kill switch is on by default. If the proxy stops while it is on, LAN devices lose internet instead of leaking your real address. Press **Stop** to release it (or turn off *Strict mode* if you enabled it).

## Small flash? Move the cores to a USB disk

Each core is 30 to 80 MB. Format a USB disk as ext4, mount it with exec (not vfat or `noexec`), then create `/etc/infinixwrt/config.json`:

```json
{ "core_dir": "/mnt/usb/infinixwrt/cores" }
```

and restart: `/etc/init.d/infinixwrt restart`. Installed cores are not moved automatically; reinstall them from the Core Update tab.

## ⚙️ config.json (all keys optional)

| key | default | meaning |
|---|---|---|
| `socket` | `/var/run/infinixwrt.sock` | control socket, root only |
| `data_dir` | `/etc/infinixwrt` | nodes, settings, log (small, on flash) |
| `core_dir` | `<data_dir>/cores` | downloaded cores (clean absolute path) |
| `core` | `xray` | core the proxy starts with |
| `lan_ifaces` | `["br-lan"]` | interfaces whose traffic is proxied |
| `tproxy_port` / `dns_port` | 12345 / 5353 | core listeners |

## Other CPUs (arm, mips, aarch64)

Only x86_64 packages are published. For another CPU build both packages with the OpenWrt SDK for your target:

```sh
git clone <this repository> && cd INFINIX-WRT
ln -s $PWD/package/infinixwrt <sdk>/package/infinixwrt
ln -s $PWD/luci-app-infinixwrt <sdk>/package/luci-app-infinixwrt
cd <sdk>
./scripts/feeds update packages luci && ./scripts/feeds install golang luci-base
make package/golang/host/compile
make package/infinixwrt/compile package/luci-app-infinixwrt/compile
```

Build from a Linux checkout so file permissions are kept. The `.apk` files appear in `bin/packages/<arch>/base/`.

## 🔄 Update and remove

```sh
apk add --allow-untrusted /tmp/infinixwrt-<new>.apk /tmp/luci-app-infinixwrt-<new>.apk
apk del luci-app-infinixwrt infinixwrt
```

Your nodes and settings in `/etc/infinixwrt` are kept when you update.

## One-command server installer (replaces the whole OS)

For a fresh x86_64 Debian/Ubuntu server (VPS), `install/infinix-wrt-install.sh`
turns the server into OpenWrt, installs INFINIX WRT and sets up your domain
with HTTPS (Let's Encrypt).

🚨 **It erases the whole disk.** Take a provider snapshot first. Point your
domain's A record at the server before you start.

```sh
curl -fsSLO https://raw.githubusercontent.com/KEVIN-BN79/INFINIX-WRT/main/install/infinix-wrt-install.sh
sudo bash infinix-wrt-install.sh --domain panel.example.com --email you@example.com --confirm-wipe /dev/vda
```

- `--confirm-wipe` must be the system disk the script detects (it refuses otherwise).
- Downloads are checked: the OpenWrt image against the official `sha256sums`,
  the INFINIX WRT packages against hashes pinned in the script.
- It opens TCP 22, 80 and 443 (also in `ufw`/`iptables` on the old OS). A firewall at
  your hosting provider must allow them too.
- Your `/root/.ssh/authorized_keys` is kept; with a key present SSH password login is off.
  A random root password is printed once for the web panel. Save it.
- After the reboot, wait about 5 minutes. The first boot installs packages and
  requests the certificate; until it succeeds the panel uses a self-signed one.
  Then open `https://your-domain`. Progress: `/root/infinix-install.log`.
- Limits: the root disk is 2 GiB; IPv4 only; tested on a VM image, not yet on a real VPS.
