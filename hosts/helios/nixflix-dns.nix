{
  # Answers *.nixflix with helios's tailnet IP for tailnet peers (set this
  # up as a Split DNS nameserver in the Tailscale admin console).
  services.dnsmasq = {
    enable = true;
    # dnsmasq only listens on tailscale0; without this, NixOS would still
    # point the whole system's DNS at it and break helios's own lookups.
    resolveLocalQueries = false;
    settings = {
      interface = "tailscale0";
      bind-interfaces = true;
      no-resolv = true;
      # /etc/hosts has *.nixflix -> 127.0.0.1 (correct for helios itself)
      # and wins over the address= wildcard below, so without this,
      # tailnet peers were told 127.0.0.1 too instead of helios's IP.
      no-hosts = true;
      address = [ "/nixflix/100.99.188.26" ];
    };
  };
}
