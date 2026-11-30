{ userSettings, ... }:

{
  sops.secrets.arffornia_vault_token = {
    sopsFile = ../../../secrets/arffornia-vault-token.yaml;
    owner = userSettings.username;
    mode = "0400";
  };

  systemd.tmpfiles.rules = [
    "L+ /home/${userSettings.username}/.vault-token - - - - /run/secrets/arffornia_vault_token"
  ];
}
