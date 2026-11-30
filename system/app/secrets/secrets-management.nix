{ pkgs, lib, config, ... }:

{
  environment.systemPackages = [
    pkgs.age
    pkgs.sops 
  ];

  sops.defaultSopsFile = ../../../secrets/secrets.yaml;
  sops.age.sshKeyPaths = lib.optional config.services.openssh.enable "/etc/ssh/ssh_host_ed25519_key";
  sops.age.keyFile = "/var/lib/sops-nix/key.txt";
  sops.age.generateKey = true;
}