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
