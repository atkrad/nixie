{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    #gnomeExtensions.persian-calendar
    gnomeExtensions.tiling-shell
    gnomeExtensions.dash-to-dock
    gnomeExtensions.user-themes
    gnomeExtensions.appindicator
    gnomeExtensions.blur-my-shell
    gnomeExtensions.auto-move-windows
    dracula-icon-theme
    gdm-settings
    gnome-tweaks
    gnome-boxes
  ];

  gtk = {
    enable = true;
    theme = {
      name = "Dracula";
      package = pkgs.dracula-theme;
    };
    iconTheme = {
      name = "Dracula";
      package = pkgs.unstable.dracula-icon-theme;
    };
    cursorTheme = {
      name = "Dracula-cursors";
      package = pkgs.dracula-theme;
    };
    gtk4 = {
      theme = {
        name = "Dracula";
        package = pkgs.dracula-theme;
      };
    };
  };

  dconf = {
    enable = true;
    settings = {
      "org/gnome/desktop/input-sources" = {
        sources = [
          (lib.hm.gvariant.mkTuple [
            "xkb"
            "us"
          ])
          (lib.hm.gvariant.mkTuple [
            "xkb"
            "ir"
          ])
        ];
        per-window = false;
      };
      "org/gnome/Console" = {
        #font-scale = 1.3;
        theme = "auto";
      };
      "org/gnome/desktop/calendar" = {
        show-weekdate = false;
      };
      "org/gnome/desktop/interface" = {
        gtk-theme = "Dracula"; # e.g. "Adwaita", "Dracula"
        show-battery-percentage = true;
        color-scheme = "prefer-dark";
        font-name = "Adwaita Sans 11";
        document-font-name = "Adwaita Sans 12";
        monospace-font-name = "JetbrainsMono Nerd Font 12";
        # GTK 4 on Wayland draws grayscale, and this panel is about 162 PPI.
        # Slight hinting keeps glyph shapes. Full hinting snaps them to the grid.
        font-antialiasing = "grayscale";
        font-hinting = "slight";
        locate-pointer = true;
      };
      "org/gnome/settings-daemon/plugins/power" = {
        power-button-action = "suspend";
      };
      "org/gnome/desktop/wm/preferences" = {
        theme = "Dracula"; # e.g. "", "Dracula"
        workspace-names = [
          "main"
          "dev"
          "etc"
        ];
        button-layout = "appmenu:minimize,close";
      };
      "org/gnome/shell/extensions/user-theme" = {
        name = "Dracula"; # e.g. "", "Dracula"
      };
      # Blur my Shell defaults to overriding popup colors. That paints the
      # calendar menu with the GNOME accent and hides the Dracula shell theme.
      "org/gnome/shell/extensions/blur-my-shell/popup" = {
        override-background = false;
      };
      "org/gnome/desktop/peripherals/mouse" = {
        natural-scroll = false;
      };
      "org/gnome/desktop/peripherals/touchpad" = {
        natural-scroll = false;
        tap-to-click = true;
      };
      "org/gnome/desktop/background" = {
        picture-uri = "file://${inputs.dracula-wallpaper}/first-collection/base.png";
        picture-uri-dark = "file://${inputs.dracula-wallpaper}/first-collection/base.png";
      };
      "org/gnome/desktop/screensaver" = {
        picture-uri = "file://${inputs.dracula-wallpaper}/first-collection/base.png";
      };
      "org/gnome/shell/app-switcher" = {
        current-workspace-only = true;
      };
      "org/gnome/shell/extensions/auto-move-windows" = {
        application-list = [
          "brave-browser.desktop:1"
          "firefox.desktop:1"
          "com.mitchellh.ghostty.desktop:1"
          "cursor.desktop:2"
          "goland.desktop:2"
          "phpstorm.desktop:2"
          "datagrip.desktop:2"
          "postman.desktop:2"
          "teams-for-linux.desktop:3"
          "spotify.desktop:3"
        ];
      };
      "org/gnome/shell/extensions/workspace-indicator" = {
        embed-previews = true;
      };
      "org/gnome/shell" = {
        disable-user-extensions = false;
        enabled-extensions = [
          #"PersianCalendar@oxygenws.com"
          "user-theme@gnome-shell-extensions.gcampax.github.com"
          "tilingshell@ferrarodomenico.com"
          "dash-to-dock@micxgx.gmail.com"
          "GPaste@gnome-shell-extensions.gnome.org"
          "appindicatorsupport@rgcjonas.gmail.com"
          "auto-move-windows@gnome-shell-extensions.gcampax.github.com"
          "workspace-indicator@gnome-shell-extensions.gcampax.github.com"
          "blur-my-shell@aunetx"
        ];
        favorite-apps = [
          "com.mitchellh.ghostty.desktop"
          "firefox.desktop"
          "org.gnome.Nautilus.desktop"
          "postman.desktop"
          "cursor.desktop"
          "goland.desktop"
          "phpstorm.desktop"
          "datagrip.desktop"
        ];
      };
    };
  };
}
