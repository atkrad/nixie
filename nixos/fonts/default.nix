{
  inputs,
  outputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  fonts = {
    enableDefaultPackages = false;
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      nerd-fonts.jetbrains-mono
      vazirmatn
      inter
    ];

    fontconfig = {
      defaultFonts = {
        serif = [
          "Vazirmatn"
          "Noto Serif"
        ];
        sansSerif = [
          "Vazirmatn"
          "Noto Sans"
        ];
        # The Alacritty can't use the emoji category, so I append the emoji fonts as the "monospace" fallback
        # JetBrains Mono has no Persian glyphs, so Vazirmatn follows it.
        monospace = [
          "JetbrainsMono Nerd Font"
          "Vazirmatn"
          "Noto Color Emoji"
        ];
        emoji = [
          "Noto Color Emoji"
          "Noto Emoji"
        ];
      };

      # Adwaita Sans and JetBrains Mono do not cover Persian. Prefer Vazirmatn
      # when the request is tagged as Persian, including fa-IR.
      localConf = ''
        <?xml version="1.0"?>
        <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
        <fontconfig>
          <match target="pattern">
            <test name="lang" compare="contains">
              <string>fa</string>
            </test>
            <edit name="family" mode="prepend" binding="strong">
              <string>Vazirmatn</string>
            </edit>
          </match>
        </fontconfig>
      '';
    };
  };
}
