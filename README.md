# Nixie [![built with nix](https://img.shields.io/badge/Built_with_Nix-7EBAE4?style=flat&logo=nixos&logoColor=white&labelColor=5277C3)](https://builtwithnix.org)

Nixie is my NixOS and Home Manager configuration. The host I use is `nixie-ci`, a Lenovo ThinkPad T14 with GNOME, Ghostty, and Neovim. The desktop theme is Dracula.

![Nixie desktop with Neovim on the left and a colorized ll listing on the right](screenshot.png)

## Hosts

- `nixie-ci`: ThinkPad T14. System config is `nixos/nixie-ci.nix`. User config is `home-manager/nixie-ci.nix`.
- `nixie-lab`: GMKtec NucBox G3 Plus. This host is unfinished. `nixos/nixie-lab.nix` imports `nixos/nixie-lab-hardware-configuration.nix`, and `home-manager/nixie-lab.nix` imports `home-manager/modules/thefuck`. Both files are missing, so the lab flake outputs do not evaluate.

## Prerequisites

- NixOS
- Git

A NixOS install already includes Nix. Enable flakes before the first build.

## Install

1. Install Git if the machine does not have it:

   ```sh
   nix-shell -p git
   ```

2. Clone this repository:

   ```sh
   git clone https://github.com/atkrad/nixie.git
   cd nixie
   ```

3. Build and activate the system. On a fresh NixOS install, pass the flake options on the command line:

   ```sh
   sudo nixos-rebuild switch --flake .#nixie-ci --option experimental-features "nix-command flakes"
   ```

   After that first switch, `nixos/nixie-ci.nix` keeps flakes enabled.

4. Activate Home Manager. The first switch uses the flake dev shell, which includes the Home Manager CLI:

   ```sh
   nix develop --command home-manager switch --flake .#nixie-ci
   ```

   After that switch, `home-manager` is on your `PATH`.

`nixos/nixie-ci-hardware-configuration.nix` matches this ThinkPad. On other hardware, generate a new file with `nixos-generate-config` and point the host config at it.

The Home Manager configs use username `mohammad` and home directory `/home/mohammad`.

If Home Manager reports that a file already exists, rerun the switch with `-b backup`.

## Update and roll back

Update flake inputs:

```sh
nix flake update
git add flake.lock
git commit -m "flake.lock: Update"
```

Apply the update:

```sh
sudo nixos-rebuild switch --flake .#nixie-ci
home-manager switch --flake .#nixie-ci
```

Roll back:

```sh
sudo nixos-rebuild switch --rollback
home-manager switch --rollback
```

`home-manager generations` lists past Home Manager generations.

## Repository structure

- `nixos/`: system configuration for each host, including hardware files
- `home-manager/`: user configuration and personal Home Manager modules
- `modules/`: reusable NixOS and Home Manager modules exported by the flake
- `overlays/`: package overrides
- `pkgs/`: custom packages

## Add a module

Personal Home Manager module:

1. Create `home-manager/modules/yourmodule/default.nix`
2. Import it from `home-manager/nixie-ci.nix`

Personal NixOS module:

1. Create `nixos/yourmodule/default.nix`
2. Import it from `nixos/nixie-ci.nix`

Reusable modules belong in `modules/home-manager/` or `modules/nixos/`. Export them from the `default.nix` in that directory.

## Add a package

Add user packages to `home.packages`. Add system packages to `environment.systemPackages`.

```nix
home.packages = with pkgs; [
  vim
  firefox
];
```

## Neovim

Leader is `Space`. In insert mode, `Alt-Space` exits insert and opens the leader menu. Press `Space` and wait for which-key, or read the [keymap list](docs/neovim-keymaps.md).

Language servers come from the Neovim module: `gopls`, `lua-language-server`, and `nil`.

## Troubleshooting

### Neovim

- Run `:checkhealth`
- Confirm `gopls`, `lua-language-server`, and `nil` are on `PATH`

### GPU and video

- Test with `vainfo` and `vdpauinfo`
- For browser acceleration, check `chrome://gpu` or `about:support`
- Set drivers in `hardware.graphics.extraPackages`

### Audio

- Use `pavucontrol` to manage audio devices
- Restart PipeWire with `systemctl --user restart pipewire`

### Nix

- Run `nix doctor`
- Check logs with `journalctl -xe`

## Secrets

Do not commit API keys, passwords, or other secrets.

## Acknowledgements

Thank you to [Misterio77](https://github.com/Misterio77) for [nix-starter-configs](https://github.com/Misterio77/nix-starter-configs). Nixie uses the standard template from that project as its starting layout.

See the [NixOS manual](https://nixos.org/manual/nixos/stable/) and the [Home Manager manual](https://nix-community.github.io/home-manager/).

## License

Licensed under the Apache License, Version 2.0. See [LICENSE](LICENSE).
