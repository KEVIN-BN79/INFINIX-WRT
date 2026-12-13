# 🛡️ INFINIX WRT

A proxy control center for OpenWrt routers. A small Go daemon (`infinixwrtd`) does the work and a LuCI panel
controls it. Every device on your LAN goes through your chosen node, with a kill switch so nothing leaks
if the connection drops.

English | [فارسی](README.fa.md)

![Basic settings](screenshots/en-01-basic-settings.png)

## ✨ Features

- 🧩 **Nodes**: add `vless://`, `vmess://`, `trojan://` and `ss://` links, or a subscription URL. Groups, rename, delete, delete all.
- 🔗 **Subscriptions**: add, update one or all. A failed update keeps your old nodes.
- 🔀 **Test and switch**: test all nodes, switch by hand, or let the panel switch automatically to your fallback node or the node with the lowest delay. Both are **off until an administrator turns them on**.
- 🛑 **Kill switch**: if the proxy stops, a node fails, or a switch is in progress, LAN traffic is dropped instead of leaving directly. The block is armed *before* every change. **Strict mode** keeps it armed after Stop and after a restart.
- 🌍 **Direct country**: send Iran or China addresses (and your local network) directly, everything else through the proxy.
- 🚦 **Status cards and connectivity check**: TCP, UDP, DNS and kill-switch state, plus a one-click ping to Google, GitHub, Instagram and Baidu, measured directly (before connecting) and through the proxy (after).
- 📊 **Live traffic**: upload and download speed and totals on the first page.
- 🧠 **Cores**: Xray and sing-box. Check for a new version, confirm, install, restart. Go back to any older version. Automatic core updates exist but are **off by default**.
- 📝 **Logs**: download, clear, or clear automatically at the start of every month (off by default).
- 🧹 **Memory tools**: clear RAM cache and panel caches with one click.
- 🌐 **Languages**: English, فارسی, 中文.
- 🪶 Light: the daemon uses about 8 MB of RAM.

## 📸 Screenshots

| | |
|---|---|
| ![Nodes](screenshots/en-02-node-list.png) | ![Auto switch](screenshots/en-04-auto-switch.png) |
| ![Subscribe](screenshots/en-03-subscribe.png) | ![Cores](screenshots/en-05-core-update.png) |
| ![Logs](screenshots/en-06-logs.png) | ![Persian](screenshots/fa-01-basic-settings.png) |

## ⬇️ Download

All files are on the [latest release](https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest) with a `SHA256SUMS` list:

| Mode | Files |
|---|---|
| OpenWrt | `infinixwrt-*.apk`, `luci-app-infinixwrt-*.apk` |
| OpenWrt on a fresh server (replaces the OS) | `infinix-wrt-install.sh` |
| MikroTik RouterOS (experimental) | `infinix-install.rsc`, `infinix-remove.rsc`, `ix-backup.sh`, `ix-reinstall-chr.sh` (or `infinix-mikrotik-*.zip`) |

## 🚀 Install: start here

Pick the guide for your case. Each one lists every download, every tool and every command, with the problems people hit:

1. **OpenWrt** (full version): [step-by-step guide](docs/GUIDE-OPENWRT.md) · [فارسی](docs/GUIDE-OPENWRT.fa.md)
2. **MikroTik RouterOS** (experimental, web traffic only): [step-by-step guide](docs/GUIDE-MIKROTIK.md) · [فارسی](docs/GUIDE-MIKROTIK.fa.md)
3. What was tested and what was not (no real router yet): [docs/TESTED.md](docs/TESTED.md) · [فارسی](docs/TESTED.fa.md)
4. Programs you may need (SSH client, Winbox, Netinstall, Rufus, ...) with download links: [docs/TOOLS.md](docs/TOOLS.md) · [فارسی](docs/TOOLS.fa.md)

Reference: [INSTALL.md](docs/INSTALL.md), [MIKROTIK.md](docs/MIKROTIK.md).

⚡ Quick start on OpenWrt (SSH to the router):

```sh
cd /tmp
wget https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/infinixwrt-0.0.4-r1.apk https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/luci-app-infinixwrt-0.0.4-r1.apk https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/SHA256SUMS
sha256sum -c SHA256SUMS --ignore-missing
apk add --allow-untrusted ./infinixwrt-0.0.4-r1.apk ./luci-app-infinixwrt-0.0.4-r1.apk
/etc/init.d/infinixwrt enable && /etc/init.d/infinixwrt start && /etc/init.d/rpcd restart
```

## 🖥️ Hardware (tested in a VM, so CPU speed is not measured)

| | OpenWrt | MikroTik container |
|---|---|---|
| RAM | **128 MB works** (daemon 5 MB + xray 29 MB, about 22 MB free). 64 MB ran out of memory at boot. | RouterOS CHR boots in 128 MB; the container needs about 250 MB |
| Storage | about 11 MB for the packages, plus 30 to 80 MB per core (use a USB disk on small flash) | about 55 MB download, extracted in RAM |
| CPU | x86_64 packages only so far | x86_64 CHR tested only |

## ⚠️ Limits you should know

- The direct country list is a static snapshot of that country's address ranges. Domains are not matched, only IP addresses.
- The router's own traffic is not covered by the kill switch, only LAN clients.
- Between router power-on and the daemon starting there is a short window with no protection.
- Only an x86_64 build is published so far; other CPUs need a build with the OpenWrt SDK (see the install guide).

All tabs in all three languages: [docs/SCREENSHOTS.md](docs/SCREENSHOTS.md)

## 🔤 Fonts

The Persian panel uses [Vazirmatn](https://github.com/rastikerdar/vazirmatn) (SIL Open Font License 1.1), bundled in the panel package.
