{ config, pkgs, systemSettings, userSettings, inputs, ... }:

let 

  user="brian";

in
{
  imports =
    [ # Include the results of the hardware scan.
      # ../../system/hardware-configuration.nix # TODO Remove for clean migration

      inputs.antigravity2.nixosModules.default

      # GPG
      ../../system/app/gpg/gpg.nix

      # Secrets management
      ../../system/app/secrets/secrets-management.nix
      ../../system/app/git/glab-secrets.nix

      # Add jp keyboard layout
      ../../system/app/layout/jp-ime.nix

      #config for simba server link
      ../../system/app/utils/cifs-utils.nix

      ../../system/app/gparted/gparted.nix
      ../../system/app/theme/theme.nix
      ../../system/app/plasma/desk.nix
      ../../system/app/desktop/wayland-wm.nix
      # ../../system/app/java/java.nix

      # Development tools
      ../../system/app/language/docker/docker.nix
      ../../system/app/sql/postgresql.nix
      ../../system/app/utils/kube.nix
      # ../../system/app/unity/unity.nix

      # Language runtimes and tools
      ../../system/app/language/java/java.nix
      ../../system/app/language/nodejs/nodejs.nix
      # ../../system/app/language/dotnet/dotnet.nix
      ../../system/app/language/python/python.nix
      ../../system/app/language/go/go.nix
      ../../system/app/language/c/c.nix
      # ../../system/app/language/r/r.nix
      ../../system/app/language/php/php.nix
      # ../../system/app/language/rust/rust.nix

      # VPN:
      ../../system/app/vpn/openvpn.nix
      ../../system/app/vpn/wireguard.nix

      # Games: 
      ../../system/app/steam/steam.nix

      # Other
      ../../system/app/obs/obs.nix
      ../../system/app/tailscale/tailscale.nix
      ../../system/app/secrets/1password.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # networking.hostName = "${userSettings.username}"; # Define your hostname.
  
  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = systemSettings.timeZone;

  # Select internationalisation properties.
  i18n.defaultLocale = systemSettings.locale;

  i18n.extraLocaleSettings = {
    LC_ADDRESS = systemSettings.extraLocale;
    LC_IDENTIFICATION = systemSettings.extraLocale;
    LC_MEASUREMENT = systemSettings.extraLocale;
    LC_MONETARY = systemSettings.extraLocale;
    LC_NAME = systemSettings.extraLocale;
    LC_NUMERIC = systemSettings.extraLocale;
    LC_PAPER = systemSettings.extraLocale;
    LC_TELEPHONE = systemSettings.extraLocale;
    LC_TIME = systemSettings.extraLocale;
  };

  services = {
    desktopManager.plasma6.enable = true;
    displayManager.sddm.enable = true;
    libinput.enable = true;   

    xserver = {
      enable = true;
      xkb = {
        layout = systemSettings.keyboardLayout;
        variant = "";
      };
    };
  };

  console.useXkbConfig = true;

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  boot.kernelModules = [ "snd-seq" "snd-rawmidi" ];

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  services.flatpak.enable = true;

  users.users.${userSettings.username} = {
    isNormalUser = true;
    description = userSettings.username;
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
    #  thunderbird
    ];
  };

  nixpkgs.config.permittedInsecurePackages = [
    "electron-38.8.4"
    "electron-41.10.7"
    "gradle-7.6.6"
    # CVE-2026-111497, no fixed release yet: https://github.com/NixOS/nixpkgs/issues/590447
    "rider-2026.2.4"
  ];

  programs.antigravity = {
    enable = true;
    displayManager = "sddm"; 
  };

  services.fprintd.enable = true;
  
  # Enable Run unpatched dynamic binaries on NixOS:
  programs.nix-ld.enable = true;

  # Enable KDE Connect  
  programs.kdeconnect.enable = true;

  system.stateVersion = "25.11"; # Did you read the comment?
 
  # enable flakes:
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];

    substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
      "https://s3.cri.epita.fr/cri-nix-cache.s3.cri.epita.fr"
      "https://vicinae.cachix.org"
    ];

    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "cache.nix.cri.epita.fr:qDIfJpZWGBWaGXKO3wZL1zmC+DikhMwFRO4RVE6VVeo="
      "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
    ];
  };

  nix.optimise.automatic = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  systemd.coredump.settings.Coredump.MaxUse = "1G";
}

