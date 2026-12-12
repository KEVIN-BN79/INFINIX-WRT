# MikroTik RouterOS (experimental)

English | [فارسی](MIKROTIK.fa.md) · OpenWrt install: [INSTALL.md](INSTALL.md)

**Status: proof of concept.** The full INFINIX WRT (daemon, panel, kill switch, country bypass) runs on OpenWrt only.
On RouterOS 7 you get a smaller feature: web traffic (TCP 80/443) from your LAN is redirected to Xray running in a
RouterOS container.

## Why it is different

INFINIX WRT uses Linux `nftables` TProxy. RouterOS has no TProxy and its container shares the RouterOS kernel, so that
design cannot run there. The RouterOS design is:

1. `dst-nat` sends LAN TCP 443 to the container (`172.31.77.2:12443`) and TCP 80 to `:12080`.
2. Xray has two `dokodemo-door` inbounds with `sniffing` (TLS SNI / HTTP Host). It reads the real host name and
   connects to it itself.

## Requirements

- RouterOS 7.x with the `container` package, container mode on, and about 250 MB of free RAM
  (the image is about 55 MB to download).
- Run `/system/device-mode/update container=yes` and power-cycle the router once.

## Install

1. Upload `mikrotik/infinix-install.rsc` and `mikrotik/infinix-remove.rsc` to the router.
2. Edit `lanIf` / `wanIf` at the top of the install file.
3. `/import infinix-install.rsc` (safe to run again).
4. Edit `infinix/config.json`: replace the `freedom` (direct) outbound with your own node, then restart the container.

Remove everything: `/import infinix-remove.rsc`. The script changes NAT, one bridge, one veth, one container and adds
one firewall rule (`infinix-guard`) that drops traffic to the container from every interface except your LAN, so the
container cannot become an open relay. It changes no other filter rule.

## Limits

- Only TCP 80/443 with a readable host name. No QUIC/UDP, no other ports, no traffic without SNI/Host.
- No kill switch, no country bypass, no panel on RouterOS.
- Small routers (little RAM/flash) cannot run the container.

## What was tested

RouterOS CHR 7.25.3 (x86_64) in QEMU: the container package installed and enabled; Xray 26.11.9 pulled from
`ghcr.io/xtls/xray-core` and started; a LAN client (an OpenWrt VM) got `200` for `https://example.com` and
`http://example.com` through the redirect, and the Xray log showed `sniffed domain: example.com`.
The install script was run on a fresh CHR (twice) and the remove script cleaned everything.
With the default `freedom` outbound this proves the redirect path, not a proxy node. Not tested: real hardware,
a real node, IPv6.

If you run OpenWrt as a VM or on another device behind the MikroTik, use the OpenWrt guide for that machine instead.
