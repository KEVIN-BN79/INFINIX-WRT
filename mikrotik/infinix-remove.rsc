# Removes everything infinix-install.rsc created (the config file is kept).
/ip/firewall/nat/remove [find comment~"^infinix"]
/ip/firewall/filter/remove [find comment="infinix-guard"]
:foreach c in=[/container/find comment="infinix"] do={
  :do { /container/stop $c } on-error={}
  :delay 5s
  /container/remove $c
}
/interface/bridge/port/remove [find comment="infinix"]
/ip/address/remove [find comment="infinix"]
/interface/bridge/remove [find comment="infinix"]
/interface/veth/remove [find comment="infinix"]
/container/mounts/remove [find list=ix-conf]
:put "INFINIX: removed. infinix/config.json and the RAM disk were left in place."
