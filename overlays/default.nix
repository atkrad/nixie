# This file defines overlays
{ inputs, ... }:
{
  # This one brings my custom packages from the 'pkgs' directory
  additions = final: _prev: import ../pkgs final.pkgs;

  # This one contains whatever you want to overlay
  # You can change versions, add patches, set compilation flags, anything really.
  # https://nixos.wiki/wiki/Overlays
  modifications = final: prev: {
    # example = prev.example.overrideAttrs (oldAttrs: rec {
    # ...
    # });

    # To update cato-client:
    # 1. Read the version from the redirect:
    #    curl -sI https://clientdownload.catonetworks.com/public/clients/cato-client-install.deb | grep -i '^location:'
    # 2. Update version and the URL below.
    # 3. Set hash to "" and run `nix build .#nixosConfigurations.nixie-ci.pkgs.cato-client` to get the new hash.
    # 6.0 ships a Flutter UI under lib/cato. nixpkgs 5.8 only links zlib,
    # so the UI libraries need the GTK stack or autoPatchelf fails.
    cato-client = prev.cato-client.overrideAttrs (oldAttrs: {
      version = "6.0.1.9678";
      src = final.fetchurl {
        url = "https://clients.catonetworks.com/linux/6.0.1.9678/cato-client-install.deb";
        hash = "sha256-Wv2JTlFzqDtjnbpRzOmwIGaW5IEX6K8kGMDvjUrtxmc=";
      };
      buildInputs =
        oldAttrs.buildInputs
        ++ (with final; [
          gtk3
          atk
          cairo
          gdk-pixbuf
          glib
          harfbuzz
          pango
          fontconfig
          libepoxy
          wayland
        ]);
      # cato-sdp-ui is shipped setuid. dpkg-deb's tar fails when the
      # build user cannot set that bit. Drop permissions on extract;
      # the Nix store strips setuid anyway.
      unpackPhase = ''
        runHook preUnpack
        mkdir source
        dpkg-deb --fsys-tarfile "$src" | tar -x --no-same-permissions --no-same-owner -C source
        cd source
        runHook postUnpack
      '';
      # OPSWAT returns -47 (invalid signature) if its libwa*.so files are
      # rewritten. autoPatchelf still has to patch the Cato binaries, and
      # DT_RPATH (not RUNPATH) lets those binaries resolve libstdc++ and the
      # sibling libwa*.so for the unmodified libraries.
      patchelfFlags = (oldAttrs.patchelfFlags or [ ]) ++ [ "--force-rpath" ];
      preFixup = ''
        ${oldAttrs.preFixup or ""}
        restoreOpswatLibs() {
          local restore
          restore=$(mktemp -d)
          dpkg-deb --fsys-tarfile "$src" | tar -x --no-same-permissions --no-same-owner -C "$restore"
          cp -a "$restore"/usr/lib/cato/libwa* "$out/lib/cato/"
          rm -rf "$restore"
        }
        postFixupHooks+=(restoreOpswatLibs)
      '';
    });

    # To update Cursor:
    # 1. Get the latest version and build hash from the update API:
    #    curl -s "https://api2.cursor.sh/updates/api/update/linux-x64/cursor/0.0.0/0000000000000000000000000000000000000000000000000000000000000000/dev"
    # 2. Update `version` and the build hash in the URL below.
    # 3. Set hash to "" and run `nix build .#nixosConfigurations.nixie-ci.pkgs.code-cursor` to get the new hash.
    code-cursor =
      let
        version = "3.37.7";
        pname = "cursor";
        appImageSrc = final.fetchurl {
          url = "https://downloads.cursor.com/production/be9b735cfbfa6dbd3e7a13d4dc8ec8b7f98e3d6e/linux/x64/Cursor-${version}-x86_64.AppImage";
          hash = "sha256-6aP/SAuHk4y3Q+2f3qtlpCnWS12v9mYMNSXtTS87WeA=";
        };
      in
      prev.code-cursor.overrideAttrs (oldAttrs: {
        inherit version;
        src = final.appimageTools.extract {
          inherit pname version;
          src = appImageSrc;
        };
        sourceRoot = "${pname}-${version}-extracted/usr/share/cursor";
        # This release ships rg under @cursor/ripgrep-linux-x64. nixpkgs removes
        # the VS Code ripgrep path, which this AppImage does not have.
        postPatch =
          prev.lib.replaceStrings
            [ "resources/app/node_modules/@vscode/ripgrep/bin/rg" ]
            [
              "resources/app/node_modules/@cursor/ripgrep-linux-x64/bin/rg"
            ]
            oldAttrs.postPatch;
        # cursor agent otherwise installs and runs ~/.local/bin/cursor-agent.
        postInstall = (oldAttrs.postInstall or "") + ''
          for launcher in $out/lib/cursor/bin/cursor $out/lib/cursor/bin/grok-build; do
            bash ${./patch-cursor-agent-launcher.sh} "$launcher" ${final.grok-build}/bin/cursor-agent
          done
        '';
      });

    # To update grok-build, the unified CLI:
    # 1. Read the version:
    #    curl -fsSL https://x.ai/cli/unified/latest
    # 2. Update `version` below. The artifact is
    #    https://x.ai/cli/unified/agent-host-<version>-linux-x86_64
    # 3. Set hash to "" and run `nix build .#nixosConfigurations.nixie-ci.pkgs.grok-build` to get the new hash.
    grok-build =
      let
        version = "2.0.31";
        src = final.fetchurl {
          url = "https://x.ai/cli/unified/agent-host-${version}-linux-x86_64";
          hash = "sha256-CW3MJsYlx0XcBFdhtcowJcLJW5VPBJrx3ktK9uxih/w=";
        };
      in
      final.stdenvNoCC.mkDerivation {
        pname = "grok-build";
        inherit version src;

        dontUnpack = true;
        dontBuild = true;
        dontStrip = true;

        nativeBuildInputs = [
          final.makeWrapper
          final.installShellFiles
        ];

        installPhase = ''
          runHook preInstall

          install -Dm755 "$src" "$out/libexec/grok-build/grok"
          makeWrapper "$out/libexec/grok-build/grok" "$out/bin/grok" \
            --set GROK_DISABLE_AUTOUPDATER 1
          ln -s grok "$out/bin/agent"
          ln -s grok "$out/bin/cursor-agent"

          installShellCompletion --cmd grok \
            --bash <("$out/bin/grok" completions bash) \
            --fish <("$out/bin/grok" completions fish) \
            --zsh <("$out/bin/grok" completions zsh)

          runHook postInstall
        '';

        meta = {
          description = "Grok Build unified CLI";
          homepage = "https://grok.com/product/build";
          license = final.lib.licenses.unfree;
          platforms = [ "x86_64-linux" ];
          mainProgram = "grok";
          sourceProvenance = [ final.lib.sourceTypes.binaryNativeCode ];
        };
      };

    # GNOME 51 needs GPaste 51. nixpkgs still packages 45.5, and its schema
    # patch targets the old settings file.
    gpaste = prev.gpaste.overrideAttrs (oldAttrs: rec {
      version = "51.3";
      src = final.fetchurl {
        url = "https://www.imagination-land.org/files/gpaste/GPaste-${version}.tar.xz";
        hash = "sha256-rHtmsbojSPCfgwPhA+5VvSa9nf9y7YJWTEXd+eGJI+U=";
      };
      patches = [
        ./gpaste-fix-paths.patch
      ];
      postPatch = ''
        substituteInPlace src/libgpaste/gpaste-3/gpaste-settings.c \
          --subst-var-by gschemasCompiled ${final.glib.makeSchemaPath (placeholder "out") "gpaste-${version}"}
      '';
      # dbus-1's interfaces_dir is an absolute /etc path. Keep the XML in $out.
      mesonFlags = oldAttrs.mesonFlags ++ [
        (final.lib.mesonOption "dbus-interfaces-dir" "${placeholder "out"}/share/dbus-1/interfaces")
      ];
      nativeBuildInputs = with final; [
        gobject-introspection
        meson
        ninja
        pkg-config
        vala
        desktop-file-utils
        wrapGAppsHook4
      ];
      buildInputs = with final; [
        glib
        gtk4
        gcr_4
        libadwaita
        pango
        # libmutter-51.pc does not propagate these, so meson cannot see them.
        libx11
        libxfixes
        libxi
        libglvnd
        wayland
        gsettings-desktop-schemas
        at-spi2-core
        libxkbcommon
        lcms2
        graphene
        pixman
        mutter
        libsodium
        sqlite
        libsecret
        libpwquality
        dbus
      ];
    });

    # To update dracula-icon-theme:
    # 1. Read HEAD from https://github.com/m4thewz/dracula-icons
    # 2. Prefetch with:
    #    nix flake prefetch --json github:m4thewz/dracula-icons/<rev>
    # nixpkgs and nixpkgs-unstable still pin 2024-05-26. pkgs.unstablePkgs
    # does not get this overlay, so GNOME and GDM use pkgs.dracula-icon-theme.
    dracula-icon-theme = prev.dracula-icon-theme.overrideAttrs (_: {
      version = "0-unstable-2025-08-02";
      src = final.fetchFromGitHub {
        owner = "m4thewz";
        repo = "dracula-icons";
        rev = "de2a8edd94608ba0ac4dcf5a187af0ffaa511ebc";
        hash = "sha256-JUjC6oalD7teSzzdMqLTXn7eJTZQbPP/oDeLBC7bG6E=";
      };
    });

    # Neovim 0.13 renamed nvim.desktop to org.neovim.nvim.desktop.
    # The 26.11 wrapper still deletes the old name, so wrapping
    # pkgs.unstablePkgs.neovim-unwrapped fails before the substitute step.
    wrapNeovimUnstable =
      neovim: config:
      (prev.wrapNeovimUnstable neovim config).overrideAttrs (old: {
        postBuild =
          prev.lib.replaceStrings
            [
              ''
                rm $out/share/applications/nvim.desktop
                substitute ${neovim}/share/applications/nvim.desktop $out/share/applications/nvim.desktop \
              ''
            ]
            [
              ''
                desktopName=nvim.desktop
                if [ -e ${neovim}/share/applications/org.neovim.nvim.desktop ]; then
                  desktopName=org.neovim.nvim.desktop
                fi
                rm -f "$out/share/applications/$desktopName"
                substitute "${neovim}/share/applications/$desktopName" "$out/share/applications/$desktopName" \
              ''
            ]
            old.postBuild;
      });
  };

  # When applied, the unstable nixpkgs set (declared in the flake inputs) will
  # be accessible through 'pkgs.unstablePkgs'
  unstable-packages = final: _prev: {
    unstablePkgs = import inputs.nixpkgs-unstable {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };

  # Kept so configs can pin unstable packages here. nixpkgs-unstable already
  # has current nvim-dap, so there is nothing to override.
  unstable-modifications = _final: _prev: { };
}
