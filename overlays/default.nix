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
      buildInputs = oldAttrs.buildInputs ++ (with final; [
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
        version = "3.35.11";
        pname = "cursor";
        appImageSrc = final.fetchurl {
          url = "https://downloads.cursor.com/production/5f33098fd15d430a926ed47b4670d4ee2d1ee805/linux/x64/Cursor-${version}-x86_64.AppImage";
          hash = "sha256-zKnn2BIQuyx3zu7au9t8DWJePcneM/tT6bqZhacgB+s=";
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
      });

    # To update cursor-cli:
    # 1. Get the latest build tag:
    #    curl -fsS https://cursor.com/install | grep -oP 'downloads\.cursor\.com/lab/\K[0-9]{4}\.[0-9]{2}\.[0-9]{2}-[a-f0-9]+'
    # 2. Update the date-hash in the URL and version below.
    # 3. Set hash to "" and run `nix build .#nixosConfigurations.nixie-ci.pkgs.cursor-cli` to get the new hash.
    cursor-cli =
      let
        version = "0-unstable-2026-12-15";
        src = final.fetchurl {
          url = "https://downloads.cursor.com/lab/2026.12.15-99da7c2/linux/x64/agent-cli-package.tar.gz";
          hash = "sha256-r2d3DOiOIL2Scaz59y8rc0qoobTS07VXaRNYztHEY0M=";
        };
      in
      prev.cursor-cli.overrideAttrs (_oldAttrs: {
        inherit version src;
      });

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

    # Neovim 0.13 renamed nvim.desktop to org.neovim.nvim.desktop.
    # The 26.11 wrapper still deletes the old name, so wrapping
    # pkgs.unstable.neovim-unwrapped fails before the substitute step.
    wrapNeovimUnstable =
      neovim: config:
      (prev.wrapNeovimUnstable neovim config).overrideAttrs (old: {
        postBuild = prev.lib.replaceStrings [
          ''
            rm $out/share/applications/nvim.desktop
            substitute ${neovim}/share/applications/nvim.desktop $out/share/applications/nvim.desktop \
          ''
        ] [
          ''
            desktopName=nvim.desktop
            if [ -e ${neovim}/share/applications/org.neovim.nvim.desktop ]; then
              desktopName=org.neovim.nvim.desktop
            fi
            rm -f "$out/share/applications/$desktopName"
            substitute "${neovim}/share/applications/$desktopName" "$out/share/applications/$desktopName" \
          ''
        ] old.postBuild;
      });
  };

  # When applied, the unstable nixpkgs set (declared in the flake inputs) will
  # be accessible through 'pkgs.unstable'
  unstable-packages = final: _prev: {
    unstable = import inputs.nixpkgs-unstable {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };

  # Kept so configs can pin unstable packages here. nixpkgs-unstable already
  # has current nvim-dap, so there is nothing to override.
  unstable-modifications = _final: _prev: { };
}
