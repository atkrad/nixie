# This is your system's configuration file.
# Use this to configure your system environment (it replaces /etc/nixos/configuration.nix)
{
  inputs,
  outputs,
  lib,
  config,
  pkgs,
  ...
}:
let
  # GNOME 51's greeter paints #lockDialogGroup from the shell theme.
  # 282a36 is the Dracula background, in place of the stock #222226.
  lockDialogGroup = ''
    #lockDialogGroup {
      background-color: #282a36; }
  '';
  # libXcursor falls back to a theme named "default" when the named theme
  # is missing from XCURSOR_PATH.
  defaultCursorTheme = pkgs.writeTextDir "share/icons/default/index.theme" ''
    [Icon Theme]
    Name=Default
    Comment=Greeter fallback
    Inherits=Dracula-cursors
  '';
  gdmCursorPath = lib.makeSearchPath "share/icons" [
    defaultCursorTheme
    pkgs.dracula-theme
    pkgs.adwaita-icon-theme
  ];
  gdmShellData = pkgs.runCommand "gdm-gnome-shell-data" { nativeBuildInputs = [ pkgs.glib ]; } ''
    orig=${pkgs.gnome-shell}/share/gnome-shell
    work=$TMPDIR/theme
    mkdir -p "$work"
    while IFS= read -r res; do
      rel="''${res#/org/gnome/shell/theme/}"
      mkdir -p "$work/$(dirname "$rel")"
      gresource extract "$orig/gnome-shell-theme.gresource" "$res" > "$work/$rel"
    done < <(gresource list "$orig/gnome-shell-theme.gresource")

    for css in gnome-shell-dark.css gnome-shell-light.css; do
      substituteInPlace "$work/$css" \
        --replace-fail '#lockDialogGroup {
      background-color: #222226; }' '${lockDialogGroup}'
    done
    substituteInPlace "$work/gnome-shell-high-contrast.css" \
      --replace-fail '#lockDialogGroup {
      background-color: #000000; }' '${lockDialogGroup}'

    {
      echo '<?xml version="1.0" encoding="UTF-8"?>'
      echo '<gresources><gresource prefix="/org/gnome/shell/theme">'
      find "$work" -type f -printf '%P\n' | sort | while IFS= read -r rel; do
        printf '    <file>%s</file>\n' "$rel"
      done
      echo '</gresource></gresources>'
    } > "$TMPDIR/gnome-shell-theme.gresource.xml"
    mkdir -p "$out"
    glib-compile-resources "$TMPDIR/gnome-shell-theme.gresource.xml" \
      --sourcedir="$work" \
      --target="$out/gnome-shell-theme.gresource"

    for item in "$orig"/*; do
      name=$(basename "$item")
      if [ "$name" = gnome-shell-theme.gresource ]; then
        continue
      fi
      ln -s "$item" "$out/$name"
    done

    gresource extract "$out/gnome-shell-theme.gresource" \
      /org/gnome/shell/theme/gnome-shell-dark.css | grep -q '#282a36'
  '';
in
{
  # You can import other NixOS modules here
  imports = [
    # If you want to use modules your own flake exports (from modules/nixos):

    # Or modules from other flakes (such as nixos-hardware):
    # inputs.hardware.nixosModules.common-cpu-amd
    # inputs.hardware.nixosModules.common-ssd

    # I also split up my configuration and import pieces of it here:
    ./fonts
    ./locate
    ./gnupg
    ./nix-ld
    ./ollama
    ./appimage
    ./plymouth

    # Import your generated (nixos-generate-config) hardware configuration
    ./nixie-ci-hardware-configuration.nix
  ];

  nixpkgs = {
    # You can add overlays here
    overlays = [
      # Add overlays your own flake exports (from overlays and pkgs dir):
      outputs.overlays.additions
      outputs.overlays.modifications
      outputs.overlays.unstable-packages
      outputs.overlays.unstable-modifications

      # You can also add overlays exported from other flakes:
      # neovim-nightly-overlay.overlays.default

      # Or define it inline, for example:
      # (final: prev: {
      #   hi = final.hello.overrideAttrs (oldAttrs: {
      #     patches = [ ./change-hello-to-hi.patch ];
      #   });
      # })
    ];
    # Configure your nixpkgs instance
    config = {
      # Disable if you don't want unfree packages
      allowUnfree = true;
    };
  };

  nix =
    let
      flakeInputs = lib.filterAttrs (_: lib.isType "flake") inputs;
    in
    {
      settings = {
        # Enable flakes and new 'nix' command
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        # Disable global registry
        flake-registry = "";
        # Workaround for https://github.com/NixOS/nix/issues/9574
        nix-path = config.nix.nixPath;
      };
      # Disable channels
      channel.enable = false;

      # Make flake registry and nix path match flake inputs
      registry = lib.mapAttrs (_: flake: { inherit flake; }) flakeInputs;
      nixPath = lib.mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;

      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
      };
    };

  boot = {
    kernelParams = [ "i915.fastboot=1" ];
    kernelModules = [
      "i915"
      "kvm-amd"
      "kvm-intel"
    ];
    supportedFilesystems = [ "ntfs" ];
    loader = {
      efi.canTouchEfiVariables = true;
      systemd-boot.configurationLimit = 3;
      # Use the systemd-boot EFI boot loader.
      systemd-boot.enable = true;
    };
  };

  networking = {
    hostName = "nixie-ci";
    hostId = "932d7537"; # head -c4 /dev/urandom | od -A none -t x4
    nameservers = [
      "1.1.1.1"
      "1.0.0.1"
    ];
  };

  networking.firewall = {
    enable = true;
    allowPing = false;
    allowedTCPPorts = [ 8080 ];
  };

  # Pick only one of the below networking options.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  networking.networkmanager = {
    enable = true; # Easiest to use and most distros use this by default.

    # one of "OFF", "ERR", "WARN", "INFO", "DEBUG", "TRACE"
    logLevel = "INFO";

    # may generate problems
    wifi = {
      scanRandMacAddress = false;
      powersave = false;
    };
  };

  # Set your time zone.
  time.timeZone = "Europe/Amsterdam";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  console = {
    earlySetup = true;
    font = "ter-powerline-v32n";
    keyMap = "us";
    packages = with pkgs; [
      terminus_font
      powerline-fonts
    ];
    colors = [
      "282a36" # redefine 'black'          as 'dracula-bg'
      "6272a4" # redefine 'bright-black'   as 'dracula-comment'
      "ff5555" # redefine 'red'            as 'dracula-red'
      "ff7777" # redefine 'bright-red'     as '#ff7777'
      "50fa7b" # redefine 'green'          as 'dracula-green'
      "70fa9b" # redefine 'bright-green'   as '#70fa9b'
      "f1fa8c" # redefine 'brown'          as 'dracula-yellow'
      "ffb86c" # redefine 'bright-brown'   as 'dracula-orange'
      "bd93f9" # redefine 'blue'           as 'dracula-purple'
      "cfa9ff" # redefine 'bright-blue'    as '#cfa9ff'
      "ff79c6" # redefine 'magenta'        as 'dracula-pink'
      "ff88e8" # redefine 'bright-magenta' as '#ff88e8'
      "8be9fd" # redefine 'cyan'           as 'dracula-cyan'
      "97e2ff" # redefine 'bright-cyan'    as '#97e2ff'
      "f8f8f2" # redefine 'white'          as 'dracula-fg'
      "ffffff" # redefine 'bright-white'   as '#ffffff'
    ];
  };

  services.desktopManager.gnome.enable = true;
  # GDM is its own session and does not read Home Manager. extraPackages
  # puts the theme files on the greeter's data path.
  services.displayManager.gdm = {
    enable = true;
    extraPackages = [
      pkgs.dracula-theme
      pkgs.unstable.dracula-icon-theme
    ];
  };

  # display-manager.service does not start the greeter. GDM opens a PAM
  # session that only copies PATH and XDG_DATA_DIRS, so the theme variables
  # have to be added there or gnome-shell never sees them.
  security.pam.services.gdm-launch-environment.rules.session.theme-env = {
    control = "required";
    modulePath = "${config.security.pam.package}/lib/security/pam_env.so";
    order = config.security.pam.services.gdm-launch-environment.rules.session.env-greeter.order + 10;
    settings = {
      readenv = 0;
      conffile = pkgs.writeText "gdm-theme-env" ''
        GNOME_SHELL_DATADIR DEFAULT=${gdmShellData}
        XCURSOR_PATH        DEFAULT=${gdmCursorPath}
        XCURSOR_THEME       DEFAULT=Dracula-cursors
      '';
    };
  };

  # mkBefore wins over greeter-dconf-defaults, which is appended later
  # and would otherwise take the same keys.
  programs.dconf.profiles.gdm.databases = lib.mkBefore [
    {
      settings."org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        gtk-theme = "Dracula";
        icon-theme = "Dracula";
        cursor-theme = "Dracula-cursors";
        accent-color = "purple";
      };
    }
  ];

  # Enable fingerprint
  services.fprintd.enable = false;
  security.pam.services.login.fprintAuth = false;

  # fwupd is a simple daemon allowing you to update some devices' firmware.
  services.fwupd.enable = true;

  # Enable CUPS to print documents.
  services.printing = {
    enable = true;
    drivers = with pkgs; [ hplip ];
  };

  # Resolve *.local (mDNS) for network printers and other LAN services.
  # Without nssmdns4/nssmdns6, avahi-resolve works but getent/CUPS/curl often cannot.
  # This HP printer answers IPP on IPv6 only; IPv4 ARP works but TCP/ICMP time out.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    nssmdns6 = true;
    openFirewall = true;
  };

  services.flatpak.enable = true;

  services.cato-client.enable = true;

  # OPSWAT loads its license from /usr/lib/cato/license.cfg. The package
  # keeps that file under $out/lib/cato, and NixOS has no /usr/lib.
  systemd.tmpfiles.rules = [
    "d /usr/lib 0755 root root -"
    "L+ /usr/lib/cato - - - - ${pkgs.cato-client}/lib/cato"
  ];

  services.udev.packages = with pkgs; [
    vial
    via
  ];

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # Accelerated Video Playback
  nixpkgs.config.packageOverrides = pkgs: {
    vaapiIntel = pkgs.vaapiIntel.override { enableHybridCodec = true; };
  };
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-gpu-tools
      libva-vdpau-driver
      libvdpau-va-gl
      intel-media-driver
      intel-compute-runtime
      libva
      libva-utils
      libGL
      libGLU
      vulkan-loader
      vulkan-validation-layers
      vpl-gpu-rt
    ];
  };

  # Docker
  virtualisation.docker = {
    enable = true;
    autoPrune = {
      enable = true;
      dates = "weekly"; # Specification (in the format described by systemd.time(7)) of the time at which the prune will occur.
    };
  };

  security.polkit.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  programs.gpaste.enable = true;
  programs.zsh.enable = true;
  programs.direnv = {
    enable = true;
    settings = {
      global = {
        log_format = "-";
        log_filter = "^$";
      };
    };
  };

  # Define a user account. Don't forget to set a password with 'passwd'.
  users.users.mohammad = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "docker"
    ]; # Enable 'sudo' for the user.
    initialPassword = "nixie";
    shell = pkgs.zsh;
  };

  environment = {
    # ZSH link for system package completion
    pathsToLink = [ "/share/zsh" ];
    shells = [
      pkgs.zsh
      pkgs.bash
    ];
    # List packages installed in system profile.
    systemPackages = with pkgs; [
      nano
      wget
      pciutils
      usbutils
      gparted
      nixd
      exfatprogs
    ];
    gnome.excludePackages = with pkgs; [
      baobab
      epiphany
      gnome-tour
      gnome-connections
      totem
      geary
      gnome-logs
      gnome-maps
      simple-scan
      gnome-music
      gnome-contacts
      gnome-characters
      gnome-disk-utility
    ];
    # Note: https://github.com/NixOS/nixpkgs/issues/195936
    variables.GST_PLUGIN_SYSTEM_PATH_1_0 = lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" [
      pkgs.gst_all_1.gst-plugins-good
      pkgs.gst_all_1.gst-plugins-bad
      pkgs.gst_all_1.gst-plugins-ugly
      pkgs.gst_all_1.gst-plugins-base
    ];
    # Alder Lake VA-API uses the iHD driver from intel-media-driver.
    # Vulkan comes from Mesa. Do not set VK_ICD_FILENAMES to intel-media-driver:
    # that package has no Vulkan ICD, and the override hides Mesa's Intel driver.
    variables.LIBVA_DRIVER_NAME = "iHD";
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "22.11"; # Did you read the comment?
}
