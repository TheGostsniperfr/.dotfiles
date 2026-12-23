{ modulesPath, lib, ... }:

# Always-on entry point of the home LAN, an unprivileged LXC on Proxmox created by
# arffornia/infra terraform/homelab. Tailscale subnet router for 192.168.1.0/24.
# Template: nix build .#nixosConfigurations.edge.config.system.build.tarball
# Update: nixos-rebuild switch --flake .#edge --target-host edge
{
  imports = [
    "${modulesPath}/virtualisation/proxmox-lxc.nix"
    ./crowdsec.nix
  ];

  # Proxmox writes the systemd-networkd config from the container's net0 (address in Terraform).
  proxmoxLXC.manageNetwork = false;

  # Fixed name, so terraform/homelab finds the template without a version in the path.
  image.baseName = "nixos-edge";

  # /dev/net/tun passthrough is root@pam only on PVE, and Terraform uses a non-root token.
  # Userspace networking still routes the advertised subnet.
  services.tailscale = {
    enable = true;
    interfaceName = "userspace-networking";
    # 4via6 site 7 (`tailscale debug via 7 192.168.1.0/24`): most foreign LANs are also
    # 192.168.1.0/24, so a plain IPv4 route would hijack them. Reach hosts as 192-168-1-X-via-7.
    # The cluster gateway also needs its plain address: LAN-only services resolve to it in
    # public DNS (arffornia/infra terraform/dns.tf), and a /32 wins over any foreign /24.
    extraSetFlags = [ "--advertise-routes=fd7a:115c:a1e0:b1a:0:7:c0a8:100/120,192.168.1.241/32" ];
  };

  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };

  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJly1aVbpM0odbZVLVOIizq43sDjBppd1Uq0+gJaLY/a brian@brian"
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };

  system.stateVersion = "26.05";
}
