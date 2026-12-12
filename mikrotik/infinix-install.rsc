# INFINIX WRT for RouterOS (experimental): xray in a container, LAN web traffic
# redirected with dst-nat + sniffing. Only TCP 80/443 is redirected.
#
# Needs: RouterOS 7.x with the "container" package and container mode enabled
#   /system/device-mode/update container=yes   (then power-cycle the router)
# Needs about 250 MB of RAM for the container image.
#
# Edit the settings below, upload the file, then:  /import infinix-install.rsc
# Remove everything again with:                    /import infinix-remove.rsc

:local lanIf "ether2"
:local wanIf "ether1"
:local image "ghcr.io/xtls/xray-core:latest"
:local ramDisk "ram1"
:local ramSize "250000000"

# --- sanity checks ---------------------------------------------------------
:if ([:len [/system/package/find name=container !disabled]] = 0) do={ :error "container package is not installed" }
:if ([/system/device-mode/get container] != true) do={ :error "container mode is off: run /system/device-mode/update container=yes and power-cycle" }
:if ([:len [/interface/find name=$lanIf]] = 0) do={ :error "LAN interface not found" }
:if ($lanIf = $wanIf) do={ :error "LAN and WAN interface must differ" }

# --- network for the container ----------------------------------------------
:if ([:len [/interface/veth/find name=ix-veth]] = 0) do={
  /interface/veth/add name=ix-veth address=172.31.77.2/24 gateway=172.31.77.1 comment="infinix"
}
:if ([:len [/interface/bridge/find name=ix-br]] = 0) do={
  /interface/bridge/add name=ix-br comment="infinix"
  /ip/address/add address=172.31.77.1/24 interface=ix-br comment="infinix"
  /interface/bridge/port/add bridge=ix-br interface=ix-veth comment="infinix"
}
:if ([:len [/ip/firewall/nat/find comment="infinix-masq"]] = 0) do={
  /ip/firewall/nat/add chain=srcnat action=masquerade src-address=172.31.77.0/24 out-interface=$wanIf comment="infinix-masq"
}

# --- xray config (replace the outbound with your own node) -------------------
:if ([:len [/file/find name="infinix/config.json"]] = 0) do={
  :local cfg "{\"log\":{\"loglevel\":\"warning\"},\"inbounds\":[{\"tag\":\"redir443\",\"listen\":\"0.0.0.0\",\"port\":12443,\"protocol\":\"dokodemo-door\",\"settings\":{\"address\":\"127.0.0.1\",\"port\":443,\"network\":\"tcp\"},\"sniffing\":{\"enabled\":true,\"destOverride\":[\"tls\"]}},{\"tag\":\"redir80\",\"listen\":\"0.0.0.0\",\"port\":12080,\"protocol\":\"dokodemo-door\",\"settings\":{\"address\":\"127.0.0.1\",\"port\":80,\"network\":\"tcp\"},\"sniffing\":{\"enabled\":true,\"destOverride\":[\"http\"]}}],\"outbounds\":[{\"tag\":\"direct\",\"protocol\":\"freedom\"}]}"
  /file/add name="infinix/config.json" contents=$cfg
}
:if ([:len [/container/mounts/find list=ix-conf]] = 0) do={
  /container/mounts/add list=ix-conf src=/infinix dst=/usr/local/etc/xray
}

# --- container -----------------------------------------------------------------
:if ([:len [/disk/find slot=$ramDisk]] = 0) do={
  /disk/add type=tmpfs slot=$ramDisk tmpfs-max-size=$ramSize
}
# layers are downloaded to flash, the unpacked image lives in RAM
/container/config/set registry-url=https://ghcr.io tmpdir=/ix-pull
:if ([:len [/container/find comment="infinix"]] = 0) do={
  /container/add remote-image=$image interface=ix-veth root-dir=($ramDisk . "/ix-root") mountlists=ix-conf logging=yes start-on-boot=yes dns=1.1.1.1 comment="infinix"
}
:local cid [/container/find comment="infinix"]
:local waited 0
# while the image is pulled the container is neither stopped nor running
:while (([:len [/container/find comment="infinix" stopped]] = 0) && ([:len [/container/find comment="infinix" running]] = 0) && $waited < 900) do={
  :delay 5s
  :set waited ($waited + 5)
}
:if ([:len [/container/find comment="infinix" stopped]] > 0) do={ /container/start $cid }

# --- guard: only the LAN may reach the container (it would be an open relay) ----
:if ([:len [/ip/firewall/filter/find comment="infinix-guard"]] = 0) do={
  :local first [/ip/firewall/filter/find]
  :if ([:len $first] > 0) do={
    /ip/firewall/filter/add chain=forward dst-address=172.31.77.2 in-interface=("!" . $lanIf) action=drop comment="infinix-guard" place-before=($first->0)
  } else={
    /ip/firewall/filter/add chain=forward dst-address=172.31.77.2 in-interface=("!" . $lanIf) action=drop comment="infinix-guard"
  }
}

# --- redirect LAN web traffic ----------------------------------------------------
:if ([:len [/ip/firewall/nat/find comment="infinix-443"]] = 0) do={
  /ip/firewall/nat/add chain=dstnat in-interface=$lanIf protocol=tcp dst-port=443 action=dst-nat to-addresses=172.31.77.2 to-ports=12443 comment="infinix-443"
  /ip/firewall/nat/add chain=dstnat in-interface=$lanIf protocol=tcp dst-port=80 action=dst-nat to-addresses=172.31.77.2 to-ports=12080 comment="infinix-80"
}
:put "INFINIX: done. Edit infinix/config.json (outbounds) to use your node, then /container/restart."
