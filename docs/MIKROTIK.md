# MikroTik RouterOS

**Not supported yet, and not tested.**

INFINIX WRT redirects traffic with Linux `nftables` (`tproxy`) and policy routing inside OpenWrt. RouterOS has its own firewall and routing, and a RouterOS 7 container shares the RouterOS kernel, so these rules cannot be applied from inside a container. A MikroTik version needs a different design (the container runs only the core, and RouterOS firewall rules do the redirecting). That work is planned, not done.

If you run OpenWrt as a virtual machine or on another device behind the MikroTik, the OpenWrt install guide applies to that machine.

## Test log (RouterOS CHR 7.25.3, x86_64, QEMU)

- Official CHR image boots; REST API answers on port 80 (`admin`, empty password on first boot).
- Only the base `routeros` package is installed: there is **no `container` package**, so no
  user program (xray, sing-box, our daemon) can run on it yet. The extra-packages bundle
  would have to be added first.
- The firewall tables (`filter`, `raw`, `mangle`) are empty and RouterOS has no `nft`/TProxy
  interface for a container, which is why the OpenWrt package does not apply.
- Result: INFINIX WRT was **not** installed on RouterOS. Support needs the container design above
  and a second round of tests with the `container` package.

### Update: container package

- `container-7.25.3.npk` (1.1 MB, official MikroTik download) was installed and the package shows up.
- `/system/device-mode/update container=yes` plus a power cycle turned `container` on (`device-mode` reports `container: true`).
- Not done yet: running a container. It needs an image (a rootfs tarball or a registry pull of xray/sing-box),
  which is another download, and a veth + routing design. Nothing of INFINIX WRT runs on RouterOS yet.

### Update 2: xray runs in a RouterOS container (CHR 7.25.3, QEMU)

Steps that worked: `veth1` (172.17.0.2/24) on bridge `dockers` (172.17.0.1/24), srcnat masquerade for
172.17.0.0/24, `container/config registry-url=https://ghcr.io`, then a container from
`ghcr.io/xtls/xray-core:latest` (19 layers, about 55 MB downloaded), config mounted from `/xrayconf`.

- Xray 26.11.9 started inside the container and listened on 0.0.0.0:1080.
- RouterOS pinged the container (0% loss) and a TCP probe to 172.17.0.2:1080 got an answer from xray.
- Pitfall: with a small disk, put the pull directory (`container/config tmpdir`) on flash and the
  extracted root on a RAM disk, otherwise "extract layer failed". The image needs about 250 MB of room.
- **Not tested:** routing real LAN traffic through the container, and TProxy inside the container.
  RouterOS has no TProxy, so redirecting LAN traffic would need policy routing to the container
  (the container acting as a gateway) or a SOCKS/redirect design. INFINIX WRT's daemon was not run on RouterOS.

### Update 3: LAN client through a RouterOS container (works for web traffic)

Because RouterOS has no TProxy, the working design is **dst-nat + sniffing** (no TProxy needed):

1. `dst-nat` TCP 443 from the LAN interface to the container (`172.17.0.2:12443`) and TCP 80 to `:12080`.
2. Xray in the container has two `dokodemo-door` inbounds (target port 443 / 80) with `sniffing`
   (`tls` / `http`). Xray learns the real host name from the TLS SNI / HTTP Host header and connects to it
   itself (it resolved the name on its own; the client's IP was not needed).

Test rig (QEMU): CHR (ether1 NAT to internet, ether2 LAN 192.168.88.1/24 with DHCP) and an OpenWrt VM as the LAN client.
From the client, `curl https://example.com` and `http://example.com` both returned 200. The Xray log showed
`accepted ... [redir443 >> direct]` / `[redir80 >> direct]` and `sniffed domain: example.com`, and the
dst-nat counters counted the packets. The outbound was `freedom` (direct), so this proved the redirect
path, not a proxy node.

Limits of this design: only TCP 80/443 with a readable host name (no QUIC/UDP, no other ports, no
traffic without SNI/Host). No kill switch, no country bypass, no INFINIX WRT daemon or panel on RouterOS.
The container image needs about 250 MB of RAM/disk room, so small routers cannot run it.

## Setup scripts (experimental)

`mikrotik/infinix-install.rsc` sets up the design above on RouterOS 7 in one step:
veth + bridge for the container, masquerade, the Xray config (`infinix/config.json`), the container
(image pulled to a RAM disk), and the two dst-nat rules for LAN TCP 80/443. `mikrotik/infinix-remove.rsc` undoes it.

1. Install the `container` package and run `/system/device-mode/update container=yes`, then power-cycle.
2. Upload both `.rsc` files, edit the LAN/WAN names at the top of the install file, then `/import infinix-install.rsc`.
3. Edit `infinix/config.json` (replace the `freedom` outbound with your node), then restart the container.

Tested on CHR 7.25.3: a fresh router, install (including a second run, so it is safe to repeat), container
running with the mounted config, and remove (nat rules, container, bridge, veth and mounts gone).
The default outbound is `freedom` (direct). Not tested: a real proxy node behind it, real hardware.
The script touches NAT, a bridge and a container only; it never changes the router's own firewall filter rules.
