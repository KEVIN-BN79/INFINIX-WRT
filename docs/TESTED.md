# ✅ What was tested, and what was not

[English](TESTED.md) | [فارسی](TESTED.fa.md)

**No real router (OpenWrt or MikroTik) has been tested yet.** Everything ran in virtual machines (QEMU) on a PC. If you try it on real hardware, please open an issue with your model and what happened.

## ✅ Tested in a virtual machine

| Area | What was checked |
|---|---|
| OpenWrt 25.12.6 (x86_64) | Package install and upgrade, daemon start, panel opens, English / Persian / Chinese |
| Proxy cores | xray and sing-box run real traffic; manual core switch; automatic fallback to the other core |
| Connectivity check | Google, GitHub, Instagram, Baidu: direct and through the proxy |
| Kill switch, direct country | Rules applied and removed correctly |
| Server installer | Image build, first boot, static IP, firewall rule, panel over HTTPS (self-signed) |
| MikroTik RouterOS CHR 7.25.3 | Container with Xray, web traffic redirected from a LAN client, install and remove scripts, backup and reinstall scripts |
| Low memory | OpenWrt works with 128 MB RAM (daemon about 5 MB, xray about 29 MB); 64 MB runs out of memory |
| Code quality | Unit tests, `go vet`, and the race detector all pass |

## ⚠️ Not tested

| Area | Why it matters |
|---|---|
| Any physical router | Drivers, flash size, real CPU speed and network speed are unknown |
| ARM, MIPS, aarch64 | Packages are built for **x86_64 only**, so most home routers are not supported yet |
| MikroTik hardware | Only the virtual CHR was used. ARM models need other packages and are untested |
| Let's Encrypt on a real server | The installer's certificate step was only checked with a self-signed certificate |
| The final disk write of the server installer on a real VPS | It erases the disk, so only a test image was used |
| A real remote node | The test node was a local server inside the VM |
| sing-box on a small router | The core is about 88 MB: plan for a USB disk. In the test VM it ran from RAM |

## 🔁 Core switch: things to know

- The fallback tries the other core **once** when the running core cannot run your node (unsupported protocol, rejected config, or it does not start). It then stays on the new core until you switch back by hand.
- It needs both cores installed (Core Update tab). Only xray and sing-box swap with each other.
- Turn it off with the checkbox on the Core Update tab.
- The MikroTik version has no panel, so it has no core switch.
