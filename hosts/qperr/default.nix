{ config, pkgs, lib, userSettings, ... }:

let
  isNvidiaTest = lib.elem "nvidia-test" config.system.nixos.tags;
in
{
  imports = [
    ./hardware-configuration.nix
    ../../profiles/pc/configuration.nix
    ../../system/app/secrets/arffornia-vault-token.nix
  ];
 
  # The ESP is the 99 MB Windows partition: too small for systemd-boot's kernels.
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.efi.efiSysMountPoint = "/boot/efi";
  boot.loader.grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
    useOSProber = true;
  };
  time.hardwareClockInLocalTime = true;

  # Accepts edge's 4via6 route to the home LAN, see hosts/edge.
  services.tailscale = {
    useRoutingFeatures = "client";
    extraSetFlags = [ "--accept-routes" ];
  };
  fileSystems."/media/raid5_proxmox".device = lib.mkForce "//192-168-1-49-via-7/raid5_proxmox";

  swapDevices = [{
    device = "/var/lib/swapfile";
    size = 16 * 1024;
  }];
 
  # The GTX 950M may be physically faulty: the default boot keeps it unbound and powered
  # off, and the nvidia-test GRUB entry loads the legacy driver only after i915 owns the panel.
  boot.initrd.kernelModules = lib.mkForce [ "i915" ];

  # Card numbering depends on probe order; a stable name keeps KWin on the iGPU.
  services.udev.extraRules = ''
    SUBSYSTEM=="drm", KERNEL=="card[0-9]*", KERNELS=="0000:00:02.0", SYMLINK+="dri/intel-igpu"
  '' + lib.optionalString (!isNvidiaTest) ''
    ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x03*", ATTR{power/control}="auto"
  '';
  environment.sessionVariables.KWIN_DRM_DEVICES = lib.mkForce "/dev/dri/intel-igpu";

  boot.blacklistedKernelModules = lib.mkIf (!isNvidiaTest) [ "nvidia" "nvidia_drm" "nvidia_modeset" "nvidia_uvm" "nouveau" ];
  services.xserver.videoDrivers = lib.mkIf (!isNvidiaTest) (lib.mkForce [ "modesetting" ]);

  specialisation.nvidia-test.configuration = {
    system.nixos.tags = [ "nvidia-test" ];
    hardware.nvidia.package = lib.mkForce config.boot.kernelPackages.nvidiaPackages.legacy_580;
  };

  home-manager.users.${userSettings.username} = {
    imports = [ ../../profiles/pc/home.nix ];
    programs.plasma.input.touchpads = [{
      name = "SynPS/2 Synaptics TouchPad";
      vendorId = "0002";
      productId = "0007";
      naturalScroll = true;
    }];
  };
}
