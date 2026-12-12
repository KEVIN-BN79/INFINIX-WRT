# 🧰 Tools you may need (download links)

English | [فارسی](TOOLS.fa.md)

You do **not** need all of them. Each guide says which one it uses.

| Tool | What it is for | Download |
|---|---|---|
| **SSH client** | Type commands on the router or server. Windows 10/11, macOS and Linux already have one: open *PowerShell* (Windows) or *Terminal* and type `ssh`. | Windows: [turn on OpenSSH](https://learn.microsoft.com/windows-server/administration/openssh/openssh_install_firstuse) · or [PuTTY](https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html) |
| **WinSCP** (optional) | Drag and drop files to a router or server on Windows. Not required: the guides use `wget` on the router instead. | [winscp.net](https://winscp.net/eng/download.php) |
| **Git for Windows** | Gives you *Git Bash*, needed only to run the `.sh` scripts (`ix-backup.sh`) on a Windows PC. | [git-scm.com](https://git-scm.com/download/win) |
| **Rufus** + **7-Zip** | Write the OpenWrt image to a USB stick on Windows (only if you install OpenWrt on a PC). | [Rufus](https://rufus.ie) · [7-Zip](https://www.7-zip.org/download.html) |
| **OpenWrt images** | The operating system, if your device does not run OpenWrt yet (x86_64 PC or virtual machine). | [downloads.openwrt.org (x86/64)](https://downloads.openwrt.org/releases/25.12.6/targets/x86/64/) · [quick start](https://openwrt.org/docs/guide-quick-start/start) |
| **Winbox** | MikroTik's own management program (Windows). | [mikrotik.com/download](https://mikrotik.com/download) → *WinBox* |
| **Netinstall** | Reinstall RouterOS on a MikroTik router (Windows). | [mikrotik.com/download](https://mikrotik.com/download) → *Tools* · [guide](https://help.mikrotik.com/docs/spaces/ROS/pages/24805390/Netinstall) |
| **RouterOS packages** | The `container` package for MikroTik (pick your CPU: `x86` or `arm64`). | [x86](https://download.mikrotik.com/routeros/7.25.3/container-7.25.3.npk) · [arm64](https://download.mikrotik.com/routeros/7.25.3/container-7.25.3-arm64.npk) |
| **RouterOS CHR image** | RouterOS as a virtual machine or server image. | [chr-7.25.3.img.zip](https://download.mikrotik.com/routeros/7.25.3/chr-7.25.3.img.zip) |

## Using an SSH client (the 30-second version)

1. Open *PowerShell* (Windows: press the Windows key, type `powershell`).
2. Type `ssh root@192.168.1.1` (use your router's address) and press Enter. Answer `yes` to the first question.
3. Type the password. **You will not see characters while typing: that is normal.**
4. You are now on the router. Paste commands with a right-click (PowerShell) or `Ctrl+Shift+V` (Linux terminal).
5. Type `exit` to leave.

With PuTTY: put the address in *Host Name*, port 22, press *Open*, log in as `root`.

## 📡 Using Git Bash (only for the MikroTik backup script)

Install *Git for Windows*, open the *Start menu → Git Bash*, go to the folder with the file (`cd /c/Users/you/Downloads`),
then run `bash ix-backup.sh admin@192.168.88.1 ./my-backup`.

## Using Winbox (MikroTik)

1. Connect your PC to the router (a LAN port). Open Winbox, press the *Neighbors* tab, pick the router and press *Connect*
   (user `admin`, empty password on a new router: **set a password at once**: *System → Password*).
2. **Files**: menu *Files*; drag a file from Windows into that window to upload it.
3. **Commands**: menu *New Terminal*; paste a command and press Enter.
