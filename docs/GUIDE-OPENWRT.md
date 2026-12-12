# 🧭 Step-by-step: INFINIX WRT on OpenWrt

English | [فارسی](GUIDE-OPENWRT.fa.md) · MikroTik: [GUIDE-MIKROTIK.md](GUIDE-MIKROTIK.md) · Tools and links: [TOOLS.md](TOOLS.md)

## 🤔 1. What do you have?

INFINIX WRT runs **on OpenWrt**. The packages are built for **x86_64** only (a PC or mini PC, a virtual machine, or a
server). Pick your case:

| Your situation | Go to |
|---|---|
| A PC / mini PC / VM that already runs OpenWrt 25.12 | [Case A](#case-a-openwrt-is-already-running) |
| An x86_64 PC or mini PC with no OpenWrt yet | [Case B](#case-b-install-openwrt-on-an-x86_64-pc-first) then Case A |
| A rented server (VPS) and you want everything done for you | [Case C](#case-c-a-vps-one-command-replaces-the-whole-system) |
| A normal home router (ARM or MIPS CPU) | Not published yet. The packages must be built for your CPU: see [INSTALL.md](INSTALL.md#other-cpus-arm-mips-aarch64) |

You need: the device, internet on it, and a computer in the same network ([SSH client](TOOLS.md)).

## Case A: OpenWrt is already running

**1️⃣ Open a terminal on the router.** On your computer open PowerShell (Windows) or Terminal and type:

```sh
ssh root@192.168.1.1
```

(192.168.1.1 is the OpenWrt default; use your router's address.) If this is a fresh OpenWrt, there is no password yet:
run `passwd` and set one now.

**2️⃣ Check that the router has internet:**

```sh
ping -c 2 downloads.openwrt.org
```

You must see replies. If not, fix the router's internet first (*Network → Interfaces* in the web page).

**3️⃣ Download the two packages and the checksum list** (links go to the latest release):

```sh
cd /tmp
wget https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/infinixwrt-0.0.1-r1.apk
wget https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/luci-app-infinixwrt-0.0.1-r1.apk
wget https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/SHA256SUMS
sha256sum -c SHA256SUMS --ignore-missing
```

The last command must print `OK` for both files. If it prints `FAILED`, delete the files and download again.

💡 **If `wget` hangs or times out** (GitHub can be blocked or slow on some internet connections): use Plan B. On your computer
download the three files from the [release page](https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest) (use any way that
works for you), then copy them to the router. In PowerShell, in the folder that holds the files:

```sh
scp -O infinixwrt-0.0.1-r1.apk luci-app-infinixwrt-0.0.1-r1.apk SHA256SUMS root@192.168.1.1:/tmp/
```

(or drag them into `/tmp` with [WinSCP](TOOLS.md)). Then continue with `cd /tmp` and the `sha256sum` line above.
If `wget` says it cannot do HTTPS, run `apk add ca-bundle` first.

**4️⃣ Install:**

```sh
apk add --allow-untrusted ./infinixwrt-0.0.1-r1.apk ./luci-app-infinixwrt-0.0.1-r1.apk
/etc/init.d/infinixwrt enable
/etc/init.d/infinixwrt start
/etc/init.d/rpcd restart
```

`--allow-untrusted` is needed because the packages are not signed by the OpenWrt project (you checked the hashes in step 3).
`apk` downloads the dependencies (`kmod-nft-tproxy`, `ip-full`, `curl`) by itself.

**5️⃣ Open the panel.** In a browser go to `http://192.168.1.1`, log in as `root`. If you were already logged in, log out and in again.
Menu **Services → INFINIX WRT**. (Panel language: the *Language* box at the top right: English, فارسی, 中文.)

**6️⃣ First use** (the tabs, left to right):

1. **Core Update** → press *Check* → install **Xray**. (The core is downloaded from its official GitHub release and verified.)
2. **Node List** or **Node Subscribe** → paste a `vless://`, `vmess://`, `trojan://` or `ss://` link, or a subscription URL.
3. **Basic Settings** → press **Start**. The status must say *RUNNING*.
4. On a phone or PC connected to this router, open any "what is my IP" website: it must show the node's country.
5. Optional: **Auto Switch** tab: country bypass (Iran / China go direct), *Kill switch* (on by default),
   *Strict mode*. Automatic and manual switching are **off until you turn them on** there.

🛑 **The kill switch is on by default.** If the proxy stops, devices behind the router lose internet instead of leaking your
real address. Press **Stop** on *Basic Settings* to give internet back.

## Case B: install OpenWrt on an x86_64 PC first

1. Download the image **`openwrt-25.12.6-x86-64-generic-ext4-combined.img.gz`** (PC with normal BIOS) or the file with **`-efi`**
   in the name (UEFI PC) from [downloads.openwrt.org](https://downloads.openwrt.org/releases/25.12.6/targets/x86/64/).
2. Unpack the `.gz` with [7-Zip](https://www.7-zip.org/download.html). You get an `.img` file.
3. Write it to a USB stick with [Rufus](https://rufus.ie) (choose the `.img`, mode *DD Image*). **This erases the stick.**
4. Boot the PC from the stick. OpenWrt runs from the stick (or copy it to the PC's disk: see the
   [OpenWrt guide](https://openwrt.org/docs/guide-quick-start/start)).
5. Plug the PC's first network port into your network and give OpenWrt internet: it uses 192.168.1.1 on the LAN side. Then Case A.

## Case C: a VPS, one command (replaces the whole system)

For a rented Debian/Ubuntu server (x86_64). The script turns it into OpenWrt, installs INFINIX WRT and gets an HTTPS
certificate for your domain.

🚨 **It erases the entire disk of the server.** Do this only on a server you can lose.

1. In the hosting panel take a **snapshot** (backup) of the server.
2. At your domain registrar create an **A record**: `panel.example.com` → the server's IP address. Wait a few minutes.
3. In the hosting panel's firewall (security group) allow TCP **22, 80, 443**.
4. SSH to the server (`ssh root@SERVER-IP`) and run:

```sh
curl -fsSLO https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/infinix-wrt-install.sh
lsblk                      # find the system disk, for example /dev/vda
sudo bash infinix-wrt-install.sh --domain panel.example.com --email you@example.com --confirm-wipe /dev/vda
```

5. **Copy the root password it prints** (shown once). After 10 seconds the server reboots into OpenWrt.
6. Wait about 5 minutes (it installs packages and requests the certificate), then open `https://panel.example.com`
   and log in as `root`. Progress is in `/root/infinix-install.log` (SSH in with your SSH key if you had one).

Details and limits: [INSTALL.md](INSTALL.md#one-command-server-installer-replaces-the-whole-os). It was tested on a VM image;
the final disk write was not tested on a real server.

## 🛠️ Problems

| Problem | What to do |
|---|---|
| `apk` says *UNTRUSTED signature* | You forgot `--allow-untrusted`. |
| `apk` cannot download dependencies | The router has no internet or wrong DNS: `ping downloads.openwrt.org`. |
| No **INFINIX WRT** menu | `/etc/init.d/rpcd restart`, log out and in, press Ctrl+F5 in the browser. |
| *Daemon unreachable* in the panel | `/etc/init.d/infinixwrt restart`; look at `logread \| grep infinix`. |
| Core download fails | The router has little flash: use a USB disk, see [INSTALL.md](INSTALL.md#small-flash-move-the-cores-to-a-usb-disk). |
| Internet is gone after the proxy stops | That is the kill switch. *Basic Settings → Stop*, or turn off *Strict mode*. |
| Less than 128 MB RAM | It does not fit: 64 MB ran out of memory in our test. |

## 🔄 Update and remove

```sh
apk del luci-app-infinixwrt infinixwrt          # remove (your nodes in /etc/infinixwrt stay)
```

To update, repeat step 3 and 4 with the new files from the [releases](https://github.com/KEVIN-BN79/INFINIX-WRT/releases).
