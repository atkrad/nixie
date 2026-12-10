{
  stdenvNoCC,
  fetchFromGitHub,
  lib,
}:
stdenvNoCC.mkDerivation {
  pname = "plymouth-dracula-theme";
  version = "0-unstable-2021-01-14";

  src = fetchFromGitHub {
    owner = "dracula";
    repo = "plymouth";
    rev = "37aa09b27ecee4a825b43d2c1d20b502e8f19c96";
    hash = "sha256-7YwkBzkAND9lfH2ewuwna1zUkQStBBx4JHGw3/+svhA=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/plymouth/themes/dracula
    cp dracula/* $out/share/plymouth/themes/dracula
    substituteInPlace $out/share/plymouth/themes/dracula/dracula.plymouth \
      --replace-fail "/usr/" "$out/"
    runHook postInstall
  '';

  meta = {
    description = "Dark Dracula theme for Plymouth";
    homepage = "https://github.com/dracula/plymouth";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
