{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  imports = [
    inputs.self.homeManagerModules.grok-build
  ];

  programs.grok-build = {
    enable = true;
    settings = {
      ui.theme = "terminal";
      features.terminal_theme = true;
    };
  };
}
