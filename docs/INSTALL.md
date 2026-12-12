# Install on OpenWrt

Tested on OpenWrt 25.12 (x86_64, `apk` package manager). You need SSH access to the router and internet on the router.

## 1. Copy the packages

The two files are in [`release/`](../release). Check them against `SHA256SUMS`, then copy them to the router:

```sh
sha256sum -c SHA256SUMS
scp infinixwrt-0.0.1-r1.apk luci-app-infinixwrt-0.0.1-r1.apk root@192.168.1.1:/tmp/
```

## 2. Install

On the router:

```sh
apk add --allow-untrusted /tmp/infinixwrt-0.0.1-r1.apk /tmp/luci-app-infinixwrt-0.0.1-r1.apk
/etc/init.d/infinixwrt enable
/etc/init.d/infinixwrt start
/etc/init.d/rpcd restart
```

`--allow-untrusted` is needed because these packages are not signed by the OpenWrt project. `apk` also installs the dependencies `kmod-nft-tproxy`, `ip-full` and `curl` from the OpenWrt repositories.

Log in to LuCI again. **Services → INFINIX WRT** appears with six tabs.

## 3. First use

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

## config.json (all keys optional)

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

## Update and remove

```sh
apk add --allow-untrusted /tmp/infinixwrt-<new>.apk /tmp/luci-app-infinixwrt-<new>.apk
apk del luci-app-infinixwrt infinixwrt
```

Your nodes and settings in `/etc/infinixwrt` are kept when you update.
