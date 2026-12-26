{
  inputs,
  outputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  imports = [
    outputs.homeManagerModules.grok-build
  ];

  programs.grok-build = {
    enable = true;
    settings = {
      ui.theme = "terminal";
      features.terminal_theme = true;
    };
  };
}
