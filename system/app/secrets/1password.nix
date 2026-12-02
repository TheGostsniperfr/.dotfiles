{ userSettings, ... }:

{
  # The CLI must come from programs._1password: the desktop app only trusts an
  # `op` binary owned by the onepassword-cli group, so a nix shell one is refused.
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ userSettings.username ];
  };
}
