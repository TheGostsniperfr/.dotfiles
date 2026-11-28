{ userSettings, ... }:

{
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # The workstation's own key and the GPG authentication subkey (gpg --export-ssh-key 0x43360B8A23B8AF8D!)
  users.users.${userSettings.username}.openssh.authorizedKeys.keyFiles = [
    ./keys/brian-ed25519.pub
    ./keys/brian-gpg.pub
  ];
}
