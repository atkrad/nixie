{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  programs.eza = {
    enable = true;
    icons = "auto";
    colors = "auto";
    git = true;
  };

  # Dracula theme for eza: https://github.com/dracula/eza
  home.sessionVariables = {
    EZA_COLORS = "uu=36:uR=31:un=35:gu=37:da=2;34:ur=34:uw=95:ux=36:ue=36:gr=34:gw=35:gx=36:tr=34:tw=35:tx=36:xx=95:";
  };
}
