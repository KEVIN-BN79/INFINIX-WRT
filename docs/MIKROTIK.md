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
