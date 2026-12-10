{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    docker-credential-helpers # docker-credential-secretservice
  ];

  # Prefer a mutable ~/.docker/config.json over programs.docker-cli.
  # HM would symlink config.json into the Nix store; docker login then fails
  # with "invalid cross-device link" when rewriting that file.
  home.activation.dockerCredsStore = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    docker_dir="${config.home.homeDirectory}/.docker"
    conf="$docker_dir/config.json"
    mkdir -p "$docker_dir"
    if [ -L "$conf" ]; then
      rm -f "$conf"
    fi
    if [ ! -f "$conf" ]; then
      printf '%s\n' '{"credsStore":"secretservice"}' > "$conf"
      chmod 600 "$conf"
    else
      ${lib.getExe pkgs.jq} --arg store secretservice \
        '.credsStore = $store' "$conf" > "$conf.tmp"
      mv "$conf.tmp" "$conf"
      chmod 600 "$conf"
    fi
  '';

  # Dracula theme for Docker BuildKit: https://github.com/dracula/docker
  home.sessionVariables = {
    BUILDKIT_COLORS = "run=189,147,249:cancel=241,250,140:error=255,85,85:warning=241,250,140";
  };
}
