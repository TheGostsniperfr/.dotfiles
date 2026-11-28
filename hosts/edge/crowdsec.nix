{ ... }:

# CrowdSec Local API for the homelab, here because edge is the only guest that is always on.
# The Kubernetes agents (arffornia/infra k8s/config/crowdsec) send their alerts to it and
# register themselves with a token. Steps outside Git: hosts/edge/README.md.
# Module: https://search.nixos.org/options?channel=unstable&query=services.crowdsec
# Config reference: https://docs.crowdsec.net/docs/configuration/crowdsec_configuration/
{
  services.crowdsec = {
    enable = true;
    autoUpdateService = true;

    hub.collections = [
      "crowdsecurity/linux"
      "crowdsecurity/sshd"
    ];

    localConfig = {
      acquisitions = [
        {
          source = "journalctl";
          journalctl_filter = [ "_SYSTEMD_UNIT=sshd.service" ];
          labels.type = "syslog";
        }
      ];

      # Default profile of the CrowdSec packages: a 4h ban for any IP-scoped alert.
      profiles = [
        {
          name = "default_ip_remediation";
          filters = [ "Alert.Remediation == true && Alert.GetScope() == \"Ip\"" ];
          decisions = [
            {
              type = "ban";
              duration = "4h";
            }
          ];
          on_success = "break";
        }
      ];
    };

    settings = {
      lapi.credentialsFile = "/var/lib/crowdsec/state/local_api_credentials.yaml";
      # Community blocklist, and sharing of our signals (free tier).
      capi.credentialsFile = "/var/lib/crowdsec/state/online_api_credentials.yaml";

      general.api.server = {
        enable = true;
        listen_uri = "192.168.1.4:8080";
        # Agents in the cluster reach the LAN from the node addresses.
        # auto_registration and ${VAR} expansion: see the config reference above.
        auto_registration = {
          enabled = true;
          # Expanded by CrowdSec from the EnvironmentFile below, kept out of the Nix store.
          token = "\${CROWDSEC_REGISTRATION_TOKEN}";
          allowed_ranges = [ "192.168.1.0/24" ];
        };
      };
    };
  };

  # Same value as Vault kvv2/crowdsec/lapi registration_token, written by hand once.
  systemd.services.crowdsec.serviceConfig.EnvironmentFile = "/var/lib/crowdsec/registration.env";

  networking.firewall.allowedTCPPorts = [ 8080 ];
}
