# 🧭 Step-by-step: INFINIX WRT on MikroTik (experimental)

English | [فارسی](GUIDE-MIKROTIK.fa.md) · OpenWrt: [GUIDE-OPENWRT.md](GUIDE-OPENWRT.md) · Tools and links: [TOOLS.md](TOOLS.md)

## 📖 1. Read this first

- This is a **smaller, experimental** version. It sends **web traffic (TCP 80 and 443)** of your LAN through Xray running in a
  RouterOS *container*. There is **no kill switch, no country bypass, no panel** on MikroTik (those are OpenWrt-only).
- Tested only on **RouterOS CHR 7.25.3, x86_64** in a virtual machine. Real MikroTik hardware: **not tested**.
  ARM routers need the arm64 container package and an Xray image for arm64: untested.
- Needs RouterOS **7.x**, about **250 MB of free RAM**, and a router that supports containers (not all models do).
- Full picture and limits: [MIKROTIK.md](MIKROTIK.md).

If you want the full version, put OpenWrt on a small x86 PC or a VM behind the MikroTik: [GUIDE-OPENWRT.md](GUIDE-OPENWRT.md).

## 🧭 2. Before you start

1. Update RouterOS to 7.x if needed (*System → Packages → Check for updates*).
2. **Set a password for `admin`** (*System → Password*). A new router has none.
3. Take a safety copy of the router. Fast way: *Files → Backup* in Winbox, or use our script (see "Back up" below).
4. Install [Winbox](https://mikrotik.com/download) on your computer ([how to use it](TOOLS.md#using-winbox-mikrotik)).
5. Find your **LAN interface** (the one your devices use, often `bridge` or `ether2`) and your **WAN interface**
   (the one with internet, often `ether1`): *Interfaces* list. Write the names down.

## 📦 3. Install the container package

1. Check *System → Resource*: note the **Architecture** (`x86` / `arm64`) and the exact **Version**.
2. Download the matching package from MikroTik (replace the version if yours differs): 
   [container, x86](https://download.mikrotik.com/routeros/7.25.3/container-7.25.3.npk) ·
   [container, arm64](https://download.mikrotik.com/routeros/7.25.3/container-7.25.3-arm64.npk) ·
   other versions and CPUs: [mikrotik.com/download](https://mikrotik.com/download) → *Extra packages*.
   **The package version must equal your RouterOS version.**
3. In Winbox open *Files* and drag the `.npk` file into the window.
4. *System → Reboot*. After the reboot, *System → Packages* must list **container**.
5. Turn on container mode. In *New Terminal* type:

   ```
   /system/device-mode/update container=yes
   ```

   RouterOS now asks you to confirm **within 5 minutes** by a physical action: press the router's reset/mode button once,
   or **power-cycle** (unplug and plug the power; on a virtual machine: shut down and start again, a normal reboot is not enough).
   Afterwards `/system/device-mode/print` must show `container: yes`.
   More: [MikroTik container manual](https://help.mikrotik.com/docs/spaces/ROS/pages/84901929/Container).

## ⚙️ 4. Install INFINIX

1. Download these two files to your computer (right-click, *Save link as*):
   [infinix-install.rsc](https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/infinix-install.rsc) and [infinix-remove.rsc](https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/infinix-remove.rsc)
   (everything is also on the [release page](https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest)).
2. Open `infinix-install.rsc` in Notepad. At the top change the two names to yours:

   ```
   :local lanIf "ether2"      # your LAN interface
   :local wanIf "ether1"      # your internet interface
   ```

3. Upload both files with Winbox (*Files*, drag and drop).
4. In *New Terminal* run:

   ```
   /import infinix-install.rsc
   ```

   It pulls the Xray image (about 55 MB) from `ghcr.io` (GitHub's registry; if your internet blocks it, the pull fails and you need another connection); it can take several minutes. It prints `INFINIX: done` at the end.
   You can run it again safely.
5. Check: *Container* menu shows `xray` as **running**.

## 🔑 5. Use your own node

The script starts Xray with a **direct** (no proxy) outbound, which only proves that the redirect works. To use your node:

1. Open the file `infinix/config.json` (*Files*, double-click or download, edit, upload again).
2. Replace the `outbounds` part with your node. Example for a VLESS + TLS node (use the values from your provider):

   ```json
   "outbounds": [{
     "tag": "proxy", "protocol": "vless",
     "settings": {"vnext": [{"address": "node.example.com", "port": 443,
        "users": [{"id": "YOUR-UUID", "encryption": "none"}]}]},
     "streamSettings": {"network": "tcp", "security": "tls",
        "tlsSettings": {"serverName": "node.example.com"}}
   }]
   ```

   Keep the two `inbounds` as they are. The Xray docs describe all other node types:
   [xtls.github.io](https://xtls.github.io/en/config/outbounds/).
3. Restart the container: *Container* menu → select `xray` → *Stop*, then *Start*.
4. On a device in your LAN open an "what is my IP" website: it should show the node's country.

`config.json` contains your node secrets: do not share it.

## 💾 6. Back up, reinstall, remove

**Back up to your own computer** (before any reinstall). On Windows use *Git Bash* ([TOOLS.md](TOOLS.md)); download
[ix-backup.sh](https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/ix-backup.sh) first:

```sh
bash ix-backup.sh admin@192.168.88.1 ./my-backup
```

It asks for a password to encrypt the backup (remember it) and saves the backup, the exported settings and your INFINIX files into `my-backup`.

**Reinstall RouterOS:**
- *A MikroTik router:* use [Netinstall](https://help.mikrotik.com/docs/spaces/ROS/pages/24805390/Netinstall) (download it from
  [mikrotik.com/download](https://mikrotik.com/download) → *Tools*). Then restore with `/import ix-export.rsc` or
  `/system/backup/load` (same model and version), then do steps 3 and 4 again.
- *A rented server (VPS) as RouterOS CHR:* download [ix-reinstall-chr.sh](https://github.com/KEVIN-BN79/INFINIX-WRT/releases/latest/download/ix-reinstall-chr.sh). **It erases the whole disk**: snapshot first.

  ```sh
  lsblk                       # find the system disk, for example /dev/vda
  sudo bash ix-reinstall-chr.sh --confirm-wipe /dev/vda --restore my-backup/ix-export.rsc
  ```

  Copy the `admin` password it prints (shown once). A free CHR is limited to 1 Mbps until you buy a licence.

**Remove INFINIX:** upload `infinix-remove.rsc`, then `/import infinix-remove.rsc`.

## 🛠️ Problems

| Problem | What to do |
|---|---|
| `container package is not installed` | Step 3.1 to 3.4: the package version must match RouterOS. |
| `container mode is off` | Step 3.5: confirm with a power-cycle or the button. |
| Image pull stops / `extract layer failed` | Not enough RAM or space. The image needs about 250 MB. |
| Websites do not open from the LAN | Check `lanIf` / `wanIf` names, and that the container is *running*. |
| Only some sites go through the node | By design: only TCP 80/443 with a readable site name (no UDP/QUIC). |
