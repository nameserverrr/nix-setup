{ ... }:

{
  networking.firewall = {
    enable = true;

    # Default policy: block incoming connections
    allowedTCPPorts = [
      # Add ports for services you expose
    ];

    allowedUDPPorts = [
      # Add ports for services you expose
    ];

    # Useful for LAN discovery
    allowedTCPPortRanges = [
      # Only add if needed
    ];

    allowedUDPPortRanges = [
      # Only add if needed
    ];
  };
}
