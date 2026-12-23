{ config, ... }:

# Server and how to add a PC: arffornia/infra k8s/config/sync.
{
  services.syncthing = {
    enable = true;
    overrideDevices = true;
    overrideFolders = true;

    settings = {
      devices.nas = {
        id = "YWDFSBZ-ABTUV46-ANT4DQB-UC5PYS5-6CSFRLI-BGG7C75-QQC3P4M-TBTKRAG";
        # Same server from the LAN and through edge's 4via6 route, see hosts/edge.
        addresses = [
          "tcp://192.168.1.247:22000"
          "tcp://192-168-1-247-via-7:22000"
        ];
      };

      folders.desktop = {
        label = "Desktop";
        path = "${config.home.homeDirectory}/Desktop";
        devices = [ "nas" ];
      };

      options = {
        globalAnnounceEnabled = false;
        localAnnounceEnabled = false;
        relaysEnabled = false;
        natEnabled = false;
        urAccepted = -1;
        crashReportingEnabled = false;
      };
    };
  };

  home.file."Desktop/.stignore".text = ''
    // Leftovers of the Nextcloud client, and KDE's per-machine view settings
    /.sync_*.db*
    /.nextcloudsync.log
    /.directory
  '';
}
