{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  # Dracula theme for GNU grep: https://github.com/dracula/grep
  programs.grep = {
    enable = true;
    colors = {
      mt = "1;38;2;255;85;85";
      fn = "38;2;255;121;198";
      ln = "38;2;80;250;123";
      bn = "38;2;80;250;123";
      se = "38;2;139;233;253";
    };
  };
}
