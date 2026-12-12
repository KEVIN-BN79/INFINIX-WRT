# MikroTik RouterOS

**Not supported yet, and not tested.**

INFINIX WRT redirects traffic with Linux `nftables` (`tproxy`) and policy routing inside OpenWrt. RouterOS has its own firewall and routing, and a RouterOS 7 container shares the RouterOS kernel, so these rules cannot be applied from inside a container. A MikroTik version needs a different design (the container runs only the core, and RouterOS firewall rules do the redirecting). That work is planned, not done.

If you run OpenWrt as a virtual machine or on another device behind the MikroTik, the OpenWrt install guide applies to that machine.
