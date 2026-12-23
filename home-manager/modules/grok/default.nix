{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.programs.grok-build;
  tomlFormat = pkgs.formats.toml { };

  mkToml = name: value: tomlFormat.generate name value;

  mkMutableMerge =
    path: staticSettings:
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "toml";
      empty = "{}";
      # Declared keys win. Keys Grok or the user added stay in the writable file.
      jqOperation = "$dynamic * $static";
      inherit path staticSettings;
    };

  configPath = "${config.home.homeDirectory}/${cfg.configDir}/config.toml";
  pagerPath = "${config.home.homeDirectory}/${cfg.configDir}/pager.toml";
  keybindingsPath = "${config.home.homeDirectory}/${cfg.configDir}/keybindings.toml";

  settingsFile = mkToml "grok-build-config.toml" cfg.settings;
  pagerFile = mkToml "grok-build-pager.toml" cfg.pager;
  keybindingsFile = mkToml "grok-build-keybindings.toml" cfg.keybindings;
in
{
  options.programs.grok-build = {
    enable = lib.mkEnableOption "Grok Build user settings";

    configDir = lib.mkOption {
      type = lib.types.str;
      default = ".grok";
      description = ''
        Directory under the home directory that holds Grok Build's user
        files. Matches the default {env}`GROK_HOME` layout.
      '';
    };

    mutableSettings = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Merge declared TOML into writable files during activation, preserving
        keys Grok writes itself. Grok rewrites {file}`config.toml` from
        {command}`/settings` and {command}`/theme`, so the default keeps that
        file mutable. Set this to false only if those saves should fail and
        Home Manager should own the files as store symlinks.
      '';
    };

    settings = lib.mkOption {
      type = tomlFormat.type;
      default = { };
      defaultText = lib.literalExpression "{ }";
      example = lib.literalExpression ''
        {
          ui.theme = "terminal";
          features.terminal_theme = true;
          models.default = "default";
        }
      '';
      description = ''
        Configuration written to {file}`$GROK_HOME/config.toml`.
        Any key from the Grok Build configuration reference is accepted.
        See the Grok user guide, Configuration reference.
      '';
    };

    pager = lib.mkOption {
      type = tomlFormat.type;
      default = { };
      defaultText = lib.literalExpression "{ }";
      example = lib.literalExpression ''
        {
          scrollback.layout.outer_vpad = 1;
        }
      '';
      description = ''
        Configuration written to {file}`$GROK_HOME/pager.toml`.
        This file controls TUI layout, animation, and block styling.
      '';
    };

    keybindings = lib.mkOption {
      type = tomlFormat.type;
      default = { };
      defaultText = lib.literalExpression "{ }";
      example = lib.literalExpression ''
        {
          agent_screen.open_settings = "F6";
        }
      '';
      description = ''
        Configuration written to {file}`$GROK_HOME/keybindings.toml`.
        Custom keys also need {option}`settings.features.keybindings`
        or {env}`GROK_KEYBINDINGS`.
      '';
    };
  };

  config = lib.mkMerge [
    {
      # The overlay packages the unified CLI as pkgs.grok-build.
      programs.grok-build = {
        enable = true;
        settings = {
          ui.theme = "terminal";
          features.terminal_theme = true;
        };
      };
    }

    (lib.mkIf cfg.enable {
      home.packages = [ pkgs.grok-build ];

      home.activation = {
        grokBuildMutableConfig = lib.mkIf (cfg.mutableSettings && cfg.settings != { }) (
          lib.hm.dag.entryAfter [ "linkGeneration" ] (mkMutableMerge configPath settingsFile)
        );

        grokBuildMutablePager = lib.mkIf (cfg.mutableSettings && cfg.pager != { }) (
          lib.hm.dag.entryAfter [ "linkGeneration" ] (mkMutableMerge pagerPath pagerFile)
        );

        grokBuildMutableKeybindings = lib.mkIf (cfg.mutableSettings && cfg.keybindings != { }) (
          lib.hm.dag.entryAfter [ "linkGeneration" ] (mkMutableMerge keybindingsPath keybindingsFile)
        );

        grokBuildImmutableConfig = lib.mkIf (!cfg.mutableSettings && cfg.settings != { }) (
          lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ] (
            lib.hm.generators.mkImpureConfigCleanup {
              file = config.home.file."${cfg.configDir}/config.toml";
            }
          )
        );

        grokBuildImmutablePager = lib.mkIf (!cfg.mutableSettings && cfg.pager != { }) (
          lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ] (
            lib.hm.generators.mkImpureConfigCleanup {
              file = config.home.file."${cfg.configDir}/pager.toml";
            }
          )
        );

        grokBuildImmutableKeybindings = lib.mkIf (!cfg.mutableSettings && cfg.keybindings != { }) (
          lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ] (
            lib.hm.generators.mkImpureConfigCleanup {
              file = config.home.file."${cfg.configDir}/keybindings.toml";
            }
          )
        );
      };

      home.file = {
        "${cfg.configDir}/config.toml" = lib.mkIf (!cfg.mutableSettings && cfg.settings != { }) {
          source = settingsFile;
        };

        "${cfg.configDir}/pager.toml" = lib.mkIf (!cfg.mutableSettings && cfg.pager != { }) {
          source = pagerFile;
        };

        "${cfg.configDir}/keybindings.toml" = lib.mkIf (!cfg.mutableSettings && cfg.keybindings != { }) {
          source = keybindingsFile;
        };
      };
    })
  ];
}
