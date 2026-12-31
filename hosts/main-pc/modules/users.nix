{ pkgs, ... }:

{
  programs.zsh.enable = true;

  users = {
    defaultUserShell = pkgs.zsh;

    # On a fresh install, set a password with `passwd cxl`.
    users.cxl = {
      isNormalUser = true;
      description = "Callum Collins";
      extraGroups = [
        "networkmanager"
        "wheel"
      ];
    };
  };
}
