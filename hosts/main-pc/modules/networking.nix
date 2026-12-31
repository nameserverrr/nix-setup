{
  networking = {
    hostName = "main-pc";

    # Cloudflare everywhere. `dns = "none"` also ignores DNS pushed by VPNs:
    # remove it if you need to resolve names that only exist inside a VPN.
    nameservers = [
      "1.1.1.1"
      "1.0.0.1"
      "2606:4700:4700::1111"
      "2606:4700:4700::1001"
    ];

    networkmanager = {
      enable = true;
      dns = "none";
    };

    # Nothing is open by default. Ports published by Docker bypass this.
    firewall.enable = true;
  };
}
